<script setup lang="ts">
defineProps<{ zone: 'HSK1' | 'HSK2' | 'HSK3' }>()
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
