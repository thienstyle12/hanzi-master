<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref, useId } from 'vue'
import { getFishArtSpec, getShinyArtSpec } from '../data/fishArtworkCatalog'
import { getFishSpriteUrl, hasDedicatedShinySprite } from '../data/fishSpriteCatalog'
import SwimmingSprite from './SwimmingSprite.vue'
import Finfish from './Finfish.vue'
import { startStroke } from '../utils/swimMotion'

const props = withDefaults(defineProps<{
  code: string
  size?: number
  locked?: boolean
  live?: boolean
  grounded?: boolean
  shiny?: boolean
  /** Continuous stroke phase, in radians. Stationary illustrations use the resting pose. */
  beat?: number
  /** Signed projection of the heading. Zero means facing the viewer. */
  facing?: number
  measureProfile?: (width: number, height: number) => void
}>(), { size: 88, facing: 1 })

const uid = useId()
const failed = ref('')
const sprite = computed(() => {
  const url = getFishSpriteUrl(props.code, props.shiny)
  return failed.value === url ? null : url
})
const spec = computed(() => props.shiny ? getShinyArtSpec(props.code) : getFishArtSpec(props.code))
const finfish = computed(() => spec.value.shape.startsWith('fish_') ||
  ['dragon','swordfish','dolphin','whale_shark'].includes(spec.value.shape))
// Only close-ups need a local clock. Schools supply a shared animation frame.
const phase = ref(0)
const cycle = computed(() => (props.beat ?? 0) + phase.value)
let frame = 0
onMounted(() => {
  if (!props.live || spec.value.category !== 'creature' || matchMedia('(prefers-reduced-motion: reduce)').matches) return
  const { cadence } = startStroke(props.code, 0, 1)
  const start = performance.now()
  function tick(now: number) {
    phase.value = (now - start) / 1000 * cadence
    frame = requestAnimationFrame(tick)
  }
  frame = requestAnimationFrame(tick)
})
onBeforeUnmount(() => cancelAnimationFrame(frame))
const stroke = computed(() => Math.sin(cycle.value))
const side = computed(() => Math.abs(props.facing))
const bilateral = computed(() => ['crab','jellyfish','octopus','urchin','starfish'].includes(spec.value.shape))
const reverse = computed(() => finfish.value || bilateral.value ? 0 : Math.max(0, .5 - side.value * 2))
const profile = computed(() => {
  const depth = finfish.value ? .25 : .55
  const width = bilateral.value ? 1 : (props.facing < 0 ? -1 : 1) * (depth + (1-depth)*side.value)
  return `translate(60 60) scale(${width} 1) translate(-60 -60)`
})
const lobster = computed(() => /LOBSTER|CRAYFISH/.test(props.code))
</script>

