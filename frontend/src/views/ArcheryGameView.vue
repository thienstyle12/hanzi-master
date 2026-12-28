<script setup lang="ts">
import RewardText from '../components/RewardText.vue'
import RewardIcon from '../components/RewardIcon.vue'
import { Check, Eye, EyeOff, Square, Volume2, X } from 'lucide-vue-next'
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import CitrusSpin from '../components/CitrusSpin.vue'
import archeryStageBg from '../assets/minigames/archery-stage-bg.jpg'
import { minigameApi } from '../api/economy'
import { useEconomyStore } from '../stores/economy'
import {
  ARCHERY_TIERS,
  formatVietnameseNumber,
  generateArcheryRound,
  type ArcheryRound,
} from '../utils/chineseNumbers'
import { useHolyySpeech } from '../utils/speech'
import FoxLogo from '../components/FoxLogo.vue'

const AUDIO_KEY = 'archery-number'
const INTRO_DISMISSED_KEY = 'holyy_archery_intro_dismissed_v1'
const BOW_X = 210
const BOW_Y = 415
const TARGET_POSITIONS = [
  { x: 84, y: 182 },
  { x: 210, y: 122 },
  { x: 336, y: 182 },
] as const

const economyStore = useEconomyStore()
const { playFresh, toggleSpeak, stopSpeech, isPlaying, getTitle } = useHolyySpeech()

const tierIndex = ref(0)
const round = ref<ArcheryRound>(generateArcheryRound(0))
const streak = ref(0)
const totalHits = ref(0)
const coins = computed(() => economyStore.coins)
const stageReady = ref(false)
const dailyCoinsEarned = ref(0)
const dailyCoinCap = ref(100)
const currentTier = computed(() => ARCHERY_TIERS[tierIndex.value] ?? ARCHERY_TIERS[0])

// Bow & arrow interaction state
const svgRef = ref<SVGSVGElement | null>(null)
const isDrawing = ref(false)
const pullRatio = ref(0) // 0..1
const aimedIndex = ref<0 | 1 | 2>(1)
const flyingArrow = ref<{
  active: boolean
  x: number
  y: number
  angleDeg: number
} | null>(null)
const pinnedArrow = ref<{ x: number; y: number; angleDeg: number } | null>(null)

const popKey = ref(0)
const popFeedback = ref<{
  kind: 'hit' | 'miss'
  text: string
  subtext: string
} | null>(null)

const lockingRound = ref(false)
const showChineseHint = ref(false)
const gameStarted = ref(false)
const introDismissed = ref(
  typeof window !== 'undefined' && localStorage.getItem(INTRO_DISMISSED_KEY) === '1',
)

function dismissIntroBanner() {
  introDismissed.value = true
  try {
    localStorage.setItem(INTRO_DISMISSED_KEY, '1')
  } catch {
    // ignore storage errors
  }
}

let dragStartY = 0
let rafId: number | null = null
let nextRoundTimer: number | null = null

const bowAngleDeg = computed(() => {
  const target = TARGET_POSITIONS[aimedIndex.value]
  const rad = Math.atan2(target.y - BOW_Y, target.x - BOW_X)
  return (rad * 180) / Math.PI + 90
})

const stringPullOffset = computed(() => Math.round(pullRatio.value * 30))

onMounted(async () => {
  await economyStore.loadSummary()
  if (typeof economyStore.summary?.archeryDailyEarned === 'number') {
    dailyCoinsEarned.value = economyStore.summary.archeryDailyEarned
  }
  if (typeof economyStore.summary?.archeryDailyCap === 'number') {
    dailyCoinCap.value = economyStore.summary.archeryDailyCap
  }
})

function startGame() {
  gameStarted.value = true
  speakCurrentNumber()
}

onBeforeUnmount(() => {
  stopSpeech()
  if (rafId) window.cancelAnimationFrame(rafId)
  if (nextRoundTimer) window.clearTimeout(nextRoundTimer)
})

function speakCurrentNumber() {
  if (!round.value) return
  playFresh(AUDIO_KEY, round.value.targetChinese, { lang: 'zh-CN', rate: 0.9 })
}

function toggleAudio() {
  if (!round.value) return
  toggleSpeak(AUDIO_KEY, round.value.targetChinese, { lang: 'zh-CN', rate: 0.9 })
}

function selectTier(idx: number) {
  if (lockingRound.value) return
  tierIndex.value = idx
  streak.value = 0
  startNewRound()
}

function startNewRound() {
  if (nextRoundTimer) {
    window.clearTimeout(nextRoundTimer)
    nextRoundTimer = null
  }
  popFeedback.value = null
  pinnedArrow.value = null
  flyingArrow.value = null
  lockingRound.value = false
  showChineseHint.value = false
  pullRatio.value = 0
  round.value = generateArcheryRound(tierIndex.value)
  if (gameStarted.value) {
    speakCurrentNumber()
  }
}

