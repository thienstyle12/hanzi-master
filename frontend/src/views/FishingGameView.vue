<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, onMounted, ref } from 'vue'
import HanziWriter from 'hanzi-writer'
import {
  minigameApi,
  type FishItem,
  type FishRarity,
  type FishingCatchResult,
  type FishingChallenge,
  type FishingState,
} from '../api/economy'
import { useEconomyStore } from '../stores/economy'
import { usePlacementStore } from '../stores/placement'
import FoxLogo from '../components/FoxLogo.vue'

type Phase = 'IDLE' | 'WAITING' | 'TIMING' | 'LOADING_CHALLENGE' | 'CHALLENGE' | 'RESULT'
type BottomTab = 'shop' | 'basket' | 'codex'

const economyStore = useEconomyStore()
const placementStore = usePlacementStore()

const fishingState = ref<FishingState | null>(null)
const selectedHsk = ref<'HSK1' | 'HSK2'>(
  placementStore.selectedLevel === 'HSK2' ? 'HSK2' : 'HSK1'
)
const phase = ref<Phase>('IDLE')
const activeTab = ref<BottomTab>('shop')
const loadingState = ref(false)
const busyAction = ref(false)
const statusText = ref('Sẵn sàng thả cần! Khi mặt hồ động, canh vạch xanh để giật cá.')
const toastMsg = ref<string | null>(null)
const toastKind = ref<'info' | 'success' | 'warn'>('info')

// Timing gauge bar state (green sweet spot) & 15s challenge timer
const markerPos = ref(0)
const sweetSpotStart = ref(38)
const sweetSpotWidth = ref(22)
const markerInSweetSpot = computed(
  () =>
    markerPos.value >= sweetSpotStart.value - 1.5 &&
    markerPos.value <= sweetSpotStart.value + sweetSpotWidth.value + 1.5
)
const challenge = ref<FishingChallenge | null>(null)
const challengeTimeLeft = ref(15)
const challengeTotalTime = ref(15)
const selectedOption = ref<string | null>(null)
const selectedTokenIndices = ref<number[]>([])
const catchResult = ref<FishingCatchResult | null>(null)

const writerContainer = ref<HTMLElement | null>(null)
let writerInstance: ReturnType<typeof HanziWriter.create> | null = null

let biteTimer: number | null = null
let escapeTimer: number | null = null
let timingRaf: number | null = null
let countdownTimer: number | null = null
let toastTimer: number | null = null

const coins = computed(() => fishingState.value?.coins ?? economyStore.coins)
const bait = computed(() => fishingState.value?.fishingBait ?? economyStore.fishingBait)
const baitPrice = computed(() => fishingState.value?.baitPrice ?? 10)
const inventory = computed(() => fishingState.value?.inventory ?? [])
const catalog = computed(() => fishingState.value?.catalog ?? [])

const discoveredCount = computed(() => catalog.value.filter((f) => f.discovered).length)
const totalBasketCount = computed(() => inventory.value.reduce((acc, f) => acc + f.quantity, 0))
const totalBasketValue = computed(() =>
  inventory.value.reduce((acc, f) => acc + f.quantity * f.sellPrice, 0)
)

const assembledReorderText = computed(() => {
  if (!challenge.value?.reorderTokens) return ''
  return selectedTokenIndices.value.map((idx) => challenge.value!.reorderTokens![idx]).join('')
})

const challengeProgressPct = computed(() => {
  if (challengeTotalTime.value <= 0) return 0
  return Math.max(0, Math.min(100, (challengeTimeLeft.value / challengeTotalTime.value) * 100))
})

function rarityStyle(rarity: FishRarity) {
  switch (rarity) {
    case 'MYTHIC':
      return {
        badge: 'bg-gradient-to-r from-[#7C2D12] via-[#B91C1C] to-[#9333EA] text-white border-[#F59E0B]',
        card: 'bg-gradient-to-br from-[#FFF4EB] via-[#FDF2FF] to-[#FFFBEB] border-[#D97706]',
        text: 'text-[#9A3412]',
      }
    case 'SUPER_RARE':
      return {
        badge: 'bg-[#FFF3CD] text-[#92400E] border-[#EAB308]',
        card: 'bg-gradient-to-br from-[#FFFBEB] to-[#FEF3C7] border-[#F59E0B]',
        text: 'text-[#B45309]',
      }
    case 'RARE':
      return {
        badge: 'bg-[#EEF2FF] text-[#3730A3] border-[#A5B4FC]',
        card: 'bg-gradient-to-br from-[#F5F7FF] to-[#EEF2FF] border-[#818CF8]',
        text: 'text-[#4338CA]',
      }
    case 'COMMON':
      return {
        badge: 'bg-[#ECFDF5] text-[#065F46] border-[#6EE7B7]',
        card: 'bg-[#F3FCF8] border-[#6EE7B7]',
        text: 'text-[#047857]',
      }
    default:
      return {
        badge: 'bg-[#F5EFE6] text-[#6B5A4E] border-[#D6C7B2]',
        card: 'bg-[#FAF6F0] border-[#D6C7B2]',
        text: 'text-[#6B5A4E]',
      }
  }
}

function showToast(msg: string, kind: 'info' | 'success' | 'warn' = 'info') {
  toastMsg.value = msg
  toastKind.value = kind
  if (toastTimer) window.clearTimeout(toastTimer)
  toastTimer = window.setTimeout(() => {
    toastMsg.value = null
  }, 3600)
}

function clearTimers() {
  if (biteTimer) {
    window.clearTimeout(biteTimer)
    biteTimer = null
  }
  if (escapeTimer) {
    window.clearTimeout(escapeTimer)
    escapeTimer = null
  }
  if (timingRaf) {
    window.cancelAnimationFrame(timingRaf)
    timingRaf = null
  }
  if (countdownTimer) {
    window.clearInterval(countdownTimer)
    countdownTimer = null
  }
}

function cleanupWriter() {
  writerInstance = null
  if (writerContainer.value) {
    writerContainer.value.innerHTML = ''
  }
}

async function loadFishingState() {
  loadingState.value = true
  try {
    const state = await minigameApi.getFishingState()
    fishingState.value = state
    economyStore.updateWallet(state.coins, state.fishingBait)
  } finally {
    loadingState.value = false
  }
}

function handleGlobalKeyDown(e: KeyboardEvent) {
  if (e.code === 'Space' && phase.value === 'TIMING') {
    e.preventDefault()
    attemptHookStrike()
  }
}

onMounted(async () => {
  window.addEventListener('keydown', handleGlobalKeyDown)
  await loadFishingState()
})

onBeforeUnmount(() => {
  window.removeEventListener('keydown', handleGlobalKeyDown)
  clearTimers()
  cleanupWriter()
  if (toastTimer) window.clearTimeout(toastTimer)
})

