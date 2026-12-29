<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { ArrowDown, Flag, MapPin, Trophy } from 'lucide-vue-next'
import type { LessonSummary } from '../api/curriculum'
import FoxLogo from './FoxLogo.vue'
import JourneyScenery from './JourneyScenery.vue'

const props = defineProps<{
  lessons: LessonSummary[]
  interval: number
  resumeLesson?: LessonSummary | null
}>()
const stops = computed(() => props.lessons.flatMap((lesson, index) => {
  const stop = { lesson, index, milestone: false }
  return lesson.lessonNumber % props.interval === 0 ? [stop, { ...stop, milestone: true }] : [stop]
}))

const map = ref<HTMLElement>()
const lane = ref<HTMLElement>()
const vehicle = ref<HTMLElement>()
const road = ref('')
const reduced = window.matchMedia('(prefers-reduced-motion: reduce)')
const observer = new ResizeObserver(measure)
let frame = 0
let points: { x: number; y: number }[] = []
let rows: HTMLElement[] = []

const jumpFrom = 5
let fifthY = Infinity
const passedFifth = ref(false)
const jumpLabel = computed(() => {
  if (props.resumeLesson === undefined) return ''
  if (passedFifth.value) return 'Về đầu trang'
  const number = props.resumeLesson?.lessonNumber
  return number && number >= jumpFrom ? `Cuộn đến bài ${number} đang học dở` : ''
})

function jump() {
  const behavior = reduced.matches ? 'instant' : 'smooth'
  if (passedFifth.value) {
    window.scrollTo({ top: 0, behavior })
    return
  }
  const target = rows.find(row => row.dataset.lesson === String(props.resumeLesson?.lessonNumber))
  target?.querySelector('.ticket')?.scrollIntoView({ block: 'center', behavior })
}

// Read the actual card heights, including wrapped titles and progress updates.
// Cubic control points at 1/3 and 2/3 keep the SVG's y coordinate linear in t.
function measure() {
  if (!map.value || !lane.value) return
  rows = Array.from(map.value.querySelectorAll<HTMLElement>('.stop'))
  const mid = lane.value.offsetWidth / 2
  const bend = mid * (mid < 40 ? .19 : .44)
  if (!mid || !rows.length) return
  const stations = rows.map(row => {
    const ticket = row.querySelector<HTMLElement>('.ticket')!
    return {
      x: mid + (row.classList.contains('right') ? bend : -bend),
      y: row.offsetTop + ticket.offsetTop + ticket.offsetHeight / 2,
    }
  })
  // The start card and practice stops are not numbered lessons.
  const fifth = rows.findIndex(row => row.dataset.lesson === String(jumpFrom))
  fifthY = stations[fifth]?.y ?? Infinity
  points = [{ x: mid, y: 0 }, ...stations, { x: mid, y: lane.value.offsetHeight }]
  road.value = points.reduce((path, p, i) => {
    if (!i) return `M${p.x} ${p.y}`
    const prev = points[i - 1]!
    const step = (p.y - prev.y) / 3
    return path + ` C${prev.x} ${prev.y + step} ${p.x} ${p.y - step} ${p.x} ${p.y}`
  }, '')
  const centers = stations.map((point, i) => point.y - rows[i]!.offsetTop)
  rows.forEach((row, i) => {
    row.style.setProperty('--station', stations[i]!.x + 'px')
    row.style.setProperty('--center', centers[i] + 'px')
  })
  draw()
}

