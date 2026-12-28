<script setup lang="ts">
import RewardText from './RewardText.vue'
import { useWheelAudio } from '../utils/wheelAudio'
import { ArrowLeft, Volume2, VolumeX } from 'lucide-vue-next'
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { economyApi, type LuckyWheelSlice, type LuckyWheelSpinResult } from '../api/economy'
import { useEconomyStore } from '../stores/economy'
import { useAuthStore } from '../stores/auth'
import WheelFestival from './WheelFestival.vue'
import WheelMachine from './WheelMachine.vue'
import WheelReveal from './WheelReveal.vue'
import { wheelRewards } from './wheelRewards'

const emit = defineEmits<{ close: [] }>()
const sound = useWheelAudio()
const { muted } = sound
const economy = useEconomyStore()
const auth = useAuthStore()
const dialog = ref<HTMLDialogElement>()
const coin = wheelRewards.COIN.icon
const narrow = matchMedia('(max-aspect-ratio: 9/10)')
const portrait = ref(narrow.matches)
function updateLayout() { portrait.value = narrow.matches }

const DEFAULT_SLICES: LuckyWheelSlice[] = [
  { index: 0, code: 'COIN_10', label: '10 Xu', rewardType: 'COIN', amount: 10, weightPercent: 29.5 },
  { index: 1, code: 'BAIT_1', label: '1 Mồi', rewardType: 'BAIT', amount: 1, weightPercent: 22 },
  { index: 2, code: 'COIN_20', label: '20 Xu', rewardType: 'COIN', amount: 20, weightPercent: 16 },
  { index: 3, code: 'BAIT_2', label: '2 Mồi', rewardType: 'BAIT', amount: 2, weightPercent: 11 },
  { index: 4, code: 'COIN_50', label: '50 Xu', rewardType: 'COIN', amount: 50, weightPercent: 8 },
  { index: 5, code: 'LUCK_POTION_1', label: 'Thuốc MM', rewardType: 'LUCK_POTION', amount: 1, weightPercent: 5 },
  { index: 6, code: 'BAIT_3', label: '3 Mồi', rewardType: 'BAIT', amount: 3, weightPercent: 5 },
  { index: 7, code: 'COIN_100', label: '100 Xu', rewardType: 'COIN', amount: 100, weightPercent: 2.4 },
  { index: 8, code: 'COIN_300', label: '300 Xu', rewardType: 'COIN', amount: 300, weightPercent: 0.5 },
  { index: 9, code: 'COIN_999', label: '999 Xu', rewardType: 'COIN', amount: 999, weightPercent: 0.1 },
  { index: 10, code: 'CHALKBOARD', label: 'Bảng phấn', rewardType: 'CHALKBOARD', amount: 1, weightPercent: 0.5 },
]
const slices = computed(() => economy.summary?.luckyWheel?.slices ?? DEFAULT_SLICES)
const spunToday = computed(() => !!economy.summary?.luckyWheel?.spunToday)
const price = computed(() => economy.summary?.luckyWheel?.extraSpinCost ?? 30)
const batchCost = computed(() => price.value * (spunToday.value ? 10 : 9))
const busy = ref(false)
const spinning = ref(false)
const rotation = ref(0)
const error = ref('')
const prizes = ref<(LuckyWheelSlice | LuckyWheelSpinResult)[]>([])
const canSpin = computed(() => !!economy.summary && !busy.value && (!spunToday.value || economy.coins >= price.value))
const canBatch = computed(() => !busy.value && economy.coins >= batchCost.value)
let spinTimer = 0

onMounted(() => {
  dialog.value?.showModal()
  sound.open()
  narrow.addEventListener('change', updateLayout)
})
onBeforeUnmount(() => {
  clearTimeout(spinTimer)
  narrow.removeEventListener('change', updateLayout)
  dialog.value?.close()
})

function back() {
  if (busy.value) return
  if (prizes.value.length) prizes.value = []
  else emit('close')
}

