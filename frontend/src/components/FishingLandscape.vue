<script setup lang="ts">
defineProps<{ zone: 'HSK1' | 'HSK2' | 'HSK3' | 'HSK4' }>()
</script>

<template>
  <g v-if="zone === 'HSK1'">
    <!-- Twilight over the village pond -->
    <circle cx="257" cy="99" r="45" fill="#fff4c9" opacity=".26"/>
    <circle cx="257" cy="99" r="26" fill="#fff1c5"/>
    <path fill="#fff0d9" opacity=".72" d="M25 78q9-12 27-10 18-19 42 3 15-2 30 7ZM272 91q17-10 35-5 18-15 35 5Z"/>
    <path d="M0 126Q60 88 129 124Q195 101 246 130Q321 101 420 83V152H0Z" fill="#d89c73"/>
    <path fill="#a28168" d="M0 121Q49 111 105 140Q154 123 223 145Q299 120 420 115V152H0Z"/>
    <path fill="#77685a" d="M206 152Q244 137 293 142Q328 130 369 130Q395 124 420 125V152Z"/>
    <g v-for="(house,i) in ['translate(266 126) scale(.72)','translate(300 115)','translate(350 118) scale(.76)']" :key="i" :transform="house">
      <path fill="#d69964" d="M0 5h41v19H0Z"/>
      <path fill="#7d5040" d="M0 5h15v19H0Z"/>
      <path fill="#584840" d="M-6 8Q1 7 8-6H31Q38 6 47 8L44 11H-3Z"/>
      <path fill="#795744" d="M8-6H31Q38 6 47 8H20Z"/>
      <path fill="#ffe39b" d="M4 14h6v6H4ZM20 14h6v6h-6ZM30 14h6v6h-6Z"/>
    </g>
    <g fill="#685f4a">
      <path d="M377 139q23-33 6-52h10q14 26-10 52Z"/>
      <path d="M346 103q3-32 31-30 27-10 43 18v34l-8-22-5 13-6-21-6 15-16-17-5 19-5-13-8 25-3-24-6 15Z"/>
    </g>
    <path d="M135 81q5-3 10 3 4-8 10-6m7-10q4-2 7 2 2-6 7-5" stroke="#945e42" stroke-width="2" fill="none" stroke-linecap="round"/>
    <path stroke="#ffe1a6" stroke-linecap="round" stroke-width="3" opacity=".72" d="M224 160h68m-47 7h24m-35 9h46m-28 9h16"/>
    <g v-for="(pos, i) in ['translate(341 169)','translate(388 181) scale(.8)','translate(302 177) scale(.5)']" :key="i" :transform="pos">
      <ellipse rx="21" ry="4" fill="#798561"/>
      <path fill="#faaf91" d="M0 0q-12-2-12-12l8 5 4-10 4 10 8-5Q10 0 0 0"/>
      <path fill="#ffdbb2" d="M0 0q-5-6 0-14Q6-5 0 0"/>
    </g>
    <path fill="#6f7254" opacity=".45" d="M0 392q65 28 117 103Q176 510 260 509Q385 471 420 432V525H0Z"/>
    <g fill="#515f48" opacity=".52">
      <path v-for="(x,i) in [0,34,60,325,375,406]" :key="x" :transform="`translate(${x} 520) scale(${i%2 ? .74 : 1})`" d="M4 0Q-18-56-14-97Q3-78 9-39Q6-128 19-164Q29-112 15-56Q31-98 48-110Q24-47 21 0Z"/>
    </g>
  </g>

  <g v-else-if="zone === 'HSK2'">
    <!-- Forest gorge and a three-part waterfall -->
    <path fill="#a0c5b9" d="M0 96L90 53 142 97 207 50 307 115 420 39V152H0Z"/>
    <path fill="#f1f7eb" opacity=".7" d="M170 79L207 50 239 71 219 67 215 75 201 64 194 74Z"/>
    <path fill="#7aab9f" d="M0 78L92 116 135 98 215 135 274 95 332 90 420 64V152H0Z"/>
    <path fill="#58877c" d="M0 104l92 29 63 1 51 14 34-9 17-32 28-11 47 1 27-16 61 10v61H0Z"/>
    <path fill="#395f59" d="M235 152l22-45 30-6-6 52Zm102-53 32-11 51-6v70h-80Z"/>
    <g v-for="(pos,i) in ['0 137 1.35','24 128 .8','92 136 .63','122 140 .72','144 141 .47','215 144 .46','261 110 .72','276 105 .42','360 106 .87','389 132 1.15','418 132 1.44']"
      :key="i" :transform="`translate(${pos.split(' ').slice(0,2).join(' ')}) scale(${pos.split(' ')[2]})`">
      <path d="M0-64 -13-37 -7-39 -19-16 -10-19 -24 0H24L10-19 19-16 7-39 13-37Z" fill="#386b5a"/>
      <path d="M0-64V0H24L10-19 19-16 7-39 13-37Z" fill="#2e584f"/>
    </g>
    <path fill="#c2ebe3" d="M286 99h53l8 54h-73Z"/>
    <path fill="#e4f9ec" d="M288 99h8l-5 52h-14Zm16 0h18l4 54h-26Zm25 0h8l7 53h-12Z"/>
    <path class="falls" stroke="#fff" stroke-dasharray="7 12" stroke-width="2" d="M298 99l-3 54m15-54v54m17-54 4 54"/>
    <path fill="#e0f8ed" d="M260 156q5-12 20-8 8-15 22-5 13-10 24 1 14-9 22 4 12-3 18 8Z"/>
    <path d="M267 160h86m-72 7h46m-25 7h31" stroke="#dff4e8" stroke-width="2" stroke-linecap="round"/>
    <path fill="#395b56" d="M368 160l9-19 15-6 10 10 18-8v24Z"/>
    <g fill="#294f4d" opacity=".45">
      <path d="M0 310l38 31 13 39 52 32 20 48 74 39 69 4 45-20 31-60 41-28 4-49 33-34V525H0Z"/>
      <path d="M0 279l20 28-20-9ZM400 277l20-9v25l-24 4Z"/>
    </g>
    <path fill="#30524f" opacity=".7" d="M0 390l51 31 18 48 47 8 24 48H0Zm420-25-39 38-31 59-68 24-19 39h157Z"/>
    <path fill="#a1c5ac" opacity=".4" d="M0 390l51 31-30-5Zm51 79 65 8-32 8Zm299-7 31-59 25 7Zm-68 24 68-24-38 30Z"/>
  </g>

  <g v-else-if="zone === 'HSK4'">
    <defs>
      <path id="amazon-canopy" d="M-56 0Q-64-15-41-17Q-37-32-16-27C-8-44 24-39 29-25Q51-28 51-13Q68-9 56 0Z"/>
      <g id="amazon-palm">
        <path d="M-8 62Q-1 21 0 0" fill="none" stroke="currentColor" stroke-width="4"/>
        <path fill="currentColor" d="M0 1Q-22-18-46 7L-30 1L-34 7L-16 0L-21 4L-2 2Q-33 5-32 31L-21 19L-21 24L-12 14L-14 21L1 4Q-9 21 2 38L2 26L5 30L5 17L9 23L4 3Q25 11 34 28L33 17L41 24Q35 4 5 1L31 5L25 0L47 6Q29-14 4-2L18-15L13-14L29-26Q8-24 1-7Q-3-27-26-27L-15-19L-21-21Z"/>
      </g>
      <g id="amazon-lily">
        <ellipse rx="32" ry="6" cy="3" fill="#144d40" opacity=".5"/>
        <path d="M-30-1a30 6 0 1 0 60 0v3a30 6 0 1 1-60 0Z" fill="#a95a43"/>
        <path d="M-30 0a30 6 0 1 1 60 0Q28 4 17 4L0 0L8 6Q-29 6-30 0" fill="#93bc51" stroke="#c9dc69" stroke-width="1"/>
        <path d="M0 1Q-9 0-12-7L-4-5L0-13L5-5L12-8Q9 0 0 1" fill="#ffc0aa"/>
        <path d="M0 1L-8-4L-2-3L0-8L3-3L8-4Z" fill="#fff9dc"/>
      </g>
    </defs>
    <!-- Dawn in the gap between the two banks -->
    <circle cx="241" cy="80" r="64" fill="#fff8c0" opacity=".24"/>
    <circle cx="241" cy="80" r="42" fill="#ffffd0" opacity=".38"/>
    <circle cx="241" cy="80" r="28" fill="#fffbd6"/>
    <path d="M86 76h94l-19-3q-12-14-30-6q-19-4-23 6Zm153 20h90l-8-5q-9-14-27-6q-15-2-25 7Z" fill="#fff7cc" opacity=".64"/>
    <path fill="#90b695" d="M0 83Q56 54 132 98T236 114Q319 72 420 69V152H0Z"/>
    <g v-for="x in [0,64,124,172,211,245,280,340,400]" :key="x" :transform="`translate(${x} 146) scale(${0.55 + Math.abs(x-225)/270})`">
      <use href="#amazon-canopy" y="-9" fill="#659c7c"/>
      <use href="#amazon-canopy" fill="#498971" x="-10"/>
    </g>
    <path d="M0 150V91L98 107L171 139L221 143L153 148L198 152H0ZM420 93L304 126L267 142L237 145L300 152H420Z" fill="#296d57"/>
    <use href="#amazon-palm" x="124" y="92" color="#387859"/>
    <use href="#amazon-palm" transform="translate(301 107) scale(-.62 .62)" color="#307258"/>
    <g v-for="x in [8,55,98,329,373,410]" :key="x" :transform="`translate(${x} ${x===98 || x===329 ? 126 : 103})`">
      <path d="M-8 24L-3 11L-29-8L0 6L20-14L4 11L7 24Z" fill="#315a48"/>
      <use href="#amazon-canopy" y="-16" fill="#68a34f"/>
      <use href="#amazon-canopy" fill="#31774e"/>
    </g>
    <path d="M0 146Q25 118 61 137Q120 120 151 151H0M420 150V113Q348 115 341 133Q310 130 285 150Z" fill="#185341"/>
    <use href="#amazon-palm" transform="translate(30 76) scale(1.38)" color="#175743"/>
    <use href="#amazon-palm" transform="translate(365 87) scale(-1.12 1.12)" color="#1f6146"/>
    <g stroke="#ffefaa" stroke-linecap="round" fill="none">
      <path d="M154 148H269M210 152H260M203 161H268M223 169H251M225 178H236" opacity=".8" stroke-width="2.4"/>
      <path d="M234 185H248M245 173H262M184 158H196M269 160H280M213 173H218"/>
    </g>
    <!-- Buttress roots above and below the waterline -->
    <path d="M420 0H396Q404 78 381 113Q364 135 322 142L369 139L348 149L387 142L372 155L406 143L420 152Z" fill="#503f30"/>
    <path d="M415 16Q420 133 354 139Q411 122 415 16M420 108Q408 141 379 149L420 134Z" fill="#805736"/>
    <path d="M420 150Q390 161 391 178T360 213Q389 198 394 192Q398 220 411 229Q399 209 405 180L420 165M0 151Q9 199 56 213Q28 201 22 178L60 193L9 151" fill="#204b3d" opacity=".6"/>
    <path d="M403 56Q334 68 300 9M385 58L348 29M0 43Q58 34 110 7" fill="none" stroke="#324635" stroke-width="7"/>
    <path d="M325 0Q301 67 340 43T392 0M78 0Q65 84 126 9M144 0Q144 43 127 52M285 0Q270 24 277 49M388 31Q352 91 378 115" fill="none" stroke="#23624b" stroke-width="2"/>
    <path fill="#65a44c" d="M276 42q-20-5-12-18q12 4 12 18m-2-13q-1-16 13-14q-1 10-13 14M134 44q1-16-13-15q2 12 13 15M372 105q-14-1-15-15q12 0 15 15"/>
    <g v-for="x in [0,49,96,136,305,356,403]" :key="x">
      <use href="#amazon-canopy" :transform="`translate(${x} 0) scale(1 ${x===136 || x===305 ? -.43 : -1})`" fill="#10493b"/>
    </g>
    <!-- Toucan -->
    <g transform="translate(349 47)">
      <path d="M0 0L15 19L6 18L-5 2Q-16-8-9-19Q3-25 6-8L6 4Z" fill="#142f32"/>
      <path d="M-11-15Q-10 0-1-5L-5-16Z" fill="#fff3b3"/>
      <path d="M-8-18Q-32-26-32-9L-25-12L-8-12Z" fill="#ffad34"/>
      <path d="M-32-8Q-34-16-26-18L-26-12Z" fill="#e45530"/>
      <circle cx="-5" cy="-17" r="1.4" fill="#fff7b1"/>
    </g>
    <path d="M173 43q6-3 10 2q3-7 10-6M199 34q4-3 8 1q3-5 8-5" stroke="#426f57" fill="none" stroke-width="1.8"/>
    <use href="#amazon-lily" x="365" y="163"/>
    <use href="#amazon-lily" transform="translate(321 173) scale(.65)"/>
    <path d="M0 525V374Q21 407 16 459Q16 421 55 392Q23 438 25 485Q35 458 66 452Q30 482 39 525ZM420 525V330Q382 386 402 425Q378 371 353 375Q388 419 394 451Q360 412 339 432Q377 441 380 525Z" fill="#0b3836" opacity=".74"/>
  </g>
  <g v-else>
    <!-- Moonlit reef, headland and working lighthouse -->
    <g class="moon">
      <circle cx="228" cy="66" r="41" fill="#ddeaff" opacity=".12"/>
      <circle cx="228" cy="66" r="25" fill="#fff4cf"/>
    </g>
    <path v-for="(pos,i) in ['57 67','133 43','159 76','258 24','301 60','385 89']"
      :key="i" :transform="`translate(${pos})`" fill="#fff6d8" d="M0-4 1-1 4 0 1 1 0 4-1 1-4 0-1-1Z"/>
    <path fill="#7388a0" d="M0 117L32 111 81 135 132 128 188 152H0Zm271 35 70-38 79-10v48Z"/>
    <defs>
      <linearGradient id="reef-beam" gradientUnits="userSpaceOnUse" x1="315" y1="69" x2="209" y2="160">
        <stop stop-color="#fff5bc" stop-opacity=".65"/>
        <stop offset="1" stop-color="#ffedac" stop-opacity=".23"/>
      </linearGradient>
      <radialGradient id="reef-glimmer">
        <stop stop-color="#fff3b6" stop-opacity=".82"/>
        <stop offset="1" stop-color="#ffefbf" stop-opacity="0"/>
      </radialGradient>
    </defs>
    <g class="beacon">
      <path fill="#435974" d="M225 152l35-14 19 1 28-21 27-6 16 3 42 23 28-4 110 18Z"/>
    <path fill="#faf4d4" d="M306 124l7-48h15l8 48Z"/>
    <path fill="#ce6247" d="M311 87h19l2 12h-23Zm-4 27h27l2 10h-30Z"/>
    <path fill="#283f55" d="M309 75h23v4h-23Zm0-11 11-8 12 8ZM317 124v-8q4-6 8 0v8Z"/>
    <path fill="#ffdf87" d="M313 65h15v10h-15Z"/>
    <g class="beam">
      <path fill="url(#reef-beam)" d="M313 66 168 160Q205 166 240 160L313 73Z"/>
      <ellipse cx="204" cy="161" rx="52" ry="10" fill="url(#reef-glimmer)"/>
      <path d="M173 160h54m-45 6h16m11 1h12m-30 6h18" stroke="#fff8cd" opacity=".82" stroke-width="2" stroke-linecap="round" fill="none"/>
    </g>
    <path fill="#364e68" d="M334 122v-15h24v15Z"/>
    <path fill="#b95e4f" d="M329 108l6-9h21l6 9Z"/>
    <path fill="#ffe2a6" d="M339 110h5v7h-5Zm9 0h5v7h-5Z"/>
    </g>
    <path class="moon" stroke="#ffefc9" opacity=".46" stroke-width="2" stroke-linecap="round" d="M225 177h18m-15 7h7"/>
    <path fill="#3c5374" d="M0 415Q86 430 122 494L232 514Q328 477 362 425L420 386V525H0Z"/>
    <g v-for="(pos,i) in ['translate(49 462)','translate(111 516) scale(.62)','translate(382 470) scale(-1.28 1.28)','translate(325 505) scale(-.75 .75)']"
      :key="i" :transform="pos" :stroke="i%2 ? '#d4a688' : '#b67979'" opacity=".82"
      stroke-width="8" stroke-linecap="round" fill="none">
      <path d="M0 0Q-4-27 0-52t-3-43M-2-32Q-35-43-34-74M0-54Q29-59 29-86M-25-51l-19-5M19-64l1-26M0-71l-14-12"/>
    </g>
    <path fill="#2e4565" d="M0 421q68 33 85 63l61 20 60 21H0Zm420 0-54 56-74 25-54 23h182Z"/>
  </g>
</template>

<style scoped>
@container fishing-stage (max-width: 420px) {
  .moon { transform: translate(-78px, 6px); }
  .beacon { transform: translateX(-101px); }
  .beam { transform-origin: 313px 69px; transform: scaleX(.56); }
}
@media (prefers-reduced-motion: no-preference) {
  .falls { animation: cascade 1.2s linear infinite; }
  @keyframes cascade { to { stroke-dashoffset: -38; } }
}
</style>
