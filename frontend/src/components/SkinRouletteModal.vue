<script setup lang="ts">
import RewardIcon from './RewardIcon.vue'
import { fallbackSkin, skinImage } from '../data/skinImages'
import { computed, nextTick, ref, watch } from 'vue'
import { Sparkles, X } from 'lucide-vue-next'
import { socialApi, type SkinItem, type SkinRarity, type SkinSpinResponse } from '../api/social'

const props = defineProps<{
  open: boolean
  skinKeys: number
  skinsCatalog: SkinItem[]
}>()

const emit = defineEmits<{
  close: []
  spun: [payload: SkinSpinResponse]
  equipped: [skinCode: string]
}>()

const CARD_WIDTH = 138
const CARD_GAP = 10
const STRIDE = CARD_WIDTH + CARD_GAP

const spinning = ref(false)
const equipping = ref(false)
const errorMsg = ref<string | null>(null)
const reelItems = ref<SkinItem[]>([])
const offsetPx = ref(0)
const transitionStyle = ref('none')
const spinResult = ref<SkinSpinResponse | null>(null)
const viewportRef = ref<HTMLElement | null>(null)

function rarityColor(rarity: SkinRarity | string): string {
  switch (rarity) {
    case 'S':
      return '#EF4444'
    case 'A':
      return '#A855F7'
    case 'B':
      return '#3B82F6'
    case 'C':
      return '#22C55E'
    default:
      return '#F8FAFC'
  }
}

const previewPool = computed(() => {
  if (reelItems.value.length > 0) return reelItems.value
  if (props.skinsCatalog.length > 0) {
    const out: SkinItem[] = []
    for (let i = 0; i < 25; i++) {
      out.push(props.skinsCatalog[i % props.skinsCatalog.length]!)
    }
    return out
  }
  return []
})

watch(
  () => props.open,
  (isOpen) => {
    if (isOpen) {
      errorMsg.value = null
      spinResult.value = null
      transitionStyle.value = 'none'
      offsetPx.value = 0
    }
  },
)

function playTickSound(freq = 760) {
  try {
    const Ctx = window.AudioContext || (window as unknown as { webkitAudioContext: typeof AudioContext }).webkitAudioContext
    if (!Ctx) return
    const ctx = new Ctx()
    const osc = ctx.createOscillator()
    const gain = ctx.createGain()
    osc.type = 'triangle'
    osc.frequency.value = freq
    gain.gain.setValueAtTime(0.05, ctx.currentTime)
    gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.045)
    osc.connect(gain)
    gain.connect(ctx.destination)
    osc.start()
    osc.stop(ctx.currentTime + 0.05)
    window.setTimeout(() => ctx.close().catch(() => {}), 80)
  } catch {
    // Ignore audio context restrictions
  }
}

function scheduleTickAudio() {
  const ticks = [60, 140, 230, 340, 470, 620, 800, 1020, 1280, 1590, 1960, 2400, 2900, 3500, 4200, 4900]
  ticks.forEach((delay, idx) => {
    window.setTimeout(() => {
      if (spinning.value) playTickSound(640 + idx * 14)
    }, delay)
  })
}

async function handleSpin() {
  if (spinning.value || props.skinKeys < 1) return
  errorMsg.value = null
  spinResult.value = null
  spinning.value = true
  transitionStyle.value = 'none'
  offsetPx.value = 0

  try {
    const res = await socialApi.spinSkinRoulette()
    reelItems.value = res.reelItems
    await nextTick()

    const viewportWidth = viewportRef.value?.clientWidth || 640
    const jitter = Math.floor(Math.random() * 44) - 22
    const targetOffset = res.winnerReelIndex * STRIDE + CARD_WIDTH / 2 - viewportWidth / 2 + jitter

    requestAnimationFrame(() => {
      requestAnimationFrame(() => {
        transitionStyle.value = 'transform 5.3s cubic-bezier(0.09, 0.86, 0.18, 1)'
        offsetPx.value = Math.max(0, targetOffset)
      })
    })
    scheduleTickAudio()

    window.setTimeout(() => {
      spinning.value = false
      spinResult.value = res
      playTickSound(res.wonSkin.rarity === 'S' ? 1180 : 940)
      emit('spun', res)
    }, 5450)
  } catch (err: unknown) {
    spinning.value = false
    errorMsg.value = err instanceof Error ? err.message : 'Không thể quay skin lúc này.'
  }
}