async function handleSpin(ten = false) {
  if (prizes.value.length || !(ten ? canBatch.value : canSpin.value)) return
  busy.value = true
  sound.pull()
  error.value = ''
  const reduced = matchMedia('(prefers-reduced-motion: reduce)').matches
  try {
    // Start the request as the paw moves, then release the wheel at the low point.
    const [result] = await Promise.all([
      ten ? economyApi.spinLuckyWheelTen() : economyApi.spinLuckyWheel(),
      new Promise(resolve => setTimeout(resolve, reduced ? 0 : 430)),
    ])
    const rewards = 'rewards' in result ? result.rewards : [result]
    const index = 'rewards' in result ? result.rewards[0].index : result.sliceIndex
    const angle = 360 / slices.value.length
    const jitter = (Math.random() - .5) * angle * .32
    spinning.value = true
    const startAngle = rotation.value
    rotation.value = (Math.ceil(rotation.value / 360) + 6) * 360 - index * angle + jitter
    if (!reduced) sound.spin(rotation.value - startAngle, angle, startAngle)
    spinTimer = window.setTimeout(() => {
      spinning.value = false
      busy.value = false
      economy.applySummary(result.summary)
      prizes.value = rewards
      sound.prize(rewards[0].rewardType, rewards[0].amount)
    }, reduced ? 120 : 3920)
  } catch (err) {
    busy.value = false
    error.value = err instanceof Error ? err.message : 'Chưa thể quay lúc này. Vui lòng thử lại.'
  }
}
</script>

<template>
  <Teleport to="body">
    <dialog ref="dialog" class="wheel-game" aria-label="Vòng quay may mắn" @cancel.prevent="back">
      <WheelFestival />
      <header class="headline" :inert="!!prizes.length">
        <div class="wheel-tools">
        <button type="button" class="leave" aria-label="Đóng vòng quay" :disabled="busy" @click="back">
          <ArrowLeft stroke-width="3.5" />
        </button>
        <button type="button" class="leave" :aria-label="muted ? 'Bật âm thanh' : 'Tắt âm thanh'" @click="sound.toggle">
          <VolumeX v-if="muted" /><Volume2 v-else />
        </button>
        </div>
        <h2>Vòng Quay May Mắn</h2>
        <div class="purse"><img :src="coin" alt="Số dư" />{{ economy.coins }}</div>
      </header>
      <WheelMachine :slices="slices" :skin="auth.user?.equippedSkinImageUrl" :portrait="portrait"
        :spinning="spinning" :pulling="busy" :rotation="rotation"/>
      <footer class="controls" :inert="!!prizes.length">
        <button type="button" :disabled="!canSpin" @click="handleSpin()"
          :aria-label="spunToday ? 'Quay một lần với ' + price + ' xu' : 'Quay miễn phí'">
          <span>Quay ×1</span>
          <span v-if="!spunToday" class="cost">Miễn phí</span>
          <span v-else class="cost"><img :src="coin" alt="" />{{ price }}</span>
        </button>
        <button type="button" :disabled="!canBatch" @click="handleSpin(true)"
          :aria-label="'Quay 10 lần với ' + batchCost + ' xu'">
          <span>Quay ×10</span>
          <span class="cost"><img :src="coin" alt="" />{{ batchCost }}</span>
        </button>
        <p v-if="error" role="alert"><RewardText :text="error" /></p>
      </footer>
      <WheelReveal v-if="prizes.length" :rewards="prizes" @next="sound.prize" @recap="sound.finish" @done="sound.accept(); back()" />
    </dialog>
  </Teleport>
</template>

