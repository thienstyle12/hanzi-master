<script setup lang="ts">
import { computed } from 'vue'

const props = withDefaults(defineProps<{ chapter: number; detail?: number }>(), { detail: 0 })
const colors = [
  ['#99c7ae', '#54967b', '#285e53'],
  ['#9bcad1', '#589ba5', '#276575'],
  ['#b9b9d5', '#858ab0', '#55557e'],
  ['#a4b8bb', '#648b91', '#365762'],
  ['#ffc791', '#d6855b', '#a44f3a'],
]
const palette = computed(() => colors[props.chapter % colors.length]!)
</script>

<template>
  <svg class="scene" viewBox="0 0 300 130" fill="none" aria-hidden="true">
    <g v-if="!detail" class="distance">
      <circle :cx="chapter % 2 ? 94 : 210" cy="55" r="38" fill="#ffb442"/>
      <path d="M18 106 98 31 144 76 196 57 282 110Z" :fill="palette[0]"/>
      <path d="m64 63 34-32 30 30-19-8-8 8-10-10Z" fill="#fff5df"/>
      <path d="m62 107 95-75 85 75Z" :fill="palette[1]"/>
      <path d="m125 57 32-25 31 28-24-8-9 9-12-10Z" fill="#fff5df"/>
      <g stroke="#a67254" stroke-width="2.3" stroke-linecap="round">
        <path d="M35 30q7-3 11 5 3-10 12-10m5-10q6-3 9 3 2-7 9-8"/>
      </g>
      <path d="M194 43h86q-1-10-16-10c-8-24-36-20-38 1q-23-5-32 9" fill="#fff7ea" stroke="#eac6a4" stroke-width="2"/>
    </g>
    <g v-if="detail !== 2">
      <path v-if="!detail" d="M6 113Q47 69 131 90T292 110Q160 126 6 113" :fill="palette[2]"/>
      <ellipse cx="151" cy="112" :rx="detail ? 90 : 141" ry="9" :fill="palette[0]" opacity=".6"/>
      <g v-if="detail === 3" stroke="#773f29" stroke-width="4" stroke-linejoin="round">
        <path d="M150 112V35m-8 77h16"/>
        <path d="M97 29h89l20 14-20 14H97Z" fill="#f68b3e"/>
        <path d="M199 63h-90L91 77l18 14h90Z" fill="#ffcb74"/>
        <path d="M128 43h43m-9-8 9 8-9 8m9 26h-44m9 8-9-8 9-8" stroke="#fff5de"/>
      </g>
      <g v-else-if="!detail && (chapter === 1 || chapter === 6)">
        <path d="M26 106Q125 89 274 106L234 119H75Z" fill="#6fbbc4"/>
        <path d="M146 90V39l40 51Z" fill="#fff3d7"/>
        <path d="M141 90V53l-30 37Z" fill="#f78241"/>
        <path d="M106 94h86l-16 12h-57Z" fill="#663a32"/>
        <path d="M79 107h28m76 3h38m-91 4h29" stroke="#fff4e5" stroke-width="3" stroke-linecap="round"/>
      </g>
      <g v-else-if="!detail && (chapter === 4 || chapter === 9)" stroke="#783825" stroke-width="2.5" stroke-linejoin="round">
        <path d="M107 110V70h86v40m-73-40V44h60v26" fill="#ffe2ab"/>
        <path d="M91 76q37-1 59-28 23 27 59 28zm14-30q24 0 45-24 22 24 45 24Z" fill="#b34f2a"/>
        <path d="M139 110V95a11 11 0 0 1 22 0v15" fill="#713d35"/>
      </g>
      <g v-else-if="!detail && (chapter === 3 || chapter === 8)">
        <path d="M99 110l42-59h48l34 59Z" fill="#fa873b"/>
        <path d="M99 110l42-59 42 59Z" fill="#ffd178"/>
        <path d="M121 110l20-33 20 33Z" fill="#773e30"/>
        <path d="M185 90l-35-49m-55 71 39-58" stroke="#784234" stroke-width="3"/>
      </g>
      <g v-for="(x, i) in (detail === 1 ? [106,148,188] : [43,75,232,258])" :key="x"
         :transform="'translate(' + x + ' 111) scale(' + (i % 2 ? .95 : .66) + ')'">
        <path d="M0 0V-20" stroke="#744833" stroke-width="6"/>
        <path d="M0-87 19-50H10L25-30H15L29-11H-29L-15-30H-25L-10-50H-19Z"
              :fill="i === 1 && detail ? '#f58b41' : palette[2]"/>
        <path d="M0-87 19-50H10L25-30H15L29-11H0Z" fill="white" opacity=".18"/>
      </g>
      <path v-if="!detail" d="M4 115Q92 98 142 114T298 111" stroke="#d79b57" stroke-width="4" stroke-linecap="round"/>
    </g>
    <g v-else class="distance">
      <path d="M100 80h107c-4-12-11-16-26-14-9-32-48-29-52-2-17-2-24 3-29 16Z"
            fill="#fff5d9" stroke="#ecc7a3" stroke-width="3"/>
      <path d="M147 35q9-3 13 7 5-12 14-12m10-11q8-1 11 5 2-8 10-9M85 64h21m73 31h48m-106 7h32"
            stroke="#c38b65" stroke-width="3" stroke-linecap="round"/>
    </g>
  </svg>
</template>

<style scoped>
.scene { overflow: visible; }
@media (prefers-reduced-motion: no-preference) {
  .distance { transform: translateY(calc(var(--drift, 0px) - 8px)); }
}
</style>
