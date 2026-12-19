<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { RouterLink } from 'vue-router'
import archeryBg from '../assets/minigames/holyy-archery-bg.webp'
import dungeonBg from '../assets/minigames/holyy-dungeon-thumb.jpg'
import fishingBg from '../assets/minigames/holyy-fishing-bg.webp'
import skinCaseBg from '../assets/minigames/holyy-skin-thumb.jpg'
import wheelBg from '../assets/minigames/holyy-wheel-bg.svg'
import dailyQuestBackground from '../assets/daily-quests-winter-bg.svg'
import FoxLogo from '../components/FoxLogo.vue'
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
const showWheelModal = ref(false)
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
  () => economyStore.summary?.totalQuestCount ?? (visibleQuests.value.length || 5),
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

function questTagClass(code: string): string {
  switch (code) {
    case 'DAILY_LOGIN':
      return 'bg-[#E3F6EA] text-[#156C46] border-[#B6E2CA]'
    case 'FISHING_CATCH_3':
      return 'bg-[#E4F4FA] text-[#0E6D82] border-[#B3DFEE]'
    case 'ARCHERY_HIT_10':
      return 'bg-[#EFE9FD] text-[#5B35B5] border-[#D7C6FA]'
    case 'STUDY_REVIEW_5':
      return 'bg-[#FFF3DC] text-[#8F5300] border-[#EFD093]'
    case 'STUDY_VOCAB_5':
      return 'bg-[#E5F6EE] text-[#176847] border-[#B5E2CB]'
    default:
      return 'bg-[#F5EFE6] text-[#6B5A4E] border-[#DFC9A6]'
  }
}

