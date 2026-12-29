<script setup lang="ts">
import RewardText from '../components/RewardText.vue'
import RewardIcon from '../components/RewardIcon.vue'
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { RouterLink } from 'vue-router'
import archeryBg from '../assets/minigames/holyy-archery-bg.webp'
import dungeonBg from '../assets/minigames/holyy-dungeon-thumb.jpg'
import fishingBg from '../assets/minigames/holyy-fishing-bg.webp'
import skinCaseBg from '../assets/minigames/holyy-skin-thumb.jpg'
import wheelBg from '../assets/minigames/holyy-wheel-bg.svg'
import DailyChest from '../components/DailyChest.vue'
import { Swords, FerrisWheel, BookOpen, CalendarCheck, ClipboardCheck, Fish, RefreshCw, RotateCcw, Target } from 'lucide-vue-next'
import CitrusSpin from '../components/CitrusSpin.vue'
import FoxLogo from '../components/FoxLogo.vue'
import { wheelRewards } from '../components/wheelRewards'
import LuckyWheelCard from '../components/LuckyWheelCard.vue'
import SkinRouletteModal from '../components/SkinRouletteModal.vue'
import { socialApi, type SkinItem, type SkinSpinResponse } from '../api/social'
import { useAuthStore } from '../stores/auth'
import { useEconomyStore } from '../stores/economy'
import type { DailyMilestoneItem, DailyQuestItem } from '../api/economy'

const authStore = useAuthStore()
const economyStore = useEconomyStore()
const claimingCode = ref<string | null>(null)
const claimingMilestone = ref<string | null>(null)
const claimingWeekly = ref(false)
const showWheel = ref(false)
const showSkinModal = ref(false)
const skinsCatalog = ref<SkinItem[]>([])
const toastMessage = ref<string | null>(null)
const toastType = ref<'success' | 'error'>('success')
let toastTimer: number | null = null

const wheelSpunToday = computed(() => Boolean(economyStore.summary?.luckyWheel?.spunToday))

const visibleQuests = computed(() =>
  (economyStore.summary?.dailyQuests ?? []).filter(
    (q) => !q.comingSoon && q.questCode !== 'WATCH_AD_SOON',
  ),
)

const completedQuestCount = computed(
  () =>
    economyStore.summary?.completedQuestCount ??
    visibleQuests.value.filter((q) => q.progress >= q.target).length,
)

const totalQuestCount = computed(
  () => economyStore.summary?.totalQuestCount ?? (visibleQuests.value.length || 7),
)

const dailyProgressPercent = computed(() => {
  if (!totalQuestCount.value) return 0
  return Math.min(100, Math.round((completedQuestCount.value / totalQuestCount.value) * 100))
})

const milestones = computed(() => economyStore.summary?.dailyMilestones ?? [])
const weeklyCheckin = computed(() => economyStore.summary?.weeklyCheckin ?? null)

onMounted(async () => {
  await economyStore.loadSummary()
})

onBeforeUnmount(() => {
  if (toastTimer !== null) window.clearTimeout(toastTimer)
})

async function openSkinRoulette() {
  if (skinsCatalog.value.length === 0) {
    try {
      const prof = await socialApi.getOwnProfile()
      skinsCatalog.value = prof.skins
    } catch {
      // ignore if loading lazily
    }
  }
  showSkinModal.value = true
}

async function handleSkinSpun(res: SkinSpinResponse) {
  await Promise.all([economyStore.loadSummary(), authStore.refreshProfile()])
  showToast(
    res.isNew
      ? `Mở khóa Skin ${res.wonSkin.nameVi}!`
      : `Nhận ${res.wonSkin.nameVi} (trùng +${res.duplicateBonusCoins} Xu)!`,
    'success',
  )
}

async function handleSkinEquipped() {
  await authStore.refreshProfile()
  showSkinModal.value = false
  showToast('Đã trang bị Skin làm Avatar!', 'success')
}

const questIcons: Record<string, typeof BookOpen> = {
  DUNGEON_FINAL_BOSS: Swords,
  LUCKY_WHEEL_10: FerrisWheel,
  DAILY_LOGIN: CalendarCheck,
  FISHING_CATCH_3: Fish,
  ARCHERY_HIT_10: Target,
  STUDY_REVIEW_5: RotateCcw,
  STUDY_VOCAB_5: BookOpen,
}

