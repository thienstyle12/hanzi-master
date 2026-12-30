<script setup lang="ts">
import FlightSky from './flight/FlightSky.vue'
import HolyyPlane from './flight/HolyyPlane.vue'
defineProps<{ scene: 'fishing' | 'archery' | 'dungeon' | 'flight' | 'wheel' | 'skin' }>()
</script>

<template>
  <div class="landscape" :class="scene" aria-hidden="true">
    <FlightSky :level="scene === 'skin' ? 4 : scene === 'archery' ? 2 : scene === 'wheel' ? 3 : 1" />
    <HolyyPlane v-if="scene === 'flight'" class="illustration plane" />
    <svg v-else class="illustration" viewBox="0 0 300 220" fill="#ffe497" stroke="#281720" stroke-width="5" stroke-linecap="round" stroke-linejoin="round">
      <g v-if="scene === 'fishing'">
        <path fill="#754128" d="M181 163Q122 20 26 63Q130 9 193 160Z"/>
        <path fill="none" stroke-width="2.5" d="M26 63Q14 97 32 137"/>
        <path fill="#fd5936" d="M23 113q10-9 14 5t-9 14Z"/>
        <path fill="#276c73" d="M143 164q-8-69 54-68t55 71Z"/>
        <image href="/holyy-head.svg" x="115" y="24" width="171" height="137" transform="rotate(-10 200 88)"/>
        <path d="M151 46Q164 4 215 24l22 24Z"/>
        <path d="M129 63Q188 16 254 51Q197 45 129 63Z" fill="#ffb63c"/>
        <path d="M169 148q-34 3-20-19t31 4Z" fill="#fc8246"/>
        <path d="M95 143q85 26 188 1l-30 39H127Z" fill="#bd5a33"/>
        <path d="M115 157q67 14 151 1" fill="none" stroke="#ffd569" stroke-width="7"/>
        <path d="M205 154v24" stroke="#432b23" stroke-width="11"/>
        <path d="M109 182q51 9 91 3t78 0M144 199h95" stroke="#eaffff" fill="none"/>
        <g transform="rotate(28 70 155)">
          <path fill="#ff6639" d="M28 155q34-54 83-3l24-17-3 43-23-18q-38 38-81-5Z"/>
          <path d="M58 138q-8 15 1 32m29-29q-6 11 1 23" fill="none" stroke="#fff4d9" stroke-width="10"/>
          <circle cx="43" cy="153" r="3" fill="#281720"/>
        </g>
      </g>
      <g v-else-if="scene === 'archery'">
        <path d="M237 144l-25 46m33-48 24 47" stroke-width="9"/>
        <circle cx="243" cy="110" r="49" fill="#fff3d3"/>
        <circle cx="243" cy="110" r="34" fill="#f55232"/>
        <circle cx="243" cy="110" r="20" fill="#fff7de"/>
        <circle cx="243" cy="110" r="8" fill="#ffc235"/>
        <path d="M33 197l31-98h57l29 96Z" fill="#1e8f80"/>
        <path d="M66 128l50 66M41 150h87" stroke="#fed18d" stroke-width="10"/>
        <image href="/holyy-head.svg" x="6" y="7" width="163" height="135"/>
        <path d="M160 46q81 57 3 138 54-79-3-138Z" fill="#fe942c"/>
        <path d="M160 46l-53 64 56 74" fill="none" stroke-width="3"/>
        <path d="M91 110H221M89 110l-13-10m13 10-14 9"/>
        <path d="M218 100l17 10-17 10Z" fill="#9ad6db"/>
        <path d="M163 135l-43 15m-31-15 17-21" stroke-width="18"/>
        <path d="M163 135l-43 15m-31-15 17-21" stroke="#fa884a" stroke-width="10"/>
        <circle cx="171" cy="131" r="13" fill="#fff2ca"/>
      </g>
      <g v-else-if="scene === 'dungeon'">
        <path d="M27 183V80Q40 1 142 11q113-3 125 77v98Z" fill="#80978a"/>
        <path d="M65 178V93Q80 40 146 45q75-3 83 53v80" fill="#224e46"/>
        <path d="M31 88h33m162 10h39M64 28l23 29m119 3 26-28M126 11l9 38h27l9-38Z" fill="#b1c4a4"/>
        <path d="M140 24l8-9 9 9-9 11Z" fill="#ffbf3e"/>
        <path d="M80 203l26-84h85l30 83Z" fill="#389e76"/>
        <image href="/holyy-head.svg" x="57" y="43" width="185" height="148"/>
        <path d="M89 86q16-56 54-36 47-18 60 36Z" fill="#bc6930"/>
        <path d="M64 90q73-26 169-1-81 17-169 1Z" fill="#ec9637"/>
        <rect x="135" y="64" width="24" height="20" rx="3"/>
        <g transform="rotate(-32 57 140)">
          <path d="M48 171V80l12-26 12 26v91Z" fill="#ebf9ff"/>
          <path d="M60 87v76" stroke="#8ac6d1"/>
          <path d="M52 170v36h16v-36M32 154h56v18H32Z" fill="#ffba42"/>
        </g>
        <circle cx="225" cy="161" r="41" fill="#ffac30"/>
        <circle cx="225" cy="161" r="31" fill="#fff4cc"/>
        <path d="M241 138l-7 31-25 15 6-31Z" fill="#ea472a"/>
        <path d="M215 153l19 16-25 15Z" fill="#80cfce"/>
      </g>
      <g v-else-if="scene === 'wheel'" transform="translate(155 109)">
        <path d="M-67 95l38-76h58l38 76Z" fill="#d53624"/>
        <circle r="92" fill="#ffad32"/>
        <circle r="79" fill="#fff3c0"/>
        <path v-for="i in 8" :key="i" :transform="'rotate('+45*i+')'" d="M0 0L-30-73A79 79 0 0 1 30-73Z"
          :fill="['#f7573d','#ffdb73','#36bead','#fff4c9'][i%4]" stroke-width="3"/>
        <circle v-for="i in 16" :key="'dot'+i" :transform="'rotate('+22.5*i+')'" cy="-85" r="3.5" stroke="none" fill="#fff7c3"/>
        <circle r="39" fill="#ffdc79"/>
        <image href="/holyy-head.svg" x="-37" y="-30" width="77" height="62"/>
        <path d="M-17-104h34L0-69Z" fill="#ff5034"/>
        <path d="M-112-60v18m-9-9h18M109 29v18m-9-9h18" stroke="#fff4c9"/>
      </g>
      <g v-else>
        <g v-for="(tilt,i) in [-23,23,0]" :key="tilt" :transform="'translate('+[81,219,150][i]+' '+[131,131,105][i]+') rotate('+tilt+')'">
          <rect x="-56" y="-78" width="112" height="156" rx="12" :fill="['#8ce3d5','#b4a5ff','#ffbb39'][i]"/>
          <rect x="-48" y="-69" width="96" height="138" rx="7" fill="#fff5de" stroke-width="3"/>
          <path d="M-35 48l15-57h40l15 57Z" :fill="['#168788','#775cac','#d83725'][i]"/>
          <image href="/holyy-head.svg" x="-51" y="-45" width="105" height="87"/>
          <path v-if="i===0" d="M-35-27l24-37L31-30Z" fill="#349b92"/>
          <path v-if="i===1" d="M-27-25L9-61 34-26Z" fill="#8c72e2"/>
          <path v-if="i===2" d="M-25-26l-6-27 19 11L0-62l12 20 20-11-7 27Z" fill="#ffbc20"/>
          <path d="M-17 50L0 37l17 13-17 13Z" fill="#ffc538"/>
        </g>
      </g>
    </svg>
  </div>
</template>

<style scoped>
.landscape { position:absolute; inset:0; pointer-events:none; overflow:hidden }
.fishing::before { content:""; position:absolute; inset:66% 0 0; z-index:1; background:linear-gradient(#7ddbdc,#30a3b8); border-top:4px solid #bff7e6 }
.dungeon :deep(.sky) { --top:#79c5a2; --bottom:#ecf09b; --near:#4e9972; --ink:#25574e }
.illustration { position:absolute; right:2%; width:52%; height:93%; top:4%; z-index:1; transition:scale .25s; filter:drop-shadow(0 4px #28172030) }
.plane { width:40%; right:6%; transform:rotate(-6deg) }
.group:hover .illustration { scale:1.045 }
@container (max-width: 410px) { .illustration { top:27%; height:72%; right:0 } }
</style>
