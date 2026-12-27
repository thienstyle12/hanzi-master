<script setup lang="ts">
import { computed, onBeforeUnmount, ref, watch } from 'vue'
import type { LuckyWheelSlice } from '../api/economy'
import { skinImage } from '../data/skinImages'
import { wheelRewards } from './wheelRewards'

const props = defineProps<{
  slices: LuckyWheelSlice[]
  skin?: string | null
  portrait: boolean
  pulling: boolean
  rotation: number
  spinning: boolean
}>()

const colors = ['#fff2c8','#ffac72','#fff2c8','#80ddcd','#ffe27c','#a6e682','#ffad8b','#ffd044','#aa6dde','#df3741','#299575']
const angle = computed(() => 360 / props.slices.length)
const sector = computed(() => {
  const half = angle.value * Math.PI / 360
  const x = 205 * Math.sin(half)
  const y = -205 * Math.cos(half)
  return `M0 0L${-x} ${y}A205 205 0 0 1 ${x} ${y}Z`
})

const skinSrc = computed(() => skinImage(props.skin))
const broken = ref(false)
watch(skinSrc, () => broken.value = false)

// Derive hand, handle and elbow from the same rotation around the brass pivot.
const pull = ref(0)
const leverAngle = computed(() => 16 + 40 * pull.value)
const tilt = computed(() => -3 + 6 * pull.value)
const elbow = computed(() => {
  // Paw anchors in the machine's coordinate space before the avatar leans.
  const src = skinSrc.value
  const [x, y] = broken.value || src === '/holyy-fox.svg' ? [652, 458]
    : src.includes('dau-ngao-ngo') ? [603, 371]
    : src.includes('buon-cua-anh') ? [638, 456]
    : [632, 448]
  const rad = tilt.value * Math.PI / 180
  return {
    x: 704 + (x - 704) * Math.cos(rad) - (y - 520) * Math.sin(rad),
    y: 520 + (x - 704) * Math.sin(rad) + (y - 520) * Math.cos(rad),
  }
})
const grip = computed(() => {
  const rad = leverAngle.value * Math.PI / 180
  return { x: 564 + 96 * Math.sin(rad), y: 482 - 96 * Math.cos(rad) }
})
const forearm = computed(() => {
  const { x, y } = elbow.value
  const end = grip.value
  const bend = Math.min(x, end.x + 16)
  return 'M' + x + ' ' + y + ' Q' + bend + ' ' + y + ' ' + (end.x + 12) + ' ' + (end.y + 7)
})
let frame = 0
watch(() => props.pulling, active => {
  cancelAnimationFrame(frame)
  pull.value = 0
  if (!active || matchMedia('(prefers-reduced-motion: reduce)').matches) return
  const start = performance.now()
  function tick(time: number) {
    const t = Math.min(1, Math.max(0, time - start) / 880)
    const phase = Math.min(1, t / .49, (1 - t) / .36)
    pull.value = .5 - .5 * Math.cos(phase * Math.PI)
    if (t < 1) frame = requestAnimationFrame(tick)
  }
  frame = requestAnimationFrame(tick)
})
onBeforeUnmount(() => cancelAnimationFrame(frame))
</script>

