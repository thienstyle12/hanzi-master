<script setup lang="ts">
defineProps<{ tier: number; opened: boolean; ready: boolean }>()
</script>

<template>
  <svg viewBox="0 0 120 106" aria-hidden="true" :class="['chest', 'tier-' + tier, { ready, opened }]"
    fill="var(--wood)" stroke="#291710" stroke-width="4" stroke-linejoin="round" stroke-linecap="round">
    <ellipse cx="60" cy="95" rx="45" ry="6" fill="#281414" opacity=".18" stroke="none"/>
    <path d="M17 49H103L99 88Q98 94 92 94H28Q22 94 21 88Z" />
    <path d="M21 72Q58 87 99 66L97 90H24Z" fill="#341426" opacity=".26" stroke="none"/>
    <path d="M23 68H97" opacity=".45" stroke-width="2"/>
    <path d="M19 48H32L35 86H85L88 48H101L98 91Q98 94 92 94H28Q22 94 22 91Z" fill="var(--trim)" stroke-width="3"/>
    <g class="lid">
      <path d="M17 52V41Q17 21 36 21H84Q103 21 103 41V52Z" />
      <path d="M24 41Q24 28 39 28H82" fill="none" stroke="#fff6d2" opacity=".7"/>
      <path d="M33 49Q33 27 43 21H32Q21 24 20 49ZM87 49Q87 27 77 21H88Q99 24 100 49Z" fill="var(--trim)" stroke-width="3"/>
      <path d="M14 45H106V56H14Z" fill="var(--trim)"/>
      <path d="M20 48H99" stroke="#fff1be" stroke-width="2"/>
      <path v-if="opened" d="M19 48Q60 38 101 48L99 62H21Z" fill="#603530"/>
    </g>
    <g v-if="opened" fill="#ffca3c" stroke-width="3">
      <circle cx="37" cy="49" r="10"/><circle cx="57" cy="46" r="12"/><circle cx="81" cy="49" r="10"/>
      <path d="M16 51H104V60H16Z" fill="var(--trim)"/>
    </g>
    <g stroke-width="3">
      <path d="M42 53L40 35L54 43Q60 41 66 43L80 35L78 53L83 59L77 60L79 65L60 74L41 65L43 60L37 59Z" fill="#ff833b"/>
      <path d="M43 56Q51 54 60 61Q69 54 77 56L73 60L76 64L60 71L44 64L47 60Z" fill="#fff1cf" stroke="none"/>
      <path d="M48 52L54 54M72 52L66 54M58 61H62L60 63Z" fill="#291710"/>
      <path v-if="tier === 7" d="M46 30L42 13L53 19L60 7L67 19L78 13L74 30Z" fill="#ffce47"/>
      <path v-else-if="tier > 1" d="M60 13L70 23L60 33L50 23Z" fill="var(--trim)"/>
    </g>
    <path v-if="ready" class="glint" d="M13 9L16 20L25 23L16 26L13 37L10 26L1 23L10 20ZM107 6L110 14L118 17L110 20L107 28L104 20L96 17L104 14Z"
      fill="#fff8bb" stroke="#f69715" stroke-width="2"/>
    <g v-if="opened">
      <circle cx="94" cy="81" r="15" fill="#189964" stroke-width="3"/>
      <path d="M87 81L92 86L102 76" stroke="white" fill="none"/>
    </g>
  </svg>
</template>

<style scoped>
.chest { --wood: #c76c3a; --trim: #ffbf63; width: min(100%, 100px); overflow: visible; }
.tier-3 { --wood: #27b59e; --trim: #b5f8e2; }
.tier-5 { --wood: #8662d9; --trim: #a5eaff; }
.tier-7 { --wood: #ee4936; --trim: #ffce47; }
.opened .lid { transform: translateY(-10px); }
.ready { filter: drop-shadow(0 0 6px #ffb52b99); }
@media (prefers-reduced-motion: no-preference) {
  .lid { transition: transform .32s ease-out; }
  .ready .glint { animation: glitter 1s ease-in-out infinite alternate; }
  @keyframes glitter { to { opacity: .3; transform: translateY(-4px); } }
}
</style>