function draw() {
  if (!map.value || !vehicle.value || points.length < 2) return
  const top = map.value.getBoundingClientRect().top
  const end = points[points.length - 1]!.y
  const viewport = window.innerHeight
  // On short pages the last stop can sit below the usual scroll line.
  const remaining = Math.max(0, document.documentElement.scrollHeight - window.scrollY - viewport)
  const normalY = viewport * .7 - top
  const y = Math.min(end, Math.max(0, normalY, end - 2 * remaining))
  passedFifth.value = y >= fifthY
  const next = points.findIndex((p, i) => i > 0 && p.y >= y)
  const a = points[next - 1]!
  const b = points[next]!
  const t = (y - a.y) / (b.y - a.y)
  const x = a.x + (b.x - a.x) * t * t * (3 - 2 * t)
  const tilt = Math.atan(6 * t * (1 - t) * (a.x - b.x) / (b.y - a.y))
  vehicle.value.style.transform = `translate3d(${x}px,${y}px,0) translate(-50%,-50%) rotate(${tilt}rad)`
  lane.value?.style.setProperty('--travel', y + 'px')

  rows.forEach((row, i) => {
    const distance = points[i + 1]!.y - y
    const reveal = reduced.matches || row.classList.contains('start')
      ? 1 : Math.max(0, Math.min(1, (146 - distance) / 112))
    row.classList.toggle('ahead', reveal === 0)
    row.classList.toggle('passed', distance <= 0.5)
    const value = reveal.toFixed(3)
    if (row.style.getPropertyValue('--reveal') !== value) {
      row.style.setProperty('--reveal', value)
    }
    if (!reduced.matches && Math.abs(distance) < viewport) {
      const drift = Math.max(-12, Math.min(12, Math.round(distance * -.045)))
      row.style.setProperty('--drift', drift + 'px')
    }
  })
}

function schedule() {
  if (frame) return
  frame = requestAnimationFrame(() => {
    frame = 0
    draw()
  })
}

onMounted(() => {
  if (!map.value || !lane.value) return
  observer.observe(map.value)
  observer.observe(lane.value)
  observer.observe(document.body)
  window.addEventListener('scroll', schedule, { passive: true })
  window.addEventListener('resize', schedule)
  reduced.addEventListener('change', schedule)
  measure()
})
watch(stops, measure, { flush: 'post' })
onBeforeUnmount(() => {
  observer.disconnect()
  window.removeEventListener('scroll', schedule)
  window.removeEventListener('resize', schedule)
  reduced.removeEventListener('change', schedule)
  cancelAnimationFrame(frame)
})
</script>

<template>
  <div v-show="stops.length" ref="map" class="journey">
    <div ref="lane" class="lane" aria-hidden="true">
      <svg class="road" width="100%" height="100%">
        <path :d="road" class="shoulder" />
        <path :d="road" class="asphalt" />
        <path :d="road" class="markings" />
        <path :d="road" class="markings traveled" />
      </svg>
      <div ref="vehicle" class="bus">
        <svg viewBox="0 0 74 82" fill="none" stroke="#352026" stroke-width="2.6" stroke-linejoin="round">
          <ellipse cx="37" cy="73" rx="29" ry="6" stroke="none" fill="#291616" opacity=".25"/>
          <g fill="#352026">
            <rect x="11" y="60" width="11" height="16" rx="3"/>
            <rect x="52" y="60" width="11" height="16" rx="3"/>
            <rect x="2" y="26" width="9" height="13" rx="3"/>
            <rect x="63" y="26" width="9" height="13" rx="3"/>
          </g>
          <rect x="9" y="5" width="56" height="65" rx="11" fill="#ff7928"/>
          <rect x="14" y="20" width="46" height="30" rx="5" fill="#fff5d7"/>
          <path d="M18 39L32 25M45 46L56 35" stroke="white" stroke-width="5"/>
          <rect x="20" y="8" width="34" height="10" rx="2" fill="#352026"/>
          <text x="37" y="16" stroke="none" fill="#ffdc90" text-anchor="middle" font-size="8" font-weight="900">HOLYY</text>
          <path d="M9 54H65" stroke="#ffda7e" stroke-width="4"/>
          <circle cx="20" cy="59" r="5" fill="#fff5cf"/>
          <circle cx="54" cy="59" r="5" fill="#fff5cf"/>
          <path d="M30 58h14m-14 4h14" stroke-linecap="round"/>
          <rect x="7" y="66" width="60" height="6" rx="3" fill="#ffe8bd"/>
        </svg>
        <FoxLogo class="driver" :size="28" />
      </div>
    </div>
    <div v-if="$slots.start" class="stop right start">
      <div class="post" aria-hidden="true"><MapPin :size="16" /></div>
      <div class="landmark" aria-hidden="true"><JourneyScenery :chapter="0" :detail="3" /></div>
      <div class="ticket"><slot name="start" /></div>
    </div>
    <div
      v-for="(stop, i) in stops" :key="stop.lesson.id + ':' + stop.milestone"
      :data-lesson="stop.milestone ? undefined : stop.lesson.lessonNumber"
      class="stop" :class="{ right: i % 2, checkpoint: stop.milestone }"
    >
      <div class="post" aria-hidden="true">
        <Trophy v-if="stop.milestone" :size="16" />
        <template v-else>{{ stop.lesson.lessonNumber }}</template>
      </div>
      <div v-if="!stop.milestone && stop.index % interval === 0" class="destination">
        <JourneyScenery :chapter="Math.floor(stop.index / interval)" />
        <h3><slot name="chapter" :index="stop.index" /></h3>
      </div>
      <div v-else class="landmark" aria-hidden="true">
        <JourneyScenery :chapter="Math.floor(stop.index / interval)" :detail="stop.milestone ? 3 : stop.index % interval" />
      </div>
      <div class="ticket">
        <slot v-if="stop.milestone" name="milestone" :lesson="stop.lesson" />
        <slot v-else name="lesson" :lesson="stop.lesson" />
      </div>
    </div>
    <div class="finish"><Flag :size="18" fill="currentColor" /> Đích đến · {{ lessons.length }} bài</div>
    <Teleport to="body">
      <button v-if="jumpLabel" type="button" class="journey-jump" :title="jumpLabel"
        :aria-label="jumpLabel" @click="jump">
        <ArrowDown :size="25" :stroke-width="3" :class="{ up: passedFifth }" aria-hidden="true" />
      </button>
    </Teleport>
  </div>
