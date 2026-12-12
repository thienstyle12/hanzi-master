<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, onMounted, ref } from 'vue'
import { Volume2, VolumeX, X } from 'lucide-vue-next'
import HanziWriter from 'hanzi-writer'
import fishingStageBg from '../assets/minigames/fishing-stage-bg.jpg'
import { createFishingAudio } from '../utils/fishingAudio'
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

type Phase = 'IDLE' | 'CASTING' | 'WAITING' | 'TIMING' | 'LOADING_CHALLENGE' | 'CHALLENGE' | 'RESULT'
type BottomTab = 'shop' | 'basket' | 'codex'

const ROD_TIP = { x: 316, y: 165 }
const IDLE_BOBBER = { x: 316, y: 184 }
const WATER_SPOT = { x: 325, y: 282 }

const INTRO_DISMISSED_KEY = 'holyy_fishing_intro_dismissed_v1'
const MUSIC_MUTED_KEY = 'holyy_fishing_music_muted_v1'

const introDismissed = ref(
  typeof window !== 'undefined' && localStorage.getItem(INTRO_DISMISSED_KEY) === '1',
)
const musicEnabled = ref(
  typeof window !== 'undefined' && localStorage.getItem(MUSIC_MUTED_KEY) !== '1',
)

const fishingAudio = createFishingAudio()

function toggleMusic() {
  musicEnabled.value = !musicEnabled.value
  try {
    localStorage.setItem(MUSIC_MUTED_KEY, musicEnabled.value ? '0' : '1')
  } catch {
    // ignore storage errors
  }
  if (musicEnabled.value) {
    fishingAudio.startMusic()
  } else {
    fishingAudio.stopMusic()
  }
}

function dismissIntroBanner() {
  introDismissed.value = true
  try {
    localStorage.setItem(INTRO_DISMISSED_KEY, '1')
  } catch {
    // ignore storage errors
  }
}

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
const blindChars = ref<string[]>([])
const blindCharIndex = ref(0)

// Animated bobber coordinates & water splash state
const bobberX = ref(IDLE_BOBBER.x)
const bobberY = ref(IDLE_BOBBER.y)
const splashActive = ref(false)

const writerContainer = ref<HTMLElement | null>(null)
let writerInstance: ReturnType<typeof HanziWriter.create> | null = null

let biteTimer: number | null = null
let escapeTimer: number | null = null
let timingRaf: number | null = null
let countdownTimer: number | null = null
let toastTimer: number | null = null
let castRaf: number | null = null
let splashTimer: number | null = null
let blindAdvanceTimer: number | null = null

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
  if (blindAdvanceTimer) {
    window.clearTimeout(blindAdvanceTimer)
    blindAdvanceTimer = null
  }
  if (castRaf) {
    window.cancelAnimationFrame(castRaf)
    castRaf = null
  }
  if (splashTimer) {
    window.clearTimeout(splashTimer)
    splashTimer = null
  }
}

function resetBobberToIdle() {
  bobberX.value = IDLE_BOBBER.x
  bobberY.value = IDLE_BOBBER.y
  splashActive.value = false
}

