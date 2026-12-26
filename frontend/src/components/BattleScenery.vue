<script setup lang="ts">
import type { DungeonHskLevel } from '../api/dungeon'
defineProps<{ level: DungeonHskLevel }>()
</script>

<template>
  <div class="backdrop" aria-hidden="true">
    <svg viewBox="0 0 1000 660" preserveAspectRatio="none">
      <template v-if="level==='HSK1'">
        <!-- Ridge line, shattered arches and a grove framing the stone circle. -->
        <path fill="#d4b774" opacity=".16" d="M0 345L155 152L206 201L277 174L434 305L612 295L804 149L850 191L939 174L1000 281V444H0Z"/>
        <path fill="#152e2a" opacity=".6" d="M0 187L80 256L174 223L275 294L320 267L442 336L630 326L795 224L844 261L1000 162V630H0Z"/>
        <g v-for="side in [0,1]" :key="side" :transform="side ? 'translate(1000 32) scale(-1 1)' : undefined">
          <g fill="#242c2c" stroke="#171e21" stroke-width="4">
            <path d="M76 417L106 168L178 164L173 202L137 220L140 401Z"/>
            <path d="M82 212L88 162L165 136L200 151L177 199Z"/>
            <path d="M127 163L137 105L206 71L263 73L241 114L204 115L180 146Z"/>
            <path d="M209 69L201 45L272 34L268 102L230 94Z"/>
            <path d="M92 267L140 262M85 320L139 321M124 205L118 231L126 248" fill="none"/>
          </g>
          <path d="M143 109L205 77L249 78L207 85L161 113ZM180 204L140 218L142 246L136 214Z" fill="#d1ae65" opacity=".5"/>
          <path v-for="(x,i) in [12,52,118,190,260,300]" :key="x"
            :transform="'translate('+x+' '+(325+i*18)+') scale('+(2-i*.22)+')'" fill="#112322"
            d="M0 -95L-21 -40L-11 -43L-30 -12L-18 -15L-46 20L-5 17L-2 47L5 47L5 16L44 20L21 -15L31 -11L14 -45L23 -42Z"/>
        </g>
      </template>
      <template v-else-if="level==='HSK2'">
        <path fill="#120f23" d="M0 0H1000V388L928 236L902 252L880 126L824 71L771 201L733 89L670 63L649 102L639 46L506 23L320 75L294 155L272 95L219 201L197 180L36 337L0 500Z"/>
        <path fill="#352045" d="M0 238L142 170L270 332L372 345L447 456L737 317L832 177L923 241L1000 165V660H0Z"/>
        <g v-for="(x,i) in [154,52,238,906,823,972,737]" :key="x"
          :transform="'translate('+x+' '+(420+(i%3)*55)+') rotate('+(i%2?16:-23)+') scale('+(1.45-(i%3)*.28)+')'">
          <path d="M-33 0L-39 -156L0 -219L39 -156L25 0Z" fill="#6f469c" stroke="#1f192f" stroke-width="6"/>
          <path d="M-35 -155L0 -212L-7 -138L12 0L-25 -12Z" fill="#bf8dfe"/>
          <path d="M-35 -155L0 -212L-7 -138Z" fill="#f1cafc"/>
          <path d="M-2 -136L35 -155L22 0Z" fill="#4e307c"/>
        </g>
      </template>
      <template v-else>
        <path d="M0 0H1000V46Q911 64 783 41T515 48T244 47T0 49Z" fill="#8af6e0" opacity=".18"/>
        <path d="M161 0L330 0L19 625H0ZM410 0H480L209 535ZM701 0H809L452 536ZM909 0H1000L792 450Z" fill="#b5f3da" opacity=".09"/>
        <path fill="#174056" d="M0 193L72 205L91 267L221 291L271 356L556 473L772 315L860 304L927 224L1000 219V630H0Z"/>
        <g v-for="(x,i) in [60,150,251,810,902,976]" :key="x"
          :transform="'translate('+x+' '+(407+(i%3)*35)+') rotate('+(i%2?16:-12)+') scale('+(1.2-i%3*.24)+')'">
          <path d="M0 45L5 -132M6 -32L-43 -78L-46 -117M3 -62L39 -104L36 -153M4 -94L-13 -113L-11 -160M34 -119L57 -143"
            fill="none" :stroke="i%2?'#3b8892':'#c46672'" stroke-linecap="round" stroke-width="14"/>
        </g>
      </template>
      <path fill="#121524" opacity=".86" d="M0 318L141 382L168 374L302 416L503 449L615 439L836 357L880 378L1000 315V670H0Z"/>
      <path fill="#0e0d19" d="M0 438L61 415L120 473L216 467L297 526L512 540L659 534L802 446L873 456L921 419L1000 446V660H0Z"/>
    </svg>
    <div class="motes">
      <i v-for="n in 29" :key="n" :style="{left:(n*37%100)+'%',top:(n*23%85+9)+'%',animationDelay:-n*.71+'s'}" />
    </div>
  </div>
</template>

<style scoped>
.backdrop {position:fixed;inset:0;pointer-events:none;z-index:-1;overflow:hidden}
.backdrop::after {content:'';position:absolute;inset:0;background:radial-gradient(ellipse at 50% 35%,transparent 23%,#0b091357 76%,#060713af)}
svg {width:100%;height:100%;position:absolute;opacity:.76}
i {position:absolute;width:4px;height:4px;background:var(--spark);box-shadow:0 0 8px 2px var(--spark);border-radius:50%}
@media (prefers-reduced-motion:no-preference){
  i {animation:float-up 5s ease-in-out infinite}
  @keyframes float-up {0%,100%{opacity:0}50%{opacity:.8}to{transform:translate(-22px,-95px)}}
}
</style>
