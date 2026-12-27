<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref } from 'vue'
import FishArtwork from './FishArtwork.vue'
import { advanceStroke, startStroke } from '../utils/swimMotion'

const props = defineProps<{
  fish: readonly {
    code: string; size: number; durationSec: number; delaySec: number; topPct: number
    direction: 'ltr' | 'rtl'; tiltDeg: number; opacity: number
  }[]
  biteSpot?: { x: number; y: number }
}>()

// Coordinates here are in the same 420 × 525 space as the rod and line.
const school = props.fish.map((fish, i) => {
  const dir = fish.direction === 'ltr' ? 1 : -1
  const size = fish.size * 1.62
  const lane = 29 + 358 * Math.abs(fish.delaySec / fish.durationSec)
  return { motion: startStroke(fish.code, i, dir), x: dir === 1 ? lane : 420 - lane, dir,
    y: fish.topPct * 5.25 + 13, size, speed: 780 / fish.durationSec }
})
const positions = ref(school.map(f => ({ x: f.x, y: f.y, facing: f.dir, beat: f.motion.beat, pitch: 0 })))
const reduced = matchMedia('(prefers-reduced-motion: reduce)')
// Fade only swimmers passing behind the hook and the silhouette extending to its right.
function swimmerOpacity(x: number, y: number, i: number) {
  const normal = Math.min(1, props.fish[i].opacity + .07)
  const spot = props.biteSpot
  if (!spot) return normal
  const dx = Math.max(0, Math.abs(x - spot.x - 32) - 32)
  const distance = Math.hypot(dx, y - spot.y - 9) - school[i].size * .35
  return normal * Math.min(1, Math.max(.08, (distance - 10) / 34))
}

let frame = 0
let last = 0
function update(now: number) {
  const dt = Math.min(.05, (now-last)/1000)
  last = now
  positions.value = school.map((f, i) => {
    const fish = props.fish[i]
    if (reduced.matches) return { x: f.x, y: f.y, facing: f.dir, beat: 0, pitch: 0 }
    const edge = f.size*.48 + 7
    const { motion } = f
    const wave = motion.depth * .63 + i*2.38
    const targetY = fish.topPct * 5.25 + 13 + Math.sin(wave) * 15
    const pitch = Math.cos(wave)*10 + fish.tiltDeg
    if (f.x < edge) f.dir = 1
    if (f.x > 420-edge) f.dir = -1
    const facing = advanceStroke(motion, dt, f.dir, pitch, .91 + .21*Math.sin(wave))
    f.x += facing * f.speed * motion.thrust * dt
    f.y += (targetY - f.y) * (1 - Math.exp(-dt*1.1))
    return { x: f.x, y: f.y, facing, beat: motion.beat, pitch: motion.pitch }
  })
  frame = requestAnimationFrame(update)
}
onMounted(() => { last = performance.now(); frame = requestAnimationFrame(update) })
onBeforeUnmount(() => cancelAnimationFrame(frame))
</script>

<template>
  <div v-for="(p,i) in positions" :key="fish[i].code" class="swimmer" aria-hidden="true" :style="{
    left: p.x / 4.2 + '%', top: p.y / 5.25 + '%', width: school[i].size / 4.2 + '%',
    opacity: swimmerOpacity(p.x, p.y, i),
    transform: 'translate(-50%, -50%) rotate(' + p.pitch*p.facing + 'deg)',
  }">
    <FishArtwork :code="fish[i].code" :beat="p.beat" :facing="p.facing" class="w-full h-full" />
  </div>
</template>

<style scoped>
.swimmer { position: absolute; aspect-ratio: 1; transition: opacity .25s; }
</style>
