<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { Pause, Play } from 'lucide-vue-next'

const defaultLabels = { pause: '暂停', resume: '继续', text: '马上就好嘻嘻 :>' }
const props = withDefaults(defineProps<{
  labels?: Partial<typeof defaultLabels>
  label?: string
  paused?: boolean
  controls?: boolean
  page?: boolean
  compact?: boolean
}>(), { controls: false })
const emit = defineEmits<{ 'update:paused': [value: boolean] }>()
const copy = computed(() => ({ ...defaultLabels, ...props.labels }))
const still = ref(props.paused)
watch(() => props.paused, value => { still.value = value })
function toggle() {
  still.value = !still.value
  emit('update:paused', still.value)
}
</script>

<template>
  <div class="fg-citrusspin" :class="{ 'page-loader': page, compact }" lang="zh-Hans">
    <div class="art" :data-still="still">
      <div class="loader" role="status">
        <div class="visual" aria-hidden="true">
          <svg viewBox="0 0 200 200">
            <circle cx="100" cy="100" r="91" fill="#ff8708" />
            <circle cx="100" cy="100" r="84" fill="#fff7cf" />
            <g v-for="(_, i) in 10" :key="i" :transform="`rotate(${i * 36} 100 100)`">
              <path d="M96 87L78 35Q76 30 81 28Q100 23 119 28Q124 30 122 35L104 87Q100 99 96 87" :fill="['#ff7332', '#ffb914', '#ff9323'][i % 3]" />
              <path d="M87 36L89 42M96 32L96 39M114 36L112 42" stroke="#fff5c5" stroke-width="3" stroke-linecap="round" />
              <ellipse cx="100" cy="63" rx="2.4" ry="6" fill="#ffe58d" />
            </g>
          </svg>
          <i /><i /><i />
        </div>
        <span v-if="!compact">{{ label ?? copy.text }}</span>
      </div>
      <button v-if="controls && !compact" type="button" :aria-label="still ? copy.resume : copy.pause" @click="toggle">
        <Play v-if="still" aria-hidden="true" />
        <Pause v-else aria-hidden="true" />
      </button>
    </div>
  </div>
</template>

<style scoped>
.fg-citrusspin {
  position: relative;
  width: 100%;
  height: 100%;
  overflow: hidden;
  container-type: size;
  isolation: isolate;
  background: transparent;
  color: var(--night-accent, #913909);
}
.page-loader { height: clamp(220px, 42vh, 400px); }
.art {
  --rate: var(--fg-rate, 1);
  position: absolute;
  inset: 0;
  display: grid;
  place-items: center;
  font: 520 min(3.125cqw, 4.6cqh)/1.3 var(--fg-sans, "Inter Variable", system-ui, sans-serif);
  letter-spacing: -.025em;
}
.loader { display: grid; justify-items: center; gap: 1.75em; width: 90%; min-width: 0; }
.visual { position: relative; display: grid; place-items: center; width: 12.5em; aspect-ratio: 1; }
.compact { position: absolute; inset: 0; pointer-events: none; }
.compact .art { font-size: 6cqh; }
.compact .visual { width: min(78cqh, 78cqw); }
.visual svg {
  display: block;
  width: 100%;
  filter: drop-shadow(.22em .72em .46em #ac4d1b40);
  animation: citrusTwist calc(2.4s / var(--rate)) cubic-bezier(.6,0,.26,1) infinite;
}
i {
  position: absolute;
  left: 99%;
  top: 22%;
  width: .66em;
  height: 1.1em;
  border-radius: 60% 60% 60% 5%;
  background: #fa791e;
  rotate: 46deg;
  animation: citrusSplash calc(1.2s / var(--rate)) ease-out infinite;
}
i:nth-last-child(2) { left: 15%; top: 87%; rotate: -139deg; scale: .74; }
i:last-child { left: 3%; top: 29%; rotate: -73deg; scale: .56; }
span {
  font: italic 700 1.55em var(--fg-serif, Georgia, serif);
  letter-spacing: -.04em;
  text-align: center;
  overflow-wrap: anywhere;
  max-width: 100%;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
  padding-inline: .2em;
}
button {
  position: absolute;
  top: 1.1em;
  right: 1.1em;
  width: max(44px, 2.7em);
  aspect-ratio: 1;
  padding: 0;
  display: grid;
  place-items: center;
  background: none;
  color: inherit;
  font: inherit;
  border: 1px solid currentColor;
  border-radius: 50%;
  cursor: pointer;
  opacity: .8;
}
button svg { width: max(18px, 1.2em); height: auto; }
button:active { scale: .96; }
button:focus-visible { outline: 2px solid currentColor; outline-offset: 3px; opacity: 1; }
@media (hover: hover) and (pointer: fine) { button:hover { opacity: 1; } }
[data-still="true"] .visual :is(svg, i) { animation-play-state: paused; }
@media (prefers-reduced-motion: reduce) {
  .visual svg { animation: none; transform: rotate(-16deg); }
  i, button { display: none; }
}
@keyframes citrusTwist {
  0% { transform: rotate(-16deg); }
  45%, 52% { transform: rotate(164deg) scale(.92); }
  100% { transform: rotate(344deg); }
}
@keyframes citrusSplash {
  0%, 20% { opacity: 0; transform: translateY(.75em) scale(.4); }
  45% { opacity: 1; }
  90%, 100% { opacity: 0; transform: translateY(-2em) scale(.6); }
}
</style>