<template>
  <span class="original-art select-none shrink-0" :style="{ '--art-size': size + 'px' }"
    :class="{ locked, iridescent: shiny && !locked, prismatic: shiny && !locked && !hasDedicatedShinySprite(code) }">
    <SwimmingSprite v-if="sprite && spec.category === 'creature' && (live || beat !== undefined)"
      :key="sprite" :src="sprite" :code="code" :shape="spec.shape"
      :beat="cycle" :facing="facing" :reverse="reverse" :grounded="grounded" :measure-profile="measureProfile" @failed="failed = $event" />
    <img v-else-if="sprite" :src="sprite" :alt="code" draggable="false" @error="failed = sprite" />
    <svg v-if="!sprite || (shiny && !locked)" :width="size" :height="size" viewBox="0 0 120 120" fill="none"
    xmlns="http://www.w3.org/2000/svg" role="img" :aria-label="code"
    :class="{ 'aquatic-art': !sprite }">
    <g v-if="!sprite" :opacity="1-reverse">
      <g :id="uid+'-side'" :transform="profile">
        <Finfish v-if="finfish" :spec="spec" :code="code" :beat="cycle" :uid="uid" :facing="facing" />
        <g v-else-if="spec.shape === 'manta'">
          <path :d="`M53 63Q20 67 3 ${68 + stroke*9}`" :stroke="spec.secondary" stroke-width="2.4" stroke-linecap="round"/>
          <path :d="`M38 60Q53 43 36 ${16 + stroke*13}Q78 24 87 56Z`" :fill="spec.secondary"/>
          <path d="M28 61Q56 41 85 49L106 42Q101 51 91 56L108 58Q102 69 80 68L54 69Z" :fill="spec.primary"/>
          <path d="M39 64Q74 67 106 59Q96 72 60 71Z" :fill="spec.belly"/>
          <path :d="`M37 60Q61 77 36 ${104 - stroke*19}Q78 ${98 - stroke*14} 85 60Z`" :fill="spec.primary"/>
          <path :d="`M52 63Q66 73 48 ${94 - stroke*16}Q73 ${86 - stroke*10} 78 63Z`" :fill="spec.fin"/>
          <circle v-for="n in 8" :key="n" :cx="43+n*5" :cy="57+Math.sin(n)*3" :r="1+n%2" :fill="spec.belly" opacity=".74"/>
          <circle cx="87" cy="56" r="2.5" fill="#162f3d" :stroke="spec.belly"/>
        </g>
        <g v-else-if="spec.shape === 'shrimp'">
          <path :d="`M81 46Q97 ${12+stroke*6} 115 26M88 47Q99 32 117 ${41+stroke*5}`" :stroke="spec.secondary" stroke-width="1.6"/>
          <g :transform="`rotate(${12*stroke} 36 57)`">
            <path d="M36 51Q16 54 16 72L6 67L8 80L20 86L24 72Q32 63 43 63Z" :fill="spec.fin"/>
            <path d="M17 70Q18 57 38 51L38 59L25 67L23 73Z" :fill="spec.secondary"/>
          </g>
          <path v-for="n in 6" :key="n" :transform="`translate(${31+n*7} 62) rotate(${12*Math.sin(cycle+n)})`"
            d="M0 0L-6 13L-2 22" :stroke="spec.secondary" stroke-width="2.3" stroke-linecap="round"/>
          <path d="M23 63Q39 36 74 40L105 41L92 50Q90 65 76 67L52 64Z" :fill="spec.primary"/>
          <path d="M25 62Q49 49 84 56Q77 67 67 66Z" :fill="spec.belly" opacity=".8"/>
          <path v-for="n in 4" :key="n" :transform="`translate(${19+n*10} ${43+Math.pow(4-n,2)})`" d="M-3 3Q6 -1 8 15L14 17L6 0Z" :fill="spec.secondary"/>
          <g :transform="`rotate(${-8*stroke} 69 60)`">
            <path d="M68 60L85 75L102 67" :stroke="spec.secondary" :stroke-width="lobster?5:2"/>
            <path v-if="lobster" d="M91 71Q83 55 113 53L101 64L116 62Q108 78 91 71Z" :fill="spec.fin"/>
          </g>
          <circle cx="83" cy="47" r="3" fill="#193340"/>
        </g>
        <g v-else-if="code.endsWith('WATER_STRIDER')">
          <g v-for="sign in [-1,1]" :key="sign" :transform="`translate(60 60) scale(1 ${sign}) rotate(${stroke*9})`">
            <path d="M-7 0L-22 22L-47 31M6 0L9 35L-13 49M14 0L32 16L48 7" :stroke="spec.secondary" stroke-width="2.8"/>
          </g>
          <path d="M20 60Q78 44 88 60Q78 76 20 60" :fill="spec.primary"/>
          <circle cx="84" cy="60" r="7" :fill="spec.secondary"/>
        </g>
        <g v-else-if="spec.shape === 'crab'">
          <g v-for="sign in [1,-1]" :key="sign" :transform="`translate(60 58) scale(${sign} 1)`">
            <path v-for="n in 3" :key="n" :transform="`rotate(${Math.sin(n*2+cycle)*6} 22 6)`"
              :d="`M19 ${n*4}L${58-n*7} ${n*11-10}l5 14`" :stroke="spec.secondary" stroke-linejoin="round" stroke-width="4"/>
            <g :transform="`rotate(${stroke*8} 20 0)`">
              <path d="M20 3Q49 -2 39 -22" :stroke="spec.secondary" stroke-width="6"/>
              <path d="M39 -12Q17 -17 21 -36L35 -26L33 -44Q57 -36 39 -12" :fill="spec.fin"/>
            </g>
          </g>
          <path d="M26 62L32 49L44 45H76L88 49L94 62L83 78L60 84L37 78Z" :fill="spec.primary"/>
          <path d="M32 67Q60 76 88 67L78 79L60 84L42 79Z" :fill="spec.belly"/>
          <path d="M34 56L47 49L61 54L74 49L86 56L59 62Z" :fill="spec.secondary" opacity=".58"/>
          <circle v-for="x in [46,74]" :key="x" :cx="x" cy="45" r="3.8" fill="#183442" :stroke="spec.belly"/>
        </g>
        <g v-else-if="spec.shape === 'squid'">
          <path :d="`M77 48Q78 ${23+stroke*5} 111 57Q92 96 74 71Z`" :fill="spec.fin"/>
          <path v-for="n in 6" :key="n" :d="`M60 ${54+n*2}Q35 ${39+n*6} 28 ${47+n*5}T${4+3*(n%3)} ${44+n*5+Math.sin(cycle+n)*10}`"
            :stroke="n%2 ? spec.secondary:spec.primary" stroke-width="3.4" stroke-linecap="round"/>
          <path :d="`M48 67Q34 55 52 47Q84 ${34+stroke*3} 111 57Q81 ${84-stroke*3} 48 67`" :fill="spec.primary"/>
          <path d="M52 65Q80 67 109 57Q80 77 52 70Z" :fill="spec.belly"/>
          <path d="M57 48Q72 41 93 50Q81 49 71 57Z" :fill="spec.secondary" opacity=".54"/>
          <circle cx="51" cy="57" r="5" fill="#233643" :stroke="spec.belly" stroke-width="2"/>
          <circle v-for="n in 5" :key="n" :cx="60+n*6" :cy="55+n%2*4" r="1.5" :fill="spec.accent"/>
        </g>
        <g v-else-if="spec.shape === 'octopus' || spec.shape === 'jellyfish'">
          <path v-for="n in 8" :key="n" :d="`M${33+n*6} 52q${(n-4)*4} 17 ${8*Math.sin(cycle+n)+(n-4)*3} 29t${13*Math.sin(cycle+n*.8)} ${9+(n%3)*6}`"
            :stroke="n%2? spec.secondary : spec.fin" :stroke-width="spec.shape==='octopus'?6:3" stroke-linecap="round"/>
          <g :transform="`translate(60 56) scale(${1-.08*stroke} ${1+.1*stroke}) translate(-60 -56)`">
            <path :d="spec.shape === 'octopus' ? 'M41 66Q19 16 60 16Q101 16 79 66Z' : 'M23 57C29 9 91 9 97 57Q77 69 60 60Q43 69 23 57Z'" :fill="spec.primary"/>
            <path d="M34 47Q59 23 85 47Q65 41 58 54Q51 41 34 47" :fill="spec.belly" opacity=".53"/>
            <path v-if="spec.crown" d="M46 28L46 15L55 21L60 10L66 21L75 15L74 28Z" :fill="spec.accent"/>
            <circle v-for="x in [49,71]" :key="x" :cx="x" cy="54" r="3" fill="#213445"/>
          </g>
        </g>
        <g v-else-if="spec.shape === 'seahorse'">
          <path d="M51 53L27 41Q24 60 49 67Z" :transform="`rotate(${stroke*19} 50 55)`" :fill="spec.fin"/>
          <path d="M51 73C37 86 37 110 56 110C74 110 80 91 65 88Q51 86 54 98Q55 92 64 94C74 97 58 111 50 98Q45 87 67 77Z" :transform="`rotate(${stroke*7} 58 75)`" :fill="spec.secondary"/>
          <path d="M44 32L32 25L49 22L47 11L63 20Q81 19 81 33L98 40L94 47L70 43L64 40Q85 66 59 84L44 79L35 72L42 66L31 58L42 51L35 42Z" :fill="spec.primary"/>
          <path d="M58 39Q80 65 54 81Q65 67 54 53Z" :fill="spec.belly"/>
          <path d="M42 47L55 50M41 57L57 60M44 67L58 70" :stroke="spec.accent" stroke-width="3"/>
          <path v-if="spec.crown" d="M64 22L82 5L73 24Z" :fill="spec.accent"/>
          <circle cx="70" cy="31" r="3.4" fill="#183442" :stroke="spec.belly"/>
        </g>
        <g v-else-if="spec.shape === 'turtle'">
          <path d="M29 58L10 44L35 46L51 55Z" :fill="spec.fin"/>
          <path d="M72 56Q62 27 91 19L84 52Z" :transform="`rotate(${stroke*21} 73 55)`" :fill="spec.secondary"/>
          <path d="M77 57Q104 38 114 58Q112 68 93 68L72 72Z" :fill="spec.primary"/>
          <path d="M80 65Q102 68 114 58Q109 70 78 72Z" :fill="spec.belly"/>
          <path d="M32 65Q17 65 11 86Q31 83 43 70Z" :transform="`rotate(${-stroke*14} 34 65)`" :fill="spec.secondary"/>
          <path d="M15 61Q53 3 94 59L77 74L42 74Z" :fill="spec.secondary"/>
          <path d="M16 61Q63 69 94 59L78 73Q49 86 16 61Z" :fill="spec.belly"/>
          <path d="M30 55L39 40L49 47L45 59ZM51 45L46 35L64 35L73 44L67 59L49 59ZM75 45L86 56L71 59Z" :fill="spec.primary"/>
          <path d="M80 61Q87 78 49 97Q52 70 69 62Z" :transform="`rotate(${stroke*26} 74 64)`" :fill="spec.fin"/>
          <circle cx="102" cy="55" r="2.6" fill="#132f38" :stroke="spec.belly"/>
        </g>
        <g v-else-if="code === 'LOTUS_FROG'">
          <path d="M56 55Q31 34 23 56L43 72L9 81L45 82L66 68Z" :fill="spec.secondary" :transform="`rotate(${stroke*15} 54 61)`"/>
          <path d="M28 57Q41 40 72 44Q84 23 93 46L111 56Q99 75 51 72Z" :fill="spec.primary"/>
          <path d="M38 65Q86 68 111 56Q94 79 39 71Z" :fill="spec.belly"/>
          <path d="M81 55L66 75L84 85" :stroke="spec.fin" stroke-width="6" stroke-linejoin="round"/>
          <circle cx="84" cy="43" r="5" fill="#223537" :stroke="spec.belly"/>
        </g>
        <!-- SALAMANDER -->
        <g v-else-if="spec.shape === 'salamander'">
          <path :transform="`rotate(${stroke*18} 32 63)`" d="M32 62 Q10 66 12 80 Q24 72 36 66 Z" :fill="spec.secondary" />
          <path d="M46 66 L38 82 M74 64 L82 80 M52 50 L44 38 M72 48 L80 38" :stroke="spec.fin" stroke-width="2" stroke-linecap="round" />
          <path d="M30 62 C44 52 72 52 94 52 C102 52 104 62 94 64 C74 66 46 68 30 62 Z" :fill="spec.primary" />
          <circle cx="52" cy="57" r="2.8" :fill="spec.accent" />
          <circle cx="66" cy="56" r="3" :fill="spec.accent" />
          <circle cx="92" cy="55" r="2.8" fill="#67594A" />
          <circle cx="92.8" cy="54.2" r="0.9" fill="#FFFFFF" />
        </g>

        <!-- SNAIL -->
        <g v-else-if="spec.shape === 'snail'">
          <path d="M24 82 C36 78 78 78 96 74 C102 74 102 86 90 86 L28 86 Z" :fill="spec.belly" />
          <g :transform="`rotate(${stroke*8} 92 74)`">
            <path d="M90 74 L96 62 M95 75 L103 65" :stroke="spec.belly" stroke-width="2.5" stroke-linecap="round" />
            <circle cx="96" cy="61" r="2.2" fill="#67594A" />
          </g>
          <path v-if="code.endsWith('HERMIT_CRAB')" d="M54 66L31 87M63 68L47 89M72 68L66 89M80 68L85 87M76 71L99 76L108 68" :stroke="spec.fin" stroke-width="5" stroke-linecap="round" :transform="`rotate(${stroke*5} 58 66)`"/>
          <circle cx="56" cy="58" r="24" :fill="spec.primary" />
          <path d="M56 58 m-14 0 a 14 14 0 1 0 28 0 a 10 10 0 1 0 -20 0 a 5 5 0 1 0 10 0" :stroke="spec.secondary" stroke-width="2" stroke-linecap="round" fill="none" />
          <ellipse v-if="spec.moss" cx="46" cy="40" rx="8" ry="4" :fill="spec.accent" />
        </g>

        <!-- STARFISH -->
        <g v-else-if="spec.shape === 'starfish'">
          <path :d="`M60 ${16+stroke*3} L71 42 L100 ${45-stroke*3} L78 64 L${85+stroke*3} 92 L60 77 L${35+stroke*3} 92 L42 64 L20 ${45+stroke*3} L49 42 Z`" :fill="spec.primary" stroke-linejoin="round" />
          <path d="M60 28 L66 46 L86 48 L72 60 L76 80 L60 70 L44 80 L48 60 L34 48 L54 46 Z" :fill="spec.fin" opacity="0.5" />
          <circle cx="60" cy="56" r="4" :fill="spec.accent" />
          <circle cx="60" cy="40" r="2.5" :fill="spec.accent" />
          <circle cx="46" cy="52" r="2.5" :fill="spec.accent" />
          <circle cx="74" cy="52" r="2.5" :fill="spec.accent" />
          <circle cx="54" cy="54" r="2.4" fill="#67594A" />
          <circle cx="66" cy="54" r="2.4" fill="#67594A" />
        </g>

        <!-- SEA URCHIN -->
        <g v-else-if="spec.shape === 'urchin'">
          <path :transform="`rotate(${stroke*4} 60 58)`" d="M60 14 L64 38 L86 22 L74 44 L102 42 L80 56 L104 68 L78 70 L94 92 L68 78 L64 104 L56 78 L34 94 L46 72 L18 72 L40 58 L16 44 L44 46 L32 24 L54 38 Z" :fill="spec.secondary" />
          <circle cx="60" cy="58" r="22" :fill="spec.primary" />
          <circle cx="52" cy="56" r="3" fill="#67594A" />
          <circle cx="68" cy="56" r="3" fill="#67594A" />
          <circle cx="53" cy="55" r="1" fill="#FFFFFF" />
          <circle cx="69" cy="55" r="1" fill="#FFFFFF" />
        </g>

        <!-- LUSH LAYERED SEAWEED / KELP -->
        <g v-else-if="spec.shape === 'seaweed'">
          <ellipse cx="60" cy="99" rx="28" ry="8" fill="#DCE3DC" opacity="0.45" />
          <!-- Shaded river base stones -->
          <ellipse cx="44" cy="95" rx="14" ry="7" fill="#64748B" />
          <ellipse cx="75" cy="95" rx="13" ry="6.5" fill="#475569" />
          <ellipse cx="60" cy="97" rx="15" ry="7.5" :fill="spec.accent" />
          <!-- Outer swaying kelp fronds -->
          <path d="M40 93 Q24 68 38 45 Q47 32 36 22 Q48 28 45 48 Q35 70 47 93 Z" :fill="spec.secondary" />
          <path d="M77 93 Q94 70 81 48 Q73 34 83 24 Q71 30 74 50 Q83 72 70 93 Z" :fill="spec.secondary" />
          <!-- Bright middle fronds -->
          <path d="M51 94 Q38 66 50 42 Q58 26 48 14 Q61 24 57 46 Q48 68 58 94 Z" :fill="spec.belly" />
          <path d="M62 94 Q76 66 64 42 Q56 26 67 13 Q76 28 70 48 Q80 70 67 94 Z" :fill="spec.primary" />
          <!-- Frond highlights & rising tiny oxygen bubbles -->
          <path d="M62 84 Q68 62 63 40 Q60 28 65 20" stroke="#FFFFFF" stroke-width="1.8" stroke-linecap="round" opacity="0.45" fill="none" />
          <circle cx="42" cy="20" r="2.8" fill="#E0F2FE" opacity="0.85" />
          <circle cx="77" cy="18" r="2.2" fill="#E0F2FE" opacity="0.85" />
        </g>

        <!-- SCALLOP SHELL -->
        <g v-else-if="spec.shape === 'shell'">
          <ellipse cx="60" cy="98" rx="26" ry="7" fill="#DCE3DC" opacity="0.45" />
          <path d="M44 85 L76 85 L69 97 L51 97 Z" :fill="spec.secondary" />
          <path d="M18 60 C18 32 39 21 60 21 C81 21 102 32 102 60 C97 76 83 89 60 89 C37 89 23 76 18 60 Z" :fill="spec.primary" />
          <path d="M60 87 L32 39 M60 87 L46 27 M60 87 L60 23 M60 87 L74 27 M60 87 L88 39" :stroke="spec.secondary" stroke-width="2.6" stroke-linecap="round" />
          <path d="M27 57 C34 71 86 71 93 57" :stroke="spec.belly" stroke-width="2" stroke-linecap="round" opacity="0.8" fill="none" />
          <path d="M35 39 C44 31 54 28 65 28" stroke="#FFFFFF" stroke-width="2.6" stroke-linecap="round" opacity="0.55" fill="none" />
        </g>

        <!-- PEARL CLAM -->
        <g v-else-if="spec.shape === 'pearl_clam'">
          <ellipse cx="60" cy="95" rx="34" ry="8" fill="#DCE3DC" opacity="0.45" />
          <path d="M20 59 C22 28 41 18 60 18 C79 18 98 28 100 59 Z" :fill="spec.primary" />
          <path d="M60 58 L35 30 M60 58 L48 22 M60 58 L60 20 M60 58 L72 22 M60 58 L85 30" :stroke="spec.fin" stroke-width="2.2" stroke-linecap="round" />
          <ellipse cx="60" cy="72" rx="40" ry="20" :fill="spec.secondary" />
          <ellipse cx="60" cy="69" rx="31" ry="14" :fill="spec.primary" />
          <!-- Shining Pearl with specular highlight -->
          <circle cx="60" cy="59" r="15" :fill="spec.belly" />
          <circle cx="54" cy="53" r="5" fill="#FFFFFF" opacity="0.9" />
          <circle cx="66" cy="63" r="2.2" :fill="spec.accent" opacity="0.85" />
          <path d="M28 32 L30 36 L34 38 L30 40 L28 44 L26 40 L22 38 L26 36 Z" fill="#FEF08A" />
        </g>

        <g v-else-if="spec.shape === 'coral'" stroke-linecap="round" stroke-linejoin="round">
          <path d="M57 89Q63 54 53 21M57 56Q75 48 72 29M56 43L39 29" :stroke="spec.secondary" stroke-width="10"/>
          <path d="M49 88Q28 72 31 45M32 63L17 52M67 89Q86 76 88 45M84 66L101 51" :stroke="spec.primary" stroke-width="9"/>
          <path d="M22 94Q30 78 48 84Q67 73 81 85L97 93Z" fill="#466272"/>
          <path d="M54 78L59 69L63 78L75 80L66 87L68 98L58 92L47 98L50 87L42 79Z" :fill="spec.accent"/>
        </g>

        <!-- CONCH SHELL -->
        <g v-else-if="spec.shape === 'conch'">
          <ellipse cx="60" cy="95" rx="28" ry="7" fill="#DCE3DC" opacity="0.45" />
          <path d="M46 33 L41 18 L57 27 L66 15 L75 28" :fill="spec.secondary" />
          <path d="M22 72 C22 43 47 25 72 25 C89 25 99 40 95 61 C88 82 62 95 37 93 C27 91 22 83 22 72 Z" :fill="spec.primary" />
          <ellipse cx="70" cy="64" rx="18" ry="22" transform="rotate(-18 70 64)" :fill="spec.belly" />
          <ellipse cx="72" cy="65" rx="10" ry="14" transform="rotate(-18 72 65)" :fill="spec.fin" opacity="0.85" />
          <path d="M32 56 C42 42 54 37 66 36" stroke="#FFFFFF" stroke-width="2.4" stroke-linecap="round" opacity="0.55" fill="none" />
        </g>

        <g v-else-if="spec.shape === 'anchor'" transform="rotate(15 60 60)">
          <circle cx="60" cy="22" r="10" :stroke="spec.secondary" stroke-width="7"/>
          <path d="M54 31H66V84Q84 80 89 68L80 66L102 51L104 78L98 74Q88 95 60 102Q31 95 22 74L16 78L18 51L40 66L31 68Q36 80 54 84Z" :fill="spec.secondary"/>
          <path d="M60 31H66V84Q82 81 89 68L80 66L102 51Q98 83 60 94ZM18 51L40 66L31 68Q36 80 54 84Q26 81 18 51Z" :fill="spec.primary"/>
          <rect x="31" y="37" width="58" height="10" rx="3" :fill="spec.primary"/>
          <path d="M52 49L68 43M52 56L68 50M52 63L68 57" stroke="#d6ad6e" stroke-width="5" stroke-linecap="round"/>
        </g>

        <g v-else-if="spec.shape === 'sandal'" transform="rotate(-25 60 60)">
          <path d="M36 38C37 5 90 7 86 42L80 83C77 113 42 111 41 85Z" :fill="spec.secondary"/>
          <path d="M36 35C37 5 90 7 86 39L80 76C77 106 42 104 41 78Z" :fill="spec.primary"/>
          <path d="M39 61Q40 42 60 35Q80 42 83 61" :stroke="spec.belly" stroke-width="8" stroke-linejoin="round"/>
          <circle cx="60" cy="35" r="4" :fill="spec.secondary"/>
          <path v-if="spec.moss" d="M54 88Q48 75 61 78Q64 65 80 74L77 87Z" :fill="spec.fin"/>
        </g>

        <!-- RIVER PEBBLE -->
        <g v-else-if="spec.shape === 'pebble'">
          <ellipse cx="62" cy="92" rx="34" ry="8" fill="#DCE3DC" opacity="0.45" />
          <ellipse cx="64" cy="70" rx="34" ry="22" :fill="spec.secondary" />
          <ellipse cx="56" cy="61" rx="30" ry="19" :fill="spec.primary" />
          <ellipse cx="48" cy="53" rx="13" ry="6" :fill="spec.belly" opacity="0.85" />
          <circle cx="77" cy="74" r="9" :fill="spec.fin" />
        </g>

        <g v-else-if="spec.shape === 'bamboo'">
          <path d="M27 83C16 40 51 23 105 17Q84 28 83 49L73 52L81 54Q61 96 27 83Z" :fill="spec.primary"/>
          <path d="M27 83Q49 48 105 17Q84 28 83 49L73 52L81 54Q61 96 27 83Z" :fill="spec.secondary"/>
          <path d="M13 103Q42 56 90 28M48 61L46 42M48 61L69 60M32 78L53 76" :stroke="spec.belly" stroke-width="3.5" stroke-linecap="round"/>
        </g>
        <g v-else-if="spec.shape === 'moss_branch'">
          <path d="M14 82L32 68L24 44L34 39L43 61L67 44L75 19L84 22L80 39L104 33L108 44L77 54L50 76L72 79L78 89L42 85L24 99Z" :fill="spec.secondary"/>
          <path d="M14 82L32 68L24 44L32 42L41 66L73 44L104 33L93 43L69 51L19 91Z" :fill="spec.primary"/>
          <path d="M37 66Q32 49 48 49Q48 33 64 35Q74 23 84 35L63 54Q66 78 58 66L54 61Z" :fill="spec.fin"/>
          <path d="M42 55Q38 48 48 49Q48 33 64 35Q74 23 84 35L67 41Z" :fill="spec.accent"/>
        </g>

        <!-- MYTHIC ORB -->
        <g v-else-if="spec.shape === 'orb'">
          <ellipse cx="60" cy="96" rx="25" ry="6.5" fill="#DCE3DC" opacity="0.45" />
          <circle cx="60" cy="58" r="32" :fill="spec.primary" />
          <circle cx="60" cy="58" r="24" :fill="spec.secondary" opacity="0.4" />
          <path v-if="code === 'H3_TRIDENT_PEARL'" d="M58 75V61Q43 60 45 42L52 50L48 49Q49 57 58 57V43L55 44L60 34L65 44L62 43V57Q71 57 72 49L68 50L75 42Q77 60 62 61V75Z" :fill="spec.belly"/>
          <path v-else-if="code === 'NINE_TAIL_ORB'" d="M60 77Q39 77 43 47L53 52Q47 43 58 33Q60 46 67 50L74 43Q83 65 60 77Z" :fill="spec.fin"/>
          <path v-else d="M44 68Q39 40 77 42Q76 69 50 67L65 51Z" :fill="spec.fin"/>
          <circle cx="48" cy="44" r="8" :fill="spec.belly" opacity="0.9" />
          <circle cx="44" cy="41" r="3.2" fill="#FFFFFF" />
        </g>

        <!-- HOLYY JADE / FOX SEAL -->
        <g v-else-if="spec.shape === 'jade_seal'">
          <ellipse cx="60" cy="96" rx="26" ry="6.5" fill="#DCE3DC" opacity="0.45" />
          <rect x="33" y="37" width="54" height="54" rx="12" :fill="spec.primary" />
          <rect x="40" y="44" width="40" height="40" rx="8" :fill="spec.secondary" />
          <path d="M45 50 L53 56 L67 56 L75 50 L73 68 L60 77 L47 68 Z" :fill="spec.fin" />
          <path d="M52 60 L60 75 L68 60 Z" :fill="spec.belly" />
          <path d="M60 22 L60 37" :stroke="spec.accent" stroke-width="2" stroke-linecap="round" />
          <circle cx="60" cy="21" r="6" :fill="spec.accent" />
        </g>

        <!-- HOLYY OCEAN CROWN -->
        <g v-else-if="spec.shape === 'crown'">
          <ellipse cx="60" cy="93" rx="32" ry="7" fill="#DCE3DC" opacity="0.45" />
          <path d="M24 82 L19 37 L44 56 L60 25 L76 56 L101 37 L96 82 Z" :fill="spec.primary" />
          <rect x="23" y="73" width="74" height="15" rx="5" :fill="spec.secondary" />
          <circle cx="19" cy="35" r="5" :fill="spec.belly" />
          <circle cx="60" cy="23" r="6" :fill="spec.fin" />
          <circle cx="101" cy="35" r="5" :fill="spec.belly" />
          <circle cx="44" cy="80.5" r="4" :fill="spec.fin" />
          <circle cx="60" cy="80.5" r="5" :fill="spec.accent" />
          <circle cx="76" cy="80.5" r="4" :fill="spec.fin" />
        </g>

        <!-- RUBBER DUCK -->
        <g v-else-if="spec.shape === 'rubber_duck'">
          <ellipse cx="58" cy="95" rx="30" ry="7" fill="#DCE3DC" opacity="0.45" />
          <path d="M26 70 C24 54 38 50 56 54 C74 58 86 58 90 66 C94 82 78 92 56 92 C36 92 26 84 26 70 Z" :fill="spec.primary" />
          <path d="M36 74 C44 84 72 86 86 74 C82 86 70 92 54 92 C40 92 32 84 36 74 Z" :fill="spec.secondary" opacity="0.55" />
          <path d="M40 66 C52 60 66 64 66 74 C56 80 42 78 40 66 Z" :fill="spec.belly" />
          <circle cx="70" cy="40" r="18" :fill="spec.primary" />
          <path d="M62 24 Q68 14 76 22 Q72 26 62 24 Z" :fill="spec.fin" />
          <circle cx="77" cy="37" r="3.2" fill="#67594A" />
          <circle cx="78" cy="36" r="1.1" fill="#FFFFFF" />
          <path d="M84 39 C96 36 102 42 96 47 C90 48 84 46 84 44 Z" :fill="spec.accent" />
          <path d="M84 44 L95 45 C92 49 85 48 84 44 Z" fill="#C2410C" />
        </g>

        <!-- CATTAIL REED -->
        <g v-else-if="spec.shape === 'cattail'">
          <ellipse cx="60" cy="97" rx="26" ry="7" fill="#DCE3DC" opacity="0.45" />
          <ellipse cx="60" cy="95" rx="19" ry="6.5" :fill="spec.belly" />
          <path d="M56 94 Q38 66 26 42 Q44 62 60 94 Z" :fill="spec.primary" />
          <path d="M64 94 Q84 68 96 46 Q78 66 60 94 Z" :fill="spec.secondary" />
          <path d="M58 94 Q50 56 44 26 Q56 54 62 94 Z" :fill="spec.primary" />
          <line x1="56" y1="94" x2="48" y2="20" :stroke="spec.secondary" stroke-width="2" stroke-linecap="round" />
          <line x1="63" y1="94" x2="74" y2="28" :stroke="spec.secondary" stroke-width="2" stroke-linecap="round" />
          <rect x="44" y="24" width="10" height="24" rx="5" transform="rotate(-6 49 36)" :fill="spec.fin" />
          <rect x="68" y="30" width="9" height="22" rx="4.5" transform="rotate(8 72 41)" :fill="spec.fin" />
        </g>

        <g v-else-if="spec.shape === 'ship_wheel'" transform="rotate(15 60 60)">
          <path v-for="i in 8" :key="i" :transform="`rotate(${i*45} 60 60)`" d="M56 60V22Q49 9 60 9Q71 9 64 22V60Z" :fill="spec.secondary"/>
          <circle cx="60" cy="60" r="32" :stroke="spec.primary" stroke-width="10"/>
          <circle cx="60" cy="60" r="12" :fill="spec.accent"/>
          <circle cx="60" cy="60" r="5" :fill="spec.belly"/>
          <path v-if="spec.moss" d="M78 73Q92 61 97 75Q94 91 73 84Z" :fill="spec.fin"/>
        </g>

        <g v-else-if="code === 'H2_WOODEN_CUP'" transform="rotate(-18 60 60)">
          <rect x="69" y="42" width="33" height="37" rx="12" :stroke="spec.secondary" stroke-width="10"/>
          <path d="M19 31H81L77 89Q53 103 25 89Z" :fill="spec.primary"/>
          <path d="M55 34H81L77 89L55 95Z" :fill="spec.secondary"/>
          <path d="M32 36L35 89M45 38L46 84" :stroke="spec.belly" stroke-width="3" opacity=".44"/>
          <path d="M21 47Q51 58 80 47M24 77Q50 88 78 77" :stroke="spec.belly" stroke-width="6"/>
          <ellipse cx="50" cy="31" rx="29" ry="9" :fill="spec.accent" :stroke="spec.belly" stroke-width="4"/>
        </g>

        <g v-else-if="spec.shape === 'barrel'">
          <ellipse cx="62" cy="94" rx="30" ry="7" fill="#DCE3DC" opacity="0.45" />
          <g transform="rotate(-18 60 60)">
            <ellipse cx="60" cy="60" rx="34" ry="26" :fill="spec.primary" />
            <path d="M36 40 Q60 44 84 40 M32 54 Q60 58 88 54 M32 68 Q60 72 88 68 M36 80 Q60 82 84 80" :stroke="spec.secondary" stroke-width="2.2" fill="none" />
            <path d="M40 36 C36 52 36 68 40 84 M80 36 C84 52 84 68 80 84" :stroke="spec.belly" stroke-width="5.5" stroke-linecap="round" fill="none" />
            <ellipse cx="32" cy="60" rx="7" ry="18" :fill="spec.accent" />
            <path v-if="spec.moss" d="M52 48 Q64 42 70 54 Q62 64 50 58 Z" :fill="spec.fin" />
          </g>
        </g>

        <!-- SNORKEL MASK -->
        <g v-else-if="spec.shape === 'snorkel'">
          <ellipse cx="56" cy="92" rx="28" ry="6.5" fill="#0F172A" opacity="0.2" />
          <path d="M24 58 C18 30 56 18 82 34" stroke-linecap="round" fill="none" />
          <path d="M22 54 C22 44 74 44 74 54 C74 68 62 74 52 68 C48 65 48 65 44 68 C34 74 22 68 22 54 Z" :fill="spec.primary" />
          <path d="M27 54 C27 48 69 48 69 54 C69 63 60 68 52 63 C48 60 48 60 44 63 C36 68 27 63 27 54 Z" :fill="spec.belly" />
          <path d="M32 51 L42 61 M54 51 L62 61" stroke="#FFFFFF" stroke-width="2.5" stroke-linecap="round" opacity="0.75" />
          <path d="M62 84 C74 88 86 78 88 60 L94 26" stroke-linecap="round" fill="none" />
          <path d="M62 84 C74 88 86 78 88 60 L94 26" :stroke="spec.secondary" stroke-width="6.5" stroke-linecap="round" fill="none" />
          <path d="M92 34 L95 22" :stroke="spec.fin" stroke-width="2" stroke-linecap="round" />
          <rect x="52" y="79" width="12" height="8" rx="4" :fill="spec.accent" />
        </g>

        <!-- DIVING HELMET -->
        <g v-else-if="spec.shape === 'diving_helmet'">
          <ellipse cx="60" cy="99" rx="34" ry="7" fill="#DCE3DC" opacity="0.45" />
          <path d="M26 88 C28 74 92 74 94 88 L98 96 C78 102 42 102 22 96 Z" :fill="spec.secondary" />
          <circle cx="60" cy="54" r="30" :fill="spec.primary" />
          <ellipse cx="60" cy="24" rx="14" ry="5" :fill="spec.fin" />
          <circle cx="52" cy="54" r="15" :fill="spec.fin" />
          <circle cx="52" cy="54" r="11" :fill="spec.belly" />
          <ellipse cx="49" cy="51" rx="4" ry="2" :fill="spec.accent" />
          <ellipse cx="55" cy="57" rx="3.5" ry="2" fill="#F43F5E" />
          <circle cx="79" cy="54" r="8" :fill="spec.secondary" />
          <path d="M74 54 L84 54 M79 49 L79 59" :stroke="spec.fin" stroke-width="2" />
          <circle cx="38" cy="86" r="2.5" :fill="spec.fin" />
          <circle cx="60" cy="88" r="2.5" :fill="spec.fin" />
          <circle cx="82" cy="86" r="2.5" :fill="spec.fin" />
        </g>

        <!-- RAIN BOOT -->
        <g v-else-if="spec.shape === 'boot'">
          <ellipse cx="60" cy="96" rx="28" ry="6.5" fill="#DCE3DC" opacity="0.45" />
          <path v-if="spec.moss" d="M46 34 Q34 18 28 24 Q36 32 46 36 Z" :fill="spec.fin" />
          <path v-if="spec.moss" d="M50 34 Q54 16 62 20 Q58 30 50 36 Z" :fill="spec.fin" />
          <rect x="38" y="34" width="28" height="46" rx="5" :fill="spec.primary" />
          <path d="M38 72 L78 74 C88 75 90 88 78 90 L38 90 Z" :fill="spec.primary" />
          <rect x="36" y="88" width="48" height="7" rx="3.5" :fill="spec.accent" />
          <rect x="36" y="32" width="32" height="7" rx="3.5" :fill="spec.secondary" />
          <circle cx="48" cy="48" r="3" :fill="spec.belly" opacity="0.9" />
          <circle cx="58" cy="58" r="3" :fill="spec.belly" opacity="0.9" />
          <circle cx="47" cy="68" r="3" :fill="spec.belly" opacity="0.9" />
          <circle cx="68" cy="80" r="2.5" :fill="spec.belly" opacity="0.9" />
        </g>

      </g>
    </g>
    <use v-if="!sprite && reverse > 0" :href="'#'+uid+'-side'" transform="translate(120 0) scale(-1 1)" :opacity="reverse" />
    <path v-if="shiny && !locked" d="M24 18L26 26L34 28L26 30L24 38L22 30L14 28L22 26ZM96 81L98 87L104 89L98 91L96 97L94 91L88 89L94 87Z" fill="#fff5bd"/>
    </svg>
  </span>
</template>

<style scoped>
.original-art { display: inline-grid; vertical-align: middle; }
.original-art:not(.w-full) { width: var(--art-size); height: var(--art-size); }
.original-art > * { grid-area: 1/1; width: 100%; height: 100%; object-fit: contain; min-width: 0; min-height: 0; }
.aquatic-art { display: block; filter: saturate(.68) contrast(.95); }
.iridescent { filter: drop-shadow(0 0 3px #fff4a38c); }
.prismatic :deep(:is(img, canvas)) { filter: hue-rotate(105deg) saturate(1.45) brightness(1.12); }
.locked { filter: brightness(0); opacity: .2; }
</style>
