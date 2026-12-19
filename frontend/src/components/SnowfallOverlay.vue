<script setup lang="ts">
interface Flake {
  id: number
  leftPct: number
  size: number
  durationSec: number
  delaySec: number
  opacity: number
  driftPx: number
  spinDeg: number
  detailed: boolean
}

// Sparse, crisp diagonal snowfall — 100% pure white SVG snowflakes (immune to dark-mode bg-white overrides)
const FLAKES: Flake[] = [
  { id: 1, leftPct: 2, size: 11, durationSec: 12.5, delaySec: -2, opacity: 0.85, driftPx: 170, spinDeg: 180, detailed: false },
  { id: 2, leftPct: 8, size: 15, durationSec: 15.5, delaySec: -7, opacity: 0.82, driftPx: 205, spinDeg: 220, detailed: true },
  { id: 3, leftPct: 14, size: 9, durationSec: 11, delaySec: -4, opacity: 0.88, driftPx: 145, spinDeg: -160, detailed: false },
  { id: 4, leftPct: 19, size: 13, durationSec: 14.2, delaySec: -10, opacity: 0.78, driftPx: 185, spinDeg: -180, detailed: true },
  { id: 5, leftPct: 25, size: 10, durationSec: 12, delaySec: -1, opacity: 0.84, driftPx: 160, spinDeg: 190, detailed: false },
  { id: 6, leftPct: 30, size: 16, durationSec: 16.8, delaySec: -12, opacity: 0.76, driftPx: 220, spinDeg: 260, detailed: true },
  { id: 7, leftPct: 36, size: 11, durationSec: 13.4, delaySec: -5.5, opacity: 0.88, driftPx: 175, spinDeg: -200, detailed: false },
  { id: 8, leftPct: 42, size: 13, durationSec: 14.8, delaySec: -8.5, opacity: 0.82, driftPx: 195, spinDeg: 210, detailed: true },
  { id: 9, leftPct: 48, size: 14, durationSec: 11.8, delaySec: -3, opacity: 0.86, driftPx: 150, spinDeg: -210, detailed: true },
  { id: 10, leftPct: 54, size: 10, durationSec: 13.8, delaySec: -11, opacity: 0.84, driftPx: 180, spinDeg: 170, detailed: false },
  { id: 11, leftPct: 60, size: 9, durationSec: 12.2, delaySec: -6, opacity: 0.86, driftPx: 162, spinDeg: -185, detailed: false },
  { id: 12, leftPct: 66, size: 16, durationSec: 16.4, delaySec: -13.5, opacity: 0.8, driftPx: 215, spinDeg: 240, detailed: true },
  { id: 13, leftPct: 72, size: 10, durationSec: 11.4, delaySec: -2.2, opacity: 0.9, driftPx: 155, spinDeg: 205, detailed: false },
  { id: 14, leftPct: 78, size: 13, durationSec: 14.6, delaySec: -9.2, opacity: 0.8, driftPx: 192, spinDeg: -195, detailed: true },
  { id: 15, leftPct: 84, size: 9.5, durationSec: 11.9, delaySec: -4.8, opacity: 0.88, driftPx: 160, spinDeg: 180, detailed: false },
  { id: 16, leftPct: 90, size: 15, durationSec: 15.2, delaySec: -14, opacity: 0.78, driftPx: 200, spinDeg: 200, detailed: true },
  { id: 17, leftPct: -5, size: 12, durationSec: 13.1, delaySec: -6.8, opacity: 0.84, driftPx: 188, spinDeg: -220, detailed: false },
  { id: 18, leftPct: 11, size: 8.5, durationSec: 10.9, delaySec: -9.5, opacity: 0.82, driftPx: 142, spinDeg: 165, detailed: false },
  { id: 19, leftPct: 22, size: 14, durationSec: 14.9, delaySec: -0.6, opacity: 0.8, driftPx: 190, spinDeg: -240, detailed: true },
  { id: 20, leftPct: 38, size: 9.5, durationSec: 12.6, delaySec: -11.6, opacity: 0.88, driftPx: 168, spinDeg: 195, detailed: false },
  { id: 21, leftPct: 51, size: 12, durationSec: 14, delaySec: -3.7, opacity: 0.8, driftPx: 176, spinDeg: -175, detailed: false },
  { id: 22, leftPct: 63, size: 13, durationSec: 11.2, delaySec: -7.9, opacity: 0.85, driftPx: 148, spinDeg: 185, detailed: true },
  { id: 23, leftPct: 75, size: 11, durationSec: 15.8, delaySec: -1.8, opacity: 0.78, driftPx: 202, spinDeg: -210, detailed: false },
  { id: 24, leftPct: 87, size: 10, durationSec: 12.9, delaySec: -10.3, opacity: 0.86, driftPx: 172, spinDeg: 190, detailed: false },
  { id: 25, leftPct: -1, size: 14, durationSec: 15.6, delaySec: -5.1, opacity: 0.78, driftPx: 198, spinDeg: -220, detailed: true },
  { id: 26, leftPct: 45, size: 10.5, durationSec: 13.4, delaySec: -13, opacity: 0.86, driftPx: 175, spinDeg: 175, detailed: false },
  { id: 27, leftPct: 57, size: 9, durationSec: 11.7, delaySec: -8.2, opacity: 0.88, driftPx: 152, spinDeg: -195, detailed: false },
  { id: 28, leftPct: 95, size: 11.5, durationSec: 14.3, delaySec: -3.4, opacity: 0.8, driftPx: 186, spinDeg: 215, detailed: false },
]
</script>