const linePathD = computed(() => {
  const bx = bobberX.value
  const by = bobberY.value
  const sagX = (ROD_TIP.x + bx) / 2 + (phase.value === 'TIMING' ? 5 : phase.value === 'CASTING' ? 12 : -4)
  const sagY = (ROD_TIP.y + by) / 2 + (phase.value === 'IDLE' || phase.value === 'RESULT' ? 3 : 10)
  return `M ${ROD_TIP.x},${ROD_TIP.y} Q ${sagX.toFixed(1)},${sagY.toFixed(1)} ${bx.toFixed(1)},${by.toFixed(1)}`
})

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
  fishingAudio.dispose()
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
  splashActive.value = false
  phase.value = 'CASTING'
  bobberX.value = IDLE_BOBBER.x
  bobberY.value = IDLE_BOBBER.y
  statusText.value = 'Holyy đang vung cần thả mồi xuống hồ...'

  if (musicEnabled.value && !fishingAudio.isPlaying()) {
    fishingAudio.startMusic()
  }

  // Smooth parabolic arc from rod tip down onto water surface (~580ms)
  const startTs = performance.now()
  const durationMs = 580
  const ctrlX = 352
  const ctrlY = 122

  const stepCast = (now: number) => {
    if (phase.value !== 'CASTING') return
    const rawT = Math.min(1, (now - startTs) / durationMs)
    const t = 1 - Math.pow(1 - rawT, 2.2) // smooth ease-out
    const inv = 1 - t
    bobberX.value = inv * inv * IDLE_BOBBER.x + 2 * inv * t * ctrlX + t * t * WATER_SPOT.x
    bobberY.value = inv * inv * IDLE_BOBBER.y + 2 * inv * t * ctrlY + t * t * WATER_SPOT.y

    if (rawT < 1) {
      castRaf = window.requestAnimationFrame(stepCast)
    } else {
      castRaf = null
      bobberX.value = WATER_SPOT.x
      bobberY.value = WATER_SPOT.y
      splashActive.value = true
      if (musicEnabled.value) {
        fishingAudio.playCastPlop()
      }
      splashTimer = window.setTimeout(() => {
        splashActive.value = false
        splashTimer = null
      }, 720)

      phase.value = 'WAITING'
      const delayMs = 1800 + Math.floor(Math.random() * 1800) // 1.8–3.6 seconds hidden wait
      statusText.value = `Holyy đã thả phao (${selectedHsk.value})... Chờ mặt hồ động đậy!`

      biteTimer = window.setTimeout(() => {
        startTimingBar()
      }, delayMs)
    }
  }

  castRaf = window.requestAnimationFrame(stepCast)
}

function startTimingBar() {
  clearTimers()
  phase.value = 'TIMING'
  bobberX.value = WATER_SPOT.x
  bobberY.value = WATER_SPOT.y + 5
  splashActive.value = true
  if (musicEnabled.value) {
    fishingAudio.playBiteChime()
  }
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
      resetBobberToIdle()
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
    resetBobberToIdle()
    phase.value = 'IDLE'
    statusText.value = '💨 Hụt vùng xanh rồi! Cá tuột mất (Không mất mồi).'
    showToast('💨 Hụt vùng xanh rồi! Cá bơi đi mất (Không mất mồi câu).', 'warn')
  }
}

function cancelFishing() {
  clearTimers()
  cleanupWriter()
  resetBobberToIdle()
  phase.value = 'IDLE'
  statusText.value = 'Đã thu cần an toàn · Bạn không bị mất mồi câu.'
}

