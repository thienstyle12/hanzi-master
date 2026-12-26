<script setup lang="ts">
import { X } from 'lucide-vue-next'
import { computed, onBeforeUnmount, ref } from 'vue'
import FoxLogo from './FoxLogo.vue'
import { useEconomyStore } from '../stores/economy'
import { economyApi, type LuckyWheelSlice, type LuckyWheelSpinResult } from '../api/economy'

const props = defineProps<{
  open: boolean
}>()

const emit = defineEmits<{
  (e: 'close'): void
  (e: 'spun', message: string): void
  (e: 'error', message: string): void
}>()

const economyStore = useEconomyStore()

const DEFAULT_SLICES: LuckyWheelSlice[] = [
  { index: 0, code: 'COIN_10', label: '10 Xu', rewardType: 'COIN', amount: 10, weightPercent: 28 },
  { index: 1, code: 'BAIT_1', label: '1 Mồi', rewardType: 'BAIT', amount: 1, weightPercent: 22 },
  { index: 2, code: 'COIN_20', label: '20 Xu', rewardType: 'COIN', amount: 20, weightPercent: 16 },
  { index: 3, code: 'BAIT_2', label: '2 Mồi', rewardType: 'BAIT', amount: 2, weightPercent: 11 },
  { index: 4, code: 'COIN_50', label: '50 Xu', rewardType: 'COIN', amount: 50, weightPercent: 8 },
  { index: 5, code: 'LUCK_POTION_1', label: 'Thuốc MM', rewardType: 'LUCK_POTION', amount: 1, weightPercent: 7 },
  { index: 6, code: 'BAIT_3', label: '3 Mồi', rewardType: 'BAIT', amount: 3, weightPercent: 5 },
  { index: 7, code: 'COIN_100', label: '100 Xu', rewardType: 'COIN', amount: 100, weightPercent: 2.4 },
  { index: 8, code: 'COIN_300', label: '300 Xu', rewardType: 'COIN', amount: 300, weightPercent: 0.5 },
  { index: 9, code: 'COIN_999', label: '999 Xu', rewardType: 'COIN', amount: 999, weightPercent: 0.1 },
]

const WEDGE_COLORS = [
  { fill: '#FFF4D6', text: '#8F5300' },
  { fill: '#FFE4D6', text: '#A12A12' },
  { fill: '#FEF0B8', text: '#7A4B00' },
  { fill: '#E3F5EB', text: '#146C43' },
  { fill: '#FDBA74', text: '#7C2D12' },
  { fill: '#D1FAE5', text: '#065F46' },
  { fill: '#DBEAFE', text: '#1E40AF' },
  { fill: '#FDE047', text: '#854D0E' },
  { fill: '#6D389D', text: '#FFF2CE' },
  { fill: '#A41932', text: '#FFF3AB' },
]

function rewardLabel(reward: LuckyWheelSlice | LuckyWheelSpinResult) {
  return reward.rewardType === 'COIN' ? String(reward.amount) : reward.label
}

function rewardEmoji(rewardType: string): string {
  if (rewardType === 'COIN') return '🪙'
  if (rewardType === 'LUCK_POTION') return '🧪'
  return '🪱'
}

const slices = computed(() => economyStore.summary?.luckyWheel?.slices ?? DEFAULT_SLICES)
const wedgeAngle = computed(() => 360 / slices.value.length)
const wedgeCenter = (index: number) => (index + .5) * wedgeAngle.value
const spunToday = computed(() => Boolean(economyStore.summary?.luckyWheel?.spunToday))
const extraSpinCost = computed(() => economyStore.summary?.luckyWheel?.extraSpinCost ?? 30)
const canSpin = computed(
  () => !spinning.value && (!spunToday.value || economyStore.coins >= extraSpinCost.value),
)

const spinning = ref(false)
const wheelRotation = ref(0)
const lastResult = ref<LuckyWheelSpinResult | null>(null)
let spinTimer: number | null = null

onBeforeUnmount(() => {
  if (spinTimer) {
    window.clearTimeout(spinTimer)
    spinTimer = null
  }
})

function wedgePath(index: number): string {
  const cx = 160
  const cy = 160
  const r = 132
  const a1 = ((index * wedgeAngle.value - 90) * Math.PI) / 180
  const a2 = (((index + 1) * wedgeAngle.value - 90) * Math.PI) / 180
  const x1 = cx + r * Math.cos(a1)
  const y1 = cy + r * Math.sin(a1)
  const x2 = cx + r * Math.cos(a2)
  const y2 = cy + r * Math.sin(a2)
  return `M ${cx} ${cy} L ${x1.toFixed(2)} ${y1.toFixed(2)} A ${r} ${r} 0 0 1 ${x2.toFixed(2)} ${y2.toFixed(2)} Z`
}

