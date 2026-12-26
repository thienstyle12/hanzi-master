import { acceptHMRUpdate, defineStore } from 'pinia'
import { computed, ref } from 'vue'
import { economyApi, type EconomySummary } from '../api/economy'

export const useEconomyStore = defineStore('economy', () => {
  const summary = ref<EconomySummary | null>(null)
  const loading = ref(false)
  const error = ref<string | null>(null)

  const coins = computed(() => summary.value?.coins ?? 0)
  const fishingBait = computed(() => summary.value?.fishingBait ?? 0)
  const premiumBait = computed(() => summary.value?.premiumBait ?? 0)
  const skinKeys = computed(() => summary.value?.skinKeys ?? 0)
  const luckPotions = computed(() => summary.value?.luckPotions ?? 0)
  const luckBuffExpiresAt = computed(() => summary.value?.luckBuffExpiresAt ?? null)
  const luckBuffRemainingSeconds = computed(() => summary.value?.luckBuffRemainingSeconds ?? 0)
  const freeLessonLimit = computed(() => summary.value?.freeLessonLimit ?? 5)
  const lessonUnlockCost = computed(() => summary.value?.lessonUnlockCost ?? 100)
  const unlockedSet = computed(() => new Set(summary.value?.unlockedLessonIds ?? []))
  const unclaimedQuestCount = computed(() => {
    const quests = (summary.value?.dailyQuests ?? []).filter((q) => q.claimable && !q.claimed).length
    const milestones = (summary.value?.dailyMilestones ?? []).filter((m) => m.claimable && !m.claimed).length
    const checkin = summary.value?.weeklyCheckin && !summary.value.weeklyCheckin.checkedInToday ? 1 : 0
    const wheel = summary.value?.luckyWheel && !summary.value.luckyWheel.spunToday ? 1 : 0
    return quests + milestones + checkin + wheel
  })

  function getLessonUnlockCost(lessonNumber: number, courseCodeOrTitle?: string | null): number {
    if (lessonNumber <= freeLessonLimit.value) return 0
    const offset = lessonNumber - (freeLessonLimit.value + 1)
    const upper = (courseCodeOrTitle ?? '').toUpperCase()
    if (upper.includes('HSK4') || upper.includes('HSK 4')) {
      return 400 + offset * 40
    }
    if (upper.includes('HSK3') || upper.includes('HSK 3')) {
      return 300 + offset * 30
    }
    if (upper.includes('HSK2') || upper.includes('HSK 2')) {
      return 200 + offset * 20
    }
    return 100 + offset * 10
  }

  function isLessonUnlocked(lessonNumber: number, lessonId: number, isAdmin = false) {
    if (isAdmin) return true
    if (lessonNumber <= freeLessonLimit.value) return true
    return unlockedSet.value.has(lessonId)
  }

  async function loadSummary() {
    loading.value = true
    error.value = null
    try {
      summary.value = await economyApi.getSummary()
    } catch (err) {
      error.value = err instanceof Error ? err.message : 'Không thể tải ví Xu và nhiệm vụ'
    } finally {
      loading.value = false
    }
  }

  async function unlockLesson(lessonId: number) {
    const res = await economyApi.unlockLesson(lessonId)
    if (summary.value) {
      summary.value.coins = res.remainingCoins
      if (!summary.value.unlockedLessonIds.includes(lessonId)) {
        summary.value.unlockedLessonIds = [...summary.value.unlockedLessonIds, lessonId]
      }
    } else {
      await loadSummary()
    }
    return res
  }

  async function claimQuest(questCode: string) {
    summary.value = await economyApi.claimQuest(questCode)
    return summary.value
  }

  async function claimMilestone(milestoneCode: string) {
    summary.value = await economyApi.claimMilestone(milestoneCode)
    return summary.value
  }

  async function claimWeeklyCheckin() {
    summary.value = await economyApi.claimWeeklyCheckin()
    return summary.value
  }

  async function spinLuckyWheel() {
    const res = await economyApi.spinLuckyWheel()
    return res
  }

  function applySummary(next: EconomySummary) {
    summary.value = next
  }

  function updateWallet(newCoins?: number, newBait?: number, newPremiumBait?: number) {
    if (!summary.value) return
    if (typeof newCoins === 'number') {
      summary.value.coins = newCoins
    }
    if (typeof newBait === 'number') {
      summary.value.fishingBait = newBait
    }
    if (typeof newPremiumBait === 'number') summary.value.premiumBait = newPremiumBait
  }

  function applyLuckBuff(nextPotions: number, expiresAt: string | null, remainingSeconds: number) {
    if (!summary.value) return
    summary.value.luckPotions = nextPotions
    summary.value.luckBuffExpiresAt = expiresAt
    summary.value.luckBuffRemainingSeconds = remainingSeconds
  }

  function reset() {
    summary.value = null
    error.value = null
  }

  return {
    summary,
    loading,
    error,
    coins,
    fishingBait,
    premiumBait,
    skinKeys,
    luckPotions,
    luckBuffExpiresAt,
    luckBuffRemainingSeconds,
    freeLessonLimit,
    lessonUnlockCost,
    unclaimedQuestCount,
    getLessonUnlockCost,
    isLessonUnlocked,
    loadSummary,
    unlockLesson,
    claimQuest,
    claimMilestone,
    claimWeeklyCheckin,
    spinLuckyWheel,
    applySummary,
    updateWallet,
    applyLuckBuff,
    reset,
  }
})

if (import.meta.hot) {
  import.meta.hot.accept(acceptHMRUpdate(useEconomyStore, import.meta.hot))
}