function castRod() {
  if (phase.value !== 'IDLE' && phase.value !== 'RESULT') return
  if (bait.value < 1) {
    activeTab.value = 'shop'
    showToast('Bạn hết mồi câu rồi! Hãy mua thêm mồi (10 Xu/mồi) ở Cửa hàng bên dưới.', 'warn')
    return
  }

  clearTimers()
  catchResult.value = null
  phase.value = 'WAITING'
  const delayMs = 1800 + Math.floor(Math.random() * 1800) // 1.8–3.6 seconds hidden wait
  statusText.value = `Holyy đã thả phao (${selectedHsk.value})... Chờ mặt hồ động đậy!`

  biteTimer = window.setTimeout(() => {
    startTimingBar()
  }, delayMs)
}

function startTimingBar() {
  clearTimers()
  phase.value = 'TIMING'
  sweetSpotWidth.value = 22
  sweetSpotStart.value = 18 + Math.floor(Math.random() * 58) // 18%..75%
  markerPos.value = 0
  statusText.value = '🐟 CÁ CẮN CÂU! Bấm nút Cá khi vạch chạy vào vùng XANH!'

  let direction = 1
  let lastTs = performance.now()
  const speedPerSec = 78

  const tick = (now: number) => {
    if (phase.value !== 'TIMING') return
    const dt = Math.min(0.05, (now - lastTs) / 1000)
    lastTs = now
    let next = markerPos.value + direction * speedPerSec * dt
    if (next >= 100) {
      next = 100
      direction = -1
    } else if (next <= 0) {
      next = 0
      direction = 1
    }
    markerPos.value = next
    timingRaf = window.requestAnimationFrame(tick)
  }

  timingRaf = window.requestAnimationFrame(tick)

  // Safety auto-escape if player never taps (no bait lost)
  escapeTimer = window.setTimeout(() => {
    if (phase.value === 'TIMING') {
      clearTimers()
      phase.value = 'IDLE'
      statusText.value = 'Cá đã bơi đi mất vì chưa kịp giật... (Không mất mồi!)'
      showToast('Cá bơi mất rồi nhưng bạn không hề bị mất mồi câu!', 'info')
    }
  }, 10000)
}

function attemptHookStrike() {
  if (phase.value !== 'TIMING') return
  const hitGreenZone = markerInSweetSpot.value
  clearTimers()
  if (hitGreenZone) {
    void reelInAndStartChallenge()
  } else {
    phase.value = 'IDLE'
    statusText.value = '💨 Hụt vùng xanh rồi! Cá tuột mất (Không mất mồi).'
    showToast('💨 Hụt vùng xanh rồi! Cá bơi đi mất (Không mất mồi câu).', 'warn')
  }
}

function cancelFishing() {
  clearTimers()
  cleanupWriter()
  phase.value = 'IDLE'
  statusText.value = 'Đã thu cần an toàn · Bạn không bị mất mồi câu.'
}

async function reelInAndStartChallenge() {
  if (phase.value !== 'TIMING') return
  clearTimers()
  phase.value = 'LOADING_CHALLENGE'
  statusText.value = 'Đang kéo cần... chuẩn bị vượt thử thách HSK (15 giây)!'

  try {
    const ch = await minigameApi.startFishingChallenge(selectedHsk.value)
    challenge.value = ch
    selectedOption.value = null
    selectedTokenIndices.value = []
    challengeTotalTime.value = ch.timeLimitSeconds || 15
    challengeTimeLeft.value = challengeTotalTime.value
    phase.value = 'CHALLENGE'

    if (ch.type === 'BLIND_WRITE' && ch.targetChar) {
      await nextTick()
      mountBlindWriter(ch.targetChar)
    }

    const startTime = Date.now()
    const totalMs = challengeTotalTime.value * 1000
    countdownTimer = window.setInterval(() => {
      const elapsed = Date.now() - startTime
      const leftSec = Math.max(0, (totalMs - elapsed) / 1000)
      challengeTimeLeft.value = Number(leftSec.toFixed(1))
      if (leftSec <= 0) {
        finishChallenge(false, 'Hết giờ! Cá đã tuột khỏi lưỡi câu (không mất mồi).')
      }
    }, 100)
  } catch (err: unknown) {
    phase.value = 'IDLE'
    showToast(err instanceof Error ? err.message : 'Không thể bắt đầu thử thách câu cá.', 'warn')
  }
}

function mountBlindWriter(char: string) {
  cleanupWriter()
  if (!writerContainer.value) return
  writerInstance = HanziWriter.create(writerContainer.value, char, {
    width: 220,
    height: 220,
    padding: 12,
    showOutline: false,
    showCharacter: false,
    showHintAfterMisses: 2,
    highlightOnComplete: true,
    strokeColor: '#1E1612',
    drawingColor: '#C8431D',
    highlightColor: '#D99B07',
    outlineColor: '#EADFD0',
  })
  writerInstance.quiz({
    onComplete: () => {
      finishChallenge(true)
    },
  })
}

function revealBlindOutline() {
  writerInstance?.showOutline()
}

function chooseMcqOption(opt: string) {
  if (phase.value !== 'CHALLENGE' || !challenge.value || busyAction.value) return
  selectedOption.value = opt
  const normalize = (s: string) => s.trim().toLowerCase()
  const ok = normalize(opt) === normalize(challenge.value.correctAnswer)
  if (ok) {
    finishChallenge(true)
  } else {
    finishChallenge(
      false,
      `Chưa chính xác! Đáp án đúng là “${challenge.value.correctAnswer}” · Cá chạy mất (không mất mồi).`
    )
  }
}

function toggleReorderToken(idx: number) {
  const existing = selectedTokenIndices.value.indexOf(idx)
  if (existing >= 0) {
    selectedTokenIndices.value.splice(existing, 1)
  } else {
    selectedTokenIndices.value.push(idx)
  }
}

function submitReorder() {
  if (!challenge.value || phase.value !== 'CHALLENGE' || busyAction.value) return
  const clean = (s: string) => s.replace(/[\s，。！？,.!?]/g, '').trim()
  const ok = clean(assembledReorderText.value) === clean(challenge.value.correctAnswer)
  if (ok) {
    finishChallenge(true)
  } else {
    finishChallenge(
      false,
      `Thứ tự chưa đúng! Câu đúng là “${challenge.value.correctAnswer}” · Bạn không mất mồi.`
    )
  }
}