async function handleEquipWon() {
  if (!spinResult.value || equipping.value) return
  equipping.value = true
  try {
    await socialApi.equipSkin(spinResult.value.wonSkin.code)
    emit('equipped', spinResult.value.wonSkin.code)
  } catch (err: unknown) {
    errorMsg.value = err instanceof Error ? err.message : 'Không thể trang bị skin.'
  } finally {
    equipping.value = false
  }
}
</script>

<template>
  <Teleport to="body">
    <div
      v-if="open"
      class="no-snow-cap fixed inset-0 z-[60] flex flex-col items-center justify-center bg-[#1C140E]/45 backdrop-blur-md p-3 sm:p-6"
      @click.self="!spinning && emit('close')"
    >
      <div class="w-full max-w-3xl flex flex-col items-center gap-4">
        <!-- Minimal Warm Top Bar -->
        <div class="w-full flex items-center justify-between rounded-2xl border border-[#E6CDA6] bg-[#FFFDF8]/95 dark:bg-[#241B15]/95 dark:border-[#4A3B30] px-4 py-2.5 shadow-lg">
          <div class="flex items-center gap-2.5">
            <span class="flex h-8 w-8 items-center justify-center rounded-xl bg-gradient-to-br from-[#FBBF24] to-[#EA580C] text-white shadow-xs">
              <Sparkles class="h-4 w-4" />
            </span>
            <span class="text-sm sm:text-base font-black text-[#1E1612] dark:text-[#FFF8EC]">
              Quay Skin Holyy
            </span>
          </div>

          <div class="flex items-center gap-2.5">
            <span class="inline-flex items-center gap-1.5 rounded-full bg-[#FEF3C7] border border-[#F59E0B]/40 px-3 py-1 text-xs font-black text-[#92400E]">
              <RewardIcon kind="key" /> {{ skinKeys }}
            </span>
            <button
              type="button"
              :disabled="spinning"
              @click="emit('close')"
              class="rounded-full bg-[#EFE4D4] dark:bg-[#3A2C22] p-1.5 text-[#5C4B41] dark:text-[#DFD2C3] hover:brightness-95 transition disabled:opacity-40 cursor-pointer"
              aria-label="Đóng"
            >
              <X class="h-4 w-4" />
            </button>
          </div>
        </div>

        <!-- Sharp Transparent CS:GO Roulette Track with Blurred Edges -->
        <div
          ref="viewportRef"
          class="relative w-full overflow-hidden rounded-3xl border-2 border-[#E6CDA6]/90 bg-[#FFFDF8]/25 dark:bg-[#1E1612]/40 backdrop-blur-xs py-6 shadow-[0_18px_50px_rgba(30,22,18,0.28)]"
        >
          <!-- Softly Blurred Outer Wings (Center stays crystal sharp!) -->
          <div class="pointer-events-none absolute inset-y-0 left-0 z-10 w-16 sm:w-28 bg-gradient-to-r from-[#2A1E15]/60 via-[#2A1E15]/25 to-transparent backdrop-blur-[2px]" />
          <div class="pointer-events-none absolute inset-y-0 right-0 z-10 w-16 sm:w-28 bg-gradient-to-l from-[#2A1E15]/60 via-[#2A1E15]/25 to-transparent backdrop-blur-[2px]" />

          <!-- Center Golden Pointer Needle -->
          <div
            class="pointer-events-none absolute inset-y-1.5 left-1/2 z-20 w-[3px] -translate-x-1/2 bg-[#F59E0B] shadow-[0_0_14px_rgba(245,158,11,0.95)]"
          >
            <div class="absolute -top-1 left-1/2 -translate-x-1/2 h-3 w-3 rotate-45 bg-[#FBBF24] border border-[#92400E]/40" />
            <div class="absolute -bottom-1 left-1/2 -translate-x-1/2 h-3 w-3 rotate-45 bg-[#FBBF24] border border-[#92400E]/40" />
          </div>

          <!-- Sliding Skin Cards -->
          <div
            class="flex items-stretch px-4"
            :style="{
              gap: `${CARD_GAP}px`,
              transform: `translate3d(-${offsetPx}px, 0, 0)`,
              transition: transitionStyle,
            }"
          >
            <div
              v-for="(item, idx) in previewPool"
              :key="`${item.code}-${idx}`"
              class="relative shrink-0 overflow-hidden rounded-2xl bg-[#FFFDF8] dark:bg-[#261D17] border border-[#E6CDA6]/80 dark:border-[#4A3B30] shadow-md flex flex-col justify-between"
              :style="{ width: `${CARD_WIDTH}px`, height: '154px' }"
            >
              <div class="relative flex-1 flex items-center justify-center p-2 bg-[#FAF2E4]/70 dark:bg-[#1E1612]/60">
                <img
                  :src="skinImage(item.imageUrl)" @error="fallbackSkin"
                  :alt="item.nameVi"
                  class="h-24 w-24 rounded-xl object-contain shadow-xs"
                />
              </div>
              <div class="px-2 py-1.5 bg-[#FFFDF8] dark:bg-[#261D17]">
                <div class="truncate text-[11px] font-extrabold text-[#1E1612] dark:text-[#FFF8EC] text-center">
                  {{ item.nameVi }}
                </div>
              </div>
              <!-- Rarity Bottom Color Strip (D white, C green, B blue, A purple, S red) -->
              <div
                class="h-[6px] w-full shrink-0"
                :style="{
                  backgroundColor: rarityColor(item.rarity),
                  boxShadow: `0 0 10px ${rarityColor(item.rarity)}`,
                }"
              />
            </div>
          </div>
        </div>

        <!-- Error Message -->
        <div
          v-if="errorMsg"
          class="w-full max-w-lg rounded-2xl border border-rose-300 bg-rose-50/95 px-4 py-2.5 text-xs font-extrabold text-rose-800 text-center shadow-lg"
        >
          {{ errorMsg }}
        </div>

        <!-- Won Result Strip -->
        <div
          v-if="spinResult && !spinning"
          class="w-full rounded-2xl border border-[#E6CDA6] bg-[#FFFDF8]/95 dark:bg-[#241B15]/95 p-4 flex flex-col sm:flex-row items-center justify-between gap-4 shadow-xl"
          :style="{ borderBottomWidth: '5px', borderBottomColor: rarityColor(spinResult.wonSkin.rarity) }"
        >
          <div class="flex items-center gap-3.5">
            <img
              :src="skinImage(spinResult.wonSkin.imageUrl)" @error="fallbackSkin"
              :alt="spinResult.wonSkin.nameVi"
              class="h-16 w-16 rounded-2xl object-contain border-2 shadow-sm"
              :style="{ borderColor: rarityColor(spinResult.wonSkin.rarity) }"
            />
            <div>
              <div class="text-base font-black text-[#1E1612] dark:text-[#FFF8EC]">
                {{ spinResult.wonSkin.nameVi }}
              </div>
              <div class="text-xs mt-0.5">
                <span v-if="spinResult.isNew" class="text-emerald-700 dark:text-emerald-300 font-extrabold">
                  ✨ Skin mới · +50 <RewardIcon />
                </span>
                <span v-else class="text-amber-700 dark:text-amber-300 font-extrabold">
                  ♻️ Đã sở hữu — thưởng +{{ spinResult.duplicateBonusCoins }} <RewardIcon />!
                </span>
              </div>
            </div>
          </div>

          <button
            type="button"
            :disabled="equipping"
            @click="handleEquipWon"
            class="holyy-btn holyy-btn-primary text-xs shrink-0"
          >
            {{ equipping ? 'Đang trang bị...' : '🦊 Trang bị Avatar ngay' }}
          </button>
        </div>

        <!-- Spin Action Button -->
        <button
          type="button"
          :disabled="spinning || skinKeys < 1"
          @click="handleSpin"
          class="holyy-btn holyy-btn-gold px-7 py-3 text-sm font-black shadow-xl disabled:opacity-50"
        >
          <template v-if="spinning">Đang quay…</template>
          <template v-else-if="skinKeys > 0">Quay · 1 <RewardIcon kind="key" /></template>
          <template v-else>Cần 1 <RewardIcon kind="key" /> từ Thám hiểm</template>
        </button>
      </div>
    </div>
  </Teleport>
</template>
