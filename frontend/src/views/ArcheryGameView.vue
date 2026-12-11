<script setup lang="ts">
import { Eye, EyeOff, Square, Volume2 } from 'lucide-vue-next'
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { minigameApi } from '../api/economy'
import { useEconomyStore } from '../stores/economy'
import {
  ARCHERY_TIERS,
  formatVietnameseNumber,
  generateArcheryRound,
  numberToChinese,
  type ArcheryRound,
} from '../utils/chineseNumbers'
import { useHolyySpeech } from '../utils/speech'
import FoxLogo from '../components/FoxLogo.vue'

const AUDIO_KEY = 'archery-number'
const BOW_X = 210
const BOW_Y = 422
const TARGET_POSITIONS = [
  { x: 82, y: 158 },
  { x: 210, y: 98 },
  { x: 338, y: 158 },
] as const

const economyStore = useEconomyStore()
const { playFresh, toggleSpeak, stopSpeech, isPlaying, getTitle } = useHolyySpeech()

const tierIndex = ref(0)
const round = ref<ArcheryRound>(generateArcheryRound(0))
const streak = ref(0)
const totalHits = ref(0)
const coins = computed(() => economyStore.coins)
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
  speakCurrentNumber()
})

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
  speakCurrentNumber()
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
  if (lockingRound.value || flyingArrow.value?.active) return
  const pt = toSvgCoords(e)
  isDrawing.value = true
  dragStartY = pt.y
  aimedIndex.value = pickAimFromX(pt.x)
  pullRatio.value = 0.25
  ;(e.currentTarget as HTMLElement)?.setPointerCapture?.(e.pointerId)
}

