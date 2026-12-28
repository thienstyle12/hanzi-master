<script setup lang="ts">
import { bosses } from '../data/dungeonBoss'
defineProps<{ kind: keyof typeof bosses }>()
const coats = { wolf: '#77829d', lion: '#e59039', leopard: '#eca245', tiger: '#e66529' }
const sides = ['translate(0 0)', 'translate(160 0) scale(-1 1)']
</script>

<template>
  <svg viewBox="0 0 160 160" role="img" :aria-label="bosses[kind][0]" class="boss-art">
    <ellipse cx="81" cy="140" rx="62" ry="11" fill="#0a0419" opacity=".55" />
    <g v-if="kind === 'skeleton' || kind === 'reaper'" stroke="#241529" stroke-width="4" stroke-linecap="round" stroke-linejoin="round">
      <g v-if="kind === 'skeleton'">
        <!-- Broken armour and a notched sword -->
        <path fill="#d1e1ee" d="M27 101L5 42L11 24L29 43L32 60L27 65L34 66L42 96Z"/>
        <path d="M12 38L33 96" stroke="#819ab4" stroke-width="5"/>
        <path d="M16 106L50 92M35 101L42 122" stroke-width="9"/>
        <path d="M16 106L50 92" stroke="#ffc444" stroke-width="5"/>
        <path d="M80 74V122" stroke="#e3d4ac" stroke-width="10"/>
        <g v-for="s in sides" :key="s" :transform="s">
          <path fill="#fff2ca" d="M72 114L63 134L57 132L61 117Q47 113 59 106Z"/>
          <path fill="#645275" d="M68 128L52 124L47 131Q30 131 33 144H66Z"/>
          <path fill="#f9e6bd" d="M58 89L43 105Q27 98 29 113Q27 123 46 120L66 97Z"/>
          <path fill="#776189" d="M38 96L38 81L55 75L68 87L57 100Z"/>
          <path fill="#ffedc5" d="M77 81Q47 86 61 108L77 113L75 105L66 101L76 102L76 96L65 93L77 91Z" stroke-width="2.5"/>
        </g>
        <path fill="#c65a42" d="M55 109L106 109L105 119L96 117L93 126L80 120L64 126Z"/>
        <rect x="73" y="110" width="14" height="10" rx="2" fill="#ffc651" stroke-width="3"/>
      </g>
      <g v-else>
        <!-- Crescent blade, raised behind the hood -->
        <path fill="#9e75e2" d="M9 65Q20 -13 133 10L135 30Q46 13 9 65Z"/>
        <path fill="#aef6fd" stroke="none" d="M16 48Q40 12 130 22V28Q55 15 16 48Z"/>
        <path d="M130 7L145 140" stroke-width="10"/>
        <path d="M130 7L145 140" stroke="#95628a" stroke-width="4"/>
        <path fill="#493567" d="M47 74Q27 100 13 129L41 117L26 146L62 135L77 151L95 135L121 146L111 115L138 126L135 94L110 80Z"/>
        <path fill="#261735" d="M63 84L47 130L67 118L78 142L86 111L106 132L99 84Z"/>
        <path fill="#674b9b" d="M24 91Q30 18 81 16Q122 21 131 90L99 103L65 101Z"/>
        <path fill="#1c112e" stroke="#a87be8" d="M35 82Q45 34 78 30Q110 33 121 81L80 101Z"/>
        <path fill="#95fff3" d="M67 100L79 94L90 100L79 117Z"/>
        <path fill="#fcf0c8" d="M133 91Q126 82 139 81L149 80Q157 81 153 91Q155 102 140 101Q130 101 133 91Z"/>
        <path d="M139 90L152 88M141 96L151 95" stroke-width="2"/>
      </g>
      <g :transform="kind === 'reaper' ? 'translate(15 28) scale(.79)' : 'rotate(-6 80 56)'">
        <path fill="#debf99" d="M44 64L54 84L71 87L76 82L82 88L104 84L116 62Z"/>
        <path fill="#fff3d2" d="M34 50C23 -6 133 -8 126 51L131 62L112 69L106 76H54L48 68L30 62Z"/>
        <path d="M54 24Q63 17 78 16" stroke="white" stroke-width="6"/>
        <path d="M98 10L85 22L92 27L84 35M66 73V82M93 73V82" fill="none" stroke-width="3"/>
        <g v-for="s in sides" :key="s" :transform="s">
          <path fill="#26162d" d="M44 38L74 49Q75 66 53 61Q40 58 44 38Z"/>
          <path :fill="kind === 'reaper' ? '#55ffea' : '#ff902e'" stroke="none" d="M51 46L69 52Q60 64 51 46Z"/>
        </g>
        <path d="M80 55L75 64L80 62L85 64Z" fill="#241529" stroke-width="2"/>
      </g>
    </g>
    <g v-else stroke="#241529" stroke-linecap="round" stroke-linejoin="round" stroke-width="4">
      <template v-if="kind === 'shark'">
        <path fill="#436397" d="M65 49Q80 5 105 4Q93 24 112 44L126 78L117 116Q137 108 149 86Q163 123 119 135L58 124Z" />
        <g v-for="s in sides" :key="s" :transform="s">
          <path fill="#426898" d="M81 110L117 110L119 128Q139 140 119 143H86Z" />
          <path fill="#6799bd" d="M83 64Q123 46 139 78L151 69L148 104L130 114L113 92L105 128H80"/>
          <path fill="#83b5cd" d="M121 94Q138 85 150 104L142 122L119 119L113 109Z"/>
          <path d="M128 116L131 107M138 118L141 108" stroke-width="3"/>
          <path fill="#cee4dc" d="M80 75L108 74Q112 94 80 92Z"/>
          <rect v-for="i in 3" :key="i" x="80" :y="90+(i-1)*12" width="20" height="13" rx="6" stroke-width="3" fill="#b4d5d5"/>
        </g>
        <path fill="#75a7c9" d="M24 49L41 43Q78 9 120 42L135 45L119 71Q75 98 39 70Z"/>
        <path fill="#dcf1e5" d="M33 58Q70 43 125 56L112 74Q77 93 44 74Z" stroke="none"/>
        <path d="M65 45l5 2m15-2 5-2" stroke-width="3"/>
      </template>
      <template v-else-if="kind === 'spider' || kind === 'crab'">
        <path v-if="kind==='spider'" d="M34 77Q24 14 80 12Q136 14 125 85Z" fill="#5f3865"/>
        <path v-if="kind==='spider'" d="M52 26L80 32L108 26L80 55Z" fill="#f15b51"/>
        <g v-for="s in sides" :key="s" :transform="s" :fill="kind==='crab'?'#c24228':'#543858'">
          <path d="M96 93L140 77L155 103L139 92L100 106Z"/>
          <path d="M104 104L139 103L149 128L131 117L97 118Z"/>
          <path d="M98 108L120 123L114 144L96 127L78 119Z"/>
          <path v-if="kind==='spider'" d="M111 87L127 36L151 27L139 48L130 87Z"/>
          <g v-else>
            <path d="M112 85L131 53L147 62L148 86L115 97Z"/>
            <path d="M117 66Q87 45 111 15L125 37L141 8Q171 71 117 66" fill="#fa6534"/>
            <path d="M140 28L143 44L129 56" fill="none" stroke="#ffbb64" stroke-width="6"/>
            <path d="M93 72L92 30H106L108 75"/>
          </g>
        </g>
        <path :fill="kind==='crab'?'#f76535':'#765182'" d="M30 75L48 56L80 48L112 56L130 75L119 107L86 122L48 113Z"/>
        <path d="M41 94Q77 110 120 96L101 118L68 125L51 115Z" :fill="kind==='crab'?'#ffb762':'#3e2249'"/>
        <g v-for="s in sides" :key="s" :transform="s">
          <g v-if="kind==='spider'" fill="#ff654b">
            <circle cx="106" cy="59" r="7"/><circle cx="89" cy="55" r="5"/><circle cx="117" cy="72" r="5"/>
            <path d="M84 99Q123 86 97 136L87 115Z" fill="#ffe8aa"/>
          </g>
          <circle v-else cx="98" cy="35" r="15" fill="#fff2c2"/>
          <path v-if="kind==='crab'" d="M85 29L115 16M97 35L99 40" stroke-width="7"/>
        </g>
        <path v-if="kind==='crab'" d="M48 72L62 76L78 72L96 79L114 71" fill="none"/>
      </template>
      <template v-else-if="kind === 'bat'">
        <g v-for="s in sides" :key="s" :transform="s">
          <path d="M98 72L137 21Q136 42 155 55L147 111Q133 86 119 119L93 100Z" fill="#a34883"/>
          <path d="M110 81L136 50L147 103M136 50L122 106" fill="none" stroke="#402646"/>
          <path d="M95 84L112 30L128 12L123 69L108 85Z" fill="#785497"/>
          <path d="M85 111L98 142L102 131L115 135L106 111Z" fill="#ffac67"/>
        </g>
        <path d="M38 86L57 53L73 59L88 44L87 59L109 55L122 85L109 116Q76 143 51 112Z" fill="#8665aa"/>
        <path fill="#de82a8" d="M68 86L81 80L94 86L80 97Z"/>
      </template>
      <template v-else>
        <path :fill="coats[kind]" d="M44 114Q21 97 15 62L7 104L19 99L16 120L60 132L125 130L130 91L109 75Z"/>
        <path v-if="kind==='lion'" d="M17 84L9 47L27 49L31 17L54 23L75 5L95 19L118 11L119 29L143 33L134 53L153 78L131 81L139 117L104 106L82 139L53 113L19 119L27 93Z" fill="#923f26"/>
        <g v-for="s in sides" :key="s" :transform="s">
          <path :fill="coats[kind]" d="M91 88Q130 83 127 119Q152 141 119 143L88 141L94 123Z"/>
          <path d="M100 143L106 132L110 143M117 143L121 132L128 142" fill="#fff0c3" stroke-width="2"/>
          <path :d="kind==='wolf'?'M86 53L134 9L129 65Z':'M90 45Q130 -2 132 43L125 61Z'" :fill="coats[kind]"/>
          <path d="M103 49L123 31L119 55Z" fill="#62384a" stroke-width="2"/>
        </g>
        <path :fill="coats[kind]" d="M34 67L20 55L47 51L57 28L68 32L77 19L86 29L104 30L119 54L137 51L126 67L145 89L125 91L131 105L111 102L80 126L48 105L27 109L35 92L17 86Z"/>
        <path d="M37 77L58 85L80 74L105 85L122 74L112 94L123 96L80 120L39 96L48 94Z" fill="#ffdda5" stroke="none"/>
        <path v-if="kind==='tiger'" fill="#321e27" d="M60 32L69 52L48 41M79 27L82 53L88 32M105 38L94 51L113 47M28 79L51 80L35 72M130 75L110 82L128 82"/>
        <g v-if="kind==='leopard'" fill="#422333" stroke="none">
          <circle v-for="(pt,i) in [[64,45],[83,38],[98,44],[34,79],[120,70],[111,123],[50,125],[128,84],[73,52]]" :key="i" :cx="pt[0]" :cy="pt[1]" :r="i%2?4:6"/>
        </g>
        <path v-if="kind==='wolf'" fill="#393450" d="M55 35L80 72L100 35L80 48Z"/>
        <path d="M68 82L92 82L80 93Z" fill="#21142b"/>
      </template>
      <g v-if="kind!=='crab'" :transform="kind==='shark'?'translate(0 -21)':kind==='bat'||kind==='spider'?'translate(8 19) scale(.9)':''">
        <g v-for="s in sides" :key="s" :transform="s">
          <path fill="#ffda6b" d="M86 68L119 56Q112 86 86 68Z" />
          <path d="M101 65L102 71M85 66L120 53" stroke-width="5"/>
        </g>
      </g>
      <g v-if="kind!=='spider'" :transform="kind==='shark'?'translate(-11 -42) scale(1.14 1.05)':kind==='bat'?'translate(13 18) scale(.83)':kind==='crab'?'translate(0 -9)':''">
        <path d="M48 89Q79 103 112 89Q106 116 80 115Q57 115 48 89Z" fill="#5c1935"/>
        <path d="M52 91L62 112L68 96L76 102L82 96L91 101L95 95L101 112L109 91Q80 99 52 91Z" fill="#fff8da" stroke-width="2.4"/>
      </g>
    </g>
  </svg>
</template>
<style scoped>
.boss-art {width:100%;height:100%;overflow:visible;filter:drop-shadow(0 3px 1px #08051977);transform-origin:50% 92%}
@media (prefers-reduced-motion:no-preference) {
  .boss-art {animation:breathe 2.4s ease-in-out infinite alternate}
  @keyframes breathe {to{transform:scale(1.025,.957) rotate(1deg)}}
}
</style>