async function reelInAndStartChallenge() {
  if (phase.value !== 'TIMING') return
  clearTimers()
  phase.value = 'LOADING_CHALLENGE'
  statusText.value = 'Đang kéo cần... chuẩn bị vượt thử thách HSK!'

  try {
    const ch = await minigameApi.startFishingChallenge(selectedHsk.value)
    challenge.value = ch
    selectedOption.value = null
    selectedTokenIndices.value = []
    blindChars.value = []
    blindCharIndex.value = 0
    challengeTotalTime.value = ch.timeLimitSeconds || 15
    challengeTimeLeft.value = challengeTotalTime.value
    phase.value = 'CHALLENGE'

    if (ch.type === 'BLIND_WRITE' && ch.targetChar) {
      blindChars.value = Array.from(ch.targetChar)
      blindCharIndex.value = 0
      await nextTick()
      if (blindChars.value[0]) {
        mountBlindWriter(blindChars.value[0])
      }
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
      if (phase.value !== 'CHALLENGE') return
      if (blindCharIndex.value + 1 < blindChars.value.length) {
        blindCharIndex.value += 1
        const nextChar = blindChars.value[blindCharIndex.value]
        blindAdvanceTimer = window.setTimeout(() => {
          blindAdvanceTimer = null
          if (phase.value === 'CHALLENGE' && nextChar) {
            mountBlindWriter(nextChar)
          }
        }, 260)
      } else {
        finishChallenge(true)
      }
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
    resetBobberToIdle()

    if (result.caught && result.fish) {
      phase.value = 'RESULT'
      if (musicEnabled.value) {
        fishingAudio.playCatchSparkle()
      }
      statusText.value = `🎉 Câu được ${result.fish.emoji} ${result.fish.nameVi}!`
    } else {
      phase.value = 'IDLE'
      statusText.value = failReason || 'Cá tuột mất rồi! Đừng lo, mồi câu vẫn còn nguyên.'
      showToast(statusText.value, 'warn')
    }
  } catch (err: unknown) {
    resetBobberToIdle()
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
        <h1 class="text-xl sm:text-2xl font-black text-[#1E1612] flex flex-wrap items-center gap-2">
          <span>🎣 Holyy Câu Cá</span>
        </h1>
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

    <!-- Portrait Storybook Pond Stage -->
    <section class="max-w-[440px] mx-auto w-full">
      <div class="holyy-card overflow-hidden p-0 border-2 border-[#D8B47C] shadow-xl rounded-[26px]">
        <div class="relative aspect-[3/4] overflow-hidden bg-[#195E72]">
          <!-- Storybook Painted Pond & Fox Illustration -->
          <img
            :src="fishingStageBg"
            alt=""
            aria-hidden="true"
            class="pointer-events-none absolute inset-0 h-full w-full object-cover select-none"
          />

          <!-- Top HUD Overlay (One-Time Golden Wood Intro + Translucent Coin/Bait Bar) -->
          <div class="absolute top-2.5 left-2.5 right-2.5 z-20 space-y-1.5">
            <!-- One-time Dismissible Wooden Intro Banner -->
            <div
              v-if="!introDismissed"
              class="flex items-center justify-between gap-2 rounded-2xl border-2 border-[#F4C97A] bg-gradient-to-b from-[#B46E2F]/95 via-[#9E5B22]/95 to-[#7D4516]/95 px-2.5 py-1.5 text-xs text-[#FFF8E7] shadow-lg backdrop-blur-[2px]"
            >
              <div class="flex items-center gap-2 min-w-0 font-bold text-[#FFF2CF]">
                <FoxLogo :size="24" class="shrink-0" />
                <span class="leading-snug truncate sm:whitespace-normal">
                  Sẵn sàng thả cần! Khi mặt hồ động, canh vạch xanh để giật!
                </span>
              </div>
              <button
                type="button"
                @click="dismissIntroBanner"
                class="flex h-6 w-6 shrink-0 items-center justify-center rounded-lg border border-[#F4C97A]/60 bg-[#5B2E0A]/70 text-[#FFE8AF] hover:bg-[#422005] transition cursor-pointer"
                title="Đóng thông báo này"
                aria-label="Đóng thông báo"
              >
                <X class="h-3.5 w-3.5" />
              </button>
            </div>

            <!-- Compact Translucent Cream Wallet, Music Toggle & Reel Strip -->
            <div class="flex items-center justify-between gap-2">
              <div class="inline-flex items-center gap-3 rounded-xl bg-[#FFFDF7]/80 px-3 py-1.5 text-xs font-black text-[#4A2E14] shadow-xs backdrop-blur-[2px] ring-1 ring-[#D9B882]/60">
                <span class="inline-flex items-center gap-1">
                  <span class="inline-flex h-4 w-4 items-center justify-center rounded-full bg-gradient-to-b from-[#FFE57F] to-[#D97706] text-[10px] text-[#5B2E0A] ring-1 ring-[#92400E]/40">★</span>
                  <span>{{ coins }} Xu</span>
                </span>
                <span class="text-[#C8A878]">·</span>
                <span class="inline-flex items-center gap-1">
                  <span>🎣</span>
                  <span>Mồi: {{ bait }}</span>
                </span>
              </div>

              <div class="flex items-center gap-1.5 shrink-0">
                <button
                  type="button"
                  @click="toggleMusic"
                  class="inline-flex items-center gap-1.5 rounded-xl px-2.5 py-1.5 text-[11px] font-extrabold shadow-xs backdrop-blur-[2px] ring-1 transition cursor-pointer"
                  :class="
                    musicEnabled
                      ? 'bg-[#FFFDF7]/85 text-[#5B2E0A] ring-[#D9B882]/70 hover:bg-[#FFFDF7]'
                      : 'bg-[#3D220D]/80 text-[#E7D8C5] ring-white/20 hover:bg-[#3D220D]'
                  "
                  :title="musicEnabled ? 'Tắt nhạc chill khi câu' : 'Bật nhạc chill khi câu'"
                >
                  <Volume2 v-if="musicEnabled" class="h-3.5 w-3.5 text-[#D97706]" />
                  <VolumeX v-else class="h-3.5 w-3.5" />
                  <span class="hidden sm:inline">{{ musicEnabled ? 'Nhạc chill' : 'Đã tắt' }}</span>
                </button>

                <button
                  v-if="phase === 'CASTING' || phase === 'WAITING' || phase === 'TIMING'"
                  type="button"
                  class="shrink-0 rounded-xl border border-[#F4C97A] bg-[#5B2E0A]/85 px-3 py-1.5 text-[11px] font-extrabold text-[#FFF2CF] shadow hover:bg-[#422005] transition cursor-pointer"
                  @click="cancelFishing"
                >
                  Thu cần
                </button>
              </div>
            </div>

            <!-- Compact Live Phase Toast Pill only during active cast/wait/catch -->
            <div
              v-if="phase === 'CASTING' || phase === 'WAITING' || phase === 'TIMING'"
              class="inline-flex items-center gap-1.5 rounded-full px-3 py-1 text-[11px] font-extrabold shadow"
              :class="
                phase === 'TIMING'
                  ? 'bg-[#15803D]/90 text-white border border-[#86EFAC]'
                  : 'bg-[#1F1510]/80 text-[#FFE5A3] border border-white/15'
              "
            >
              <span>
                {{
                  phase === 'TIMING'
                    ? '⚡ Cá đớp mồi! Canh đúng vùng XANH rồi bấm (hoặc Space)!'
                    : phase === 'CASTING'
                      ? '🎣 Đang tung phao câu ra giữa hồ...'
                      : '🌊 Mặt nước đang gợn sóng... hãy tập trung!'
                }}
              </span>
            </div>
          </div>

          <!-- Transparent Live SVG Layer for Animated Cast, Fishing Line, Bobber & Splash -->
          <svg
            viewBox="0 0 420 560"
            class="pointer-events-none absolute inset-0 z-10 h-full w-full select-none"
          >
            <!-- Dynamic Fishing Line -->
            <path
              :d="linePathD"
              fill="none"
              stroke="#FFFDF4"
              stroke-width="1.5"
              opacity="0.9"
            />

            <!-- Subtle Submerged Hook & Bait Line when bobber is on water -->
            <g v-if="phase === 'WAITING' || phase === 'TIMING'">
              <line
                :x1="bobberX"
                :y1="bobberY + 5"
                :x2="bobberX"
                :y2="bobberY + 42"
                stroke="#E0F7FA"
                stroke-width="1.2"
                stroke-dasharray="2,2"
                opacity="0.58"
              />
              <circle
                :cx="bobberX"
                :cy="bobberY + 44"
                r="3.2"
                fill="#F59E0B"
                opacity="0.72"
              />
            </g>

            <!-- Water Ripples around Bobber when resting in water -->
            <template v-if="phase === 'WAITING' || phase === 'TIMING'">
              <ellipse
                :cx="bobberX"
                :cy="bobberY + 2"
                rx="22"
                ry="6"
                fill="none"
                :stroke="phase === 'TIMING' ? '#FEF08A' : '#E0F7FA'"
                :stroke-width="phase === 'TIMING' ? 2.4 : 1.6"
                class="holyy-ripple"
                :style="{ transformOrigin: `${bobberX}px ${bobberY + 2}px` }"
              />
              <ellipse
                :cx="bobberX"
                :cy="bobberY + 2"
                rx="34"
                ry="9"
                fill="none"
                :stroke="phase === 'TIMING' ? '#86EFAC' : '#FFFFFF'"
                stroke-width="1.5"
                class="holyy-ripple holyy-ripple-delayed"
                :style="{ transformOrigin: `${bobberX}px ${bobberY + 2}px` }"
              />
            </template>

            <!-- Water Splash Droplets on cast landing or bite -->
            <g v-if="splashActive" :transform="`translate(${WATER_SPOT.x}, ${WATER_SPOT.y})`">
              <circle cx="-14" cy="-8" r="2.6" fill="#E0F7FA" class="holyy-splash-left" />
              <circle cx="15" cy="-10" r="2.4" fill="#FFFFFF" class="holyy-splash-right" />
              <circle cx="-5" cy="-14" r="2" fill="#BAE6FD" class="holyy-splash-up" />
              <circle cx="6" cy="-12" r="2.2" fill="#E0F7FA" class="holyy-splash-up" />
            </g>

            <!-- Red & White Fishing Bobber (Animated sway/float/bite) -->
            <g :transform="`translate(${bobberX}, ${bobberY})`">
              <g
                :class="
                  phase === 'TIMING'
                    ? 'holyy-bite-jiggle'
                    : phase === 'WAITING'
                      ? 'holyy-float-bob'
                      : phase === 'IDLE' || phase === 'RESULT'
                        ? 'holyy-sway'
                        : ''
                "
              >
                <circle cx="0" cy="-4.5" r="6" fill="#E64A2E" stroke="#7A1C0E" stroke-width="1.2" />
                <circle cx="0" cy="1.5" r="6" fill="#FFFDF7" stroke="#64748B" stroke-width="0.9" />
                <circle cx="-1.8" cy="-6" r="1.6" fill="#FFFFFF" opacity="0.68" />
              </g>
            </g>

            <!-- Bite Exclamation Bubble -->
            <g v-if="phase === 'TIMING'" transform="translate(325, 246)">
              <rect x="-54" y="-17" width="108" height="27" rx="13.5" fill="#FFFBEB" stroke="#16A34A" stroke-width="2.2" />
              <text x="0" y="1" text-anchor="middle" font-size="12.5" font-weight="900" fill="#15803D">
                ⚡ ĐỚP MỒI!
              </text>
            </g>
          </svg>

          <!-- Circular Golden Fish Button + Timing Gauge INSIDE Underwater Foreground -->
          <div class="absolute bottom-4 left-1/2 -translate-x-1/2 z-20 flex flex-col items-center gap-2 w-full px-5">
            <!-- IDLE / RESULT: Glossy Golden Fish Medallion Button -->
            <template v-if="phase === 'IDLE' || phase === 'RESULT'">
              <button
                type="button"
                class="group relative w-[86px] h-[86px] rounded-full bg-gradient-to-b from-[#FFF1A8] via-[#F7B733] to-[#D67806] border-[3.5px] border-[#FFFBEB] shadow-[0_6px_22px_rgba(245,158,11,0.55),0_0_0_3px_rgba(245,158,11,0.35)] flex items-center justify-center text-[#FFF8E2] hover:scale-105 active:scale-95 transition-transform cursor-pointer"
                title="Thả cần câu"
                @click="castRod"
              >
                <span class="pointer-events-none absolute inset-1 rounded-full border-2 border-[#B45309]/35" />
                <svg viewBox="0 0 48 48" class="w-11 h-11 drop-shadow-[0_2px_2px_rgba(120,53,15,0.45)]" fill="none">
                  <path
                    d="M32 24C27 15.5 16.5 15 10.5 24C16.5 33 27 32.5 32 24Z"
                    fill="#FFE082"
                    stroke="#92400E"
                    stroke-width="2.1"
                    stroke-linejoin="round"
                  />
                  <polygon
                    points="31,24 41.5,15.5 41.5,32.5"
                    fill="#FFE082"
                    stroke="#92400E"
                    stroke-width="2.1"
                    stroke-linejoin="round"
                  />
                  <path d="M22 18.5C20.5 15 18 14.5 16.5 17.5" stroke="#92400E" stroke-width="1.9" stroke-linecap="round" />
                  <circle cx="16.5" cy="22.5" r="2.1" fill="#78350F" />
                </svg>
              </button>
              <button
                type="button"
                @click="castRod"
                class="px-5 py-1.5 rounded-full border-2 border-[#F4C97A] bg-gradient-to-b from-[#BA7332] to-[#844B18] text-[#FFF8E7] text-xs font-black shadow-[0_3px_0_#4E2A0B,0_6px_14px_rgba(0,0,0,0.3)] hover:brightness-105 active:translate-y-0.5 transition cursor-pointer"
              >
                Thả cần câu
              </button>
            </template>

            <!-- CASTING: Throwing bobber into water -->
            <template v-else-if="phase === 'CASTING'">
              <div class="w-[82px] h-[82px] rounded-full bg-[#B46E2F]/90 backdrop-blur-sm border-[3.5px] border-[#FFE5A3] shadow-xl flex items-center justify-center text-[#FFF8E2] scale-95 transition-transform">
                <svg viewBox="0 0 48 48" class="w-10 h-10 opacity-95" fill="none">
                  <path d="M32 24C27 16 17 15 11 24C17 33 27 32 32 24Z" fill="currentColor" />
                  <polygon points="31,24 41,16 41,32" fill="currentColor" />
                  <circle cx="17" cy="22" r="2" fill="#844B18" />
                </svg>
              </div>
              <span class="px-4 py-1.5 rounded-full border border-[#F4C97A]/80 bg-[#5B2E0A]/90 text-[#FFF2CF] text-xs font-extrabold shadow">
                Đang thả mồi xuống hồ...
              </span>
            </template>

            <!-- WAITING: Bobbing Waiting Fish Medallion -->
            <template v-else-if="phase === 'WAITING'">
              <div class="w-[82px] h-[82px] rounded-full bg-[#0E6D82]/85 backdrop-blur-sm border-[3.5px] border-[#A5F3FC] shadow-xl flex items-center justify-center text-white holyy-bob">
                <svg viewBox="0 0 48 48" class="w-10 h-10 opacity-95" fill="none">
                  <path d="M32 24C27 16 17 15 11 24C17 33 27 32 32 24Z" fill="currentColor" />
                  <polygon points="31,24 41,16 41,32" fill="currentColor" />
                  <circle cx="17" cy="22" r="2" fill="#0E6D82" />
                </svg>
              </div>
              <span class="px-4 py-1.5 rounded-full border border-[#F4C97A]/70 bg-[#5B2E0A]/90 text-[#FFF2CF] text-xs font-extrabold shadow">
                Đang chờ cá đớp mồi...
              </span>
            </template>

            <!-- TIMING: Precision Green-Zone Gauge + Circular Fish Strike Button -->
            <template v-else-if="phase === 'TIMING'">
              <div class="w-full max-w-[310px] rounded-2xl bg-[#3D220D]/90 backdrop-blur-sm border-2 border-[#F4C97A] p-2.5 shadow-xl space-y-1.5">
                <div class="flex items-center justify-between text-[11px] font-extrabold px-1">
                  <span :class="markerInSweetSpot ? 'text-[#86EFAC]' : 'text-[#FFE5A3]'">
                    {{ markerInSweetSpot ? '🎯 ĐÚNG VÙNG XANH — BẤM NGAY!' : 'Canh vạch chạy vào vùng xanh...' }}
                  </span>
                </div>
                <div class="relative h-6 w-full rounded-full bg-[#241307] border-2 border-[#8B5A2B] overflow-hidden shadow-inner">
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
                  class="relative w-[82px] h-[82px] rounded-full border-[3.5px] border-white shadow-2xl flex items-center justify-center text-white hover:scale-105 active:scale-95 transition-all cursor-pointer"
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
                class="px-4 py-1 rounded-full text-xs font-black border-2 shadow-lg transition-colors"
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
              <div class="w-[82px] h-[82px] rounded-full bg-[#3D220D]/90 border-[3.5px] border-[#FFE5A3] flex items-center justify-center text-[#FFE5A3] text-xs font-black animate-pulse">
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
          <div v-if="blindChars.length > 1" class="flex flex-col items-center gap-2">
            <div class="text-xs font-bold text-[#7B695E]">
              Tiến độ viết mù: chữ {{ blindCharIndex + 1 }} / {{ blindChars.length }}
            </div>
            <div class="flex items-center gap-2">
              <span
                v-for="(ch, idx) in blindChars"
                :key="`${ch}-${idx}`"
                class="hanzi-font flex h-10 w-10 items-center justify-center rounded-xl border-2 text-lg font-black transition-all"
                :class="
                  idx < blindCharIndex
                    ? 'border-[#16A34A] bg-[#ECFDF5] text-[#15803D]'
                    : idx === blindCharIndex
                      ? 'border-[#C8431D] bg-[#FFF4ED] text-[#C8431D] scale-105 shadow-xs'
                      : 'border-[#E5D7C4] bg-[#FAF4EA] text-[#A8988A]'
                "
              >
                {{ idx < blindCharIndex ? ch : '?' }}
              </span>
            </div>
          </div>
          <div v-else class="text-xs text-[#7B695E] font-semibold">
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

        <div class="pt-2 grid grid-cols-2 gap-3">
          <button
            type="button"
            class="holyy-btn holyy-btn-gold w-full flex-col gap-0.5 py-3 px-3 rounded-2xl text-sm font-black"
            @click="sellCaughtImmediately"
          >
            <span>🪙 Bán ngay</span>
            <span class="text-xs font-extrabold opacity-85">(+{{ catchResult.fish.sellPrice }} Xu)</span>
          </button>
          <button
            type="button"
            class="holyy-btn holyy-btn-primary w-full flex-col gap-0.5 py-3 px-3 rounded-2xl text-sm font-black"
            @click="phase = 'IDLE'"
          >
            <span>🧺 Cất giỏ</span>
            <span class="text-xs font-extrabold opacity-90">&amp; Câu tiếp</span>
          </button>
        </div>
      </div>
    </div>

    <!-- Shop / Basket / Codex Panel -->
    <section class="holyy-card p-4 sm:p-6 space-y-5">
      <div class="border-b border-[#EFE3D2] pb-4">
        <div class="grid grid-cols-1 sm:flex sm:flex-wrap gap-2.5 w-full">
          <button
            class="holyy-tab w-full sm:w-auto justify-center text-sm py-2.5 px-4"
            :class="{ 'holyy-tab--active': activeTab === 'shop' }"
            @click="activeTab = 'shop'"
          >
            🪱 Cửa hàng Mồi câu
          </button>
          <button
            class="holyy-tab w-full sm:w-auto justify-center text-sm py-2.5 px-4"
            :class="{ 'holyy-tab--active': activeTab === 'basket' }"
            @click="activeTab = 'basket'"
          >
            🧺 Giỏ cá &amp; Bán lấy Xu ({{ totalBasketCount }})
          </button>
          <button
            class="holyy-tab w-full sm:w-auto justify-center text-sm py-2.5 px-4"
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
              Giá: <strong>{{ baitPrice }} Xu / 1 mồi</strong>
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
              class="holyy-btn holyy-btn-gold w-full justify-center py-3 text-sm font-black rounded-xl"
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
            class="holyy-btn holyy-btn-gold w-full sm:w-auto justify-center py-2.5 text-xs sm:text-sm"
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
                class="holyy-btn holyy-btn-soft flex-1 justify-center text-xs sm:text-sm py-2.5"
                :disabled="busyAction"
                @click="handleSellFish(item, 1)"
              >
                Bán 1 (+{{ item.sellPrice }} Xu)
              </button>
              <button
                v-if="item.quantity > 1"
                class="holyy-btn holyy-btn-gold flex-1 justify-center text-xs sm:text-sm py-2.5"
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

@keyframes holyySway {
  0%,
  100% {
    transform: translateX(-1.5px) translateY(0);
  }
  50% {
    transform: translateX(1.5px) translateY(-1px);
  }
}

@keyframes holyyFloatBob {
  0%,
  100% {
    transform: translateY(0);
  }
  50% {
    transform: translateY(3px);
  }
}

@keyframes holyyBiteJiggle {
  0%,
  100% {
    transform: translateY(0) scale(1);
  }
  25% {
    transform: translateY(4px) translateX(-1.5px) scale(0.96);
  }
  75% {
    transform: translateY(2px) translateX(1.5px) scale(1.04);
  }
}

@keyframes holyyRipple {
  0% {
    transform: scale(0.6);
    opacity: 0.9;
  }
  100% {
    transform: scale(1.55);
    opacity: 0;
  }
}

@keyframes holyySplashLeft {
  0% {
    transform: translate(0, 0) scale(1);
    opacity: 0.95;
  }
  100% {
    transform: translate(-12px, -14px) scale(0.4);
    opacity: 0;
  }
}

@keyframes holyySplashRight {
  0% {
    transform: translate(0, 0) scale(1);
    opacity: 0.95;
  }
  100% {
    transform: translate(12px, -15px) scale(0.4);
    opacity: 0;
  }
}

@keyframes holyySplashUp {
  0% {
    transform: translateY(0) scale(1);
    opacity: 0.95;
  }
  100% {
    transform: translateY(-18px) scale(0.35);
    opacity: 0;
  }
}

.holyy-bob {
  animation: holyyBob 1.8s ease-in-out infinite;
}

.holyy-sway {
  animation: holyySway 2.8s ease-in-out infinite;
}

.holyy-float-bob {
  animation: holyyFloatBob 1.6s ease-in-out infinite;
}

.holyy-bite-jiggle {
  animation: holyyBiteJiggle 0.28s ease-in-out infinite;
}

.holyy-ripple {
  animation: holyyRipple 1.5s ease-out infinite;
}

.holyy-ripple-delayed {
  animation-delay: 0.75s;
}

.holyy-splash-left {
  animation: holyySplashLeft 0.65s ease-out infinite;
}

.holyy-splash-right {
  animation: holyySplashRight 0.65s ease-out infinite;
}

.holyy-splash-up {
  animation: holyySplashUp 0.65s ease-out infinite;
}
</style>