function onStagePointerMove(e: PointerEvent) {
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
  if (lockingRound.value || flyingArrow.value?.active || isDrawing.value) return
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
    let earned = currentTier.value.rewardCoins
    try {
      const res = await minigameApi.recordArcheryHit(tierIndex.value)
      earned = res.coinsEarned
      economyStore.updateWallet(res.coins, economyStore.fishingBait)
      await economyStore.loadSummary()
    } catch {
      // Fallback display uses tier rewardCoins while still advancing round
    }

    popKey.value += 1
    popFeedback.value = {
      kind: 'hit',
      text: `Chính xác ! +${earned} Xu`,
      subtext: `${formatVietnameseNumber(round.value.targetNumber)} = ${round.value.targetChinese}`,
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
  <div class="space-y-5 pb-12">
    <!-- Top Header -->
    <section class="holyy-card p-4 sm:p-5 flex flex-col lg:flex-row lg:items-center lg:justify-between gap-4">
      <div class="flex items-center gap-3.5">
        <div>
          <h1 class="text-xl sm:text-2xl font-black text-[#1E1612] flex flex-wrap items-center gap-2">
            <span>🏹 Holyy Bắn Cung Số Đếm</span>
            <span class="px-2.5 py-0.5 rounded-full text-xs font-extrabold bg-[#FEF3C7] text-[#92400E] border border-[#F3D179]">
              Mức {{ tierIndex + 1 }}: {{ currentTier.rangeText }}
            </span>
          </h1>
          <p class="text-xs sm:text-sm text-[#7B695E]">
            Nghe Holyy đọc số tiếng Trung, <strong>kéo giương cung và thả ra</strong> (hoặc chạm vào bia) để bắn!
          </p>
        </div>
      </div>

      <div class="flex flex-wrap items-center gap-2.5">
        <div class="px-3.5 py-2 rounded-xl bg-[#EEF7EA] border border-[#A8D59B] text-[#226227] font-black text-sm">
          🎯 Trúng: {{ totalHits }}
        </div>
        <div class="px-3.5 py-2 rounded-xl bg-[#ECFDF5] border border-[#6EE7B7] text-[#065F46] font-black text-sm">
          🔥 Chuỗi: {{ streak }}
        </div>
        <div class="px-3.5 py-2 rounded-xl bg-[#FFF6DC] border border-[#E7BC52] text-[#8F5300] font-black text-sm">
          🪙 {{ coins }} Xu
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
          Mốc hiện tại thưởng <strong>+{{ currentTier.rewardCoins }} Xu</strong> mỗi phát trúng
        </span>
      </div>
      <div class="grid grid-cols-2 sm:grid-cols-4 lg:grid-cols-8 gap-2">
        <button
          v-for="tier in ARCHERY_TIERS"
          :key="tier.tierIndex"
          class="rounded-xl border p-2.5 text-left transition-all"
          :class="
            tierIndex === tier.tierIndex
              ? 'bg-gradient-to-br from-[#D97706] to-[#B45309] text-white border-[#92400E] shadow-md'
              : 'bg-white border-[#E5D7C4] text-[#4A3B32] hover:border-[#D97706]'
          "
          @click="selectTier(tier.tierIndex)"
        >
          <div class="text-xs font-black leading-tight">{{ tier.label }}</div>
          <div
            class="text-[11px] font-bold mt-1"
            :class="tierIndex === tier.tierIndex ? 'text-[#FEF3C7]' : 'text-[#8F5300]'"
          >
            +{{ tier.rewardCoins }} Xu
          </div>
        </button>
      </div>
    </section>

    <!-- Narrow Mobile-First Vertical Arena Wrapper -->
    <div class="max-w-[440px] mx-auto w-full">
      <!-- Portrait Top-Behind-Back Archery Arena -->
      <section class="holyy-card overflow-hidden p-0 border-[#D8C4A8] relative">
        <!-- Popping Hit / Miss Text Overlay -->
        <div
          v-if="popFeedback"
          :key="popKey"
          class="absolute inset-0 flex items-center justify-center pointer-events-none z-20 px-4"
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
              {{ popFeedback.text }}
            </div>
            <div class="text-xs font-bold mt-1 opacity-90">
              {{ popFeedback.subtext }}
            </div>
          </div>
        </div>

        <div
          class="relative select-none touch-none cursor-crosshair bg-[#4A7C44]"
          @pointerdown="onStagePointerDown"
          @pointermove="onStagePointerMove"
          @pointerup="onStagePointerUp"
        >
          <!-- Chinese Numeral Hint Pill when toggled on -->
          <div
            v-if="showChineseHint"
            class="absolute top-2.5 left-1/2 -translate-x-1/2 z-20 pointer-events-none px-3.5 py-1 rounded-full bg-[#1F1510]/90 text-[#FEF3C7] border border-[#F59E0B] font-black text-sm shadow-lg whitespace-nowrap"
          >
            {{ round.targetChinese }}
          </div>

          <!-- Symmetrical Bottom-Left Hint Button inside Arena -->
          <div
            class="absolute bottom-12 left-3.5 z-20 flex flex-col items-center gap-1"
            @pointerdown.stop
          >
            <button
              type="button"
              class="w-12 h-12 rounded-full border-2 shadow-xl flex items-center justify-center transition-transform hover:scale-105 active:scale-95 cursor-pointer"
              :class="
                showChineseHint
                  ? 'bg-gradient-to-b from-[#FF9640] to-[#C8431D] border-[#FFE5A3] text-white'
                  : 'bg-[#FFFDF8]/95 border-[#E2CCA9] text-[#5C3A21]'
              "
              :title="showChineseHint ? 'Ẩn gợi ý chữ Hán' : 'Xem gợi ý chữ Hán'"
              @click.stop="showChineseHint = !showChineseHint"
            >
              <EyeOff v-if="showChineseHint" class="w-5 h-5" />
              <Eye v-else class="w-5 h-5" />
            </button>
            <span class="px-2 py-0.5 rounded-full bg-[#1F1510]/80 text-[#FFE5A3] text-[10px] font-extrabold border border-white/15">
              {{ showChineseHint ? 'Ẩn gợi ý' : 'Gợi ý' }}
            </span>
          </div>

          <!-- Symmetrical Bottom-Right Audio Button inside Arena -->
          <div
            class="absolute bottom-12 right-3.5 z-20 flex flex-col items-center gap-1"
            @pointerdown.stop
          >
            <button
              type="button"
              class="w-12 h-12 rounded-full bg-gradient-to-b from-[#FFE58C] via-[#F7BE42] to-[#DF981B] border-2 border-[#FFFBEB] text-[#2A1710] shadow-xl flex items-center justify-center transition-transform hover:scale-105 active:scale-95 cursor-pointer"
              :title="getTitle(AUDIO_KEY, 'Nghe lại số')"
              @click.stop="toggleAudio"
            >
              <Square v-if="isPlaying(AUDIO_KEY)" class="w-4 h-4 fill-current" />
              <Volume2 v-else class="w-5 h-5" />
            </button>
            <span class="px-2 py-0.5 rounded-full bg-[#1F1510]/80 text-[#FFE5A3] text-[10px] font-extrabold border border-white/15">
              {{ isPlaying(AUDIO_KEY) ? 'Dừng' : 'Nghe số' }}
            </span>
          </div>

          <svg ref="svgRef" viewBox="0 0 420 560" class="w-full h-auto block">
            <defs>
              <linearGradient id="archeryTurfPortrait" x1="0" y1="0" x2="0" y2="1">
                <stop offset="0%" stop-color="#6AA355" />
                <stop offset="45%" stop-color="#538B42" />
                <stop offset="100%" stop-color="#3E6E32" />
              </linearGradient>
              <linearGradient id="horizonSkyPortrait" x1="0" y1="0" x2="0" y2="1">
                <stop offset="0%" stop-color="#CBE8F4" />
                <stop offset="100%" stop-color="#EEF7E6" />
              </linearGradient>
            </defs>

            <!-- Horizon Sky & Fence Wall -->
            <rect x="0" y="0" width="420" height="64" fill="url(#horizonSkyPortrait)" />
            <rect x="0" y="58" width="420" height="12" fill="#A67C52" />
            <rect x="0" y="70" width="420" height="490" fill="url(#archeryTurfPortrait)" />

            <!-- Perspective Shooting Lanes -->
            <polygon points="40,70 124,70 154,560 12,560" fill="#639E4E" opacity="0.55" />
            <polygon points="165,70 255,70 270,560 150,560" fill="#639E4E" opacity="0.55" />
            <polygon points="296,70 380,70 408,560 266,560" fill="#639E4E" opacity="0.55" />

            <!-- Shooting Line Rail -->
            <rect x="0" y="398" width="420" height="6" fill="#C79C6E" opacity="0.5" />

            <!-- Dashed Aim Trajectory -->
            <line
              v-if="isDrawing || !lockingRound"
              :x1="BOW_X"
              :y1="BOW_Y"
              :x2="TARGET_POSITIONS[aimedIndex].x"
              :y2="TARGET_POSITIONS[aimedIndex].y"
              :stroke="isDrawing ? '#FDE047' : '#FFFFFF'"
              :stroke-width="isDrawing ? 3 : 1.5"
              stroke-dasharray="7,7"
              :opacity="isDrawing ? 0.92 : 0.42"
            />

            <!-- 3 Wooden Bullseye Targets (Staggered for narrow portrait width) -->
            <g
              v-for="(num, idx) in round.options"
              :key="`target-${idx}`"
              class="cursor-pointer"
              @pointerdown.stop
              @click.stop="quickShootTarget(idx as 0 | 1 | 2)"
            >
              <!-- Target Stand Legs -->
              <rect
                :x="TARGET_POSITIONS[idx].x - 28"
                :y="TARGET_POSITIONS[idx].y + 32"
                width="7"
                height="30"
                fill="#6B4423"
              />
              <rect
                :x="TARGET_POSITIONS[idx].x + 21"
                :y="TARGET_POSITIONS[idx].y + 32"
                width="7"
                height="30"
                fill="#6B4423"
              />

              <!-- Aim Halo Ring -->
              <circle
                v-if="aimedIndex === idx"
                :cx="TARGET_POSITIONS[idx].x"
                :cy="TARGET_POSITIONS[idx].y"
                r="51"
                fill="none"
                :stroke="isDrawing ? '#FACC15' : '#FFFFFF'"
                :stroke-width="isDrawing ? 3.5 : 2"
                stroke-dasharray="6,4"
                opacity="0.92"
              />

              <!-- Target Concentric Circles -->
              <circle :cx="TARGET_POSITIONS[idx].x" :cy="TARGET_POSITIONS[idx].y" r="44" fill="#8B5A2B" />
              <circle :cx="TARGET_POSITIONS[idx].x" :cy="TARGET_POSITIONS[idx].y" r="40" fill="#FFFDF7" />
              <circle :cx="TARGET_POSITIONS[idx].x" :cy="TARGET_POSITIONS[idx].y" r="30" fill="#DC2626" />
              <circle :cx="TARGET_POSITIONS[idx].x" :cy="TARGET_POSITIONS[idx].y" r="19" fill="#FFFDF7" />

              <!-- Number Plate on Target -->
              <rect
                :x="TARGET_POSITIONS[idx].x - 58"
                :y="TARGET_POSITIONS[idx].y - 17"
                width="116"
                height="34"
                rx="10"
                fill="#1E1612"
                fill-opacity="0.92"
                stroke="#F59E0B"
                stroke-width="2"
              />
              <text
                :x="TARGET_POSITIONS[idx].x"
                :y="TARGET_POSITIONS[idx].y + 5"
                text-anchor="middle"
                :font-size="targetFontSize(labelForOption(num))"
                font-weight="900"
                fill="#FEF3C7"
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
                :d="`M -52,${8 + stringPullOffset * 0.25} Q 0,-40 52,${8 + stringPullOffset * 0.25}`"
                fill="none"
                stroke="#7C2D12"
                stroke-width="7.5"
                stroke-linecap="round"
              />
              <polyline
                :points="`-50,${8 + stringPullOffset * 0.25} 0,${14 + stringPullOffset} 50,${8 + stringPullOffset * 0.25}`"
                fill="none"
                stroke="#FFFBEB"
                stroke-width="2.4"
              />
              <g v-if="!flyingArrow?.active">
                <line
                  x1="0"
                  :y1="-28 + stringPullOffset"
                  x2="0"
                  :y2="16 + stringPullOffset"
                  stroke="#451A03"
                  stroke-width="3.6"
                  stroke-linecap="round"
                />
                <polygon
                  :points="`0,${-38 + stringPullOffset} -5,${-25 + stringPullOffset} 5,${-25 + stringPullOffset}`"
                  fill="#E2E8F0"
                />
                <polygon
                  :points="`-4,${12 + stringPullOffset} 0,${5 + stringPullOffset} 4,${12 + stringPullOffset}`"
                  fill="#EF4444"
                />
              </g>
            </g>

            <!-- Foreground Holyy Fox viewed from ABOVE & BEHIND -->
            <g transform="translate(210, 488)">
              <!-- Fluffy Fox Tail -->
              <path d="M -8,18 Q -60,54 -22,60 Q 4,54 10,20 Z" fill="#E65C28" />
              <path d="M -36,52 Q -22,60 -15,54 Q -22,44 -36,52 Z" fill="#FFF7ED" />

              <!-- Quiver on Back -->
              <g transform="translate(22, 2) rotate(22)">
                <rect x="-7" y="-16" width="14" height="32" rx="5" fill="#78350F" stroke="#451A03" stroke-width="2" />
                <line x1="-3" y1="-22" x2="-3" y2="-15" stroke="#EF4444" stroke-width="3" />
                <line x1="2" y1="-24" x2="2" y2="-15" stroke="#F59E0B" stroke-width="3" />
              </g>

              <!-- Shoulders & Arms -->
              <path d="M -34,-2 Q -22,-32 -10,-52" fill="none" stroke="#E65C28" stroke-width="14" stroke-linecap="round" />
              <path d="M 34,-2 Q 24,-28 4,-44" fill="none" stroke="#E65C28" stroke-width="14" stroke-linecap="round" />
              <ellipse cx="0" cy="10" rx="33" ry="21" fill="#D94E1F" />

              <!-- Top-down Fox Head & Ears -->
              <polygon points="-24,-18 -34,-42 -8,-28" fill="#B83B14" />
              <polygon points="24,-18 34,-42 8,-28" fill="#B83B14" />
              <ellipse cx="0" cy="-14" rx="24" ry="20" fill="#E65C28" />
              <ellipse cx="-21" cy="-12" rx="6" ry="4" fill="#FFF7ED" />
              <ellipse cx="21" cy="-12" rx="6" ry="4" fill="#FFF7ED" />
            </g>
          </svg>

          <!-- Bottom Hint Strip -->
          <div class="bg-[#1F1510]/90 text-white px-4 py-2.5 flex items-center justify-between gap-2 text-xs">
            <div class="flex items-center gap-2 font-bold text-[#FFE5A3]">
              <FoxLogo :size="22" />
              <span>
                {{
                  isDrawing
                    ? `Đang ngắm bia ${aimedIndex === 0 ? 'Trái' : aimedIndex === 1 ? 'Giữa' : 'Phải'} — thả để bắn!`
                    : 'Kéo giương cung & thả (hoặc chạm thẳng vào bia)!'
                }}
              </span>
            </div>
            <span v-if="numberToChinese(round.options[0])" class="text-white/75 shrink-0 font-semibold">
              {{ currentTier.hskNote }}
            </span>
          </div>
        </div>
      </section>
    </div>
  </div>
</template>

<style scoped>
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
