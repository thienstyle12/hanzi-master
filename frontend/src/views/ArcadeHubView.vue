<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import { RouterLink } from 'vue-router'
import archeryBg from '../assets/minigames/holyy-archery-bg.webp'
import fishingBg from '../assets/minigames/holyy-fishing-bg.webp'
import FoxLogo from '../components/FoxLogo.vue'
import { useEconomyStore } from '../stores/economy'
import type { DailyMilestoneItem, DailyQuestItem } from '../api/economy'

const economyStore = useEconomyStore()
const claimingCode = ref<string | null>(null)
const claimingMilestone = ref<string | null>(null)
const claimingWeekly = ref(false)
const toastMessage = ref<string | null>(null)
const toastType = ref<'success' | 'error'>('success')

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
  window.setTimeout(() => {
    if (toastMessage.value === msg) toastMessage.value = null
  }, 3500)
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

function formatTime(iso: string): string {
  try {
    return new Date(iso).toLocaleString('vi-VN', {
      hour: '2-digit',
      minute: '2-digit',
      day: '2-digit',
      month: '2-digit',
    })
  } catch {
    return iso
  }
}
</script>

<template>
  <div class="space-y-7 pb-10">
    <!-- Toast -->
    <div
      v-if="toastMessage"
      class="fixed bottom-5 right-5 z-50 px-5 py-3.5 rounded-2xl shadow-xl font-bold text-sm border transition-all"
      :class="
        toastType === 'success'
          ? 'bg-[#FFF9E2] border-[#D99B07] text-[#7A4B00]'
          : 'bg-[#FFF0EE] border-[#D74B28] text-[#8F240D]'
      "
    >
      {{ toastMessage }}
    </div>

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
            <p class="mt-2 text-sm sm:text-base text-white/90 max-w-2xl leading-relaxed">
              Mỗi cấp HSK mở miễn phí <strong>{{ economyStore.freeLessonLimit }} bài đầu</strong>.
              Từ <strong>Bài {{ economyStore.freeLessonLimit + 1 }} trở đi</strong> giá Xu tăng dần theo bài
              (<strong>HSK 1: từ 100 Xu, +10 Xu/bài</strong> · <strong>HSK 2: từ 200 Xu, +20 Xu/bài</strong>).
            </p>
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
        <div class="group relative overflow-hidden holyy-card p-6 flex flex-col justify-between border-[#E6CDA6] min-h-[280px]">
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

          <div class="relative z-10">
            <div class="flex items-center justify-between gap-3 mb-4">
              <div class="flex items-center gap-3">
                <div class="w-14 h-14 rounded-2xl bg-gradient-to-br from-[#FF8C3B] to-[#D74B28] text-white flex items-center justify-center text-3xl shadow-md">
                  🎣
                </div>
                <div>
                  <span class="inline-block px-2.5 py-0.5 rounded-full text-[11px] font-extrabold bg-[#EAF7FB]/95 text-[#0E6D82] border border-[#B5E2EE]">
                    Đúng trình độ HSK · Im lặng 100%
                  </span>
                  <h3 class="text-xl font-black text-[#1E1612] mt-1">Holyy Câu Cá</h3>
                </div>
              </div>
              <span class="px-3 py-1 rounded-xl bg-[#FFF3D1]/95 border border-[#E7BC52] text-[#8F5300] text-xs font-extrabold shadow-2xs">
                24 loài thủy sinh
              </span>
            </div>

            <p class="text-sm text-[#423229] font-medium leading-relaxed max-w-[88%]">
              Thả cần bên hồ hoàng hôn cùng Holyy! Chờ <strong>5–10 giây</strong> cá đớp mồi,
              giật cần vượt thử thách (sắp xếp câu, viết mù Hán tự, điền khuyết, dịch nghĩa —
              <strong>không có bài nói</strong>) để rinh cá hiếm bán lấy Xu.
            </p>

            <div class="mt-4 flex flex-wrap gap-2 text-xs font-bold">
              <span class="px-2.5 py-1 rounded-lg bg-white/85 backdrop-blur-xs border border-[#E7D8C5] text-[#5C4B41]">
                🪱 1 mồi = {{ economyStore.summary?.baitPrice ?? 10 }} Xu = Cá Cùi bắp
              </span>
              <span class="px-2.5 py-1 rounded-lg bg-white/85 backdrop-blur-xs border border-[#E7D8C5] text-[#0D7452]">
                🛡️ Dừng / Hụt không mất mồi
              </span>
              <span class="px-2.5 py-1 rounded-lg bg-white/85 backdrop-blur-xs border border-[#E7D8C5] text-[#9A3412]">
                🐉 Cá Bí Ẩn 0.1% tới 1.200 Xu
              </span>
            </div>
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
        <div class="group relative overflow-hidden holyy-card p-6 flex flex-col justify-between border-[#E6CDA6] min-h-[280px]">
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

          <div class="relative z-10">
            <div class="flex items-center justify-between gap-3 mb-4">
              <div class="flex items-center gap-3">
                <div class="w-14 h-14 rounded-2xl bg-gradient-to-br from-[#E29A1B] to-[#B45309] text-white flex items-center justify-center text-3xl shadow-md">
                  🏹
                </div>
                <div>
                  <span class="inline-block px-2.5 py-0.5 rounded-full text-[11px] font-extrabold bg-[#FEF3C7]/95 text-[#92400E] border border-[#F3D179]">
                    Luyện nghe &amp; phản xạ số đếm
                  </span>
                  <h3 class="text-xl font-black text-[#1E1612] mt-1">Holyy Bắn Cung Số</h3>
                </div>
              </div>
              <span class="px-3 py-1 rounded-xl bg-[#EEF7EA]/95 border border-[#A8D59B] text-[#226227] text-xs font-extrabold shadow-2xs">
                8 mốc: 0 → 1 tỷ
              </span>
            </div>

            <p class="text-sm text-[#423229] font-medium leading-relaxed max-w-[88%]">
              Ngắm 3 tấm bia từ góc nhìn sau lưng Holyy! Nghe máy đọc số tiếng Trung,
              <strong>kéo chuột giương cung và thả ra</strong> để bắn trúng tấm bia chứa đúng con số đó.
            </p>

            <div class="mt-4 flex flex-wrap gap-2 text-xs font-bold">
              <span class="px-2.5 py-1 rounded-lg bg-white/85 backdrop-blur-xs border border-[#E7D8C5] text-[#5C4B41]">
                🎯 3 tấm bia mỗi lượt
              </span>
              <span class="px-2.5 py-1 rounded-lg bg-white/85 backdrop-blur-xs border border-[#E7D8C5] text-[#92400E]">
                🪙 Cấp cao hơn thưởng +3 → +10 Xu/phát
              </span>
              <span class="px-2.5 py-1 rounded-lg bg-white/85 backdrop-blur-xs border border-[#E7D8C5] text-[#0E6D82]">
                🔊 Hỗ trợ giọng đọc Holyy
              </span>
            </div>
          </div>

          <div class="relative z-10 mt-6 pt-4 border-t border-[#E6D6BE]/80 flex items-center justify-between gap-3">
            <div class="text-xs font-bold text-[#5C4B41]">
              Chơi không giới hạn · Free 100%
            </div>
            <RouterLink to="/games/archery" class="holyy-btn holyy-btn-gold">
              🏹 Vào trường bắn →
            </RouterLink>
          </div>
        </div>
      </div>
    </section>

    <!-- Upgraded Gamified Daily Quests Board -->
    <section class="rounded-[28px] border-2 border-[#E2CCA9] bg-gradient-to-b from-[#FCF6EA] to-[#F7EEDC] p-5 sm:p-7 shadow-[0_8px_24px_rgba(120,82,36,0.08)] space-y-6">
      <!-- Top Daily Progress & 4 Interactive Chests -->
      <div class="grid grid-cols-1 lg:grid-cols-12 gap-5 items-center">
        <div class="lg:col-span-5 flex items-start gap-3.5">
          <!-- Custom Checklist Scroll SVG Icon -->
          <div class="w-14 h-14 shrink-0 rounded-2xl bg-[#FFFDF8] border border-[#E2CCA9] shadow-2xs flex items-center justify-center">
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
              <h2 class="text-xl sm:text-2xl font-black text-[#2A1C12]">Nhiệm vụ hằng ngày</h2>
              <button
                type="button"
                class="rounded-full bg-[#FFFDF8] border border-[#DFC9A6] px-2.5 py-0.5 text-[11px] font-bold text-[#7A5B3E] hover:bg-[#FFF3DC] transition"
                :disabled="economyStore.loading"
                @click="economyStore.loadSummary()"
              >
                {{ economyStore.loading ? 'Đang cập nhật...' : '↻ Làm mới' }}
              </button>
            </div>
            <p class="text-xs sm:text-sm text-[#6E5540] leading-relaxed">
              Hoàn thành nhiệm vụ nhận thêm Xu, Mồi câu &amp; mở Rương Báu mỗi ngày.
            </p>
          </div>
        </div>

        <div class="lg:col-span-7 space-y-3">
          <div class="flex items-center justify-between text-xs sm:text-sm font-extrabold text-[#4D3422]">
            <span>Tiến độ ngày: <strong class="text-[#B45309]">{{ completedQuestCount }} / {{ totalQuestCount }}</strong> nhiệm vụ</span>
            <span class="text-[#8A6748]">{{ dailyProgressPercent }}%</span>
          </div>

          <!-- Glossy 3D Progress Track -->
          <div class="w-full h-4 rounded-full bg-[#E8DAC2] border border-[#D4C0A0] p-0.5 shadow-inner overflow-hidden">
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
                  ? 'bg-[#EAF8EF] border-[#9CD9B4] text-[#176847]'
                  : ms.claimable
                    ? 'bg-gradient-to-b from-[#FFF7D6] to-[#FDE68A] border-[#EAB308] text-[#7A4B00] shadow-md hover:-translate-y-0.5 cursor-pointer ring-2 ring-[#FACC15]/50'
                    : 'bg-[#FFFDF8]/80 border-[#E2CCA9] text-[#7D6550] opacity-80 cursor-default'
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
        class="rounded-2xl border border-[#DFC9A6] bg-[#FFFBF2] p-4 shadow-[0_3px_0_#E6D3B3] ring-1 ring-inset ring-[#F6EAD6]"
      >
        <div class="flex flex-col xl:flex-row xl:items-center justify-between gap-4">
          <div class="shrink-0">
            <h3 class="text-sm sm:text-base font-black text-[#2A1C12]">Chuỗi điểm danh tuần</h3>
            <p class="text-xs text-[#7D6550]">(Nhận quà mỗi ngày · Ngày thứ {{ weeklyCheckin.currentDay }}/7)</p>
          </div>

          <div class="grid grid-cols-4 sm:grid-cols-7 gap-2 flex-1">
            <div
              v-for="d in weeklyCheckin.days"
              :key="d.day"
              class="relative rounded-xl border px-2 py-2 text-center transition-all"
              :class="
                d.claimed
                  ? 'bg-[#EEF9F1] border-[#9CD9B4] text-[#176847]'
                  : d.isToday
                    ? 'bg-gradient-to-b from-[#FFF9E2] to-[#FCEBB6] border-2 border-[#D99B07] text-[#7A4B00] shadow-xs'
                    : 'bg-[#FAF5EB] border-[#E5D5BA] text-[#5C4B41]'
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
          class="rounded-2xl border border-[#DFC9A6] bg-[#FFFDF8] p-4 shadow-[0_3px_0_#E6D3B3] ring-1 ring-inset ring-[#F6EAD6] flex flex-col justify-between gap-3.5 transition-transform hover:-translate-y-0.5"
        >
          <div class="space-y-2.5">
            <div class="flex items-start justify-between gap-2.5">
              <div class="flex items-start gap-3">
                <!-- Illustrated Quest Icon -->
                <div class="w-12 h-12 rounded-xl bg-[#FFF6E5] border border-[#EBD6B2] flex items-center justify-center shrink-0">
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
                  <h3 class="font-black text-[#2A1C12] text-[15px] leading-snug">{{ quest.titleVi }}</h3>
                  <span
                    class="mt-1 inline-block rounded-full border px-2 py-0.5 text-[10px] font-extrabold"
                    :class="questTagClass(quest.questCode)"
                  >
                    {{ quest.categoryTag || 'Nhiệm vụ' }}
                  </span>
                </div>
              </div>

              <span class="shrink-0 rounded-full border border-[#E7C673] bg-[#FFF3CD] px-2.5 py-1 text-[11px] font-black text-[#8F5300]">
                +{{ quest.rewardCoins }} Xu{{ quest.rewardBait && quest.rewardBait > 0 ? ` · +${quest.rewardBait} Mồi` : '' }}
              </span>
            </div>

            <p class="text-xs text-[#6B5A4E] leading-relaxed">
              {{ quest.descriptionVi }}
            </p>
          </div>

          <div class="pt-1 flex items-end justify-between gap-3">
            <div class="flex-1 space-y-1.5">
              <div class="flex items-center justify-between text-[11px] font-extrabold text-[#5C4B41]">
                <span>Tiến độ: {{ quest.progress }} / {{ quest.target }}</span>
                <span class="text-[#8A6748]">({{ progressPercent(quest) }}%)</span>
              </div>
              <div class="w-full h-2.5 rounded-full bg-[#EFE3CE] border border-[#E0CEAF] overflow-hidden">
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
        <div class="inline-flex items-center gap-2 rounded-2xl border border-[#E5CFA9] bg-[#FFF8E6] px-4 py-2.5 text-xs font-bold text-[#7A5520] shadow-2xs text-center">
          <span>💡 Mẹo: Hoàn thành cả 5 nhiệm vụ hằng ngày để mở <strong>Rương Vàng</strong> nhận thêm <strong>+50 Xu &amp; +3 Mồi câu</strong>!</span>
        </div>
      </div>
    </section>

    <!-- Coin Transaction History -->
    <section class="holyy-card p-6">
      <div class="flex items-center justify-between mb-4">
        <h2 class="text-lg font-black text-[#1E1612]">📜 Biến động Xu gần đây</h2>
        <RouterLink to="/roadmap" class="holyy-btn holyy-btn-soft text-xs">
          📖 Quay lại Lộ trình học
        </RouterLink>
      </div>

      <div
        v-if="!economyStore.summary?.recentTransactions?.length"
        class="text-sm text-[#7B695E] py-6 text-center bg-[#FAF5ED] rounded-2xl border border-[#EAE0D2]"
      >
        Chưa có giao dịch Xu nào. Hãy nhận thưởng điểm danh hoặc chơi Mini Game ngay nhé!
      </div>

      <div v-else class="divide-y divide-[#F0E6D8]">
        <div
          v-for="tx in economyStore.summary.recentTransactions"
          :key="tx.id"
          class="py-3 flex items-center justify-between gap-4 text-sm"
        >
          <div>
            <div class="font-bold text-[#1E1612]">{{ tx.note || tx.reason }}</div>
            <div class="text-xs text-[#8A7768]">{{ formatTime(tx.createdAt) }} · {{ tx.reason }}</div>
          </div>
          <div
            class="font-black text-base shrink-0"
            :class="tx.delta >= 0 ? 'text-[#157F52]' : 'text-[#C8431D]'"
          >
            {{ tx.delta >= 0 ? `+${tx.delta}` : tx.delta }} Xu
          </div>
        </div>
      </div>
    </section>
  </div>
</template>