async function finishChallenge(success: boolean, failReason?: string) {
  if (phase.value !== 'CHALLENGE' || !challenge.value || busyAction.value) return
  clearTimers()
  cleanupWriter()
  busyAction.value = true
  const currentId = challenge.value.challengeId

  try {
    const result = await minigameApi.resolveFishingCatch(currentId, success)
    catchResult.value = result
    challenge.value = null

    await loadFishingState()

    if (result.caught && result.fish) {
      phase.value = 'RESULT'
      statusText.value = `🎉 Câu được ${result.fish.emoji} ${result.fish.nameVi}!`
    } else {
      phase.value = 'IDLE'
      statusText.value = failReason || 'Cá tuột mất rồi! Đừng lo, mồi câu vẫn còn nguyên.'
      showToast(statusText.value, 'warn')
    }
  } catch (err: unknown) {
    phase.value = 'IDLE'
    challenge.value = null
    showToast(err instanceof Error ? err.message : 'Lỗi kết thúc câu cá.', 'warn')
  } finally {
    busyAction.value = false
  }
}

async function handleBuyBait(qty: number) {
  if (busyAction.value) return
  busyAction.value = true
  try {
    const res = await minigameApi.buyBait(qty)
    showToast(`Đã mua +${res.quantityBought} mồi câu với giá ${res.totalCost} Xu!`, 'success')
    await loadFishingState()
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không đủ Xu để mua mồi.', 'warn')
  } finally {
    busyAction.value = false
  }
}

async function handleSellFish(item: FishItem, qty: number) {
  if (busyAction.value) return
  busyAction.value = true
  try {
    const res = await minigameApi.sellFish({ fishCode: item.code, quantity: qty })
    showToast(`Đã bán ${res.soldCount}x ${item.nameVi} thu về +${res.coinsEarned} Xu!`, 'success')
    await loadFishingState()
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không thể bán cá.', 'warn')
  } finally {
    busyAction.value = false
  }
}

async function handleSellAllFish() {
  if (busyAction.value || totalBasketCount.value === 0) return
  busyAction.value = true
  try {
    const res = await minigameApi.sellFish({ sellAll: true })
    showToast(`Đã bán sạch giỏ (${res.soldCount} con), nhận +${res.coinsEarned} Xu!`, 'success')
    await loadFishingState()
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không thể bán giỏ cá.', 'warn')
  } finally {
    busyAction.value = false
  }
}

async function sellCaughtImmediately() {
  const fish = catchResult.value?.fish
  if (!fish) return
  await handleSellFish(fish, 1)
  catchResult.value = null
  phase.value = 'IDLE'
}
</script>