<template>
  <svg class="machine" preserveAspectRatio="xMidYMax meet" :viewBox="portrait ? '0 0 557 735' : '0 0 870 554'"
    stroke="#2b1718" stroke-linejoin="round" stroke-linecap="round" aria-label="Vòng quay và cáo Holyy" role="img">
    <defs>
      <linearGradient id="wheelGold" x2="0" y2="1">
        <stop stop-color="#fff499"/><stop offset=".45" stop-color="#ffbd38"/><stop offset="1" stop-color="#eb751e"/>
      </linearGradient>
    </defs>
    <!-- On narrow screens the wheel stands behind the lever, above the floor. -->
    <g v-if="portrait" stroke-width="6">
      <path d="M132 508H416L438 663H112Z" fill="#982f2a"/>
      <path d="M149 525H399L417 644H132Z" fill="#df4b2b"/>
      <path d="M154 543H390M143 623H402" stroke="#ffc354" stroke-width="8"/>
      <path d="M173 582L193 562L213 582L193 602Z" fill="#ffc354"/>
      <rect x="95" y="646" width="357" height="26" rx="10" fill="#f68b30"/>
      <path d="M105 655H422" stroke="#ffdc72"/>
    </g>
    <ellipse v-else cx="274" cy="528" rx="226" ry="18" fill="#66241d" opacity=".28" stroke="none"/>
    <g stroke-width="7">
      <path d="M138 514L207 392H351L419 514Z" fill="#922832"/>
      <rect x="113" y="500" width="333" height="32" rx="13" fill="#eb5230"/>
      <path d="M132 510H425" stroke="#ff9963"/>
      <circle cx="280" cy="276" r="239" fill="#8f2a25"/>
      <circle cx="280" cy="268" r="239" fill="url(#wheelGold)"/>
      <circle cx="280" cy="268" r="226" fill="#c22f2c" stroke-width="4"/>
      <circle cx="280" cy="268" r="208" fill="#ffd959" stroke-width="4"/>
    </g>
    <g transform="translate(280 268)">
      <g :class="{ spinning }">
        <g class="rotor" :style="{ transform: 'rotate(' + rotation + 'deg)' }">
          <g v-for="slice in slices" :key="slice.code" :transform="`rotate(${slice.index * angle})`">
            <path :d="sector" :fill="colors[slice.index % colors.length]" stroke-width="3.5"/>
            <g :transform="`translate(0 -147) rotate(${-slice.index * angle})`">
              <g class="rotor" :style="{ transform: 'rotate(' + -rotation + 'deg)' }">
                <image :aria-label="wheelRewards[slice.rewardType].name" :href="wheelRewards[slice.rewardType].icon" x="-25" y="-42" width="50" height="50"/>
                <text y="36" text-anchor="middle" font-size="28" font-weight="900"
                  :fill="slice.index >= 8 ? '#fff7c7' : '#401c18'" paint-order="stroke"
                  :stroke-width="slice.index >= 8 ? 4 : 0">{{ slice.amount }}</text>
              </g>
            </g>
          </g>
        </g>
        <circle v-for="i in 30" :key="i" class="bulb" cx="0" cy="-217" r="6.5" stroke="#782720"
          :transform="`rotate(${12 * i})`" stroke-width="2.5" fill="#fff8b1" :style="{animationDelay: (i%3)*.13+'s'}" />
      </g>
      <circle r="77" cy="4" fill="#b34527" stroke-width="6"/>
      <circle r="74" fill="url(#wheelGold)" stroke-width="6"/>
      <circle r="63" fill="#fff1c8" stroke="#9b4624" stroke-width="4"/>
      <image href="/holyy-head.svg" x="-58" y="-50" width="116" height="98" />
      <g class="pointer" :class="{ ticking: spinning }">
        <path d="M-32 -243Q-34 -260 -21 -260H21Q34 -260 32 -243L7 -199Q0 -187 -7 -199Z" fill="#f04434" stroke-width="6"/>
        <path d="M-21 -243L-13 -222M-18 -251H8" fill="none" stroke="#ff9583" stroke-width="6"/>
        <circle cy="-238" r="11" fill="#ffe269" stroke-width="4"/>
      </g>
    </g>
    <g :transform="portrait ? 'translate(-277 253) scale(.89)' : ''">
      <ellipse cx="687" cy="525" rx="164" ry="17" fill="#65201d" stroke="none" opacity=".3"/>
      <g :transform="`rotate(${tilt} 704 520)`">
        <image :href="broken ? '/holyy-fox.svg' : skinSrc" x="580" y="221" width="279" height="318"
          preserveAspectRatio="xMidYMax meet" @error="broken = true"/>
      </g>
      <g stroke-width="6">
        <rect x="510" y="487" width="107" height="43" rx="13" fill="#a32a22"/>
        <path d="M524 500H604" stroke="#ff7748"/>
        <g :transform="`rotate(${leverAngle} 564 482)`">
          <rect x="554" y="377" width="20" height="107" rx="6" fill="#efab3d"/>
          <path d="M561 398V458" stroke="#fff1a4" stroke-width="4"/>
        </g>
        <path d="M519 512V485A45 45 0 0 1 609 485V512Z" fill="url(#wheelGold)"/>
        <circle cx="564" cy="482" r="21" fill="#bd4629"/>
        <circle cx="564" cy="482" r="9" fill="#ffce5d" stroke-width="4"/>
        <path :d="forearm"
          fill="none" stroke-width="29"/>
        <path :d="forearm"
          fill="none" stroke="#753927" stroke-width="19"/>
        <g :transform="`translate(${grip.x} ${grip.y})`">
          <circle r="26" fill="#ec3927"/>
          <path d="M-15 -6Q-12 -16 -3 -16" stroke="#ffd7b5" fill="none"/>
          <path d="M19 23Q-2 21 2 9Q3 4 9 4Q7 -7 18 -7Q18 -18 30 -13Q45 5 26 22" fill="#753927" stroke-width="4.5"/>
          <path d="M9 4L15 6M18 -7L23 -4" stroke-width="3.5"/>
        </g>
      </g>
    </g>
  </svg>
</template>

<style scoped>
.machine { display: block; width: 100%; height: 100%; min-height: 0; position: relative; }
.rotor { transform-origin: 0 0; }
.spinning .rotor { transition: transform 3.65s cubic-bezier(.14,.62,.12,1); }
.spinning .bulb { animation: light .4s alternate infinite; }
.pointer { transform-origin: 0 -238px; }
.ticking { animation: tick .13s 17 alternate; }
@keyframes light { to { fill: #ff9a3f; } }
@keyframes tick { to { transform: rotate(-12deg); } }
@media (prefers-reduced-motion: reduce) {
  .spinning .rotor { transition: none; }
  .ticking, .spinning .bulb { animation: none; }
}
</style>