function toSvgCoords(e: PointerEvent): { x: number; y: number } {
  const svg = svgRef.value
  if (!svg) return { x: BOW_X, y: BOW_Y }
  const rect = svg.getBoundingClientRect()
  const x = ((e.clientX - rect.left) / rect.width) * 420
  const y = ((e.clientY - rect.top) / rect.height) * 560
  return { x, y }
}

function pickAimFromX(x: number): 0 | 1 | 2 {
  if (x < 148) return 0
  if (x > 272) return 2
  return 1
}

function onStagePointerDown(e: PointerEvent) {
  if (!gameStarted.value || lockingRound.value || flyingArrow.value?.active) return
  const pt = toSvgCoords(e)
  isDrawing.value = true
  dragStartY = pt.y
  aimedIndex.value = pickAimFromX(pt.x)
  pullRatio.value = 0.25
  ;(e.currentTarget as HTMLElement)?.setPointerCapture?.(e.pointerId)
}

function onStagePointerMove(e: PointerEvent) {
  if (!gameStarted.value) return
  const pt = toSvgCoords(e)
  if (!isDrawing.value) {
    if (!lockingRound.value) {
      aimedIndex.value = pickAimFromX(pt.x)
    }
    return
  }
  aimedIndex.value = pickAimFromX(pt.x)
  const dragDelta = Math.max(0, pt.y - dragStartY)
  const bowRelativeDelta = Math.max(0, pt.y - (BOW_Y - 14))
  const effectivePull = Math.max(dragDelta, bowRelativeDelta * 0.75)
  pullRatio.value = Math.min(1, Math.max(0.18, effectivePull / 75))
}

function onStagePointerUp(e: PointerEvent) {
  if (!isDrawing.value) return
  isDrawing.value = false
  ;(e.currentTarget as HTMLElement)?.releasePointerCapture?.(e.pointerId)

  if (pullRatio.value >= 0.22) {
    shootAtTarget(aimedIndex.value)
  } else {
    pullRatio.value = 0
  }
}

function quickShootTarget(idx: 0 | 1 | 2) {
  if (!gameStarted.value || lockingRound.value || flyingArrow.value?.active || isDrawing.value) return
  aimedIndex.value = idx
  pullRatio.value = 0.85
  window.setTimeout(() => {
    shootAtTarget(idx)
  }, 90)
}

function shootAtTarget(idx: 0 | 1 | 2) {
  if (lockingRound.value || flyingArrow.value?.active) return
  lockingRound.value = true
  pullRatio.value = 0

  const dest = TARGET_POSITIONS[idx]
  const rad = Math.atan2(dest.y - BOW_Y, dest.x - BOW_X)
  const angleDeg = (rad * 180) / Math.PI + 90
  const startTs = performance.now()
  const durationMs = 230

  const step = (now: number) => {
    const t = Math.min(1, (now - startTs) / durationMs)
    const ease = 1 - Math.pow(1 - t, 2)
    flyingArrow.value = {
      active: true,
      x: BOW_X + (dest.x - BOW_X) * ease,
      y: BOW_Y + (dest.y - BOW_Y) * ease,
      angleDeg,
    }
    if (t < 1) {
      rafId = window.requestAnimationFrame(step)
    } else {
      flyingArrow.value = null
      pinnedArrow.value = { x: dest.x, y: dest.y + 4, angleDeg }
      void evaluateShot(idx)
    }
  }

  rafId = window.requestAnimationFrame(step)
}

async function evaluateShot(idx: 0 | 1 | 2) {
  const chosenNum = round.value.options[idx]
  const isHit = chosenNum === round.value.targetNumber

  if (isHit) {
    streak.value += 1
    totalHits.value += 1
    let earned = Math.max(0, Math.min(currentTier.value.rewardCoins, dailyCoinCap.value - dailyCoinsEarned.value))
    try {
      const res = await minigameApi.recordArcheryHit(tierIndex.value)
      earned = res.coinsEarned
      dailyCoinsEarned.value = res.dailyCoinsEarned
      dailyCoinCap.value = res.dailyCoinCap
      economyStore.updateWallet(res.coins, economyStore.fishingBait)
      await economyStore.loadSummary()
    } catch {
      // Fallback display uses tier rewardCoins while still advancing round
    }

    popKey.value += 1
    popFeedback.value =
      earned > 0
        ? {
            kind: 'hit',
            text: `Chính xác ! +${earned} Xu`,
            subtext: `${formatVietnameseNumber(round.value.targetNumber)} = ${round.value.targetChinese}`,
          }
        : {
            kind: 'hit',
            text: `Chính xác ! (Đủ ${dailyCoinCap.value} Xu hôm nay)`,
            subtext: `${formatVietnameseNumber(round.value.targetNumber)} = ${round.value.targetChinese} · Bạn vẫn có thể bắn luyện tập thoải mái!`,
          }

    nextRoundTimer = window.setTimeout(() => {
      startNewRound()
    }, 1350)
  } else {
    streak.value = 0
    popKey.value += 1
    popFeedback.value = {
      kind: 'miss',
      text: 'Sai rồi ! Bắn lại nhé !',
      subtext: `Đáp án đúng: ${formatVietnameseNumber(round.value.targetNumber)} (${round.value.targetChinese})`,
    }

    nextRoundTimer = window.setTimeout(() => {
      startNewRound()
    }, 1400)
  }
}