function textTransform(index: number): string {
  const midDeg = wedgeCenter(index)
  return `rotate(${midDeg} 160 160)`
}

function tryClose() {
  if (spinning.value) return
  emit('close')
}

async function handleSpin() {
  if (!canSpin.value) return
  spinning.value = true
  lastResult.value = null

  try {
    const res = await economyApi.spinLuckyWheel()
    const wedgeCenterOffset = wedgeCenter(res.sliceIndex)
    const targetMod = (360 - (wedgeCenterOffset % 360)) % 360
    const jitter = (Math.random() - .5) * wedgeAngle.value * .36
    const nextBase = Math.ceil(wheelRotation.value / 360) * 360 + 6 * 360
    wheelRotation.value = nextBase + targetMod + jitter

    spinTimer = window.setTimeout(() => {
      spinning.value = false
      lastResult.value = res
      if (res.summary && typeof economyStore.applySummary === 'function') {
        economyStore.applySummary(res.summary)
      } else {
        economyStore.updateWallet(res.coins, res.fishingBait)
        void economyStore.loadSummary()
      }
      const rewardIcon = rewardEmoji(res.rewardType)
      const prizeText = res.rewardType === 'LUCK_POTION' ? `${res.amount} Thuốc May Mắn (15 phút)` : rewardLabel(res)
      emit('spun', `🎉 Vòng quay may mắn: Bạn trúng ${rewardIcon} +${prizeText}!`)
    }, 4300)
  } catch (err: unknown) {
    spinning.value = false
    emit('error', err instanceof Error ? err.message : 'Không thể quay vòng quay lúc này.')
  }
}
</script>

