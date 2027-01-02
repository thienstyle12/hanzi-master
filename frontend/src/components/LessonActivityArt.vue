<script setup lang="ts">
defineProps<{ kind: 'cards' | 'drill' | 'write' | 'talk' | 'grammar' | 'read' | 'photo' }>()
</script>

<template>
  <svg viewBox="0 0 160 116" fill="none" stroke="#281720" stroke-width="3.2"
    stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
    <ellipse cx="80" cy="106" rx="53" ry="6" fill="#532534" opacity=".14" stroke="none"/>
    <path d="M23 22q0 10 9 11-9 1-9 11-1-10-10-11 9-1 10-11ZM137 66q0 8 8 9-8 1-8 9-1-8-8-9 7-1 8-9Z"
      stroke-width="2" fill="#fffbe0"/>
    <!-- Green tunic and cream collar from the Holyy mascot. -->
    <path fill="#24836f" d="M41 99Q38 57 80 59Q122 57 119 99Q82 113 41 99Z"/>
    <path fill="#fff3cf" d="M58 67l23 29 21-29Z"/>
    <image href="/holyy-head.svg" x="34" y="0" width="99" height="79"
      :transform="kind === 'write' ? 'rotate(10 80 45)' : kind === 'drill' || kind === 'talk' ? 'rotate(-9 80 45)' : 'rotate(-3 80 45)'"/>
    <g v-if="kind === 'cards'">
      <g transform="rotate(-21 67 102)">
        <rect x="38" y="64" width="37" height="44" rx="5" fill="#57c8ed"/>
        <path d="M46 73h15m-15 7h8" stroke="#fff"/>
      </g>
      <g transform="rotate(20 92 102)">
        <rect x="86" y="63" width="37" height="44" rx="5" fill="#fa5c3e"/>
        <path d="M97 72h17m-12 7h12" stroke="#fff"/>
      </g>
      <rect x="60" y="66" width="40" height="45" rx="5" fill="#fff9e7"/>
      <path d="M65 102h30" stroke="#f1aa32"/>
      <text x="80" y="95">学</text>
      <path d="M127 29l7-9m-3 18 11-3" stroke-width="4"/>
    </g>
    <g v-else-if="kind === 'drill'">
      <rect x="32" y="65" width="52" height="43" rx="6" fill="#fffaf0" transform="rotate(-7 58 86)"/>
      <text x="58" y="95" transform="rotate(-7 58 86)">字</text>
      <g transform="rotate(12 106 85)">
        <rect x="99" y="51" width="14" height="10" rx="2" fill="#ff6451"/>
        <circle cx="106" cy="85" r="25" fill="#27a6be"/>
        <circle cx="106" cy="85" r="19" fill="#fff8db"/>
        <path d="M106 71v14l10 5" stroke-width="4"/>
      </g>
      <path fill="#ffda35" d="M134 7l-16 25h12l-4 17 22-27h-13l8-15Z"/>
    </g>
    <g v-else-if="kind === 'write'">
      <path fill="#fffaf0" d="M40 77h67l15 31H25Z"/>
      <path d="M45 87h48m-52 11h58" stroke="#8fc7ef" stroke-width="2"/>
      <path d="M52 90q11-13 5 0 13-14 9 1l8-4" stroke="#34326e"/>
      <g transform="rotate(37 94 76)">
        <path fill="#ffc22f" d="M86 29h16v49l-8 18-8-18Z"/>
        <path fill="#ffdaba" d="M86 78h16l-8 18Z"/>
        <path d="M94 94v-4M92 43v28" stroke="#923c16"/>
        <rect x="86" y="21" width="16" height="14" rx="4" fill="#ff7461"/>
        <path d="M86 34h16v6H86Z" fill="#b8eeff"/>
      </g>
    </g>
    <g v-else-if="kind === 'talk'">
      <path fill="#fffaf0" d="M22 52h39q9 0 9 9v16q0 9-9 9H38L25 96l2-10h-5q-9 0-9-9V61q0-9 9-9Z"/>
      <text x="42" y="77">你</text>
      <path fill="#ffe174" d="M100 57h37q9 0 9 9v16q0 9-9 9h-4l2 10-14-10h-21q-9 0-9-9V66q0-9 9-9Z"/>
      <text x="118" y="82">好</text>
      <path d="M124 34l9-10m-6 18 12-2"/>
    </g>
    <g v-else-if="kind === 'photo'">
      <path d="M40 70h20l6-9h28l6 9h20v36H40Z" fill="#374359"/>
      <rect x="37" y="68" width="86" height="38" rx="6" fill="#ff6559"/>
      <rect x="102" y="73" width="12" height="8" rx="2" fill="#fff4a5"/>
      <circle cx="80" cy="88" r="22" fill="#fff2d3"/>
      <circle cx="80" cy="88" r="16" fill="#334f7f"/>
      <circle cx="75" cy="83" r="6" fill="#aff3ff" stroke="none"/>
      <path d="M86 97l4-5" stroke="#82e6fd"/>
      <path d="M130 14l4 13 12 4-12 4-4 13-4-13-12-4 12-4Z" fill="#fffbd9"/>
    </g>
    <g v-else>
      <path fill="#7160d3" d="M32 71l48 6 48-6-4 36-44 4-44-4Z"/>
      <path fill="#fff9e5" d="M80 74q-16-12-42-9l3 35q22-3 39 7 17-10 39-7l3-35q-26-3-42 9Zm0 0v33"/>
      <text x="60" y="93">文</text>
      <text v-if="kind === 'read'" x="101" y="93">A</text>
      <path v-else d="M91 84l7 6 13-16" stroke="#097b60" stroke-width="6"/>
    </g>
    <g fill="#ff8a3b">
      <path d="M37 83c-15-2-15 22 1 21q13-2 8-13l-4-6Z"
        :transform="kind === 'talk' ? 'translate(12 4)' : ''"/>
      <path d="M123 83c15-2 15 22-1 21q-13-2-8-13l4-6Z"
        :transform="kind === 'write' ? 'translate(-17 -19)' : kind === 'talk' ? 'translate(-12 7)' : ''"/>
    </g>
  </svg>
</template>

<style scoped>
text { font: 900 23px serif; fill: #281720; stroke: none; text-anchor: middle }
</style>