</template>

<style scoped>
.journey-jump {
  position: fixed;
  z-index: 25;
  right: calc(clamp(12px, 2vw, 28px) + env(safe-area-inset-right));
  bottom: calc(clamp(16px, 3vh, 28px) + env(safe-area-inset-bottom));
  display: grid;
  place-items: center;
  width: clamp(46px, 5vw, 52px);
  aspect-ratio: 1;
  border-radius: 50%;
  border: 2px solid #301907;
  box-shadow: 2px 3px 0 #301907, inset 0 2px #ffda98;
  color: #301907;
  background: #ffac51;
  cursor: pointer;
}
.journey-jump:hover { background: #ffc783; }
.journey-jump:active { transform: translateY(2px); box-shadow: 1px 1px 0 #301907; }
.journey-jump:focus-visible { outline: 3px solid #ea580c; outline-offset: 4px; }
.journey-jump .up { transform: rotate(180deg); }
@media (prefers-reduced-motion: no-preference) {
  .journey-jump svg { transition: transform .25s ease; }
}
.journey {
  --lane: clamp(142px, 18vw, 210px);
  --side: calc((100% - var(--lane)) / 2);
  --map-ink: #803415;
  --paper: #fff1ce;
  --edge: #d1a87a;
  --road: #73615a;
  --stripe: #ffedc8;
  position: relative;
  isolation: isolate;
  margin: 40px auto 0;
  padding: 38px 0 74px;
  background: radial-gradient(#c4874e22 1px, transparent 1.1px) center / 18px 18px;
}
:global(html.dark .journey) {
  --map-ink: #ffcb97;
  --paper: #413741;
  --edge: #8f7366;
  --road: #242129;
  --stripe: #ac9483;
}
.lane {
  position: absolute;
  inset: 0 auto 65px var(--side);
  width: var(--lane);
  pointer-events: none;
}
.road { display: block; fill: none; overflow: visible; }
.shoulder { stroke: var(--edge); stroke-width: 42; }
.asphalt { stroke: var(--road); stroke-width: 36; }
.markings { stroke: var(--stripe); stroke-width: 3; stroke-dasharray: 10 10; }
.traveled { stroke: #ffad4a; stroke-width: 5; clip-path: inset(0 0 calc(100% - var(--travel)) 0); }
.bus {
  position: absolute;
  top: 0;
  left: 0;
  width: 70px;
  z-index: 3;
  will-change: transform;
}
.bus svg { width: 100%; display: block; }
.driver { position: absolute; top: 26%; left: 31%; width: 38%; }
.driver :deep(svg) { width: 100%; height: auto; }
.stop {
  position: relative;
  display: grid;
  grid-template-columns: var(--side) var(--lane) var(--side);
  align-items: center;
  --entry: -26px;
}
.stop + .stop { margin-top: -16px; }
.checkpoint + .stop { margin-top: 24px; }
.stop.right { --entry: 26px; }
.ticket, .destination, .landmark { grid-row: 1; min-width: 0; }
.ticket {
  grid-column: 1;
  opacity: var(--reveal, 0);
  transform: translateX(calc((1 - var(--reveal, 0)) * var(--entry))) scale(calc(.95 + .05 * var(--reveal, 0)));
  transform-origin: center;
}
.ticket :deep(button) { width: 100%; scroll-margin-top: 130px; }
.right .ticket { grid-column: 3; }
.ahead .ticket { pointer-events: none; }
.ticket:focus-within { opacity: 1; transform: none; pointer-events: auto; }
.destination, .landmark { grid-column: 3; text-align: center; pointer-events: none; }
.right :is(.destination, .landmark) { grid-column: 1; }
.destination h3, .finish {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 7px;
  color: var(--map-ink);
  font-size: 14px;
  font-weight: 900;
  background: var(--paper);
  border: 2px solid var(--map-ink);
  padding: 6px 13px;
  box-shadow: 3px 3px 0 var(--edge);
}
.destination :deep(svg.scene) { width: 85%; max-width: 330px; margin: 0 auto 6px; }
.landmark :deep(svg.scene) { width: 55%; max-width: 205px; margin: auto; }
.post {
  position: absolute;
  z-index: 1;
  top: var(--center);
  left: calc(var(--side) + var(--station));
  transform: translate(-50%, -50%);
  width: 32px;
  height: 32px;
  border: 3px solid #462a1e;
  border-radius: 50%;
  background: #fff6df;
  color: #462a1e;
  font-size: 13px;
  font-weight: 900;
  display: grid;
  place-items: center;
}
.passed .post { background: #ffac54; }
.finish {
  position: absolute;
  bottom: -12px;
  left: 50%;
  transform: translateX(-50%);
  white-space: nowrap;
}
@media (min-width: 851px) and (max-width: 1220px) {
  .right .ticket :deep(.holyy-lesson-meta) { padding-right: 16px; }
}
@media (max-width: 850px) {
  .journey-jump { right: calc(8px + env(safe-area-inset-right)); }
  .journey { --lane: 62px; --side: 0px; margin: 30px 0 0 -13px; padding-top: 16px; }
  .bus { width: 48px; }
  .shoulder { stroke-width: 28; }
  .asphalt { stroke-width: 24; }
  .post { width: 24px; height: 24px; border-width: 2px; font-size: 11px; }
  .stop, .stop.right { --entry: 10px; grid-template-columns: var(--lane) minmax(0, 1fr); row-gap: 14px; }
  .stop + .stop { margin-top: 26px; }
  .stop .ticket { grid-column: 2; grid-row: auto; }
  .stop .destination { grid-column: 2; grid-row: 1; }
  .destination h3, .finish { font-size: 12px; padding: 5px 8px; }
  .landmark { display: none; }
  .destination :deep(svg.scene) { width: 164px; }
  .ticket :deep(.holyy-lesson-card) { padding: 12px; }
  .ticket :deep(.holyy-lesson-meta) { flex-wrap: wrap; gap: 8px; padding-right: 12px; }
  .finish { left: 62px; bottom: 46px; transform: none; }
}
@media (prefers-reduced-motion: reduce), print {
  .ticket { opacity: 1; transform: none; }
  .bus { left: 50%; transform: translate(-50%, -50%) !important; }
}
</style>
