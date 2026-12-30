<script setup lang="ts">
defineProps<{ level: number }>()
</script>

<template>
  <div class="sky" :class="'sky-' + level" aria-hidden="true">
    <div class="sun"></div>
    <div class="stars"></div>
    <div v-for="i in 6" :key="i" class="mist" :style="{top: (i * 13 - 6) + '%', animationDelay: (-i * 17) + 's', animationDuration: (i % 2 ? 38 : 55) + 's'}">
      <svg viewBox="0 0 270 78">
        <path fill="#fff9df" d="M10 65Q4 49 34 48Q38 16 82 29C112-20 182 6 181 37Q218 27 225 52Q248 47 260 65Z"/>
        <path fill="none" stroke="#edb687" stroke-width="3" d="M42 65h189M16 74h67m90 0h79"/>
      </svg>
    </div>
    <svg class="land" viewBox="0 0 1440 390" preserveAspectRatio="none" stroke-linejoin="round">
      <path fill="var(--far)" d="M0 200L97 113l53 41 48-16 144 119 138-88 44 20L690 65l74 45 21-8 130 99 125-48 81 24 139-98 180 120v200H0Z"/>
      <path fill="#fff6dc" opacity=".84" d="M564 159l126-94 74 45 21-8 83 63-73-35-38 12-65-43-56 49 8-21Z"/>
      <path fill="var(--near)" d="M0 162Q88 168 240 295Q350 224 484 278Q591 330 760 243Q852 182 979 272Q1120 320 1190 208Q1300 119 1440 141V390H0Z"/>
      <g fill="var(--ink)">
        <g v-for="(x,i) in [1170,280,1320]" :key="x" :transform="'translate('+x+' '+[291,350,271][i]+') scale('+[.93,.58,.49][i]+')'">
          <path d="M-38 3v-121h76V3M-86-32Q-44-36 0-72q44 36 86 40l-17 11H-69ZM-70-79Q-29-88 0-120q29 32 70 41l-16 10H-54ZM-55-127Q-17-135 0-164q17 29 55 37l-9 9H-46Z"/>
          <path stroke="var(--ink)" stroke-width="5" d="M0-156v-26"/>
          <path fill="#ffe798" d="M-21-59h8v12h-8Zm17 0h8v12h-8Zm17 0h8v12h-8Zm-17-48h8v12h-8Z"/>
        </g>
        <path d="M0 241Q140 255 236 322Q376 295 483 348T895 340Q1004 315 1103 260Q1252 283 1440 208V390H0Z"/>
        <path v-for="x in [20,76,174,386,962,1030,1261,1380]" :key="x" :transform="'translate('+x+' '+(235+100*Math.sin(x/460))+')'" d="M0 0l28 52-16-5 26 40-15-4 26 45h-98l26-45-15 4 26-40-16 5Z"/>
      </g>
      <path fill="var(--near)" d="M0 329Q127 310 275 365T766 369Q1247 356 1440 290V390H0Z"/>
    </svg>
  </div>
</template>

<style scoped>
.sky {
  --top:#62c8ec; --bottom:#fff4c4; --far:#a3d6bf; --near:#54afa0; --ink:#236469;
  position:absolute; inset:0; overflow:hidden; pointer-events:none;
  background:linear-gradient(var(--top), var(--bottom) 80%);
}
.sky-2 { --top:#66bbdf; --bottom:#ffcdac; --far:#da9d9c; --near:#ae7085; --ink:#604764 }
.sky-3 { --top:#9269bc; --bottom:#ffbd75; --far:#c07788; --near:#754875; --ink:#392d54 }
.sky-4 { --top:#14274c; --bottom:#6394ca; --far:#5664a3; --near:#354379; --ink:#172748 }
.sun { position:absolute; top:15%; right:12%; width:min(17%,21vh); aspect-ratio:1; border-radius:50%; background:#fff4ad; box-shadow:0 0 0 9px #fff8ce5e,0 0 0 24px #fff8ce30,0 0 60px #ffeca2 }
.sky-4 .sun { background:#fffbea }
.sky-4 .stars,.sky-3 .stars { position:absolute; inset:0; background:radial-gradient(1.8px 1.8px at 23% 30%,#fff,transparent) 0 0/135px 98px,radial-gradient(2px 2px at 55% 74%,#ffe9b4,transparent) 0 0/213px 178px }
.land { position:absolute; bottom:-1px; width:100%; height:42% }
.mist { position:absolute; width:26%; left:100%; animation:drift linear infinite; opacity:.7 }
.mist:nth-child(even) { width:18%; opacity:.46 }
.sky-4 .mist { opacity:.18 }
@keyframes drift { to { transform:translateX(-800%) } }
@media (prefers-reduced-motion: reduce) { .mist { animation-play-state:paused } }
</style>