function questShortcut(code: string): { to: string; label: string } | null {
  switch (code) {
    case 'DUNGEON_FINAL_BOSS':
      return { to: '/games/dungeon', label: 'Thám hiểm ngay' }
    case 'FISHING_CATCH_3':
      return { to: '/games/fishing', label: 'Đi câu cá' }
    case 'ARCHERY_HIT_10':
      return { to: '/games/archery', label: 'Bắn cung ngay' }
    case 'STUDY_REVIEW_5':
      return { to: '/review', label: 'Ôn & Viết ngay' }
    case 'STUDY_VOCAB_5':
      return { to: '/', label: 'Học ngay' }
    default:
      return null
  }
}

function chestReward(ms: DailyMilestoneItem): string {
  if (ms.rewardSkinKeys) return `+${ms.rewardSkinKeys} chìa quay skin`
  if (ms.rewardTickets) return `+${ms.rewardTickets} vé thám hiểm`
  if (ms.rewardBait) return `+${ms.rewardBait} mồi câu`
  return `+${ms.rewardCoins} Xu`
}

function progressPercent(quest: DailyQuestItem): number {
  if (!quest.target || quest.target <= 0) return 0
  return Math.min(100, Math.round((quest.progress / quest.target) * 100))
}

function showToast(msg: string, type: 'success' | 'error' = 'success') {
  toastMessage.value = msg
  toastType.value = type
  if (toastTimer !== null) window.clearTimeout(toastTimer)
  toastTimer = window.setTimeout(() => {
    toastMessage.value = null
    toastTimer = null
  }, 5000)
}

async function handleClaim(quest: DailyQuestItem) {
  if (!quest.claimable || quest.claimed || quest.comingSoon) return
  claimingCode.value = quest.questCode
  try {
    await economyStore.claimQuest(quest.questCode)
    const baitTxt = quest.rewardBait && quest.rewardBait > 0 ? ` và +${quest.rewardBait} Mồi` : ''
    showToast(`Nhận thành công +${quest.rewardCoins} Xu${baitTxt} từ "${quest.titleVi}"!`, 'success')
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Chưa thể nhận thưởng nhiệm vụ này.', 'error')
  } finally {
    claimingCode.value = null
  }
}

async function handleClaimMilestone(ms: DailyMilestoneItem) {
  if (claimingMilestone.value || !ms.claimable || ms.claimed) return
  claimingMilestone.value = ms.code
  try {
    await economyStore.claimMilestone(ms.code)
    showToast(ms.titleVi + ' · ' + chestReward(ms), 'success')
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Chưa thể mở rương thưởng này.', 'error')
  } finally {
    claimingMilestone.value = null
  }
}

async function handleWeeklyCheckin() {
  if (!weeklyCheckin.value || weeklyCheckin.value.checkedInToday || claimingWeekly.value) return
  claimingWeekly.value = true
  try {
    const next = await economyStore.claimWeeklyCheckin()
    const dayNum = next?.weeklyCheckin?.currentDay ?? 1
    const dayObj = next?.weeklyCheckin?.days.find((d) => d.day === dayNum)
    const baitTxt = dayObj && dayObj.rewardBait > 0 ? ` + ${dayObj.rewardBait} Mồi` : ''
    showToast(`Điểm danh Ngày ${dayNum} thành công! +${dayObj?.rewardCoins ?? 10} Xu${baitTxt}!`, 'success')
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Chưa thể điểm danh lúc này.', 'error')
  } finally {
    claimingWeekly.value = false
  }
}
</script>