function questShortcut(code: string): { to: string; label: string } | null {
  switch (code) {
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

function milestoneEmoji(code: string): string {
  switch (code) {
    case 'MILESTONE_1':
      return '🎁'
    case 'MILESTONE_3':
      return '🧰'
    case 'MILESTONE_4':
      return '💰'
    case 'MILESTONE_5':
      return '👑'
    default:
      return '🎁'
  }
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
  if (!ms.claimable || ms.claimed) return
  claimingMilestone.value = ms.code
  try {
    await economyStore.claimMilestone(ms.code)
    const baitTxt = ms.rewardBait > 0 ? ` và +${ms.rewardBait} Mồi` : ''
    showToast(`Mở ${ms.titleVi} thành công! Nhận +${ms.rewardCoins} Xu${baitTxt}!`, 'success')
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
        class="fixed bottom-5 right-5 z-[100] max-w-[calc(100vw-2.5rem)] rounded-2xl border px-5 py-3.5 text-sm font-bold shadow-2xl"
        :class="
          toastType === 'success'
            ? 'bg-[#18392B] border-[#74C69A] text-white'
            : 'bg-[#4A211D] border-[#E7846E] text-white'
        "
      >
        {{ toastMessage }}
      </div>
    </Teleport>

    <!-- Hero -->
    <section class="holyy-hero p-6 sm:p-8">
      <div class="flex flex-col lg:flex-row lg:items-center lg:justify-between gap-6">
        <div class="flex items-start gap-4">
          <div class="shrink-0 bg-white/15 backdrop-blur-sm rounded-2xl p-3 border border-white/25">
            <FoxLogo :size="54" />
          </div>
          <div>
            <div class="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-white/15 text-[#FFE5A3] text-xs font-extrabold tracking-wide uppercase mb-2">
              <span>🦊 Holyy Arcade · Sân chơi kiếm Xu</span>
            </div>
            <h1 class="text-2xl sm:text-3xl font-black tracking-tight text-white">
              Nhiệm vụ hằng ngày &amp; Mini Game
            </h1>
          </div>
        </div>

        <div class="grid grid-cols-2 gap-3 shrink-0 sm:min-w-[280px]">
          <div class="rounded-2xl bg-black/25 border border-white/20 px-4 py-3 text-white">
            <div class="text-xs text-[#FFE5A3] font-bold uppercase">Ví Xu Holyy</div>
            <div class="mt-1 text-2xl font-black flex items-center gap-1.5">
              <span>🪙</span>
              <span>{{ economyStore.coins }}</span>
            </div>
          </div>
          <div class="rounded-2xl bg-black/25 border border-white/20 px-4 py-3 text-white">
            <div class="text-xs text-[#FFE5A3] font-bold uppercase">Mồi câu cá</div>
            <div class="mt-1 text-2xl font-black flex items-center gap-1.5">
              <span>🪱</span>
              <span>{{ economyStore.fishingBait }}</span>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- Mini Games Showcase -->
    <section>
      <div class="flex items-center justify-between mb-4">
        <div>
          <h2 class="text-xl font-black text-[#1E1612]">Chọn Mini Game để kiếm Xu</h2>
          <p class="text-sm text-[#7B695E]">Rèn phản xạ tiếng Trung mỗi ngày, tích lũy Xu mở khóa toàn bộ lộ trình HSK.</p>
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
              Mồi hiện có: <span class="text-[#C8431D] text-sm font-black">{{ economyStore.fishingBait }} mồi</span>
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
              Tối đa 100 Xu/ngày · Bắn không giới hạn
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
            <h3 class="text-xl font-black text-[#1E1612] drop-shadow-[0_1px_4px_rgba(255,253,248,0.95)]">Thám hiểm cùng Holyy</h3>
          </div>

          <div class="relative z-10 mt-6 pt-4 border-t border-[#E6D6BE]/80 flex items-center justify-between gap-3">
            <div class="inline-flex items-center gap-1 rounded-full bg-[#FFFDF8]/88 px-2.5 py-1 text-xs font-extrabold text-[#4A2E14] shadow-2xs">
              🔑 Săn Chìa &amp; 🌟 Mồi câu xịn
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
          @click="showWheelModal = true"
          @keydown.enter="showWheelModal = true"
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
                <span class="text-[#176847] font-black">✓ Đã dùng lượt miễn phí</span> · Quay thêm 30 Xu/lượt
              </template>
              <template v-else>
                <span class="text-[#C8431D] font-black">✨ Còn 1 lượt quay miễn phí hôm nay</span>
              </template>
            </div>
            <button
              type="button"
              class="holyy-btn holyy-btn-gold shrink-0"
              @click.stop="showWheelModal = true"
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
            Chìa hiện có: <span class="text-[#C8431D] text-sm font-black">{{ economyStore.summary?.skinKeys ?? 0 }} chìa</span>
          </div>
          <button
            type="button"
            class="holyy-btn holyy-btn-gold shrink-0"
            @click.stop="openSkinRoulette"
          >
            🔑 Mở vòng quay →
          </button>
        </div>
      </div>
    </section>

    <!-- Upgraded Gamified Daily Quests Board -->
    <section
      class="no-snow-cap daily-quest-board relative overflow-hidden rounded-[28px] border-2 border-[#C9B78F] p-5 sm:p-7 shadow-[0_12px_32px_rgba(12,20,16,0.4)] space-y-6"
      :style="{ backgroundImage: `url(${dailyQuestBackground})`, backgroundPosition: 'center', backgroundSize: 'cover' }"
    >
      <!-- Top Daily Progress & 4 Interactive Chests -->
      <div class="grid grid-cols-1 lg:grid-cols-12 gap-5 items-center">
        <div class="lg:col-span-5 flex items-start gap-3.5">
          <!-- Custom Checklist Scroll SVG Icon -->
          <div class="w-14 h-14 shrink-0 rounded-2xl bg-[#2D2A23]/90 border border-[#D4C29B] shadow-2xs flex items-center justify-center">
            <svg viewBox="0 0 48 48" class="w-10 h-10" fill="none">
              <rect x="10" y="7" width="26" height="34" rx="4" fill="#FDE6B8" stroke="#9A6838" stroke-width="2" />
              <path d="M16 7V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2v2" fill="#E8BA6B" stroke="#9A6838" stroke-width="2" />
              <path d="M15 17l2.5 2.5L22 15" stroke="#1F8A5B" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" />
              <line x1="25" y1="17" x2="31" y2="17" stroke="#8C5D32" stroke-width="2.2" stroke-linecap="round" />
              <path d="M15 24l2.5 2.5L22 22" stroke="#1F8A5B" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" />
              <line x1="25" y1="24" x2="31" y2="24" stroke="#8C5D32" stroke-width="2.2" stroke-linecap="round" />
              <circle cx="17.5" cy="31" r="2" fill="#D97706" />
              <line x1="25" y1="31" x2="31" y2="31" stroke="#8C5D32" stroke-width="2.2" stroke-linecap="round" />
            </svg>
          </div>

          <div class="space-y-1">
            <div class="flex flex-wrap items-center gap-2">
              <h2 class="text-xl sm:text-2xl font-black text-[#FFF5E2] drop-shadow-md">Nhiệm vụ hằng ngày</h2>
              <button
                type="button"
                class="rounded-full bg-[#29231E]/90 border border-[#BDA77F] px-2.5 py-0.5 text-[11px] font-bold text-[#F3E2C4] hover:bg-[#45352A] transition"
                :disabled="economyStore.loading"
                @click="economyStore.loadSummary()"
              >
                {{ economyStore.loading ? 'Đang cập nhật...' : '↻ Làm mới' }}
              </button>
            </div>
            <p class="text-xs sm:text-sm text-[#E6D7BD] leading-relaxed drop-shadow-sm">
              Hoàn thành nhiệm vụ nhận thêm Xu &amp; mở Rương Báu mỗi ngày.
            </p>
          </div>
        </div>

        <div class="lg:col-span-7 space-y-3">
          <div class="flex items-center justify-between text-xs sm:text-sm font-extrabold text-[#FFF4DE] drop-shadow-sm">
            <span>Tiến độ ngày: <strong class="text-[#FFD46B]">{{ completedQuestCount }} / {{ totalQuestCount }}</strong> nhiệm vụ</span>
            <span class="text-[#F3DDB7]">{{ dailyProgressPercent }}%</span>
          </div>

          <!-- Glossy 3D Progress Track -->
          <div class="w-full h-4 rounded-full bg-[#211C18]/90 border border-[#A99774] p-0.5 shadow-inner overflow-hidden">
            <div
              class="h-full rounded-full bg-gradient-to-r from-[#FBBF24] via-[#F59E0B] to-[#EA580C] shadow-[inset_0_2px_2px_rgba(255,255,255,0.45)] transition-all duration-500"
              :style="{ width: `${dailyProgressPercent}%` }"
            />
          </div>

          <!-- 4 Interactive Chests -->
          <div class="grid grid-cols-2 sm:grid-cols-4 gap-2.5 pt-1">
            <button
              v-for="ms in milestones"
              :key="ms.code"
              type="button"
              :disabled="!ms.claimable || claimingMilestone === ms.code"
              @click="handleClaimMilestone(ms)"
              class="rounded-2xl border p-2.5 text-center transition-all flex flex-col items-center gap-0.5"
              :class="
                ms.claimed
                  ? 'bg-[#193B2C]/95 border-[#5EB883] text-[#D2F5D8]'
                  : ms.claimable
                    ? 'bg-gradient-to-b from-[#795A27]/95 to-[#4D371D]/95 border-[#E9BA4E] text-[#FFF0BE] shadow-md hover:-translate-y-0.5 cursor-pointer ring-2 ring-[#FACC15]/35'
                    : 'bg-[#211D1A]/90 border-[#6E5C43] text-[#E0D1B5] opacity-95 cursor-default'
              "
            >
              <span class="text-[11px] font-bold">{{ ms.requiredQuests }} nhiệm vụ</span>
              <span class="text-xl leading-none my-0.5" :class="{ 'animate-bounce': ms.claimable }">
                {{ milestoneEmoji(ms.code) }}
              </span>
              <span class="text-xs font-black">{{ ms.titleVi }}</span>
              <span class="text-[11px] font-bold opacity-90">
                <template v-if="ms.claimed">✓ Đã mở</template>
                <template v-else-if="ms.claimable">Nhấn mở!</template>
                <template v-else>+{{ ms.rewardCoins }} Xu{{ ms.rewardBait > 0 ? ` + ${ms.rewardBait} Mồi` : '' }}</template>
              </span>
            </button>
          </div>
        </div>
      </div>

      <!-- 7-Day Weekly Check-in Strip -->
      <div
        v-if="weeklyCheckin"
        class="rounded-2xl border border-[#C5B28E] bg-[#211D1A]/90 p-4 shadow-[0_3px_0_rgba(12,14,12,.65)] ring-1 ring-inset ring-white/10"
      >
        <div class="flex flex-col xl:flex-row xl:items-center justify-between gap-4">
          <div class="shrink-0">
            <h3 class="text-sm sm:text-base font-black text-[#FFF4DE]">Chuỗi điểm danh tuần</h3>
            <p class="text-xs text-[#D9C8A9]">(Nhận quà mỗi ngày · Ngày thứ {{ weeklyCheckin.currentDay }}/7)</p>
          </div>

          <div class="grid grid-cols-4 sm:grid-cols-7 gap-2 flex-1">
            <div
              v-for="d in weeklyCheckin.days"
              :key="d.day"
              class="relative rounded-xl border px-2 py-2 text-center transition-all"
              :class="
                d.claimed
                  ? 'bg-[#193B2C]/90 border-[#4A9C6B] text-[#D2F5D8]'
                  : d.isToday
                    ? 'bg-gradient-to-b from-[#735426]/95 to-[#49341F]/95 border-2 border-[#D99B07] text-[#FFF0BE] shadow-xs'
                    : 'bg-[#30271F]/90 border-[#66543F] text-[#E7D7BA]'
              "
            >
              <div class="text-[11px] font-bold opacity-85">Ngày {{ d.day }}</div>
              <div class="mt-1 flex items-center justify-center gap-1 text-xs font-black">
                <span v-if="d.claimed" class="text-[#1F8A5B]">✔</span>
                <span>+{{ d.rewardCoins }} Xu</span>
              </div>
              <div v-if="d.rewardBait > 0" class="text-[10px] font-extrabold text-[#B93815]">
                + {{ d.rewardBait }} Mồi 🪱
              </div>
              <span
                v-if="d.isToday"
                class="mt-1 inline-block rounded-full bg-[#D97706] px-2 py-0.5 text-[9px] font-extrabold text-white"
              >
                {{ weeklyCheckin.checkedInToday ? 'Đã nhận' : 'Hôm nay' }}
              </span>
            </div>
          </div>

          <div class="shrink-0 flex justify-end">
            <span
              v-if="weeklyCheckin.checkedInToday"
              class="inline-flex items-center gap-1.5 rounded-xl border border-[#8AD1A6] bg-gradient-to-b from-[#74D097] to-[#4DAE73] px-4 py-2.5 text-xs font-black text-white shadow-[0_3px_0_#3A8C5A]"
            >
              ✓ Đã điểm danh
            </span>
            <button
              v-else
              type="button"
              :disabled="claimingWeekly"
              @click="handleWeeklyCheckin"
              class="inline-flex items-center gap-1.5 rounded-xl border border-[#D97706] bg-gradient-to-b from-[#FBBF24] to-[#EA580C] px-4 py-2.5 text-xs font-black text-white shadow-[0_3px_0_#B45309] hover:brightness-105 active:translate-y-0.5 transition cursor-pointer"
            >
              {{ claimingWeekly ? 'Đang nhận...' : '🎁 Điểm danh ngay' }}
            </button>
          </div>
        </div>
      </div>

      <!-- 5 Storybook Quest Cards (NO Affiliate) -->
      <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
        <div
          v-for="quest in visibleQuests"
          :key="quest.questCode"
          class="rounded-2xl border border-[#BBA984] bg-[#241F1C]/95 p-4 shadow-[0_3px_0_rgba(10,12,10,.72)] ring-1 ring-inset ring-white/10 flex flex-col justify-between gap-3.5 transition-transform hover:-translate-y-0.5"
        >
          <div class="space-y-2.5">
            <div class="flex items-start justify-between gap-2.5">
              <div class="flex items-start gap-3">
                <!-- Illustrated Quest Icon -->
                <div class="w-12 h-12 rounded-xl bg-[#352A20] border border-[#A78A61] flex items-center justify-center shrink-0">
                  <!-- Calendar + Cute Paw -->
                  <svg v-if="quest.questCode === 'DAILY_LOGIN'" viewBox="0 0 40 40" class="w-8 h-8" fill="none">
                    <rect x="6" y="8" width="28" height="26" rx="4" fill="#FFFDF8" stroke="#9A6838" stroke-width="2" />
                    <path d="M6 14h28" stroke="#D95D39" stroke-width="5" stroke-linecap="round" />
                    <circle cx="20" cy="25" r="4" fill="#EA7B3C" />
                    <circle cx="14.5" cy="20.5" r="1.8" fill="#EA7B3C" />
                    <circle cx="20" cy="18.8" r="1.8" fill="#EA7B3C" />
                    <circle cx="25.5" cy="20.5" r="1.8" fill="#EA7B3C" />
                  </svg>

                  <!-- Fishing Rod + Cute Fish -->
                  <svg v-else-if="quest.questCode === 'FISHING_CATCH_3'" viewBox="0 0 40 40" class="w-8 h-8" fill="none">
                    <path d="M9 31 Q14 14 28 10" stroke="#8B5A2B" stroke-width="2.5" stroke-linecap="round" />
                    <line x1="28" y1="10" x2="28" y2="21" stroke="#64748B" stroke-width="1.4" />
                    <ellipse cx="26" cy="26" rx="7" ry="4.5" fill="#4BA3C7" stroke="#1E5F7A" stroke-width="1.5" />
                    <polygon points="32,26 37,22 37,30" fill="#4BA3C7" stroke="#1E5F7A" stroke-width="1.5" />
                    <circle cx="22.5" cy="25.2" r="1.1" fill="#1E1612" />
                  </svg>

                  <!-- Bow & Arrow -->
                  <svg v-else-if="quest.questCode === 'ARCHERY_HIT_10'" viewBox="0 0 40 40" class="w-8 h-8" fill="none">
                    <path d="M12 8 Q26 20 12 32" stroke="#8B4513" stroke-width="3" stroke-linecap="round" />
                    <line x1="12" y1="8" x2="12" y2="32" stroke="#9A7B56" stroke-width="1.5" />
                    <line x1="10" y1="20" x2="32" y2="20" stroke="#C8431D" stroke-width="2.2" stroke-linecap="round" />
                    <polygon points="34,20 28,16.5 28,23.5" fill="#94A3B8" stroke="#475569" stroke-width="1" />
                  </svg>

                  <!-- Calligraphy Scroll 文 + Brush -->
                  <svg v-else-if="quest.questCode === 'STUDY_REVIEW_5'" viewBox="0 0 40 40" class="w-8 h-8" fill="none">
                    <rect x="7" y="9" width="22" height="23" rx="3" fill="#FFF7E2" stroke="#9A6838" stroke-width="1.8" />
                    <text x="18" y="25" text-anchor="middle" font-size="14" font-weight="900" fill="#2A1C12">文</text>
                    <line x1="26" y1="30" x2="34" y2="12" stroke="#7C3F1D" stroke-width="2.8" stroke-linecap="round" />
                    <circle cx="25.5" cy="31" r="2" fill="#1E1612" />
                  </svg>

                  <!-- Open HSK Vocab Book -->
                  <svg v-else viewBox="0 0 40 40" class="w-8 h-8" fill="none">
                    <path d="M6 12 Q13 10 20 13 Q27 10 34 12 V30 Q27 28 20 31 Q13 28 6 30 Z" fill="#FFFDF8" stroke="#0E7490" stroke-width="2" />
                    <line x1="20" y1="13" x2="20" y2="31" stroke="#0E7490" stroke-width="1.6" />
                    <line x1="10" y1="18" x2="16" y2="18" stroke="#F59E0B" stroke-width="2" stroke-linecap="round" />
                    <line x1="10" y1="23" x2="16" y2="23" stroke="#94A3B8" stroke-width="1.8" stroke-linecap="round" />
                    <line x1="24" y1="18" x2="30" y2="18" stroke="#10B981" stroke-width="2" stroke-linecap="round" />
                    <line x1="24" y1="23" x2="30" y2="23" stroke="#94A3B8" stroke-width="1.8" stroke-linecap="round" />
                  </svg>
                </div>

                <div>
                  <h3 class="font-black text-[#FFF4DF] text-[15px] leading-snug">{{ quest.titleVi }}</h3>
                  <span
                    class="mt-1 inline-block rounded-full border px-2 py-0.5 text-[10px] font-extrabold"
                    :class="questTagClass(quest.questCode)"
                  >
                    {{ quest.categoryTag || 'Nhiệm vụ' }}
                  </span>
                </div>
              </div>

              <span class="shrink-0 rounded-full border border-[#D8B65C] bg-[#59431E] px-2.5 py-1 text-[11px] font-black text-[#FFE5A3]">
                +{{ quest.rewardCoins }} Xu{{ quest.rewardBait && quest.rewardBait > 0 ? ` · +${quest.rewardBait} Mồi` : '' }}
              </span>
            </div>

            <p class="text-xs text-[#DDCFB8] leading-relaxed">
              {{ quest.descriptionVi }}
            </p>
          </div>

          <div class="pt-1 flex items-end justify-between gap-3">
            <div class="flex-1 space-y-1.5">
              <div class="flex items-center justify-between text-[11px] font-extrabold text-[#EEE0C7]">
                <span>Tiến độ: {{ quest.progress }} / {{ quest.target }}</span>
                <span class="text-[#D8C39E]">({{ progressPercent(quest) }}%)</span>
              </div>
              <div class="w-full h-2.5 rounded-full bg-[#171512] border border-[#6E5C43] overflow-hidden">
                <div
                  class="h-full rounded-full transition-all duration-300"
                  :class="
                    quest.claimed
                      ? 'bg-[#2EA169]'
                      : quest.claimable
                        ? 'bg-gradient-to-r from-[#FBBF24] to-[#D97706]'
                        : 'bg-gradient-to-r from-[#F59E0B] to-[#EA580C]'
                  "
                  :style="{ width: `${progressPercent(quest)}%` }"
                />
              </div>
            </div>

            <div class="shrink-0">
              <span
                v-if="quest.claimed"
                class="inline-flex items-center gap-1 rounded-xl border border-[#8AD1A6] bg-gradient-to-b from-[#74D097] to-[#4DAE73] px-3 py-2 text-xs font-black text-white shadow-[0_2px_0_#3A8C5A]"
              >
                ✓ Đã nhận thưởng
              </span>
              <button
                v-else-if="quest.claimable"
                type="button"
                class="inline-flex items-center gap-1 rounded-xl border border-[#D97706] bg-gradient-to-b from-[#FBBF24] to-[#EA580C] px-3.5 py-2 text-xs font-black text-white shadow-[0_2px_0_#B45309] hover:brightness-105 cursor-pointer"
                :disabled="claimingCode === quest.questCode"
                @click="handleClaim(quest)"
              >
                {{ claimingCode === quest.questCode ? 'Đang nhận...' : '🪙 Nhận thưởng' }}
              </button>
              <template v-else>
                <RouterLink
                  v-if="questShortcut(quest.questCode)"
                  :to="questShortcut(quest.questCode)!.to"
                  class="inline-flex items-center gap-1 rounded-xl border border-[#D97706] bg-gradient-to-b from-[#FFA73B] to-[#E6651A] px-3.5 py-2 text-xs font-black text-white shadow-[0_2px_0_#B84A0F] hover:brightness-105"
                >
                  {{ questShortcut(quest.questCode)!.label }} →
                </RouterLink>
                <span v-else class="text-xs font-bold text-[#8A7768]">Đang làm</span>
              </template>
            </div>
          </div>
        </div>
      </div>

      <!-- Bottom Tip Pill -->
      <div class="flex justify-center pt-1">
        <div class="inline-flex items-center gap-2 rounded-2xl border border-[#9F855A] bg-[#211D1A]/95 px-4 py-2.5 text-xs font-bold text-[#F5DDAE] shadow-2xs text-center">
          <span>💡 Mẹo: Hoàn thành cả 5 nhiệm vụ hằng ngày để mở <strong>Rương Vàng</strong> nhận thêm <strong>+50 Xu &amp; +3 Mồi câu</strong>!</span>
        </div>
      </div>
    </section>

    <!-- Lucky Wheel Modal Popup -->
    <LuckyWheelCard
      :open="showWheelModal"
      @close="showWheelModal = false"
      @spun="(msg) => showToast(msg, 'success')"
      @error="(msg) => showToast(msg, 'error')"
    />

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