function labelForOption(n: number): string {
  return formatVietnameseNumber(n)
}

function targetFontSize(label: string): string {
  if (label.length <= 5) return '15'
  if (label.length <= 9) return '13'
  return '11'
}
</script>

<template>
  <div class="no-snow-cap space-y-5 pb-12">
    <!-- Top Header -->
    <section class="holyy-card p-4 sm:p-5 flex flex-col lg:flex-row lg:items-center lg:justify-between gap-4">
      <div class="flex items-center gap-3.5">
        <h1 class="text-xl sm:text-2xl font-black text-[#1E1612] flex flex-wrap items-center gap-2">
          <span>🏹 Holyy Bắn Cung Số Đếm</span>
        </h1>
      </div>

      <div class="flex flex-wrap items-center gap-2.5">
        <div class="px-3.5 py-2 rounded-xl bg-[#EEF7EA] border border-[#A8D59B] text-[#226227] font-black text-sm">
          🎯 Trúng: {{ totalHits }}
        </div>
        <div class="px-3.5 py-2 rounded-xl bg-[#ECFDF5] border border-[#6EE7B7] text-[#065F46] font-black text-sm">
          🔥 Chuỗi: {{ streak }}
        </div>
        <div class="px-3.5 py-2 rounded-xl bg-[#FFF3CD] border border-[#EAB308] text-[#7A4B00] font-black text-sm">
          🎯 Hôm nay: {{ dailyCoinsEarned }}/{{ dailyCoinCap }} <RewardIcon />
        </div>
        <div class="px-3.5 py-2 rounded-xl bg-[#FFF6DC] border border-[#E7BC52] text-[#8F5300] font-black text-sm">
          <RewardIcon /> {{ coins }}
        </div>
      </div>
    </section>

    <!-- Number Tier Selector (8 tiers: 0 -> 1 tỷ) -->
    <section class="holyy-card p-4">
      <div class="flex flex-wrap items-center justify-between gap-2 mb-3">
        <h2 class="text-sm font-black text-[#1E1612] uppercase tracking-wide">
          Chọn mốc số luyện phản xạ (0 → 1 tỷ)
        </h2>
        <span class="text-xs text-[#7B695E] font-semibold">
          Mốc hiện tại thưởng <strong>+{{ currentTier.rewardCoins }} <RewardIcon /></strong> mỗi phát trúng
        </span>
      </div>
      <div class="grid grid-cols-2 sm:grid-cols-4 lg:grid-cols-8 gap-2">
        <button
          v-for="tier in ARCHERY_TIERS"
          :key="tier.tierIndex"
          type="button"
          class="tier"
          :disabled="lockingRound"
          :aria-pressed="tierIndex === tier.tierIndex"
          @click="selectTier(tier.tierIndex)"
        >
          <span>{{ tier.label }}</span>
          <Check v-if="tierIndex === tier.tierIndex" aria-hidden="true" :size="16" :stroke-width="3" />
          <small>+{{ tier.rewardCoins }} <RewardIcon /></small>
        </button>
      </div>
    </section>

    <!-- Narrow Mobile-First Vertical Arena Wrapper -->
    <div class="max-w-[440px] mx-auto w-full">
      <!-- Portrait Storybook Top-Behind-Back Archery Arena -->
      <section class="holyy-card archery-arena-card overflow-hidden p-0 border-2 border-[#D8B47C] shadow-xl rounded-[26px] relative">
        <div v-if="!stageReady" class="absolute inset-0 z-40">
          <CitrusSpin />
        </div>
        <!-- Popping Hit / Miss Text Overlay -->
        <div
          v-if="popFeedback"
          :key="popKey"
          class="absolute inset-0 flex items-center justify-center pointer-events-none z-30 px-4"
        >
          <div
            class="holyy-pop-jump rounded-2xl px-5 py-3.5 text-center border-2 shadow-2xl max-w-[340px]"
            :class="
              popFeedback.kind === 'hit'
                ? 'bg-[#ECFDF5]/95 border-[#16A34A] text-[#15803D]'
                : 'bg-[#FEF2F2]/95 border-[#DC2626] text-[#B91C1C]'
            "
          >
            <div class="text-xl sm:text-2xl font-black tracking-tight">
              <RewardText :text="popFeedback.text" />
            </div>
            <div class="text-xs font-bold mt-1 opacity-90">
              {{ popFeedback.subtext }}
            </div>
          </div>
        </div>

        <div
          class="relative aspect-[3/4] select-none touch-none cursor-crosshair overflow-hidden bg-[#6BA353]"
          :inert="!stageReady"
          @pointerdown="onStagePointerDown"
          @pointermove="onStagePointerMove"
          @pointerup="onStagePointerUp"
        >
          <!-- Storybook Painted Range Background -->
          <img
            :src="archeryStageBg"
            @load="stageReady = true"
            @error="stageReady = true"
            alt=""
            aria-hidden="true"
            class="pointer-events-none absolute inset-0 h-full w-full object-cover select-none"
          />

          <!-- Top Translucent HUD Strip -->
          <div class="archery-stage-hud pointer-events-none absolute top-0 inset-x-0 z-20 flex items-center justify-between gap-2 bg-gradient-to-b from-[#FFFDF7]/85 via-[#FFFDF7]/55 to-transparent px-3.5 py-2.5">
            <div class="archery-hud-tier inline-flex items-center gap-1.5 text-xs font-black text-[#4A2E14] drop-shadow-[0_1px_0_rgba(255,255,255,0.85)]">
              <span>🎯</span>
              <span>{{ currentTier.label }}</span>
            </div>
            <div class="archery-hud-coins inline-flex items-center gap-1.5 text-xs font-black text-[#6B3B08] drop-shadow-[0_1px_0_rgba(255,255,255,0.85)]">
              <RewardIcon />
              <span>{{ coins }}</span>
              <span aria-hidden="true">🏹</span>
            </div>
          </div>

          <!-- Chinese Numeral Hint Pill when toggled on -->
          <div
            v-if="showChineseHint"
            class="absolute top-11 left-1/2 -translate-x-1/2 z-20 pointer-events-none px-3.5 py-1 rounded-full bg-[#1F1510]/90 text-[#FEF3C7] border border-[#F59E0B] font-black text-sm shadow-lg whitespace-nowrap"
          >
            {{ round.targetChinese }}
          </div>

          <!-- Start Screen Overlay (with Audio Notice) -->
          <div
            v-if="!gameStarted"
            class="absolute inset-0 z-30 flex items-center justify-center bg-[#1F1510]/60 p-5"
            @pointerdown.stop
            @click.stop
          >
            <div class="w-full max-w-[330px] space-y-3.5 rounded-3xl border-2 border-[#E3B469] bg-gradient-to-b from-[#FFFDF7] to-[#FAF0DC] p-5 text-center shadow-2xl">
              <div class="flex justify-center">
                <FoxLogo :size="52" />
              </div>
              <div class="space-y-1">
                <h2 class="text-lg font-black text-[#1E1612]">Sẵn sàng vào trường bắn?</h2>
                <p class="text-xs font-semibold text-[#6B5A4E]">
                  Mức hiện chọn: <strong class="text-[#92400E]">{{ currentTier.label }}</strong> ({{ currentTier.rangeText }})
                </p>
              </div>
              <div class="rounded-2xl border border-[#F3D179] bg-[#FFF3CD] px-3.5 py-2.5 text-xs font-bold leading-relaxed text-[#7A4B00]">
                🔊 Lưu ý: Trò chơi có phát âm thanh đọc số tiếng Trung. Hãy bật loa hoặc đeo tai nghe trước khi bắt đầu!
              </div>
              <button
                type="button"
                @click="startGame"
                class="holyy-btn holyy-btn-gold w-full justify-center py-3 text-sm font-black cursor-pointer"
              >
                🏹 Bắt đầu chơi
              </button>
            </div>
          </div>

          <!-- Symmetrical Bottom-Left Golden Hint Medallion -->
          <div
            v-if="gameStarted"
            class="absolute bottom-3.5 left-3.5 z-20 flex flex-col items-center gap-1"
            @pointerdown.stop
          >
            <button
              type="button"
              class="w-13 h-13 rounded-full border-2 shadow-[0_4px_14px_rgba(91,46,10,0.45),0_0_0_3px_rgba(255,244,199,0.45)] flex items-center justify-center transition-transform hover:scale-105 active:scale-95 cursor-pointer"
              :class="
                showChineseHint
                  ? 'bg-gradient-to-b from-[#FF9640] to-[#C8431D] border-[#FFE5A3] text-white'
                  : 'bg-gradient-to-b from-[#FFE98E] via-[#F7BE42] to-[#D4820A] border-[#FFFBEB] text-[#5B2E0A]'
              "
              :title="showChineseHint ? 'Ẩn gợi ý chữ Hán' : 'Xem gợi ý chữ Hán'"
              @click.stop="showChineseHint = !showChineseHint"
            >
              <EyeOff v-if="showChineseHint" class="w-5 h-5" />
              <Eye v-else class="w-5 h-5" />
            </button>
            <span class="px-2 py-0.5 rounded-full bg-[#1F1510]/70 text-[#FFF8E7] text-[10px] font-extrabold shadow">
              {{ showChineseHint ? 'Ẩn gợi ý' : 'Gợi ý' }}
            </span>
          </div>

          <!-- Symmetrical Bottom-Right Golden Audio Medallion -->
          <div
            v-if="gameStarted"
            class="absolute bottom-3.5 right-3.5 z-20 flex flex-col items-center gap-1"
            @pointerdown.stop
          >
            <button
              type="button"
              class="w-13 h-13 rounded-full bg-gradient-to-b from-[#FFE98E] via-[#F7BE42] to-[#D4820A] border-2 border-[#FFFBEB] text-[#5B2E0A] shadow-[0_4px_14px_rgba(91,46,10,0.45),0_0_0_3px_rgba(255,244,199,0.45)] flex items-center justify-center transition-transform hover:scale-105 active:scale-95 cursor-pointer"
              :title="getTitle(AUDIO_KEY, 'Nghe lại số')"
              @click.stop="toggleAudio"
            >
              <Square v-if="isPlaying(AUDIO_KEY)" class="w-4 h-4 fill-current" />
              <Volume2 v-else class="w-5 h-5" />
            </button>
            <span class="px-2 py-0.5 rounded-full bg-[#1F1510]/70 text-[#FFF8E7] text-[10px] font-extrabold shadow">
              {{ isPlaying(AUDIO_KEY) ? 'Dừng' : 'Nghe số' }}
            </span>
          </div>

          <svg ref="svgRef" viewBox="0 0 420 560" class="relative z-10 w-full h-full block">
            <defs>
              <linearGradient id="woodPlaqueGrad" x1="0" y1="0" x2="0" y2="1">
                <stop offset="0%" stop-color="#C6874B" />
                <stop offset="52%" stop-color="#A86932" />
                <stop offset="100%" stop-color="#7D481D" />
              </linearGradient>
              <linearGradient id="strawRimGrad" x1="0" y1="0" x2="1" y2="1">
                <stop offset="0%" stop-color="#E7C684" />
                <stop offset="100%" stop-color="#B98A46" />
              </linearGradient>
              <marker
                id="aimArrowHead"
                viewBox="0 0 10 10"
                refX="7"
                refY="5"
                markerWidth="5.5"
                markerHeight="5.5"
                orient="auto-start-reverse"
              >
                <path d="M 0 1.2 L 9 5 L 0 8.8 z" fill="#FFFDF4" />
              </marker>
            </defs>

            <!-- Dashed Cream-Gold Aim Trajectory with Arrowhead -->
            <line
              v-if="isDrawing || !lockingRound"
              :x1="BOW_X"
              :y1="BOW_Y - 12"
              :x2="TARGET_POSITIONS[aimedIndex].x"
              :y2="TARGET_POSITIONS[aimedIndex].y + 52"
              :stroke="isDrawing ? '#FEF08A' : '#FFFDF4'"
              :stroke-width="isDrawing ? 3.2 : 2.6"
              stroke-dasharray="7,7"
              stroke-linecap="round"
              :opacity="isDrawing ? 0.96 : 0.78"
              marker-end="url(#aimArrowHead)"
            />

            <!-- 3 Storybook Wooden Bullseye Targets -->
            <g
              v-for="(num, idx) in round.options"
              :key="`target-${idx}`"
              class="cursor-pointer"
              @pointerdown.stop
              @click.stop="quickShootTarget(idx as 0 | 1 | 2)"
            >
              <!-- Target Stand Tripod Legs -->
              <line
                :x1="TARGET_POSITIONS[idx].x - 20"
                :y1="TARGET_POSITIONS[idx].y + 30"
                :x2="TARGET_POSITIONS[idx].x - 31"
                :y2="TARGET_POSITIONS[idx].y + 62"
                stroke="#6E441E"
                stroke-width="7.5"
                stroke-linecap="round"
              />
              <line
                :x1="TARGET_POSITIONS[idx].x + 20"
                :y1="TARGET_POSITIONS[idx].y + 30"
                :x2="TARGET_POSITIONS[idx].x + 31"
                :y2="TARGET_POSITIONS[idx].y + 62"
                stroke="#6E441E"
                stroke-width="7.5"
                stroke-linecap="round"
              />
              <line
                :x1="TARGET_POSITIONS[idx].x"
                :y1="TARGET_POSITIONS[idx].y + 32"
                :x2="TARGET_POSITIONS[idx].x"
                :y2="TARGET_POSITIONS[idx].y + 57"
                stroke="#4F2F13"
                stroke-width="6"
                stroke-linecap="round"
              />
              <!-- Cute Small Range Flag next to tripod -->
              <line
                :x1="TARGET_POSITIONS[idx].x + (idx === 1 ? 39 : 37)"
                :y1="TARGET_POSITIONS[idx].y + 42"
                :x2="TARGET_POSITIONS[idx].x + (idx === 1 ? 39 : 37)"
                :y2="TARGET_POSITIONS[idx].y + 63"
                stroke="#6E441E"
                stroke-width="2"
                stroke-linecap="round"
              />
              <polygon
                :points="`${TARGET_POSITIONS[idx].x + (idx === 1 ? 39 : 37)},${TARGET_POSITIONS[idx].y + 42} ${TARGET_POSITIONS[idx].x + (idx === 1 ? 51 : 49)},${TARGET_POSITIONS[idx].y + 46} ${TARGET_POSITIONS[idx].x + (idx === 1 ? 39 : 37)},${TARGET_POSITIONS[idx].y + 51}`"
                :fill="idx === 0 ? '#E05245' : idx === 1 ? '#3B82F6' : '#EC709B'"
              />

              <!-- Aim Halo Ring -->
              <circle
                v-if="aimedIndex === idx"
                :cx="TARGET_POSITIONS[idx].x"
                :cy="TARGET_POSITIONS[idx].y"
                r="56"
                fill="none"
                :stroke="isDrawing ? '#FEF08A' : '#FFFFFF'"
                :stroke-width="isDrawing ? 3.2 : 2.2"
                stroke-dasharray="7,5"
                opacity="0.92"
              />

              <!-- Braided Straw Outer Rim + Bullseye Rings -->
              <circle :cx="TARGET_POSITIONS[idx].x" :cy="TARGET_POSITIONS[idx].y" r="47" fill="url(#strawRimGrad)" stroke="#7D5422" stroke-width="2.2" />
              <circle :cx="TARGET_POSITIONS[idx].x" :cy="TARGET_POSITIONS[idx].y" r="43.5" fill="none" stroke="#9E7132" stroke-width="2.2" stroke-dasharray="4,3" />
              <circle :cx="TARGET_POSITIONS[idx].x" :cy="TARGET_POSITIONS[idx].y" r="39" fill="#FFFDF4" stroke="#C5A880" stroke-width="1" />
              <circle :cx="TARGET_POSITIONS[idx].x" :cy="TARGET_POSITIONS[idx].y" r="29" fill="#D94B38" />
              <circle :cx="TARGET_POSITIONS[idx].x" :cy="TARGET_POSITIONS[idx].y" r="19" fill="#FFFDF4" />
              <circle :cx="TARGET_POSITIONS[idx].x" :cy="TARGET_POSITIONS[idx].y" r="10" fill="#4C8BC9" />

              <!-- Carved Wooden Number Nameplate Plaque -->
              <rect
                :x="TARGET_POSITIONS[idx].x - 58"
                :y="TARGET_POSITIONS[idx].y - 16"
                width="116"
                height="32"
                rx="8"
                fill="url(#woodPlaqueGrad)"
                stroke="#5A3314"
                stroke-width="2.2"
              />
              <rect
                :x="TARGET_POSITIONS[idx].x - 54"
                :y="TARGET_POSITIONS[idx].y - 12.5"
                width="108"
                height="25"
                rx="5"
                fill="none"
                stroke="#E5B376"
                stroke-opacity="0.45"
                stroke-width="1"
              />
              <!-- Brass Corner Rivets -->
              <circle :cx="TARGET_POSITIONS[idx].x - 50" :cy="TARGET_POSITIONS[idx].y - 8" r="1.8" fill="#F6D27B" />
              <circle :cx="TARGET_POSITIONS[idx].x + 50" :cy="TARGET_POSITIONS[idx].y - 8" r="1.8" fill="#F6D27B" />
              <circle :cx="TARGET_POSITIONS[idx].x - 50" :cy="TARGET_POSITIONS[idx].y + 8" r="1.8" fill="#F6D27B" />
              <circle :cx="TARGET_POSITIONS[idx].x + 50" :cy="TARGET_POSITIONS[idx].y + 8" r="1.8" fill="#F6D27B" />

              <text
                :x="TARGET_POSITIONS[idx].x"
                :y="TARGET_POSITIONS[idx].y + 5.5"
                text-anchor="middle"
                :font-size="targetFontSize(labelForOption(num))"
                font-weight="900"
                fill="#FFFFFF"
                stroke="#4A270B"
                stroke-width="2.4"
                paint-order="stroke"
              >
                {{ labelForOption(num) }}
              </text>
            </g>

            <!-- Pinned Arrow on hit/miss target -->
            <g
              v-if="pinnedArrow"
              :transform="`translate(${pinnedArrow.x}, ${pinnedArrow.y}) rotate(${pinnedArrow.angleDeg})`"
            >
              <line x1="0" y1="0" x2="0" y2="30" stroke="#451A03" stroke-width="4" stroke-linecap="round" />
              <polygon points="-5,27 0,19 5,27" fill="#EF4444" />
              <circle cx="0" cy="0" r="4" fill="#FDE047" />
            </g>

            <!-- Flying Arrow Animation -->
            <g
              v-if="flyingArrow?.active"
              :transform="`translate(${flyingArrow.x}, ${flyingArrow.y}) rotate(${flyingArrow.angleDeg})`"
            >
              <line x1="0" y1="-22" x2="0" y2="24" stroke="#78350F" stroke-width="4" stroke-linecap="round" />
              <polygon points="0,-32 -6,-18 6,-18" fill="#E2E8F0" />
              <polygon points="-5,19 0,11 5,19" fill="#EF4444" />
            </g>

            <!-- Bow + String (Top-Behind View) -->
            <g :transform="`translate(${BOW_X}, ${BOW_Y}) rotate(${bowAngleDeg})`">
              <path
                :d="`M -54,${10 + stringPullOffset * 0.25} Q -24,-24 0,-28 Q 24,-24 54,${10 + stringPullOffset * 0.25}`"
                fill="none"
                stroke="#6E3314"
                stroke-width="8"
                stroke-linecap="round"
              />
              <path
                :d="`M -54,${10 + stringPullOffset * 0.25} Q -24,-24 0,-28 Q 24,-24 54,${10 + stringPullOffset * 0.25}`"
                fill="none"
                stroke="#B96F3B"
                stroke-width="3.5"
                stroke-linecap="round"
              />
              <polyline
                :points="`-52,${10 + stringPullOffset * 0.25} 0,${16 + stringPullOffset} 52,${10 + stringPullOffset * 0.25}`"
                fill="none"
                stroke="#FFFDF4"
                stroke-width="2.4"
              />
              <g v-if="!flyingArrow?.active">
                <line
                  x1="0"
                  :y1="-30 + stringPullOffset"
                  x2="0"
                  :y2="18 + stringPullOffset"
                  stroke="#5A2F12"
                  stroke-width="3.8"
                  stroke-linecap="round"
                />
                <polygon
                  :points="`0,${-40 + stringPullOffset} -5.5,${-26 + stringPullOffset} 5.5,${-26 + stringPullOffset}`"
                  fill="#CBD5E1"
                  stroke="#475569"
                  stroke-width="1"
                />
                <polygon
                  :points="`-4.5,${14 + stringPullOffset} 0,${7 + stringPullOffset} 4.5,${14 + stringPullOffset}`"
                  fill="#E05245"
                />
              </g>
            </g>

            <!-- Wooden Arrow Quiver resting on grass right of Holyy -->
            <g transform="translate(262, 504) rotate(42)">
              <rect x="-8" y="-17" width="16" height="34" rx="6" fill="#8C582B" stroke="#4F2D12" stroke-width="2" />
              <rect x="-8" y="-13" width="16" height="5" fill="#B9824D" />
              <line x1="-4" y1="-26" x2="-4" y2="-16" stroke="#D94B38" stroke-width="3" stroke-linecap="round" />
              <line x1="0" y1="-28" x2="0" y2="-16" stroke="#F6D27B" stroke-width="3" stroke-linecap="round" />
              <line x1="4" y1="-25" x2="4" y2="-16" stroke="#E2E8F0" stroke-width="3" stroke-linecap="round" />
            </g>

            <!-- Foreground Holyy Fox with Straw Sun Hat viewed from ABOVE & BEHIND -->
            <g transform="translate(210, 480)">
              <!-- Fluffy Curved Fox Tail -->
              <path d="M -8,18 Q -58,52 -20,58 Q 6,52 10,20 Z" fill="#E45C24" stroke="#8C2E0D" stroke-width="1.4" />
              <path d="M -38,50 Q -21,58 -14,52 Q -21,42 -38,50 Z" fill="#FFF7EB" />

              <!-- Arms reaching up to grip bow & draw arrow -->
              <path d="M -30,-4 Q -20,-34 -7,-54" fill="none" stroke="#E45C24" stroke-width="13" stroke-linecap="round" />
              <path d="M 30,-4 Q 21,-30 4,-44" fill="none" stroke="#E45C24" stroke-width="13" stroke-linecap="round" />
              <!-- Shoulders & Body -->
              <ellipse cx="0" cy="11" rx="31" ry="20" fill="#D94E1B" />

              <!-- Fox Ears poking cleanly through straw hat -->
              <polygon points="-24,-14 -33,-39 -9,-24" fill="#C23E13" stroke="#7A2408" stroke-width="1.2" />
              <polygon points="24,-14 33,-39 9,-24" fill="#C23E13" stroke="#7A2408" stroke-width="1.2" />
              <polygon points="-22,-16 -29,-33 -13,-23" fill="#2A1710" />
              <polygon points="22,-16 29,-33 13,-23" fill="#2A1710" />

              <!-- Woven Straw Hat (Back/Top View) -->
              <ellipse cx="0" cy="-12" rx="30" ry="20" fill="#E8BE67" stroke="#8D6123" stroke-width="1.8" />
              <ellipse cx="0" cy="-12" rx="23" ry="14" fill="none" stroke="#BA8A38" stroke-width="1.4" stroke-dasharray="4,3" />
              <ellipse cx="0" cy="-13" rx="15" ry="10.5" fill="#F2CE7D" stroke="#A6762C" stroke-width="1.4" />
              <ellipse cx="0" cy="-13" rx="16" ry="11" fill="none" stroke="#C84B24" stroke-width="2.2" />
            </g>
          </svg>
        </div>

        <!-- One-time Dismissible Wooden Intro Strip -->
        <div
          v-if="!introDismissed"
          class="flex items-center justify-between gap-2 border-t-2 border-[#E3B469] bg-gradient-to-b from-[#8F5328] to-[#6B3B19] px-3.5 py-2.5 text-xs text-[#FFF8E7]"
        >
          <div class="flex items-center gap-2 min-w-0 font-bold text-[#FFE8AF]">
            <FoxLogo :size="24" class="shrink-0" />
            <span class="leading-snug">
              🎯 Kéo giương cung &amp; thả (hoặc chạm thẳng vào bia)!
            </span>
          </div>
          <div class="flex items-center gap-1.5 shrink-0">
            <span class="hidden sm:inline-block rounded-lg border border-[#D49B4E]/60 bg-[#4E2A10]/80 px-2.5 py-1 text-[11px] font-bold text-[#FFE8AF]">
              {{ currentTier.label }}
            </span>
            <button
              type="button"
              @click="dismissIntroBanner"
              class="flex h-7 w-7 items-center justify-center rounded-lg border border-[#E3B469]/60 bg-[#4E2A10]/70 text-[#FFE8AF] hover:bg-[#3A1E0A] transition cursor-pointer"
              title="Đóng thông báo này"
              aria-label="Đóng thông báo"
            >
              <X class="h-3.5 w-3.5" />
            </button>
          </div>
        </div>
      </section>
    </div>
  </div>