<template>
  <div class="space-y-7 pb-10">
    <!-- Keep reward notices above app overlays and route stacking contexts. -->
    <Teleport to="body">
      <div
        v-if="toastMessage"
        role="status"
        aria-live="polite"
        class="no-snow-cap holyy-toast rounded-2xl border px-5 py-3.5 text-sm font-bold shadow-2xl"
        :class="
          toastType === 'success'
            ? 'bg-[#18392B] border-[#74C69A] text-white'
            : 'bg-[#4A211D] border-[#E7846E] text-white'
        "
      >
        <RewardText :text="toastMessage" />
      </div>
    </Teleport>

    <!-- Hero -->
    <section class="holyy-hero p-4 sm:p-8">
      <div class="relative z-10 flex flex-col lg:flex-row lg:items-center lg:justify-between gap-5 lg:mr-28">
        <div class="flex items-start gap-4">
          <div class="hidden sm:block shrink-0 bg-white/15 backdrop-blur-sm rounded-2xl p-3 border border-white/25">
            <FoxLogo :size="54" />
          </div>
          <div>
            <div class="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-white/15 text-[#FFE5A3] text-xs font-extrabold tracking-wide uppercase mb-2">
              <span>🦊 Holyy Arcade<span class="hidden sm:inline"> · Sân chơi kiếm <RewardIcon /></span></span>
            </div>
            <h1 class="text-xl sm:text-3xl font-black tracking-tight text-white text-balance">
              Nhiệm vụ hằng ngày &amp; Mini Game
            </h1>
          </div>
        </div>

        <div class="self-start lg:self-center shrink-0 flex items-center gap-3 border-2 border-[#371905] bg-[#6e260a]/75 px-4 py-3 text-white shadow-[3px_3px_0_#371905]">
          <span class="text-xs font-bold uppercase">Ví Holyy</span>
          <strong class="text-xl"><img :src="wheelRewards.COIN.icon" class="inline-block h-6" alt="Xu" /> {{ economyStore.coins }}</strong>
        </div>
      </div>
    </section>

    <!-- Mini Games Showcase -->
    <section>
      <div class="flex items-center justify-between mb-4">
        <div>
          <h2 class="text-xl font-black text-[#1E1612]">Chọn Mini Game để kiếm <RewardIcon /></h2>
          <p class="text-sm text-[#7B695E]">Rèn phản xạ tiếng Trung mỗi ngày, tích lũy <RewardIcon /> mở khóa toàn bộ lộ trình HSK.</p>
        </div>
      </div>

      <div class="grid grid-cols-1 md:grid-cols-2 gap-5">
        <!-- Fishing Game Card -->
        <div class="group relative overflow-hidden holyy-card p-6 flex flex-col justify-between border-[#E6CDA6] min-h-[240px]">
          <img
            :src="fishingBg"
            alt=""
            aria-hidden="true"
            class="pointer-events-none absolute inset-0 h-full w-full object-cover object-right transition-transform duration-500 group-hover:scale-105"
          />
          <div
            class="holyy-game-scrim-r pointer-events-none absolute inset-0 bg-gradient-to-r from-[#FFFDF8]/92 via-[#FFF9EC]/76 to-[#FFF6E5]/20"
            aria-hidden="true"
          />
          <div
            class="holyy-game-scrim-b pointer-events-none absolute inset-x-0 bottom-0 h-24 bg-gradient-to-t from-[#FFFDF8]/90 via-[#FFFDF8]/50 to-transparent"
            aria-hidden="true"
          />

          <div class="relative z-10 flex items-center gap-3.5">
            <div class="w-14 h-14 rounded-2xl bg-gradient-to-br from-[#FF8C3B] to-[#D74B28] text-white flex items-center justify-center text-3xl shadow-md">
              🎣
            </div>
            <h3 class="text-xl font-black text-[#1E1612]">Holyy Câu Cá</h3>
          </div>

          <div class="relative z-10 mt-6 pt-4 border-t border-[#E6D6BE]/80 flex items-center justify-between gap-3">
            <div class="text-xs font-bold text-[#5C4B41]">
              <RewardIcon kind="bait" /> <span class="text-sm font-black">{{ economyStore.fishingBait }}</span>
            </div>
            <RouterLink to="/games/fishing" class="holyy-btn holyy-btn-primary">
              🎣 Vào hồ câu cá →
            </RouterLink>
          </div>
        </div>

        <!-- Archery Game Card -->
        <div class="group relative overflow-hidden holyy-card p-6 flex flex-col justify-between border-[#E6CDA6] min-h-[240px]">
          <img
            :src="archeryBg"
            alt=""
            aria-hidden="true"
            class="pointer-events-none absolute inset-0 h-full w-full object-cover object-right transition-transform duration-500 group-hover:scale-105"
          />
          <div
            class="holyy-game-scrim-r pointer-events-none absolute inset-0 bg-gradient-to-r from-[#FFFDF8]/92 via-[#FFF9EC]/76 to-[#FFF6E5]/20"
            aria-hidden="true"
          />
          <div
            class="holyy-game-scrim-b pointer-events-none absolute inset-x-0 bottom-0 h-24 bg-gradient-to-t from-[#FFFDF8]/90 via-[#FFFDF8]/50 to-transparent"
            aria-hidden="true"
          />

          <div class="relative z-10 flex items-center gap-3.5">
            <div class="w-14 h-14 rounded-2xl bg-gradient-to-br from-[#E29A1B] to-[#B45309] text-white flex items-center justify-center text-3xl shadow-md">
              🏹
            </div>
            <h3 class="text-xl font-black text-[#1E1612]">Holyy Bắn Cung Số</h3>
          </div>

          <div class="relative z-10 mt-6 pt-4 border-t border-[#E6D6BE]/80 flex items-center justify-between gap-3">
            <div class="text-xs font-bold text-[#5C4B41]">
              Tối đa 100 <RewardIcon />/ngày · Bắn không giới hạn
            </div>
            <RouterLink to="/games/archery" class="holyy-btn holyy-btn-gold">
              🏹 Vào trường bắn →
            </RouterLink>
          </div>
        </div>
      </div>

      <!-- Thám hiểm cùng Holyy + Vòng Quay May Mắn + Quay Skin Holyy -->
      <div class="mt-5 grid grid-cols-1 md:grid-cols-2 gap-5">
        <!-- Dungeon Explorer Card (Warm Holyy Theme matching Fishing & Archery) -->
        <div class="group relative overflow-hidden holyy-card p-6 flex flex-col justify-between border-[#E6CDA6] min-h-[240px]">
          <img
            :src="dungeonBg"
            alt=""
            aria-hidden="true"
            class="pointer-events-none absolute inset-0 h-full w-full object-cover object-right transition-transform duration-500 group-hover:scale-105"
          />
          <div
            class="holyy-game-scrim-r pointer-events-none absolute inset-0 bg-gradient-to-r from-[#FFFDF8]/92 via-[#FFF9EC]/76 to-[#FFF6E5]/20"
            aria-hidden="true"
          />
          <div
            class="holyy-game-scrim-b pointer-events-none absolute inset-x-0 bottom-0 h-24 bg-gradient-to-t from-[#FFFDF8]/90 via-[#FFFDF8]/50 to-transparent"
            aria-hidden="true"
          />

          <div class="relative z-10 flex items-center gap-3.5">
            <div class="w-14 h-14 rounded-2xl bg-gradient-to-br from-[#2E9E68] to-[#147451] text-white flex items-center justify-center text-3xl shadow-md">
              🧭
            </div>
            <h3 class="text-xl font-black text-[#1E1612]">Thám hiểm cùng Holyy</h3>
          </div>

          <div class="relative z-10 mt-6 pt-4 border-t border-[#E6D6BE]/80 flex items-center justify-between gap-3">
            <div class="inline-flex items-center gap-1 rounded-full bg-[#FFFDF8]/88 px-2.5 py-1 text-xs font-extrabold text-[#4A2E14] shadow-2xs">
              <RewardIcon kind="key" /> <RewardIcon kind="premium" />
            </div>
            <RouterLink to="/games/dungeon" class="holyy-btn holyy-btn-primary shrink-0">
              🧭 Thám hiểm →
            </RouterLink>
          </div>
        </div>

        <!-- Lucky Wheel Thumbnail Card -->
        <div
          role="button"
          tabindex="0"
          @click="showWheel = true"
          @keydown.enter="showWheel = true"
          class="group relative overflow-hidden holyy-card p-6 flex flex-col justify-between border-[#E6CDA6] min-h-[240px] cursor-pointer"
        >
          <img
            :src="wheelBg"
            alt=""
            aria-hidden="true"
            class="pointer-events-none absolute inset-0 h-full w-full object-cover object-right transition-transform duration-500 group-hover:scale-105"
          />
          <div
            class="holyy-game-scrim-r pointer-events-none absolute inset-0 bg-gradient-to-r from-[#FFFDF8]/92 via-[#FFF9EC]/75 to-[#FFF6E5]/15"
            aria-hidden="true"
          />
          <div
            class="holyy-game-scrim-b pointer-events-none absolute inset-x-0 bottom-0 h-24 bg-gradient-to-t from-[#FFFDF8]/90 via-[#FFFDF8]/50 to-transparent"
            aria-hidden="true"
          />

          <div class="relative z-10 flex items-center gap-3.5">
            <div class="w-14 h-14 rounded-2xl bg-gradient-to-br from-[#FBBF24] to-[#EA580C] text-white flex items-center justify-center text-3xl shadow-md">
              🎡
            </div>
            <h3 class="text-xl font-black text-[#1E1612]">Vòng Quay May Mắn</h3>
          </div>

          <div class="relative z-10 mt-6 pt-4 border-t border-[#E6D6BE]/80 flex items-center justify-between gap-3">
            <div class="text-xs font-bold text-[#5C4B41]">
              <template v-if="wheelSpunToday">
                <span class="text-[#176847] font-black">✓ Đã dùng lượt miễn phí</span> · <img :src="wheelRewards.COIN.icon" class="inline-block h-5" alt="Xu" /> {{ economyStore.summary?.luckyWheel?.extraSpinCost ?? 30 }}
              </template>
              <template v-else>
                <span class="text-[#C8431D] font-black">✨ Còn 1 lượt quay miễn phí hôm nay</span>
              </template>
            </div>
            <button
              type="button"
              class="holyy-btn holyy-btn-gold shrink-0"
              @click.stop="showWheel = true"
            >
              🎡 Mở vòng quay →
            </button>
          </div>
        </div>
      </div>

      <!-- Quay Skin Holyy Thumbnail Card (Same warm thumbnail format as other minigames) -->
      <div
        role="button"
        tabindex="0"
        @click="openSkinRoulette"
        @keydown.enter="openSkinRoulette"
        class="mt-5 group relative overflow-hidden holyy-card p-6 flex flex-col justify-between border-[#E6CDA6] min-h-[210px] cursor-pointer"
      >
        <img
          :src="skinCaseBg"
          alt=""
          aria-hidden="true"
          class="pointer-events-none absolute inset-0 h-full w-full object-cover object-right transition-transform duration-500 group-hover:scale-105"
        />
        <div
          class="holyy-game-scrim-r pointer-events-none absolute inset-0 bg-gradient-to-r from-[#FFFDF8]/92 via-[#FFF9EC]/75 to-[#FFF6E5]/15"
          aria-hidden="true"
        />
        <div
          class="holyy-game-scrim-b pointer-events-none absolute inset-x-0 bottom-0 h-24 bg-gradient-to-t from-[#FFFDF8]/90 via-[#FFFDF8]/50 to-transparent"
          aria-hidden="true"
        />

        <div class="relative z-10 flex items-center gap-3.5">
          <div class="w-14 h-14 rounded-2xl bg-gradient-to-br from-[#F59E0B] to-[#C8431D] text-white flex items-center justify-center text-3xl shadow-md">
            🦊
          </div>
          <h3 class="text-xl font-black text-[#1E1612]">Quay Skin Holyy</h3>
        </div>

        <div class="relative z-10 mt-6 pt-4 border-t border-[#E6D6BE]/80 flex items-center justify-between gap-3">
          <div class="text-xs font-bold text-[#5C4B41]">
            <RewardIcon kind="key" /> <span class="text-sm font-black">{{ economyStore.summary?.skinKeys ?? 0 }}</span>
          </div>
          <button
            type="button"
            class="holyy-btn holyy-btn-gold shrink-0"
            @click.stop="openSkinRoulette"
          >
            Quay ngay →
          </button>
        </div>
      </div>
    </section>

    <CitrusSpin v-if="economyStore.loading && !economyStore.summary" page />
    <section v-else class="holyy-card daily-quest-board space-y-5 p-4 sm:p-6">
      <div class="grid lg:grid-cols-[2fr_3fr] items-center gap-5">
        <div>
          <div class="flex items-center gap-3 mb-4">
            <ClipboardCheck class="quest-icon" aria-hidden="true" />
            <h2 class="font-black text-xl sm:text-2xl">Nhiệm vụ hằng ngày</h2>
            <button type="button" class="refresh" aria-label="Làm mới nhiệm vụ" title="Làm mới"
              :disabled="economyStore.loading" @click="economyStore.loadSummary()">
              <RefreshCw :size="18" :class="{ 'motion-safe:animate-spin': economyStore.loading }" />
            </button>
          </div>
          <div class="flex justify-between text-sm font-bold mb-2">
            <span>Hoàn thành {{ completedQuestCount }} / {{ totalQuestCount }}</span>
            <span>{{ dailyProgressPercent }}%</span>
          </div>
          <div class="meter"><i :style="{ width: dailyProgressPercent + '%' }" /></div>
        </div>
        <div class="grid grid-cols-2 min-[520px]:grid-cols-4 gap-3">
          <button v-for="ms in milestones" :key="ms.code" type="button"
            class="milestone" :title="ms.titleVi"
            :disabled="!ms.claimable || claimingMilestone !== null" @click="handleClaimMilestone(ms)">
            <span>{{ ms.requiredQuests }} nhiệm vụ</span>
            <DailyChest :tier="ms.requiredQuests" :opened="ms.claimed" :ready="ms.claimable" />
            <strong><RewardText :text="chestReward(ms)" /></strong>
            <span v-if="ms.claimed" class="received">✓ Đã mở</span>
            <span v-else-if="ms.claimable" class="open-chest">{{ claimingMilestone === ms.code ? 'Đang mở…' : 'Mở rương' }}</span>
            <span v-else class="opacity-75">Còn {{ ms.requiredQuests - completedQuestCount }}</span>
          </button>
        </div>
      </div>

      <div v-if="weeklyCheckin" class="checkin grid gap-3 items-center xl:grid-cols-[auto_1fr_auto]">
        <div>
          <h3 class="font-black">Điểm danh tuần</h3>
          <span class="text-xs font-bold">Ngày {{ weeklyCheckin.currentDay }} / 7</span>
        </div>
        <div class="grid grid-cols-3 min-[481px]:grid-cols-4 sm:grid-cols-7 gap-2">
          <div v-for="d in weeklyCheckin.days" :key="d.day" class="cell"
            :class="{ done: d.claimed, today: d.isToday }">
            <span>{{ d.isToday ? 'Hôm nay' : 'Ngày ' + d.day }}</span>
            <strong><span v-if="d.claimed">✓ </span>+{{ d.rewardCoins }} <RewardIcon /></strong>
            <span v-if="d.rewardBait">+{{ d.rewardBait }} <RewardIcon kind="bait" /></span>
          </div>
        </div>
        <span v-if="weeklyCheckin.checkedInToday" class="received">✓ Đã điểm danh</span>
        <button v-else type="button" class="holyy-btn holyy-btn-primary px-4 py-2 text-sm"
          :disabled="claimingWeekly" @click="handleWeeklyCheckin">
          {{ claimingWeekly ? 'Đang nhận…' : 'Điểm danh ngay' }}
        </button>
      </div>

      <div class="flex flex-wrap gap-4">
        <article v-for="quest in visibleQuests" :key="quest.questCode"
          class="task flex flex-col gap-3" :class="{ complete: quest.claimed }">
          <div class="flex items-start gap-3">
            <component :is="questIcons[quest.questCode] || BookOpen" class="quest-icon" aria-hidden="true" />
            <div>
              <h3 class="font-black leading-snug">{{ quest.titleVi }}</h3>
              <span class="text-xs font-bold">{{ quest.categoryTag }}</span>
            </div>
            <strong class="reward">+{{ quest.rewardCoins }} <RewardIcon /><span v-if="quest.rewardBait"> · {{ quest.rewardBait }} <RewardIcon kind="bait" /></span></strong>
          </div>
          <p class="text-sm">{{ quest.descriptionVi }}</p>
          <div class="mt-auto flex flex-wrap gap-3 items-center">
            <div class="flex-1 min-w-20 text-xs font-bold">
              {{ quest.progress }} / {{ quest.target }}
              <div class="meter mt-1"><i :style="{ width: progressPercent(quest) + '%' }" /></div>
            </div>
            <span v-if="quest.claimed" class="received">✓ Đã nhận thưởng</span>
            <button v-else-if="quest.claimable" type="button" class="holyy-btn holyy-btn-primary px-3 py-2 text-sm"
              :disabled="claimingCode !== null" @click="handleClaim(quest)">
              {{ claimingCode === quest.questCode ? 'Đang nhận…' : 'Nhận thưởng' }}
            </button>
            <button v-else-if="quest.questCode === 'LUCKY_WHEEL_10'" type="button"
              class="holyy-btn holyy-btn-gold px-3 py-2 text-sm" @click="showWheel = true">
              Mở vòng quay →
            </button>
            <RouterLink v-else-if="questShortcut(quest.questCode)" :to="questShortcut(quest.questCode)!.to"
              class="holyy-btn holyy-btn-gold px-3 py-2 text-sm">
              {{ questShortcut(quest.questCode)!.label }} →
            </RouterLink>
          </div>
        </article>
      </div>
    </section>

    <LuckyWheelCard v-if="showWheel" @close="showWheel = false" />

    <!-- Holyy Skin CS:GO Roulette Popup -->
    <SkinRouletteModal
      :open="showSkinModal"
      :skin-keys="economyStore.summary?.skinKeys ?? 0"
      :skins-catalog="skinsCatalog"
      @close="showSkinModal = false"
      @spun="handleSkinSpun"
      @equipped="handleSkinEquipped"
    />
  </div>
