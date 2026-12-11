<script setup lang="ts">
withDefaults(
  defineProps<{
    size?: number
    badge?: boolean
  }>(),
  {
    size: 40,
    badge: false,
  },
)
const uid = `fox-${Math.random().toString(36).slice(2, 8)}`
</script>

<template>
  <span
    :class="
      badge
        ? 'inline-flex items-center justify-center rounded-2xl bg-gradient-to-br from-rose-50 via-amber-50 to-white p-1.5 ring-1 ring-rose-200/80 shadow-xs'
        : 'inline-flex items-center justify-center'
    "
  >
    <svg
      :width="size"
      :height="size"
      viewBox="0 0 64 64"
      xmlns="http://www.w3.org/2000/svg"
      role="img"
      aria-label="Holyy — Biểu tượng hồ ly"
      class="shrink-0 drop-shadow-xs"
    >
      <defs>
        <linearGradient :id="`${uid}-fur`" x1="0.15" y1="0" x2="0.85" y2="1">
          <stop offset="0%" stop-color="#FF9E3D" />
          <stop offset="55%" stop-color="#E5500F" />
          <stop offset="100%" stop-color="#B9350B" />
        </linearGradient>
        <linearGradient :id="`${uid}-cream`" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stop-color="#FFFDF8" />
          <stop offset="100%" stop-color="#FFEAD2" />
        </linearGradient>
      </defs>

      <!-- Outer ears & sleek fox head -->
      <path
        d="M8 7 L24.5 17.5 Q32 15 39.5 17.5 L56 7 L58.5 33.5 Q58 46.5 32 58.5 Q6 46.5 5.5 33.5 Z"
        :fill="`url(#${uid}-fur)`"
      />
      <!-- Dark obsidian ear tips / inner ears -->
      <path d="M11.5 13 L21.5 19.5 L13.5 27.5 Z" fill="#2A1710" />
      <path d="M52.5 13 L42.5 19.5 L50.5 27.5 Z" fill="#2A1710" />
      <path d="M13 15 L19 19 L14 23.5 Z" fill="#FFD166" opacity="0.35" />
      <path d="M51 15 L45 19 L50 23.5 Z" fill="#FFD166" opacity="0.35" />

      <!-- Soft cream cheek fur -->
      <path
        d="M5.6 33.5 Q18.5 35.5 32 45.5 Q45.5 35.5 58.4 33.5 Q57.8 46.5 32 58.5 Q6.2 46.5 5.6 33.5 Z"
        :fill="`url(#${uid}-cream)`"
      />

      <!-- Golden forehead spirit mark -->
      <path d="M32 18 L35.5 24 L32 29.5 L28.5 24 Z" fill="#FFD166" />
      <path d="M32 20.5 L33.8 24 L32 26.8 L30.2 24 Z" fill="#FFF7E2" opacity="0.8" />

      <!-- Expressive clever fox eyes -->
      <path d="M15.5 29.5 Q21.5 25.8 26.5 30.8 Q21 33.5 15.5 29.5 Z" fill="#2A1710" />
      <path d="M48.5 29.5 Q42.5 25.8 37.5 30.8 Q43 33.5 48.5 29.5 Z" fill="#2A1710" />
      <circle cx="22.8" cy="29.4" r="1.1" fill="#FFFDF8" />
      <circle cx="41.2" cy="29.4" r="1.1" fill="#FFFDF8" />

      <!-- Cute warm blush & dark button nose -->
      <ellipse cx="16.5" cy="38.5" rx="3.2" ry="1.7" fill="#FF8A3A" opacity="0.35" />
      <ellipse cx="47.5" cy="38.5" rx="3.2" ry="1.7" fill="#FF8A3A" opacity="0.35" />
      <path d="M29 50.5 Q32 48.5 35 50.5 Q34 54.2 32 54.8 Q30 54.2 29 50.5 Z" fill="#2A1710" />
      <ellipse cx="31.3" cy="50.6" rx="1.1" ry="0.6" fill="#FFFDF8" opacity="0.5" />
    </svg>
  </span>
</template>
