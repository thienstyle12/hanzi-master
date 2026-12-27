<template>
  <div class="festival" aria-hidden="true">
    <svg class="sky" viewBox="0 0 1440 900" preserveAspectRatio="none" stroke-linejoin="round" stroke-linecap="round">
      <defs>
        <linearGradient id="festivalSky" x2="0" y2="1">
          <stop stop-color="#66cacc"/><stop offset=".38" stop-color="#ffedb2"/><stop offset=".83" stop-color="#ffae70"/>
        </linearGradient>
        <linearGradient id="floorboards" x2="0" y2="1">
          <stop stop-color="#ffc077"/><stop offset="1" stop-color="#df7952"/>
        </linearGradient>
        <g id="swirl">
          <path fill="#fff6d6" d="M0 46H51Q55 20 83 27C99 -14 155 -12 162 19Q202 12 212 42H275Q292 42 292 49H0Z"/>
          <path d="M81 47Q78 32 94 33Q91 14 119 14Q145 16 132 32Q123 41 115 31M237 57H163M151 57H141" fill="none" stroke="#f6c983" stroke-width="5"/>
        </g>
        <g id="pavilion" fill="#c96547" stroke="#a04c39" stroke-width="3">
          <path d="M-40 0V-148H40V0Z"/>
          <path d="M-40 -111H40M-40 -57H40M-40 -4H40" stroke="#ffbc77" stroke-width="26" stroke-dasharray="9,9"/>
          <path d="M0 -216V-176M0 -190Q-34 -150 -66 -165Q-53 -144 -34 -144H34Q53 -144 66 -165Q35 -150 0 -190Z
            M-34 -113Q-51 -98 -74 -107Q-58 -87 -37 -87H37Q58 -87 74 -107Q51 -98 34 -113Z
            M-35 -54Q-59 -37 -82 -47Q-65 -26 -41 -26H41Q65 -26 82 -47Q59 -37 35 -54Z" fill="#695362"/>
          <circle cy="-206" r="6" fill="#ffe388"/>
        </g>
        <g id="rail">
          <path d="M-6 630H6V764H-6Z" fill="#bd4a32" stroke="#723127" stroke-width="4"/>
          <path d="M-5 638V737" stroke="#f89852" stroke-width="3"/>
        </g>
        <g id="post" stroke="#683328" stroke-width="5">
          <rect x="-15" y="609" width="30" height="144" rx="4" fill="#ca4933"/>
          <path d="M-7 615V737" stroke="#ff8e45"/>
          <path d="M-21 628V604H21V628ZM-22 728H22V761H-22Z" fill="#ffbd4d"/>
          <circle cy="588" r="19" fill="#ffbc37"/><path d="M-10 587Q-8 579 0 579" stroke="#fff7c8"/>
        </g>
      </defs>
      <rect width="1440" height="900" fill="url(#festivalSky)"/>
      <circle cx="1100" cy="326" r="145" fill="#fff7cb" opacity=".64"/>
      <circle cx="1100" cy="326" r="112" fill="#fff9d7"/>
      <use href="#swirl" transform="translate(38 254) scale(1.4)"/>
      <use href="#swirl" transform="translate(1200 302) scale(1.2)"/>
      <use href="#swirl" transform="translate(745 148) scale(.72)"/>
      <path d="M0 459Q112 398 230 485T502 447T825 493Q944 290 1103 445Q1232 555 1440 365V800H0Z" fill="#eea671"/>
      <path d="M0 542Q83 526 201 584Q274 327 382 509Q472 628 623 524Q893 367 958 532Q1163 599 1226 490Q1331 370 1440 500V800H0Z" fill="#d78260"/>
      <use href="#pavilion" transform="translate(1306 530) scale(.91)"/>
      <use href="#pavilion" transform="translate(132 540) scale(.61)"/>
      <path d="M0 536Q100 481 187 539Q249 548 280 592Q480 507 800 550Q1079 659 1203 531Q1328 468 1440 509V744H0Z" fill="#9e6861"/>
      <use href="#swirl" transform="translate(-60 512) scale(1.3)" opacity=".72"/>
      <use href="#swirl" transform="translate(1150 528)" opacity=".76"/>
      <path d="M0 591Q44 535 115 577Q171 552 219 614Q260 567 335 609L1150 627Q1183 550 1300 581Q1386 526 1440 556V766H0Z" fill="#549987" stroke="#367567" stroke-width="5"/>
      <path d="M0 614Q75 562 131 619Q198 607 224 654H1262Q1330 592 1382 612Q1416 580 1440 589V735H0Z" fill="#35766c"/>
      <g transform="translate(0 -91)">
      <use v-for="i in 30" :key="i" href="#rail" :x="i*48-24"/>
      <path d="M0 636H1440M0 719H1440" stroke="#642d24" stroke-width="31"/>
      <path d="M0 636H1440M0 719H1440" stroke="#bb402b" stroke-width="22"/>
      <path d="M0 628H1440M0 711H1440" stroke="#ff9552" stroke-width="6"/>
      <rect y="739" width="1440" height="260" fill="url(#floorboards)"/>
      <path d="M0 739H1440M0 776H1440M0 832H1440" stroke="#8b4028" stroke-width="5"/>
      <path d="M0 743H1440M0 780H1440M0 836H1440" stroke="#ffda8d" stroke-width="4"/>
      <path d="M240 741L200 774M1137 741L1177 774M60 781L0 830M420 782L389 829M1010 782L1041 829M1380 781L1440 830M269 838L207 900M1171 838L1233 900" stroke="#a55535" stroke-width="4"/>
      <path d="M38 762H117M314 811H349M1125 799H1255M1281 799H1296M81 874H180M1000 867H1080M1230 852H1382" stroke="#ab4b2a" stroke-width="6" opacity=".4"/>
      <path d="M0 920H1440" stroke="#8b4028" stroke-width="5"/>
      <path d="M0 924H1440" stroke="#ffda8d" stroke-width="4"/>
      <use v-for="i in 7" :key="'post'+i" href="#post" :x="i*232-208"/>
      </g>
    </svg>
    <svg v-for="side in ['left','right']" :key="side" :class="['lanterns', side]" viewBox="0 0 340 340" fill="none" stroke="#441f1d" stroke-width="5" stroke-linejoin="round" stroke-linecap="round">
      <defs>
        <g :id="'lamp-'+side">
          <path d="M0 0V77M-5 206L-7 254M5 206L7 254" stroke="#842b24" stroke-width="7"/>
          <path d="M0 215V262" stroke="#e52c22" stroke-width="9"/>
          <rect x="-26" y="65" width="52" height="143" rx="8" fill="#ffb735"/>
          <rect x="-55" y="78" width="110" height="116" rx="46" fill="#bf302b"/>
          <ellipse cy="136" rx="36" ry="57" fill="#ff5640" stroke="#96291d" stroke-width="3"/>
          <path d="M-42 111Q-39 98 -30 94" stroke="#ffba83" stroke-width="7"/>
          <path d="M0 100Q5 125 25 135Q5 142 0 170Q-6 143 -25 135Q-5 125 0 100" fill="#ffe17c" stroke="none"/>
          <circle cy="216" r="9" fill="#ffbf30" stroke-width="4"/>
        </g>
      </defs>
      <path d="M-9 84Q176 94 331 -15" stroke="#723127" stroke-width="6"/>
      <path d="M-10 54Q163 65 287 -13L-10 -12" fill="#9e2e29"/>
      <path d="M-10 27Q139 54 249 -12" stroke="#ff7452" stroke-width="16"/>
      <use :href="'#lamp-'+side" transform="translate(91 80) scale(.94)"/>
      <use :href="'#lamp-'+side" transform="translate(220 44) scale(.6)"/>
    </svg>
  </div>
</template>

<style scoped>
.festival, .sky { position: absolute; inset: 0; width: 100%; height: 100%; pointer-events: none; }
.lanterns { position: absolute; top: 0; width: min(24vw, 41vh); }
.left { left: 0; }
.right { right: 0; transform: scaleX(-1); }
@media (max-aspect-ratio: 1) { .sky { width: 160%; left: -30%; } .lanterns { width: 32vw; } .lanterns use:last-child { display: none; } }
</style>