<style scoped>
:global(html:has(.wheel-game[open])) { overflow: hidden; }
.wheel-game {
  --ink: #2c1716;
  position: fixed; inset: 0; padding: 0; margin: 0; isolation: isolate;
  width: 100%; max-width: none; height: 100dvh; max-height: none;
  border: 0; background: #ffdc93; overflow: clip; color: var(--ink);
  user-select: none; overscroll-behavior: none; font-weight: 800;
  padding-block: env(safe-area-inset-top) env(safe-area-inset-bottom);
}
.wheel-game[open] { display: grid; grid-template-rows: 13% minmax(0, 1fr) 17%; }
.headline {
  position: relative; display: grid; grid-template-columns: 1fr auto 1fr;
  align-items: center; padding: 0 max(3vw, env(safe-area-inset-left));
  font-size: clamp(12px, min(2vw, 3vh), 28px);
}
.headline h2 {
  font-size: min(4.6vw, 6dvh); color: #fff4cb; letter-spacing: -.045em; line-height: 1.35;
  font-weight: 900; text-align: center; -webkit-text-stroke: .13em var(--ink); paint-order: stroke;
  text-shadow: 0 .085em #e15723, 0 .14em var(--ink);
  filter: drop-shadow(0 .07em 0 #2c1716);
}
.wheel-game button { cursor: pointer; touch-action: manipulation; }
.wheel-game button:disabled { cursor: default; }
.wheel-game button:focus-visible { outline: 4px solid white; outline-offset: 3px; }
.wheel-tools { display: flex; gap: .5em; }
.leave, .purse {
  display: flex; align-items: center; justify-content: center;
  background: #fff1bd; border: .16em solid var(--ink); border-radius: 50%;
  height: 2.4em; box-shadow: inset 0 -.22em #ffa638, 0 .14em var(--ink);
}
.leave { width: 2.4em; }
.leave svg { width: 60%; height: 60%; }
.purse {
  border-radius: 2em; gap: .4em; justify-self: end; padding: 0 .9em 0 .28em;
  background: #52281e; color: #fff4cb; box-shadow: inset 0 -.18em #341914, 0 .1em #ffcb65;
}
.purse img { height: 1.75em; }
.controls {
  position: relative; display: flex; justify-content: center; align-items: center; gap: 1em;
  font-size: clamp(14px, min(2.1vw, 3.25dvh), 32px); padding-bottom: 1dvh;
}
.controls button {
  display: flex; align-items: center; justify-content: center; gap: .55em;
  padding: .5em .8em; min-width: 10.3em; line-height: 1.35; font-weight: 900;
  color: #fffbea; text-shadow: 0 .09em #104e49;
  border-radius: .85em; border: .14em solid var(--ink);
  background: #24ae8a; box-shadow: inset 0 .14em #71eeb7, inset 0 -.18em #078071, 0 .16em var(--ink);
  transition: transform .16s, filter .16s;
}
.controls button + button {
  background: #f55231; text-shadow: 0 .09em #912b1e;
  box-shadow: inset 0 .14em #ff9662, inset 0 -.18em #c12d25, 0 .16em var(--ink);
}
.cost { display: flex; align-items: center; justify-content: center; gap: .24em; border-radius: 1.5em; padding: .18em .6em; background: #3b1d19; color: #ffdf87; font-size: .78em; text-shadow: none; }
.cost img { width: 1.45em; }
.controls button:disabled { filter: saturate(.45) brightness(.92); }
.controls button:enabled:hover, .leave:enabled:hover { transform: translateY(-3px); filter: brightness(1.06); }
.controls button:enabled:active, .leave:enabled:active { transform: translateY(3px); }
.controls p { position: absolute; bottom: 100%; background: #461915; color: white; border-radius: 1em; padding: .6em 1em; font-size: .78em; text-align: center; }
@media (max-aspect-ratio: 9/10) {
  .headline { grid-template-columns: 1fr 1fr; grid-template-rows: 50% 50%; font-size: min(4vw, 2dvh); }
  .headline h2 { grid-column: 1/-1; grid-row: 2; font-size: min(7vw, 3.8dvh); }
  .purse { grid-column: 2; grid-row: 1; }
  .controls { font-size: min(4.9vw, 2.5dvh); gap: 4vw; }
  .controls button { min-width: 40vw; flex-direction: column; gap: .1em; padding: .38em .5em; }
}
@media (max-height: 480px) and (orientation: landscape) {
  .controls { font-size: 3.6dvh; }
}
</style>