<template>
  <Teleport to="body">
    <div
      v-if="props.open"
      class="no-snow-cap fixed inset-0 z-50 bg-black/65 backdrop-blur-xs flex items-center justify-center p-4"
      @click.self="tryClose"
    >
      <div
        class="relative w-full max-w-md max-h-full overflow-y-auto rounded-3xl border-2 border-[#E2CCA9] dark:border-[#4A3A30] bg-gradient-to-b from-[#FFFDF7] to-[#FAF0DC] dark:from-[#261D17] dark:to-[#1C1510] p-5 sm:p-6 shadow-2xl space-y-4 text-center"
      >
        <!-- Close Button -->
        <button
          type="button"
          :disabled="spinning"
          aria-label="Đóng vòng quay"
          class="absolute top-2 right-2 sm:top-3.5 sm:right-3.5 w-9 h-9 rounded-full border border-[#DFC9A6] dark:border-[#4A3A30] bg-white/85 dark:bg-[#332720] text-[#5C4B41] dark:text-[#EADBC9] flex items-center justify-center hover:bg-[#FFF3DC] dark:hover:bg-[#3F3027] disabled:opacity-40 disabled:cursor-not-allowed transition cursor-pointer"
          @click="tryClose"
        >
          <X class="w-4 h-4" />
        </button>

        <!-- Header -->
        <div class="space-y-1.5 pt-1">
          <h2 class="text-sm sm:text-xl px-7 font-black text-[#2A1C12] dark:text-[#F5EDE3]">
            <span class="hidden sm:inline">🎡 </span>Vòng Quay May Mắn
          </h2>
          <div>
            <span
              class="inline-flex items-center gap-1 rounded-full px-3 py-0.5 text-xs font-extrabold border"
              :class="
                spunToday
                  ? 'bg-[#EEF9F1] border-[#9CD9B4] text-[#176847] dark:bg-[#162920] dark:border-[#34D399]/40 dark:text-[#A7F3D0]'
                  : 'bg-[#FFF3CD] border-[#EAB308] text-[#8F5300] dark:bg-[#3A2A15] dark:border-[#F59E0B] dark:text-[#FDE68A]'
              "
            >
              <template v-if="!spunToday">✨ 1 lượt miễn phí hôm nay</template>
              <template v-else>Ví · 🪙 {{ economyStore.coins.toLocaleString('vi-VN') }}</template>
            </span>
          </div>
        </div>

        <!-- Wheel Stage -->
        <div class="flex justify-center pt-1">
          <div class="relative w-full max-w-[292px] aspect-square select-none">
            <!-- Fixed Top Pointer -->
            <div class="absolute -top-2.5 left-1/2 -translate-x-1/2 z-20 pointer-events-none drop-shadow-md">
              <svg width="28" height="30" viewBox="0 0 28 30" fill="none">
                <path d="M14 29L3 6C2 3.5 3.8 1 6.5 1H21.5C24.2 1 26 3.5 25 6L14 29Z" fill="#D74B28" stroke="#FFFBEB" stroke-width="2.2" />
              </svg>
            </div>

            <!-- Rotating Wheel SVG -->
            <svg viewBox="0 0 320 320" class="w-full h-full drop-shadow-xl">
              <circle cx="160" cy="160" r="148" fill="#8B4513" stroke="#F59E0B" stroke-width="4" />
              <circle cx="160" cy="160" r="136" fill="#FDE68A" />

              <circle
                v-for="n in slices.length * 2"
                :key="`stud-${n}`"
                :cx="160 + 142 * Math.cos(((n * wedgeAngle / 2) * Math.PI) / 180)"
                :cy="160 + 142 * Math.sin(((n * wedgeAngle / 2) * Math.PI) / 180)"
                r="3.2"
                fill="#FFFBEB"
              />

              <g
                :style="{
                  transform: `rotate(${wheelRotation}deg)`,
                  transformOrigin: '160px 160px',
                  transition: spinning ? 'transform 4.2s cubic-bezier(0.14, 0.86, 0.2, 1)' : 'none',
                }"
              >
                <g v-for="slice in slices" :key="slice.code">
                  <path
                    :d="wedgePath(slice.index)"
                    :fill="WEDGE_COLORS[slice.index % WEDGE_COLORS.length].fill"
                    stroke="#B45309"
                    stroke-width="1.8"
                  />
                  <g :transform="textTransform(slice.index)">
                    <text
                      x="160"
                      y="51"
                      text-anchor="middle"
                      font-size="14"
                      :fill="WEDGE_COLORS[slice.index % WEDGE_COLORS.length].text"
                    >
                      {{ rewardEmoji(slice.rewardType) }}
                    </text>
                    <text
                      x="160"
                      y="70"
                      text-anchor="middle"
                      :font-size="slice.rewardType === 'COIN' ? 15 : slice.label.length > 6 ? 10.5 : 12"
                      font-weight="900"
                      :fill="WEDGE_COLORS[slice.index % WEDGE_COLORS.length].text"
                    >
                      {{ rewardLabel(slice) }}
                    </text>
                  </g>
                </g>
              </g>
            </svg>

            <!-- Center Fox Hub -->
            <div class="pointer-events-none absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-14 h-14 rounded-full bg-gradient-to-b from-[#FFF9E2] to-[#FDE68A] border-4 border-[#B45309] shadow-md flex items-center justify-center">
              <FoxLogo :size="34" />
            </div>
          </div>
        </div>

        <!-- Congratulation Banner -->
        <div
          v-if="lastResult"
          class="rounded-2xl border-2 border-[#EAB308] bg-gradient-to-r from-[#FFF9E2] to-[#FEF3C7] dark:from-[#3A2B18] dark:to-[#2D2114] px-4 py-2.5 text-sm font-black text-[#7A4B00] dark:text-[#FDE68A]"
        >
          🎉 Chúc mừng! Bạn vừa quay trúng
          <span class="text-[#C8431D] dark:text-[#FDBA74]">
            {{ rewardEmoji(lastResult.rewardType) }} +{{ lastResult.rewardType === 'LUCK_POTION' ? `${lastResult.amount} Thuốc May Mắn` : rewardLabel(lastResult) }}
          </span>!
        </div>

        <!-- Action Button -->
        <button
          type="button"
          :disabled="!canSpin"
          :aria-label="spinning ? 'Đang quay' : !spunToday ? 'Quay miễn phí' : 'Quay với ' + extraSpinCost + ' Xu'"
          @click="handleSpin"
          class="holyy-btn w-full justify-center py-3 text-sm font-black cursor-pointer"
          :class="
            !canSpin && !spinning
              ? 'bg-[#EAE2D6] text-[#8A7766] border border-[#D4C4AF] cursor-not-allowed dark:bg-[#332720] dark:text-[#9F8D7D] dark:border-[#4E3D33]'
              : 'holyy-btn-gold'
          "
        >
          <template v-if="spinning">🌀 Đang quay...</template>
          <template v-else-if="!spunToday">🎰 Quay miễn phí</template>
          <template v-else>
            <span aria-hidden="true">🪙</span> {{ extraSpinCost }}
          </template>
        </button>
      </div>
    </div>
  </Teleport>
</template>
