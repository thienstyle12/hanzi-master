<template>
  <svg viewBox="0 0 640 250" role="img" aria-label="Ông lão hồ ly bên quầy mồi câu"
    preserveAspectRatio="xMidYMid slice">
    <rect width="640" height="250" fill="#f5d6a9"/>
    <circle cx="494" cy="91" r="39" fill="#ffebc7"/>
    <circle cx="494" cy="91" r="58" fill="#ffebc7" opacity=".34"/>
    <path d="M0 130Q130 63 240 125T520 123Q606 77 640 87V155H0Z" fill="#c1c0a1"/>
    <path d="M0 115Q168 85 265 146T540 130Q588 113 640 112V150H0Z" fill="#8ea593"/>
    <path d="M0 150H640V240H0Z" fill="#a7c3b5"/>
    <path d="M0 161Q90 154 160 161T320 161T480 161T640 161M444 178h73m-45 9h58"
      fill="none" stroke="#dbe3c9" stroke-width="4" stroke-linecap="round"/>
    <!-- Wooden stall, bamboo rods and lanterns -->
    <path fill="#815742" d="M0 0h640v22H0Zm0 22h35v201H0Zm605 0h35v226h-35Z"/>
    <path fill="#a97751" d="M0 22h15v201H0Zm605 0h12v201h-12ZM0 0h640v8H0Z"/>
    <path d="M0 21q20 23 40 0 20 23 40 0 20 23 40 0 20 23 40 0 20 23 40 0 20 23 40 0 20 23 40 0 20 23 40 0 20 23 40 0 20 23 40 0 20 23 40 0 20 23 40 0 20 23 40 0 20 23 40 0 20 23 40 0 20 23 40 0" fill="#815742"/>
    <g v-for="x in [95,545]" :key="x" :transform="`translate(${x} 74)`">
      <path stroke="#855034" stroke-width="3" d="M0-50v26M0 24v24"/>
      <ellipse rx="31" ry="27" fill="#d1663a"/>
      <ellipse rx="18" ry="27" fill="#ee8d45"/>
      <path stroke="#89472c" stroke-width="7" d="M-13-25h26m-26 50h26"/>
      <path d="M-3 37h6l3 21H-6Z" fill="#cc5636"/>
    </g>
    <path fill="none" stroke="#835b3c" stroke-linecap="round" stroke-width="5" d="M65 217Q64 123 43 64M71 217Q81 91 144 59M80 217Q108 111 182 96"/>
    <path d="M45 166h65l-9 57H53Z" fill="#ab7047"/>
    <path d="M42 168h70m-66 32h60" stroke="#e0b074" stroke-width="8"/>
    <!-- Fox in the same flat palette and straw hat as the angler -->
    <path fill="#d96f2e" d="M272 229Q162 254 154 171Q147 123 192 111Q190 158 243 163Q273 166 293 204Z"/>
    <path fill="#f7ece0" d="M154 171Q147 123 192 111Q181 141 207 156L179 153 188 174 166 163Z"/>
    <path fill="#336660" d="M211 226Q223 139 315 139Q381 139 398 175L420 145 456 161Q432 234 367 221Z"/>
    <path fill="#e0bd81" d="M265 150l56 61 54-63-9-4-45 50-47-51ZM411 153l40 17 5-9-36-16Z"/>
    <path fill="#c96228" d="M417 146Q420 119 437 126Q444 116 451 124Q463 134 453 159Z"/>
    <path d="M449 125q0-10 9-9c19 1-4 25 11 25" stroke="#be5250" stroke-width="7" fill="none" stroke-linecap="round"/>
    <path fill="#cf6027" d="M248 100L234 42l46 21h69l46-21-11 61Z"/>
    <path fill="#e47b38" d="M231 123q11-77 86-77t85 77l-84 41Z"/>
    <path fill="#fff1db" d="M230 116q53-3 87 25 30-26 86-25-18 31-48 34l7 11-18-3q-5 21-28 35-17-9-27-34l-20 2 9-11q-29-4-48-34"/>
    <path fill="#e6d4ba" d="M276 146q18-31 41-21 22-11 42 21-19 6-42-6-21 12-41 6"/>
    <path fill="#4b342b" d="M306 124q10-6 22 0-4 10-11 10t-11-10"/>
    <path d="M267 100q13-10 27-3m43 0q14-7 27 3" stroke="#fff4e4" stroke-width="7" stroke-linecap="round" fill="none"/>
    <path d="M279 112q7-7 14 0m48 0q7-7 14 0" stroke="#523527" stroke-width="4" stroke-linecap="round" fill="none"/>
    <g stroke="#6b4931" stroke-width="3.5" fill="none">
      <circle cx="286" cy="112" r="19"/><circle cx="348" cy="112" r="19"/>
      <path d="M305 112q12-7 24 0"/>
    </g>
    <path d="M191 77 314 10 440 76Q304 99 191 77" fill="#dec18b"/>
    <path d="M314 10 440 76 319 84Z" fill="#ebd3a4"/>
    <path d="M191 77Q320 99 440 76" fill="none" stroke="#b7915d" stroke-width="6" stroke-linecap="round"/>
    <path fill="#956b4d" d="M0 214h640v36H0Z"/>
    <path fill="#bd9061" d="M0 214h640v9H0Z"/>
    <ellipse cx="255" cy="215" rx="26" ry="12" fill="#cb612b"/>
    <g v-for="(x,i) in [148,455,547]" :key="x" :transform="`translate(${x} 210)`">
      <path fill="#7e5941" d="M-35-8h70l-6 31h-58Z"/>
      <path stroke="#ddaf72" stroke-width="5" d="M-38-7h76m-68 20h60"/>
      <path d="M-22-12q3-18 11-5 4 6 10 0t9 0q7-13 14 3" :stroke="i===1 ? '#dfaa57' : '#b84d3a'" stroke-width="8" stroke-linecap="round" fill="none"/>
    </g>
  </svg>
</template>
