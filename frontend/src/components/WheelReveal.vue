<script setup lang="ts">
import RewardIcon from './RewardIcon.vue'
import { computed, onMounted, ref } from 'vue'
import type { LuckyWheelSlice, LuckyWheelSpinResult } from '../api/economy'
import { wheelRewards } from './wheelRewards'

const props = defineProps<{ rewards: (LuckyWheelSlice | LuckyWheelSpinResult)[] }>()
const emit = defineEmits<{ done: []; next: [kind: string, amount: number]; recap: [] }>()
const index = ref(0)
const acceptButton = ref<HTMLButtonElement>()
onMounted(() => acceptButton.value?.focus({ preventScroll: true }))
const prize = computed(() => props.rewards[index.value])
const batch = props.rewards.length > 1
function accept() {
  if (batch && prize.value) {
    const next = props.rewards[++index.value]
    if (next) emit('next', next.rewardType, next.amount)
    else emit('recap')
  }
  else emit('done')
}
</script>

<template>
  <section class="reveal" aria-label="Phần thưởng vòng quay">
    <div v-if="prize" class="counter">{{ batch ? 'Còn ' + (rewards.length - index) + ' món' : 'Bạn đã trúng' }}</div>
    <h3 class="ribbon">
      <RewardIcon v-if="prize?.rewardType === 'BAIT'" kind="bait" />
      <template v-else>{{ prize ? wheelRewards[prize.rewardType].name : 'Quà đã nhận' }}</template>
    </h3>
    <div v-if="prize" :key="index" class="stage" aria-live="polite">
      <div class="burst">
        <div class="rays"></div>
        <span v-for="i in 14" :key="i" class="spark" :style="{ '--i': i }">✦</span>
        <img class="loot" :src="wheelRewards[prize.rewardType].icon" :alt="wheelRewards[prize.rewardType].name"/>
      </div>
      <div v-if="prize.rewardType === 'CHALKBOARD'" class="unlocked">Đã mở khóa · Bật trong Túi đồ</div>
      <div v-else class="amount">+{{ prize.amount }}</div>
    </div>
    <ol v-else class="results">
      <li v-for="(item, i) in rewards" :key="i" :style="{ animationDelay: i * 40 + 'ms' }">
        <img :src="wheelRewards[item.rewardType].icon" :alt="wheelRewards[item.rewardType].name" />
        +{{ item.amount }}
      </li>
    </ol>
    <button ref="acceptButton" type="button" class="accept" @click="accept">{{ prize ? 'Nhận' : 'Xong' }}</button>
  </section>
</template>

<style scoped>
.reveal {
  position: absolute; inset: 0; overflow: clip; isolation: isolate;
  display: flex; flex-direction: column; align-items: center; justify-content: center;
  gap: 2.1dvh; color: white; font-weight: 900; text-align: center;
  background: radial-gradient(ellipse at 50% 48%, #62e6ff, #1976bd 51%, #102966 100%);
  padding: env(safe-area-inset-top) 0 env(safe-area-inset-bottom);
  font-size: min(4.6vw, 3.2dvh);
}
.counter { padding: .2em 1em; border-radius: 2em; background: #082c61ad; font-size: .84em; }
.ribbon {
  min-width: min(80vw, 16em); padding: .42em 2em; position: relative;
  color: #fffbe5; font-size: 1.42em; text-shadow: 0 .08em #a22724;
  background: linear-gradient(#ff7546, #e63239); border-block: .1em solid #ffbc56;
  clip-path: polygon(0 0,100% 0,95% 50%,100% 100%,0 100%,5% 50%);
}
.stage { display: grid; justify-items: center; }
.burst { position: relative; display: grid; place-items: center; width: min(85vw, 38dvh); aspect-ratio: 1; }
.rays {
  position: absolute; inset: -55%; background: repeating-conic-gradient(#fffb 0deg 8deg, transparent 9deg 24deg);
  mask-image: radial-gradient(closest-side, black, transparent); animation: rays 22s linear infinite;
  z-index: -1;
}
.spark { position: absolute; color:#fff7aa; font-size: 1.4em; rotate: calc(var(--i) * 137deg); animation: sparkle 1.5s ease-out infinite; animation-delay: calc(var(--i) * -0.22s); }
.loot { width: 54%; filter: drop-shadow(0 .4em .2em #10285866); animation: pop .45s both, float 2s .45s ease-in-out infinite; }
.unlocked { position: relative; color: #fff6c2; font-size: 1em; text-shadow: 0 2px 3px #15427b; }
.amount { position: relative; font-size: 2.35em; line-height: 1.15; color: #fff3a2; text-shadow: 0 .08em #9e4e09, 0 .14em .25em #102858; animation: pop .4s .1s both; }
.reveal button { cursor: pointer; color: white; }
.accept {
  min-width: min(55vw, 11em); border-radius: .75em; background: linear-gradient(#60dc6b, #17a64c);
  border: .1em solid #a6ff89; box-shadow: 0 .22em #086436; padding: .34em 1.5em; font-size: 1.23em; text-shadow: 0 .09em #075c2d;
}
.accept:focus-visible { outline: 3px solid white; outline-offset: 4px; }
.accept:active { transform: translateY(3px); }
.results { display: grid; grid-template-columns: repeat(5, 1fr); gap: .4em; margin-block: 3dvh; }
.results li { width: min(17vw, 16dvh); padding: .6em 0; border-radius: .7em; background: #083576cc; border: 2px solid #96eeff; animation: pop .3s both; }
.results img { margin: 0 auto .24em; width: 68%; }
@keyframes pop { 0% { transform: scale(.15) rotate(-18deg); opacity: 0; } 65% { transform: scale(1.2) rotate(6deg); } }
@keyframes rays { to { transform: rotate(360deg); } }
@keyframes float { 50% { transform: translateY(-7px) rotate(-5deg); } }
@keyframes sparkle { from { transform: translateY(1em) scale(.1); } to { transform: translateY(min(40vw,23dvh)); opacity: 0; } }
@media (prefers-reduced-motion: reduce) { .reveal * { animation: none !important; } .spark { display: none; } }
</style>