</template>

<style scoped>
.tier {
  display: grid;
  grid-template-columns: 1fr auto;
  align-items: center;
  gap: 4px;
  padding: 10px;
  text-align: left;
  font-size: .8rem;
  font-weight: 850;
  color: var(--night-paper, #392416);
  background: var(--night-raised, #fffaf1);
  border: 2px solid var(--night-ink, #281912);
  box-shadow: 2px 2px var(--night-ink, #281912);
  cursor: pointer;
}
.tier small { grid-column: 1 / -1; color: var(--night-accent, #993701); font-size: .75rem; }
.tier:disabled { cursor: wait; }
.tier:focus-visible { outline: 3px solid var(--night-accent, #c44309); outline-offset: 3px; }
.tier[aria-pressed="true"] {
  background: linear-gradient(110deg, #ffab51, #ff801e);
  color: #311501;
}
.tier[aria-pressed="true"] small { color: inherit; }
@media (hover: hover) and (pointer: fine) {
  .tier:enabled:hover { border-color: #ff8734; box-shadow: 3px 4px var(--night-ink, #281912); }
  .tier:enabled[aria-pressed="false"]:hover { background: var(--night-hover, #ffe5c3); }
}
@media (prefers-reduced-motion: no-preference) {
  .tier { transition: transform .15s, box-shadow .15s, background-color .15s, border-color .15s; }
  .tier svg { animation: tick .32s ease-out; }
  @keyframes tick { from { transform: scale(.3) rotate(-25deg); } 65% { transform: scale(1.3); } }
  @media (hover: hover) and (pointer: fine) {
    .tier:enabled:hover { transform: translateY(-3px); }
  }
  .tier:enabled:active { transform: translate(2px, 2px); box-shadow: none; }
}

@keyframes holyyPopJump {
  0% {
    opacity: 0;
    transform: translateY(22px) scale(0.72);
  }
  45% {
    opacity: 1;
    transform: translateY(-10px) scale(1.08);
  }
  75% {
    transform: translateY(2px) scale(0.98);
  }
  100% {
    opacity: 1;
    transform: translateY(0) scale(1);
  }
}

.holyy-pop-jump {
  animation: holyyPopJump 0.42s cubic-bezier(0.22, 1, 0.36, 1) both;
}
</style>