</template>

<style scoped>
.daily-quest-board {
  --edge: var(--night-ink, #241a15);
  --line: var(--night-line, #e0caaa);
  --success: var(--night-green, #126342);
  color: #322115;
}
:global(html.dark .daily-quest-board) { --success: #9ce7c0; color: #fff6ea; }
.quest-icon, .refresh {
  flex: none;
  width: 40px;
  height: 40px;
  padding: 8px;
  border: 2px solid var(--edge);
  box-shadow: 2px 2px var(--edge);
  background: #ff892e;
  color: #2b1609;
}
.refresh { display: grid; place-items: center; margin-left: auto; color: inherit; background: var(--night-raised, #fff); }
.meter { height: 10px; background: var(--night-page, #f3e4d3); border: 1px solid var(--edge); }
.meter i { display: block; height: 100%; background: linear-gradient(90deg, #ea5306, #ffac43); }
.complete .meter i { background: #38b679; }
.cell, .task {
  background: var(--night-raised, #fffaf4);
  border: 1px solid var(--line);
  padding: 10px 4px;
}
.cell { display: grid; place-items: center; gap: 2px; font-size: .75rem; font-weight: 650; }
.milestone {
  display: grid;
  grid-template-rows: auto auto 1fr 26px;
  place-items: center;
  font-size: .75rem;
  font-weight: 700;
  gap: 3px;
  color: inherit;
  background: transparent;
  border: none;
  opacity: 1;
}
.milestone strong { display: inline-flex; align-items: center; gap: 4px; font-size: .9rem; font-weight: 900; }
.open-chest { border-radius: 20px; padding: 3px 12px; background: #ffaf4c; color: #301907; box-shadow: 0 2px #a34a0c; }
.task { border: 2px solid var(--edge); box-shadow: 3px 3px var(--edge); }
.task { padding: 1rem; flex: 1 1 300px; min-width: 0; }
@media (min-width: 1280px) { .task { flex-basis: 30%; } }
@media (max-width: 480px) {
  .task > div:first-child { display: grid; grid-template-columns: auto 1fr; gap: 6px 10px; }
  .task .reward { grid-column: 2; margin: 0; justify-self: start; }
  .checkin .cell:last-child { grid-column: 1 / -1; grid-auto-flow: column; justify-content: center; gap: 8px; }
}
.reward { margin-left: auto; flex: none; background: #ffe0a3; color: #76330d; font-size: .75rem; padding: 4px 6px; }
.checkin { padding-block: 1.2rem; border-block: 1px solid var(--line); }
.received { font-size: .85rem; font-weight: 850; color: var(--success); }
.done { background: color-mix(in srgb, #25ae75 15%, var(--night-panel, white)); border-color: #30976d; color: var(--success); }
.today:not(.done) { background: #ffbd68; color: #402001; border-color: var(--edge); }
.daily-quest-board button:enabled { cursor: pointer; }
.daily-quest-board button:focus-visible { outline: 3px solid #ff7a19; outline-offset: 3px; }
@media (prefers-reduced-motion: no-preference) {
  .meter i { transition: width .3s; }
  .refresh, .milestone { transition: transform .16s; }
  @media (hover: hover) and (pointer: fine) {
    .refresh:enabled:hover, .milestone:enabled:hover { transform: translateY(-3px); }
  }
  .refresh:enabled:active, .milestone:enabled:active { transform: translate(2px,2px); }
}
</style>