<template>
  <div class="space-y-6 pb-12">
    <!-- Toast -->
    <div
      v-if="toastMsg"
      class="fixed bottom-5 right-5 z-50 px-5 py-3.5 rounded-2xl shadow-xl font-bold text-sm border max-w-md"
      :class="
        toastKind === 'success'
          ? 'bg-[#ECFDF5] border-[#10B981] text-[#065F46]'
          : toastKind === 'warn'
            ? 'bg-[#FFF4ED] border-[#EA580C] text-[#9A3412]'
            : 'bg-[#FFFDF7] border-[#D6C7B2] text-[#3F3128]'
      "
    >
      {{ toastMsg }}
    </div>

    <!-- Top Header & Wallet Bar -->
    <section class="holyy-card p-4 sm:p-5 flex flex-col lg:flex-row lg:items-center lg:justify-between gap-4">
      <div class="flex items-center gap-3.5">
        <div>
          <h1 class="text-xl sm:text-2xl font-black text-[#1E1612] flex flex-wrap items-center gap-2">
            <span>🎣 Holyy Câu Cá</span>
            <span class="px-2.5 py-0.5 rounded-full text-xs font-extrabold bg-[#EAF7FB] text-[#0E6D82] border border-[#B5E2EE]">
              Im lặng 100%
            </span>
          </h1>
          <p class="text-xs sm:text-sm text-[#7B695E]">
            Thả cần → Canh vạch xanh khi cá cắn câu → Vượt thử thách {{ selectedHsk }} trong 15 giây (không cần nói)!
          </p>
        </div>
      </div>

      <div class="flex flex-wrap items-center gap-3">
        <!-- HSK Difficulty Switch -->
        <div class="inline-flex rounded-xl bg-[#F4ECE0] p-1 border border-[#E5D7C4]">
          <button
            class="px-3 py-1.5 rounded-lg text-xs font-extrabold transition-all"
            :class="
              selectedHsk === 'HSK1'
                ? 'bg-[#C8431D] text-white shadow-sm'
                : 'text-[#6B5A4E] hover:text-[#1E1612]'
            "
            :disabled="phase !== 'IDLE'"
            @click="selectedHsk = 'HSK1'"
          >
            Cấp HSK 1
          </button>
          <button
            class="px-3 py-1.5 rounded-lg text-xs font-extrabold transition-all"
            :class="
              selectedHsk === 'HSK2'
                ? 'bg-[#C8431D] text-white shadow-sm'
                : 'text-[#6B5A4E] hover:text-[#1E1612]'
            "
            :disabled="phase !== 'IDLE'"
            @click="selectedHsk = 'HSK2'"
          >
            Cấp HSK 1+2
          </button>
        </div>

        <div class="px-3.5 py-2 rounded-xl bg-[#FFF6DC] border border-[#E7BC52] text-[#8F5300] font-black text-sm flex items-center gap-1.5">
          <span>🪙</span>
          <span>{{ coins }} Xu</span>
        </div>
        <div class="px-3.5 py-2 rounded-xl bg-[#FFF1EB] border border-[#F2B59D] text-[#B93815] font-black text-sm flex items-center gap-1.5">
          <span>🪱</span>
          <span>{{ bait }} Mồi</span>
        </div>
      </div>
    </section>

    <!-- Portrait Mobile-First Pond Stage (Front-Facing Holyy + Circular Fish Button INSIDE Pond) -->
    <section class="max-w-[440px] mx-auto w-full">
      <div class="holyy-card overflow-hidden p-0 border-[#DFC9AE] shadow-xl">
        <div class="relative bg-gradient-to-b from-[#FFBE7B] via-[#FFE0B5] to-[#195E72]">
          <!-- Compact Top HUD inside pond frame -->
          <div class="absolute top-3 left-3 right-3 z-20 flex items-center justify-between gap-2 px-3 py-2 rounded-2xl bg-[#1F1510]/80 backdrop-blur-sm text-white border border-white/15">
            <div class="flex items-center gap-2 min-w-0">
              <FoxLogo :size="24" class="shrink-0" />
              <div class="min-w-0">
                <div class="text-xs font-extrabold text-[#FFE5A3] truncate">{{ statusText }}</div>
                <div v-if="phase === 'WAITING'" class="text-[11px] text-white/80">
                  Mặt nước đang gợn sóng nhẹ... hãy tập trung!
                </div>
                <div v-else-if="phase === 'TIMING'" class="text-[11px] text-[#86EFAC] font-bold">
                  Canh đúng vạch chạy vào vùng XANH rồi bấm (hoặc phím Space)!
                </div>
              </div>
            </div>

            <button
              v-if="phase === 'WAITING' || phase === 'TIMING'"
              class="shrink-0 px-2.5 py-1 rounded-xl bg-white/15 hover:bg-white/25 text-white text-[11px] font-extrabold border border-white/20 transition-colors"
              @click="cancelFishing"
            >
              Thu cần
            </button>
          </div>

          <!-- Portrait Front-Facing Fishing Scene SVG -->
          <svg viewBox="0 0 420 540" class="w-full h-auto block select-none">
            <defs>
              <linearGradient id="skySunsetPortrait" x1="0" y1="0" x2="0" y2="1">
                <stop offset="0%" stop-color="#F97316" stop-opacity="0.78" />
                <stop offset="58%" stop-color="#FDBA74" stop-opacity="0.82" />
                <stop offset="100%" stop-color="#FEF3C7" stop-opacity="0.96" />
              </linearGradient>
              <linearGradient id="lakeWaterPortrait" x1="0" y1="0" x2="0" y2="1">
                <stop offset="0%" stop-color="#58BCCB" />
                <stop offset="48%" stop-color="#2D8A9E" />
                <stop offset="100%" stop-color="#144E61" />
              </linearGradient>
            </defs>

            <!-- Sky -->
            <rect x="0" y="0" width="420" height="190" fill="url(#skySunsetPortrait)" />

            <!-- Sun -->
            <circle cx="328" cy="82" r="34" fill="#FFF2B2" opacity="0.95" />
            <circle cx="328" cy="82" r="48" fill="#FDE047" opacity="0.22" />

            <!-- Clouds -->
            <g fill="#FFFDF7" opacity="0.72">
              <ellipse cx="95" cy="74" rx="36" ry="12" />
              <ellipse cx="118" cy="69" rx="22" ry="11" />
              <ellipse cx="228" cy="62" rx="34" ry="11" />
            </g>

            <!-- Distant Mountains & Shore Bank -->
            <path d="M0,174 Q75,126 165,168 T320,162 T420,172 L420,192 L0,192 Z" fill="#C97C5D" opacity="0.52" />
            <path d="M0,184 Q120,145 245,178 T420,174 L420,196 L0,196 Z" fill="#8C583C" opacity="0.55" />

            <!-- Foreground Lake stretching toward viewer -->
            <rect x="0" y="185" width="420" height="355" fill="url(#lakeWaterPortrait)" />

            <!-- Sun Reflection Shimmers -->
            <ellipse cx="328" cy="212" rx="34" ry="4" fill="#FDE68A" opacity="0.45" />
            <ellipse cx="323" cy="232" rx="22" ry="3" fill="#FDE68A" opacity="0.32" />
            <ellipse cx="332" cy="252" rx="14" ry="2.5" fill="#FDE68A" opacity="0.24" />

            <!-- Wooden Pier extending from far bank toward viewer -->
            <polygon points="146,184 274,184 302,226 118,226" fill="#8B5A2B" />
            <rect x="118" y="226" width="184" height="10" rx="3" fill="#6E441E" />
            <!-- Pier Planks Lines -->
            <line x1="140" y1="194" x2="280" y2="194" stroke="#A9713D" stroke-width="1.8" />
            <line x1="132" y1="205" x2="288" y2="205" stroke="#A9713D" stroke-width="2" />
            <line x1="125" y1="216" x2="295" y2="216" stroke="#A9713D" stroke-width="2" />
            <!-- Pier Support Posts in Water -->
            <rect x="128" y="236" width="14" height="34" rx="2" fill="#5A3615" />
            <rect x="278" y="236" width="14" height="34" rx="2" fill="#5A3615" />

            <!-- Holyy Fox sitting FRONT-FACING on the pier fishing toward US -->
            <g transform="translate(210, 148)">
              <!-- Bushy Fox Tail curving out to the side -->
              <path d="M 18,46 Q 58,42 54,18 Q 34,20 14,34 Z" fill="#E65C28" />
              <path d="M 54,18 Q 48,26 42,27 Q 45,19 54,18 Z" fill="#FFF7ED" />

              <!-- Seated Body + Creamy Belly -->
              <ellipse cx="0" cy="40" rx="24" ry="24" fill="#E65C28" />
              <ellipse cx="0" cy="42" rx="13" ry="17" fill="#FFF7ED" />

              <!-- Left & Right Ears -->
              <polygon points="-22,4 -28,-22 -6,-5" fill="#D94E1F" />
              <polygon points="-20,-1 -24,-16 -10,-4" fill="#FFF7ED" />
              <polygon points="22,4 28,-22 6,-5" fill="#D94E1F" />
              <polygon points="20,-1 24,-16 10,-4" fill="#FFF7ED" />

              <!-- Front-Facing Fox Head -->
              <ellipse cx="0" cy="7" rx="24" ry="20" fill="#E65C28" />
              <!-- Cheek Fluffs -->
              <path d="M -23,10 Q -12,24 0,25 Q 12,24 23,10 Q 13,13 0,20 Q -13,13 -23,10 Z" fill="#FFF7ED" />

              <!-- Eyes looking straight forward toward float -->
              <circle cx="-8.5" cy="6" r="3" fill="#1E1612" />
              <circle cx="-7.5" cy="5" r="1" fill="#FFFFFF" />
              <circle cx="8.5" cy="6" r="3" fill="#1E1612" />
              <circle cx="9.5" cy="5" r="1" fill="#FFFFFF" />

              <!-- Cute Nose & Smile -->
              <ellipse cx="0" cy="13" rx="3.4" ry="2.4" fill="#1E1612" />
              <path d="M -4,17 Q 0,20 4,17" fill="none" stroke="#5A2A14" stroke-width="1.5" stroke-linecap="round" />

              <!-- Conical Straw Hat (Nón Lá) -->
              <polygon points="-28,-4 0,-26 28,-4" fill="#F4C769" stroke="#B7791F" stroke-width="1.6" />
              <ellipse cx="0" cy="-4" rx="28" ry="4.5" fill="#E8B44C" stroke="#B7791F" stroke-width="1.3" />

              <!-- Paws holding the forward rod -->
              <circle cx="-11" cy="43" r="5.5" fill="#FFF7ED" stroke="#D94E1F" stroke-width="1.2" />
              <circle cx="11" cy="43" r="5.5" fill="#FFF7ED" stroke="#D94E1F" stroke-width="1.2" />

              <!-- Bamboo Fishing Rod reaching FORWARD toward viewer -->
              <line
                x1="8"
                y1="44"
                :x2="phase === 'TIMING' ? 14 : 18"
                :y2="phase === 'TIMING' ? 92 : 76"
                stroke="#6B4226"
                stroke-width="4"
                stroke-linecap="round"
              />
            </g>

            <!-- Lotus Pads & Reeds framing the sides -->
            <ellipse cx="54" cy="306" rx="26" ry="8" fill="#2F855A" />
            <ellipse cx="36" cy="326" rx="18" ry="6" fill="#38A169" />
            <circle cx="56" cy="301" r="5.5" fill="#F472B6" />

            <ellipse cx="368" cy="356" rx="24" ry="7.5" fill="#2F855A" />
            <ellipse cx="386" cy="336" rx="16" ry="5.5" fill="#38A169" />

            <!-- Swimming Fish Silhouettes below water surface -->
            <g opacity="0.34" fill="#0A3340">
              <g :transform="phase === 'TIMING' ? 'translate(210, 355)' : 'translate(132, 376)'">
                <ellipse cx="0" cy="0" rx="18" ry="7" />
                <polygon points="16,0 28,-6 28,6" />
              </g>
              <g transform="translate(292, 396) scale(0.85)">
                <ellipse cx="0" cy="0" rx="17" ry="6.5" />
                <polygon points="-15,0 -26,-5.5 -26,5.5" />
              </g>
            </g>

            <!-- Fishing Line + Bobber in center foreground -->
            <template v-if="phase !== 'IDLE'">
              <line
                :x1="phase === 'TIMING' ? 224 : 228"
                :y1="phase === 'TIMING' ? 240 : 224"
                x2="210"
                :y2="phase === 'TIMING' ? 344 : 332"
                stroke="#FFFFFF"
                stroke-width="1.5"
                stroke-dasharray="3,2"
                opacity="0.88"
              />

              <!-- Water Ripples -->
              <ellipse
                cx="210"
                cy="340"
                :rx="phase === 'TIMING' ? 44 : 24"
                :ry="phase === 'TIMING' ? 11 : 6"
                fill="none"
                stroke="#E0F7FA"
                :stroke-width="phase === 'TIMING' ? 2.6 : 1.5"
                opacity="0.78"
              />
              <ellipse
                v-if="phase === 'TIMING'"
                cx="210"
                cy="340"
                rx="64"
                ry="16"
                fill="none"
                stroke="#FDE68A"
                stroke-width="2"
                opacity="0.65"
              />

              <!-- Red/White Bobber (Phao) -->
              <g :transform="phase === 'TIMING' ? 'translate(210, 344)' : 'translate(210, 332)'">
                <circle cx="0" cy="-6" r="6.5" fill="#EF4444" />
                <circle cx="0" cy="0.5" r="6.5" fill="#FFFFFF" />
              </g>

              <!-- Bite Exclamation Bubble -->
              <g v-if="phase === 'TIMING'" transform="translate(210, 294)">
                <rect x="-58" y="-20" width="116" height="30" rx="14" fill="#FFFBEB" stroke="#16A34A" stroke-width="2.5" />
                <text x="0" y="0" text-anchor="middle" font-size="13.5" font-weight="900" fill="#15803D">
                  ⚡ ĐỚP MỒI!
                </text>
              </g>
            </template>
          </svg>

          <!-- Circular Reel / Cast Fish Button + Timing Gauge INSIDE the Pond Frame -->
          <div class="absolute bottom-4 left-1/2 -translate-x-1/2 z-20 flex flex-col items-center gap-2 w-full px-5">
            <!-- IDLE / RESULT: Cast Rod Circular Button -->
            <template v-if="phase === 'IDLE' || phase === 'RESULT'">
              <button
                type="button"
                class="w-20 h-20 rounded-full bg-gradient-to-b from-[#FF7A38] to-[#C8431D] border-4 border-[#FFE5A3] shadow-2xl flex items-center justify-center text-white hover:scale-105 active:scale-95 transition-transform cursor-pointer"
                title="Thả cần câu"
                @click="castRod"
              >
                <svg viewBox="0 0 48 48" class="w-10 h-10" fill="none">
                  <path d="M32 24C27 16 17 15 11 24C17 33 27 32 32 24Z" fill="currentColor" />
                  <polygon points="31,24 41,16 41,32" fill="currentColor" />
                  <circle cx="17" cy="22" r="2" fill="#C8431D" />
                </svg>
              </button>
              <span class="px-3.5 py-1 rounded-full bg-[#1F1510]/85 text-[#FFE5A3] text-xs font-extrabold border border-white/15 shadow">
                Thả cần câu
              </span>
            </template>

            <!-- WAITING: Bobbing Waiting Fish Circle (No Timer Text) -->
            <template v-else-if="phase === 'WAITING'">
              <div class="w-20 h-20 rounded-full bg-[#0E6D82]/80 backdrop-blur-sm border-4 border-[#99E2F2] shadow-xl flex items-center justify-center text-white holyy-bob">
                <svg viewBox="0 0 48 48" class="w-10 h-10 opacity-90" fill="none">
                  <path d="M32 24C27 16 17 15 11 24C17 33 27 32 32 24Z" fill="currentColor" />
                  <polygon points="31,24 41,16 41,32" fill="currentColor" />
                  <circle cx="17" cy="22" r="2" fill="#0E6D82" />
                </svg>
              </div>
              <span class="px-3.5 py-1 rounded-full bg-[#1F1510]/85 text-white text-xs font-bold border border-white/15">
                Đang chờ mặt hồ động...
              </span>
            </template>

            <!-- TIMING: Precision Green-Zone Gauge + Circular Fish Strike Button -->
            <template v-else-if="phase === 'TIMING'">
              <div class="w-full max-w-[300px] rounded-2xl bg-[#1F1510]/85 backdrop-blur-sm border border-white/20 p-2.5 shadow-xl space-y-1.5">
                <div class="flex items-center justify-between text-[11px] font-extrabold px-1">
                  <span :class="markerInSweetSpot ? 'text-[#86EFAC]' : 'text-[#FFE5A3]'">
                    {{ markerInSweetSpot ? '🎯 ĐÚNG VÙNG XANH — BẤM NGAY!' : 'Canh vạch chạy vào vùng xanh...' }}
                  </span>
                </div>
                <div class="relative h-6 w-full rounded-full bg-[#2F241D] border-2 border-[#6B503B] overflow-hidden shadow-inner">
                  <!-- Green Sweet Spot Zone -->
                  <div
                    class="absolute inset-y-0 rounded-md bg-gradient-to-b from-[#4ADE80] to-[#16A34A] border-x-2 border-[#DCFCE7] shadow-[0_0_12px_rgba(74,222,128,0.6)]"
                    :style="{ left: `${sweetSpotStart}%`, width: `${sweetSpotWidth}%` }"
                  />
                  <!-- Center tick mark inside green zone -->
                  <div
                    class="absolute inset-y-0 w-0.5 bg-white/70"
                    :style="{ left: `${sweetSpotStart + sweetSpotWidth / 2}%` }"
                  />
                  <!-- Moving Marker Needle -->
                  <div
                    class="absolute -top-0.5 -bottom-0.5 w-2 -translate-x-1/2 rounded-full border shadow-md"
                    :class="
                      markerInSweetSpot
                        ? 'bg-[#ECFDF5] border-[#22C55E] scale-110'
                        : 'bg-[#FEF3C7] border-[#F59E0B]'
                    "
                    :style="{ left: `${markerPos}%` }"
                  />
                </div>
              </div>

              <div class="relative flex items-center justify-center">
                <span
                  v-if="markerInSweetSpot"
                  class="absolute w-24 h-24 rounded-full bg-[#4ADE80]/55 animate-ping pointer-events-none"
                />
                <button
                  type="button"
                  class="relative w-20 h-20 rounded-full border-4 border-white shadow-2xl flex items-center justify-center text-white hover:scale-105 active:scale-95 transition-all cursor-pointer"
                  :class="
                    markerInSweetSpot
                      ? 'bg-gradient-to-b from-[#4ADE80] via-[#16A34A] to-[#15803D]'
                      : 'bg-gradient-to-b from-[#FACC15] via-[#F59E0B] to-[#DC2626]'
                  "
                  title="Bấm khi vạch vào vùng xanh!"
                  @click="attemptHookStrike"
                >
                  <svg viewBox="0 0 48 48" class="w-11 h-11 drop-shadow" fill="none">
                    <path d="M32 24C27 15 16 14 9 24C16 34 27 33 32 24Z" fill="currentColor" />
                    <polygon points="31,24 42,15 42,33" fill="currentColor" />
                    <circle cx="16" cy="22" r="2.2" :fill="markerInSweetSpot ? '#15803D' : '#B91C1C'" />
                  </svg>
                </button>
              </div>
              <span
                class="px-4 py-1 rounded-full text-xs font-black border shadow-lg transition-colors"
                :class="
                  markerInSweetSpot
                    ? 'bg-[#15803D] text-white border-[#86EFAC]'
                    : 'bg-[#B91C1C] text-white border-[#FDE047]'
                "
              >
                {{ markerInSweetSpot ? '⚡ GIẬT CẦN NGAY!' : '🎯 CANH VÙNG XANH!' }}
              </span>
            </template>

            <!-- LOADING_CHALLENGE -->
            <template v-else-if="phase === 'LOADING_CHALLENGE'">
              <div class="w-20 h-20 rounded-full bg-[#1F1510]/85 border-4 border-[#FFE5A3] flex items-center justify-center text-[#FFE5A3] text-xs font-black animate-pulse">
                Đang kéo...
              </div>
            </template>
          </div>
        </div>
      </div>
    </section>

    <!-- Challenge Modal (Silent only!) -->
    <div
      v-if="phase === 'CHALLENGE' && challenge"
      class="fixed inset-0 z-50 bg-black/60 backdrop-blur-sm flex items-center justify-center p-4"
    >
      <div class="holyy-card w-full max-w-xl p-6 space-y-5 bg-[#FFFDF8] border-2 border-[#D97706]">
        <div class="flex items-center justify-between gap-3">
          <div class="flex items-center gap-2">
            <span class="px-3 py-1 rounded-full bg-[#FFF3CD] text-[#92400E] text-xs font-black border border-[#F3D179]">
              ⚡ Thử thách giật cá · {{ challenge.hskScope }}
            </span>
            <span class="px-2.5 py-1 rounded-full bg-[#EAF7FB] text-[#0E6D82] text-xs font-bold">
              Không cần nói
            </span>
          </div>
          <div
            class="text-sm font-black px-3 py-1 rounded-xl border"
            :class="
              challengeTimeLeft <= 3.5
                ? 'bg-[#FEE2E2] text-[#B91C1C] border-[#FCA5A5]'
                : 'bg-[#FFF7ED] text-[#C2410C] border-[#FDBA74]'
            "
          >
            ⏱ {{ challengeTimeLeft.toFixed(1) }}s
          </div>
        </div>

        <!-- Countdown Bar -->
        <div class="w-full h-2.5 rounded-full bg-[#EFE5D6] overflow-hidden">
          <div
            class="h-full transition-all duration-100 rounded-full"
            :class="challengeTimeLeft <= 3.5 ? 'bg-[#DC2626]' : 'bg-[#EA580C]'"
            :style="{ width: `${challengeProgressPct}%` }"
          />
        </div>

        <!-- Prompt -->
        <div class="rounded-2xl bg-[#FAF4EA] border border-[#E8DACA] p-4 space-y-2 text-center">
          <div class="text-sm font-bold text-[#5C4B41]">{{ challenge.promptVi }}</div>
          <div v-if="challenge.promptZh" class="text-2xl sm:text-3xl font-black text-[#1E1612] tracking-wide">
            {{ challenge.promptZh }}
          </div>
          <div v-if="challenge.hintPinyin" class="text-xs font-semibold text-[#9A3412]">
            Pinyin gợi ý: {{ challenge.hintPinyin }}
          </div>
        </div>

        <!-- MCQ: TRANSLATE_ZH_VI / TRANSLATE_VI_ZH / CLOZE -->
        <div
          v-if="
            challenge.type === 'TRANSLATE_ZH_VI' ||
            challenge.type === 'TRANSLATE_VI_ZH' ||
            challenge.type === 'CLOZE'
          "
          class="grid grid-cols-1 sm:grid-cols-2 gap-3"
        >
          <button
            v-for="opt in challenge.options ?? []"
            :key="opt"
            class="holyy-choice p-4 text-left font-bold text-base"
            :class="{ 'holyy-choice--selected': selectedOption === opt }"
            :disabled="busyAction"
            @click="chooseMcqOption(opt)"
          >
            {{ opt }}
          </button>
        </div>

        <!-- REORDER -->
        <div v-else-if="challenge.type === 'REORDER'" class="space-y-4">
          <div class="min-h-[56px] rounded-2xl border-2 border-dashed border-[#D6C7B2] bg-white p-3 flex flex-wrap gap-2 items-center justify-center">
            <span v-if="selectedTokenIndices.length === 0" class="text-xs text-[#9C8B7E] font-semibold">
              Bấm các thẻ từ bên dưới theo đúng thứ tự câu...
            </span>
            <button
              v-for="idx in selectedTokenIndices"
              :key="`picked-${idx}`"
              class="px-3 py-1.5 rounded-xl bg-[#FFF3CD] border border-[#E7BC52] text-[#7A4B00] font-black text-base"
              @click="toggleReorderToken(idx)"
            >
              {{ challenge.reorderTokens?.[idx] }}
            </button>
          </div>

          <div class="flex flex-wrap gap-2 justify-center">
            <button
              v-for="(tok, idx) in challenge.reorderTokens ?? []"
              :key="`pool-${idx}`"
              class="px-3.5 py-2 rounded-xl border font-bold text-base transition-all"
              :class="
                selectedTokenIndices.includes(idx)
                  ? 'bg-[#EFE7DA] border-[#D8CBB8] text-[#A8988A] opacity-50 cursor-not-allowed'
                  : 'bg-white border-[#D6C7B2] text-[#1E1612] hover:border-[#C8431D]'
              "
              :disabled="selectedTokenIndices.includes(idx)"
              @click="toggleReorderToken(idx)"
            >
              {{ tok }}
            </button>
          </div>

          <div class="flex items-center justify-end gap-3">
            <button
              class="holyy-btn holyy-btn-soft text-xs"
              @click="selectedTokenIndices = []"
            >
              Xóa chọn lại
            </button>
            <button
              class="holyy-btn holyy-btn-primary"
              :disabled="selectedTokenIndices.length === 0 || busyAction"
              @click="submitReorder"
            >
              ⚡ Xác nhận giật cá
            </button>
          </div>
        </div>

        <!-- BLIND_WRITE -->
        <div v-else-if="challenge.type === 'BLIND_WRITE'" class="flex flex-col items-center space-y-3">
          <div class="text-xs text-[#7B695E] font-semibold">
            Bộ thủ: <strong>{{ challenge.radical || '—' }}</strong> ·
            Số nét: <strong>{{ challenge.strokeCount ?? '?' }}</strong>
          </div>
          <div
            ref="writerContainer"
            class="w-[220px] h-[220px] rounded-2xl border-2 border-[#DECBB3] bg-white shadow-inner flex items-center justify-center"
          />
          <div class="flex items-center gap-3">
            <button class="holyy-btn holyy-btn-soft text-xs" @click="revealBlindOutline">
              👁️ Gợi ý nét mờ
            </button>
          </div>
        </div>

        <div class="pt-2 border-t border-[#EFE3D2] flex items-center justify-between text-xs text-[#7B695E]">
          <span>🛡️ Dừng giữa chừng hoặc sai không mất mồi câu.</span>
          <button
            class="font-extrabold text-[#C8431D] hover:underline"
            @click="finishChallenge(false, 'Bạn đã thả cá ra · Mồi câu vẫn được giữ nguyên!')"
          >
            Thả cần (Không mất mồi)
          </button>
        </div>
      </div>
    </div>

    <!-- Catch Result Modal -->
    <div
      v-if="phase === 'RESULT' && catchResult?.caught && catchResult.fish"
      class="fixed inset-0 z-50 bg-black/60 backdrop-blur-sm flex items-center justify-center p-4"
    >
      <div
        class="holyy-card w-full max-w-md p-6 text-center space-y-4 border-2"
        :class="rarityStyle(catchResult.fish.rarity).card"
      >
        <div class="flex items-center justify-center gap-2">
          <span
            class="px-3 py-1 rounded-full text-xs font-black border"
            :class="rarityStyle(catchResult.fish.rarity).badge"
          >
            {{ catchResult.fish.rarityLabel }} ({{ catchResult.fish.rateLabel }})
          </span>
          <span
            v-if="catchResult.newDiscovery"
            class="px-2.5 py-1 rounded-full text-xs font-black bg-[#FEF08A] text-[#854D0E] border border-[#EAB308]"
          >
            ✨ Khám phá mới!
          </span>
        </div>

        <div class="text-7xl py-2">{{ catchResult.fish.emoji }}</div>
        <h3 class="text-2xl font-black text-[#1E1612]">{{ catchResult.fish.nameVi }}</h3>
        <p class="text-sm text-[#5C4B41] leading-relaxed">{{ catchResult.fish.loreVi }}</p>

        <div class="rounded-xl bg-white/80 border border-[#E5D7C4] py-2.5 px-4 inline-flex items-center gap-2 font-black text-[#8F5300]">
          <span>Giá thu mua tại Shop:</span>
          <span>🪙 {{ catchResult.fish.sellPrice }} Xu</span>
        </div>

        <div class="pt-2 flex flex-col sm:flex-row gap-3 justify-center">
          <button class="holyy-btn holyy-btn-gold" @click="sellCaughtImmediately">
            🪙 Bán ngay (+{{ catchResult.fish.sellPrice }} Xu)
          </button>
          <button class="holyy-btn holyy-btn-primary" @click="phase = 'IDLE'">
            🧺 Cất giỏ &amp; Câu tiếp
          </button>
        </div>
      </div>
    </div>

    <!-- Shop / Basket / Codex Panel -->
    <section class="holyy-card p-6 space-y-5">
      <div class="flex flex-wrap items-center justify-between gap-3 border-b border-[#EFE3D2] pb-4">
        <div class="flex flex-wrap gap-2">
          <button
            class="holyy-tab"
            :class="{ 'holyy-tab--active': activeTab === 'shop' }"
            @click="activeTab = 'shop'"
          >
            🪱 Cửa hàng Mồi câu
          </button>
          <button
            class="holyy-tab"
            :class="{ 'holyy-tab--active': activeTab === 'basket' }"
            @click="activeTab = 'basket'"
          >
            🧺 Giỏ cá &amp; Bán lấy Xu ({{ totalBasketCount }})
          </button>
          <button
            class="holyy-tab"
            :class="{ 'holyy-tab--active': activeTab === 'codex' }"
            @click="activeTab = 'codex'"
          >
            📖 Bách khoa thủy sinh ({{ discoveredCount }}/{{ catalog.length || 24 }})
          </button>
        </div>
      </div>

      <!-- TAB 1: Bait Shop -->
      <div v-if="activeTab === 'shop'" class="space-y-4">
        <div class="rounded-2xl bg-[#FFF8EB] border border-[#EAD4B0] p-4 flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
          <div>
            <div class="font-black text-[#1E1612]">🪱 Mồi câu Holyy thượng hạng</div>
            <div class="text-xs text-[#6B5A4E] mt-1">
              Giá: <strong>{{ baitPrice }} Xu / 1 mồi</strong> (đúng bằng giá bán 1 loài Cùi bắp).
              Không mất mồi nếu dừng câu hoặc trả lời sai!
            </div>
          </div>
          <div class="text-sm font-black text-[#B93815]">
            Đang có: {{ bait }} mồi
          </div>
        </div>

        <div class="grid grid-cols-1 sm:grid-cols-3 gap-4">
          <div
            v-for="pack in [
              { qty: 1, title: 'Gói Câu Thử', badge: '1 mồi' },
              { qty: 5, title: 'Gói Chiều Tà', badge: '5 mồi' },
              { qty: 10, title: 'Gói Cần Thủ', badge: '10 mồi' },
            ]"
            :key="pack.qty"
            class="rounded-2xl border border-[#EAE0D2] bg-white p-4 flex flex-col justify-between gap-3"
          >
            <div>
              <div class="flex items-center justify-between">
                <span class="font-black text-[#1E1612]">{{ pack.title }}</span>
                <span class="px-2 py-0.5 rounded-lg bg-[#FFF1EB] text-[#B93815] text-xs font-extrabold">
                  🪱 {{ pack.badge }}
                </span>
              </div>
              <div class="mt-2 text-sm font-bold text-[#8F5300]">
                Giá: {{ pack.qty * baitPrice }} Xu
              </div>
            </div>
            <button
              class="holyy-btn holyy-btn-gold w-full justify-center text-xs"
              :disabled="busyAction || coins < pack.qty * baitPrice"
              @click="handleBuyBait(pack.qty)"
            >
              Mua {{ pack.qty }} mồi ({{ pack.qty * baitPrice }} Xu)
            </button>
          </div>
        </div>
      </div>

      <!-- TAB 2: Basket & Sell -->
      <div v-else-if="activeTab === 'basket'" class="space-y-4">
        <div class="flex flex-wrap items-center justify-between gap-3 bg-[#FAF5ED] rounded-2xl p-4 border border-[#EAE0D2]">
          <div class="text-sm text-[#5C4B41]">
            Trong giỏ đang có <strong>{{ totalBasketCount }} con</strong> · Tổng giá trị:
            <strong class="text-[#8F5300]">🪙 {{ totalBasketValue }} Xu</strong>
          </div>
          <button
            class="holyy-btn holyy-btn-gold text-xs"
            :disabled="busyAction || totalBasketCount === 0"
            @click="handleSellAllFish"
          >
            🪙 Bán tất cả (+{{ totalBasketValue }} Xu)
          </button>
        </div>

        <div
          v-if="inventory.length === 0"
          class="py-8 text-center text-sm text-[#7B695E] rounded-2xl border border-dashed border-[#D8CBB8]"
        >
          Giỏ cá đang trống! Hãy thả cần câu ở trên để thu thập tôm, cua, cá hiếm và bán lấy Xu nhé.
        </div>

        <div v-else class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
          <div
            v-for="item in inventory"
            :key="item.code"
            class="rounded-2xl border p-4 flex flex-col justify-between gap-3"
            :class="rarityStyle(item.rarity).card"
          >
            <div class="flex items-start gap-3">
              <div class="text-4xl">{{ item.emoji }}</div>
              <div class="min-w-0">
                <div class="flex flex-wrap items-center gap-1.5">
                  <h4 class="font-black text-[#1E1612]">{{ item.nameVi }}</h4>
                  <span
                    class="px-2 py-0.5 rounded-full text-[10px] font-black border"
                    :class="rarityStyle(item.rarity).badge"
                  >
                    {{ item.rarityLabel }}
                  </span>
                </div>
                <div class="text-xs font-bold text-[#6B5A4E] mt-1">
                  Số lượng: <strong>{{ item.quantity }}</strong> · Giá: <strong>{{ item.sellPrice }} Xu/con</strong>
                </div>
              </div>
            </div>

            <div class="flex gap-2">
              <button
                class="holyy-btn holyy-btn-soft flex-1 justify-center text-xs py-1.5"
                :disabled="busyAction"
                @click="handleSellFish(item, 1)"
              >
                Bán 1 (+{{ item.sellPrice }} Xu)
              </button>
              <button
                v-if="item.quantity > 1"
                class="holyy-btn holyy-btn-gold flex-1 justify-center text-xs py-1.5"
                :disabled="busyAction"
                @click="handleSellFish(item, item.quantity)"
              >
                Bán hết (+{{ item.quantity * item.sellPrice }} Xu)
              </button>
            </div>
          </div>
        </div>
      </div>

      <!-- TAB 3: Codex (24 species) -->
      <div v-else class="space-y-4">
        <div class="flex flex-wrap gap-2 text-xs font-bold">
          <span class="px-2.5 py-1 rounded-full bg-[#F5EFE6] text-[#6B5A4E]">Cùi bắp: 55%</span>
          <span class="px-2.5 py-1 rounded-full bg-[#ECFDF5] text-[#065F46]">Thường: 30%</span>
          <span class="px-2.5 py-1 rounded-full bg-[#EEF2FF] text-[#3730A3]">Hiếm: 10%</span>
          <span class="px-2.5 py-1 rounded-full bg-[#FFF3CD] text-[#92400E]">Siêu hiếm: 4.9%</span>
          <span class="px-2.5 py-1 rounded-full bg-[#FDE8E8] text-[#9B1C1C]">Bí ẩn: 0.1%</span>
        </div>

        <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3.5">
          <div
            v-for="species in catalog"
            :key="species.code"
            class="rounded-2xl border p-4 transition-all"
            :class="
              species.discovered
                ? rarityStyle(species.rarity).card
                : 'bg-[#F8F5F0] border-[#E4DDD3] opacity-75'
            "
          >
            <div class="flex items-start gap-3">
              <div class="text-3xl">{{ species.discovered ? species.emoji : '❓' }}</div>
              <div class="min-w-0 flex-1">
                <div class="flex flex-wrap items-center justify-between gap-1">
                  <span class="font-black text-sm text-[#1E1612]">
                    {{ species.discovered ? species.nameVi : 'Loài bí ẩn chưa câu được' }}
                  </span>
                  <span
                    class="px-2 py-0.5 rounded-full text-[10px] font-black border"
                    :class="rarityStyle(species.rarity).badge"
                  >
                    {{ species.rarityLabel }} ({{ species.rateLabel }})
                  </span>
                </div>
                <p class="text-xs text-[#6B5A4E] mt-1 leading-relaxed">
                  {{ species.discovered ? species.loreVi : 'Hãy câu thêm ở hồ Holyy để mở khóa hồ sơ loài này.' }}
                </p>
                <div class="mt-2 flex items-center justify-between text-[11px] font-bold text-[#8F5300]">
                  <span>Giá bán: {{ species.sellPrice }} Xu</span>
                  <span v-if="species.discovered">Đã câu: {{ species.totalCaught }} lần</span>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  </div>
</template>

<style scoped>
@keyframes holyyBob {
  0%,
  100% {
    transform: translateY(0);
  }
  50% {
    transform: translateY(-5px);
  }
}

.holyy-bob {
  animation: holyyBob 1.8s ease-in-out infinite;
}
</style>
