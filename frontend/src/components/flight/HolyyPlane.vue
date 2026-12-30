<template>
  <svg viewBox="0 0 248 156" fill="none" stroke="#281720" stroke-linecap="round" stroke-linejoin="round" stroke-width="5" aria-hidden="true">
    <!-- The pilot's scarf streams behind the cockpit. -->
    <path fill="#d72f23" d="M135 76C94 101 85 34 28 48l15-10-17-10c58-12 61 43 105 32Z"/>
    <path d="M56 36q15 1 27 14" stroke="#ff9973" stroke-width="4"/>
    <path fill="#ffb83c" d="M132 90l-44-34q-3-5 11-5l73 26Z"/>
    <image href="/holyy-head.svg" x="77" y="1" width="104" height="85" transform="rotate(7 129 43)"/>
    <path fill="#a7eff9" d="M157 84l7-36q26 6 26 33Z"/>
    <path stroke="white" d="M171 58l6 9"/>
    <path fill="#e84623" d="M33 95L13 59Q8 48 30 53Q42 53 56 77L93 80Q135 108 176 71L205 77L199 120Q155 145 33 95Z"/>
    <path d="M42 92Q149 121 200 91L201 112Q147 142 42 92" fill="#ff9e28" stroke="none"/>
    <path d="M65 80L73 105M31 75L45 75" stroke="#fff3c8" stroke-width="8"/>
    <path d="M86 98l-39-9q-8-1-32 10 16 7 45 3Z" fill="#ffb83c"/>
    <path d="M172 104L107 147Q99 152 68 143L124 105Z" fill="#ffba35"/>
    <path d="M91 137l28-21" stroke="#fffae2" stroke-width="6"/>
    <path fill="#ffdc67" d="M183 73Q188 65 203 72Q224 85 207 116L186 122Q177 106 183 73Z"/>
    <path d="M194 81l-1 11" stroke="#fff5cc"/>
    <path d="M218 78V110" stroke-width="9"/>
    <g class="prop">
      <path fill="#49334a" d="M222 95Q204 39 224 41Q236 49 222 95Q242 146 223 149Q207 144 222 95Z"/>
      <path stroke="#ffe4a0" d="M219 55h8m-7 80h8"/>
    </g>
    <circle cx="222" cy="95" r="11" fill="#ff6836"/>
    <circle cx="225" cy="92" r="3" fill="white" stroke="none"/>
  </svg>
</template>

<style scoped>
.prop { transform-origin: 222px 95px; animation: rotor .10s linear infinite alternate }
@keyframes rotor { to { transform: scaleY(.09) } }
@media (prefers-reduced-motion: reduce) { .prop { animation: none } }
</style>