<template>
  <div
    class="pointer-events-none fixed inset-0 z-40 overflow-hidden select-none"
    aria-hidden="true"
  >
    <div
      v-for="flake in FLAKES"
      :key="flake.id"
      class="snow-flake absolute -top-6"
      :style="{
        left: `${flake.leftPct}%`,
        width: `${flake.size}px`,
        height: `${flake.size}px`,
        opacity: flake.opacity,
        animationDuration: `${flake.durationSec}s`,
        animationDelay: `${flake.delaySec}s`,
        '--drift-x': `${flake.driftPx}px`,
        '--spin-deg': `${flake.spinDeg}deg`,
      }"
    >
      <svg
        v-if="flake.detailed"
        viewBox="0 0 24 24"
        class="w-full h-full drop-shadow-[0_0_5px_rgba(255,255,255,0.92)]"
        fill="none"
        stroke="#FFFFFF"
        stroke-width="1.8"
        stroke-linecap="round"
        stroke-linejoin="round"
      >
        <line x1="12" y1="2" x2="12" y2="22" />
        <line x1="2" y1="12" x2="22" y2="12" />
        <line x1="4.9" y1="4.9" x2="19.1" y2="19.1" />
        <line x1="19.1" y1="4.9" x2="4.9" y2="19.1" />
        <path d="M9.5 4.8 L12 7.2 L14.5 4.8 M9.5 19.2 L12 16.8 L14.5 19.2 M4.8 9.5 L7.2 12 L4.8 14.5 M19.2 9.5 L16.8 12 L19.2 14.5" />
      </svg>
      <svg
        v-else
        viewBox="0 0 24 24"
        class="w-full h-full drop-shadow-[0_0_4px_rgba(255,255,255,0.9)]"
        fill="none"
        stroke="#FFFFFF"
        stroke-width="2"
        stroke-linecap="round"
      >
        <line x1="12" y1="3" x2="12" y2="21" />
        <line x1="4.2" y1="7.5" x2="19.8" y2="16.5" />
        <line x1="19.8" y1="7.5" x2="4.2" y2="16.5" />
        <circle cx="12" cy="12" r="1.8" fill="#FFFFFF" stroke="none" />
      </svg>
    </div>
  </div>
</template>

<style scoped>
@keyframes snowDiagonalFall {
  0% {
    transform: translate3d(0, -24px, 0) rotate(0deg);
  }
  100% {
    transform: translate3d(var(--drift-x, 175px), 108vh, 0) rotate(var(--spin-deg, 180deg));
  }
}

.snow-flake {
  animation-name: snowDiagonalFall;
  animation-timing-function: linear;
  animation-iteration-count: infinite;
  will-change: transform;
}
</style>
