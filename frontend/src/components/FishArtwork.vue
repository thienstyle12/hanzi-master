<script lang="ts">
let svgUidSeq = 0
</script>

<script setup lang="ts">
import { computed } from 'vue'
import { getFishArtSpec, getShinyArtSpec } from '../data/fishArtworkCatalog'
import { getFishSpriteUrl } from '../data/fishSpriteCatalog'

const props = withDefaults(
  defineProps<{
    code: string
    size?: number
    locked?: boolean
    shiny?: boolean
  }>(),
  {
    size: 88,
    locked: false,
    shiny: false,
  },
)

const instanceUid = ++svgUidSeq
const shinySpec = computed(() => (props.shiny ? getShinyArtSpec(props.code) : null))
const spec = computed(() => shinySpec.value ?? getFishArtSpec(props.code))
const spriteUrl = computed(() => getFishSpriteUrl(props.code))
const uid = computed(() => `fa-${instanceUid}-${props.code.replace(/[^a-zA-Z0-9_-]/g, '')}`)

const spriteStyle = computed(() => {
  if (props.locked) {
    return { filter: 'brightness(0) saturate(0) opacity(0.2)' }
  }
  if (props.shiny) {
    return {
      filter: 'hue-rotate(28deg) saturate(1.28) brightness(1.08) drop-shadow(0 0 6px rgba(253, 224, 71, 0.72))',
    }
  }
  return undefined
})
</script>

<template>
  <img
    v-if="spriteUrl"
    :src="spriteUrl"
    :alt="props.code"
    :width="props.size"
    :height="props.size"
    draggable="false"
    decoding="async"
    class="select-none shrink-0 object-contain transition-transform duration-300 pointer-events-none"
    :style="spriteStyle"
  />
  <svg
    v-else
    :width="props.size"
    :height="props.size"
    viewBox="0 0 120 120"
    fill="none"
    xmlns="http://www.w3.org/2000/svg"
    class="select-none shrink-0 transition-transform duration-300"
    :style="
      props.locked
        ? { filter: 'brightness(0) saturate(0) opacity(0.2)' }
        : { filter: 'saturate(0.76) contrast(0.96)' }
    "
  >
    <defs>
      <clipPath :id="`${uid}-clip-slender`">
        <path d="M22 60 C34 38 78 35 103 58 C84 79 38 80 22 60 Z" />
      </clipPath>
      <clipPath :id="`${uid}-clip-round`">
        <ellipse cx="64" cy="60" rx="34" ry="26" />
      </clipPath>
      <clipPath :id="`${uid}-clip-koi`">
        <path d="M26 60 C38 35 76 34 102 58 C84 82 40 83 26 60 Z" />
      </clipPath>
    </defs>

    <g>
    <!-- 1. SLENDER FISH -->
    <g v-if="spec.shape === 'fish_slender'">
      <!-- Dorsal & Ventral Fins -->
      <path d="M44 43 Q58 22 76 41 Z" :fill="spec.fin" />
      <path d="M45 73 Q55 90 66 74 Z" :fill="spec.secondary" />
      <!-- Tail Fin -->
      <path d="M27 60 L9 40 Q15 60 9 80 Z" :fill="spec.fin" />
      <!-- Body -->
      <g :clip-path="`url(#${uid}-clip-slender)`">
        <rect x="18" y="34" width="88" height="52" :fill="spec.primary" />
        <ellipse cx="66" cy="76" rx="38" ry="15" :fill="spec.belly" />
        <path d="M22 46 Q62 32 103 52 L103 34 L22 34 Z" :fill="spec.secondary" opacity="0.45" />
        <!-- Patterns -->
        <template v-if="spec.pattern === 'stripes'">
          <path d="M24 53 Q62 48 92 54 L92 59 Q62 54 24 58 Z" :fill="spec.accent" opacity="0.82" />
          <path d="M48 39 L43 79 L50 79 L55 39 Z" :fill="spec.secondary" opacity="0.4" />
          <path d="M64 38 L59 80 L66 80 L71 38 Z" :fill="spec.secondary" opacity="0.4" />
        </template>
        <template v-else-if="spec.pattern === 'spots'">
          <circle cx="44" cy="52" r="3.2" :fill="spec.accent" opacity="0.7" />
          <circle cx="57" cy="49" r="2.8" :fill="spec.accent" opacity="0.7" />
          <circle cx="68" cy="55" r="3.3" :fill="spec.accent" opacity="0.7" />
          <circle cx="52" cy="60" r="2.5" :fill="spec.accent" opacity="0.6" />
        </template>
        <template v-else-if="spec.pattern === 'scales'">
          <path d="M44 50 Q49 55 44 60 M54 48 Q59 53 54 58 M64 50 Q69 55 64 60 M50 58 Q55 63 50 68 M60 58 Q65 63 60 68" :stroke="spec.accent" stroke-width="2" stroke-linecap="round" opacity="0.65" />
        </template>
      </g>
      <!-- Pectoral Fin -->
      <path d="M67 62 Q54 71 58 78 Q72 72 72 64 Z" :fill="spec.fin" opacity="0.9" />
      <!-- Eye -->
      <circle cx="88" cy="55" r="4.2" fill="#67594A" />
      <circle cx="89.4" cy="53.6" r="1.4" fill="#FFFFFF" />
    </g>

    <!-- 2. ROUND TROPICAL FISH -->
    <g v-else-if="spec.shape === 'fish_round'">
      <path d="M44 38 Q62 18 82 37 Z" :fill="spec.fin" />
      <path d="M48 82 Q64 98 78 82 Z" :fill="spec.secondary" />
      <path d="M32 60 L12 42 Q18 60 12 78 Z" :fill="spec.fin" />
      <g :clip-path="`url(#${uid}-clip-round)`">
        <rect x="26" y="30" width="76" height="60" :fill="spec.primary" />
        <ellipse cx="66" cy="79" rx="32" ry="15" :fill="spec.belly" />
        <template v-if="spec.pattern === 'bands'">
          <path d="M44 33 C48 52 48 68 44 87 L56 87 C60 68 60 52 56 33 Z" :fill="spec.belly" />
          <path d="M72 33 C76 52 76 68 72 87 L83 87 C86 68 86 52 83 33 Z" :fill="spec.belly" />
          <path d="M55 33 L58 87" :stroke="spec.accent" stroke-width="2.2" />
          <path d="M71 33 L74 87" :stroke="spec.accent" stroke-width="2.2" />
        </template>
        <template v-else-if="spec.pattern === 'stripes'">
          <path d="M46 34 L42 86 L49 86 L53 34 Z" :fill="spec.accent" opacity="0.55" />
          <path d="M62 34 L58 86 L65 86 L69 34 Z" :fill="spec.accent" opacity="0.55" />
          <path d="M77 35 L73 85 L80 85 L84 35 Z" :fill="spec.accent" opacity="0.55" />
        </template>
        <template v-else-if="spec.pattern === 'scales'">
          <path d="M46 50 Q52 56 46 62 M58 47 Q64 53 58 59 M70 50 Q76 56 70 62 M52 60 Q58 66 52 72 M64 60 Q70 66 64 72" :stroke="spec.belly" stroke-width="2.2" stroke-linecap="round" opacity="0.8" />
        </template>
      </g>
      <path d="M68 62 Q54 68 58 76 Q71 71 74 64 Z" :fill="spec.fin" opacity="0.92" />
      <circle cx="84" cy="54" r="4.5" fill="#67594A" />
      <circle cx="85.5" cy="52.5" r="1.5" fill="#FFFFFF" />
    </g>

    <!-- 3. FLYING FISH -->
    <g v-else-if="spec.shape === 'fish_flying'">
      <path d="M28 60 L10 42 L18 60 L10 78 Z" :fill="spec.secondary" />
      <path d="M44 48 Q64 36 82 48 Z" :fill="spec.fin" />
      <path d="M24 60 C38 45 78 44 102 58 C84 72 40 73 24 60 Z" :fill="spec.primary" />
      <ellipse cx="64" cy="67" rx="34" ry="8" :fill="spec.belly" />
      <!-- Giant Gliding Wing Fins -->
      <path d="M68 58 C52 28 24 22 14 28 C26 42 48 54 66 61 Z" :fill="spec.fin" opacity="0.92" />
      <path d="M66 64 C52 76 34 86 24 84 C34 74 52 66 66 64 Z" :fill="spec.fin" opacity="0.85" />
      <circle cx="89" cy="55" r="4" fill="#67594A" />
      <circle cx="90.3" cy="53.7" r="1.3" fill="#FFFFFF" />
    </g>

    <!-- 4. PUFFERFISH -->
    <g v-else-if="spec.shape === 'fish_puffer'">
      <!-- Spikes -->
      <path d="M60 22 L64 32 L56 32 Z M38 30 L46 37 L40 42 Z M84 30 L80 42 L74 37 Z M26 56 L35 53 L35 61 Z M60 98 L56 88 L64 88 Z M38 90 L40 78 L46 83 Z M84 90 L74 83 L80 78 Z" :fill="spec.secondary" />
      <!-- Tail -->
      <path d="M31 60 L15 47 Q20 60 15 73 Z" :fill="spec.fin" />
      <!-- Round Body -->
      <circle cx="62" cy="60" r="30" :fill="spec.primary" />
      <path d="M36 67 C42 84 82 84 88 67 C76 74 48 74 36 67 Z" :fill="spec.belly" />
      <circle cx="52" cy="48" r="3.4" :fill="spec.accent" opacity="0.6" />
      <circle cx="64" cy="43" r="4" :fill="spec.accent" opacity="0.55" />
      <circle cx="46" cy="59" r="3" :fill="spec.accent" opacity="0.6" />
      <path d="M68 60 Q58 63 58 70 Q68 69 72 62 Z" :fill="spec.fin" />
      <circle cx="80" cy="52" r="5" fill="#67594A" />
      <circle cx="81.6" cy="50.4" r="1.7" fill="#FFFFFF" />
      <ellipse cx="92" cy="60" rx="4" ry="2.5" :fill="spec.secondary" />
    </g>

    <!-- 5. KOI / DRAGON CARP -->
    <g v-else-if="spec.shape === 'fish_dragon_koi'">
      <path d="M27 59 C16 42 5 39 7 51 C14 55 18 59 18 60 C18 61 14 65 7 69 C5 81 16 78 27 61 Z" :fill="spec.fin" />
      <path d="M46 41 Q64 20 82 40 Z" :fill="spec.fin" />
      <g :clip-path="`url(#${uid}-clip-koi)`">
        <rect x="22" y="32" width="84" height="54" :fill="spec.primary" />
        <ellipse cx="64" cy="76" rx="34" ry="12" :fill="spec.belly" />
        <template v-if="spec.pattern === 'koi'">
          <ellipse cx="52" cy="48" rx="14" ry="11" :fill="spec.secondary" />
          <ellipse cx="78" cy="50" rx="11" ry="10" :fill="spec.secondary" />
          <circle cx="64" cy="57" r="6" :fill="spec.accent" />
        </template>
        <template v-else-if="spec.pattern === 'scales'">
          <path d="M42 49 Q48 55 42 61 M53 47 Q59 53 53 59 M64 49 Q70 55 64 61 M75 49 Q81 55 75 61 M48 58 Q54 64 48 70 M59 58 Q65 64 59 70" :stroke="spec.secondary" stroke-width="2.4" stroke-linecap="round" />
        </template>
      </g>
      <path d="M68 62 C55 70 49 82 58 84 C68 82 74 71 73 63 Z" :fill="spec.fin" />
      <path v-if="spec.whiskers" d="M98 61 Q109 66 105 76 M96 63 Q104 71 99 80" :stroke="spec.secondary" stroke-width="2.2" stroke-linecap="round" />
      <circle cx="88" cy="54" r="4.3" fill="#67594A" />
      <circle cx="89.5" cy="52.5" r="1.4" fill="#FFFFFF" />
    </g>

    <!-- 6. STURGEON / LOACH -->
    <g v-else-if="spec.shape === 'fish_sturgeon'">
      <path d="M20 58 L7 43 L13 58 L7 70 Z" :fill="spec.fin" />
      <path d="M40 48 Q50 32 62 47 Z" :fill="spec.fin" />
      <path d="M16 58 C32 44 82 44 108 58 C88 71 34 73 16 58 Z" :fill="spec.primary" />
      <path d="M24 62 C44 70 82 69 101 60 C84 68 42 71 24 62 Z" :fill="spec.belly" />
      <circle cx="44" cy="54" r="3" :fill="spec.accent" />
      <circle cx="58" cy="52" r="3.4" :fill="spec.accent" />
      <circle cx="72" cy="54" r="3" :fill="spec.accent" />
      <path v-if="spec.whiskers" d="M98 63 Q106 72 100 79 M94 64 Q100 74 92 80" :stroke="spec.secondary" stroke-width="2" stroke-linecap="round" />
      <circle cx="91" cy="55" r="3.6" fill="#67594A" />
      <circle cx="92.2" cy="53.8" r="1.2" fill="#FFFFFF" />
    </g>

    <!-- 7. DOLPHIN -->
    <g v-else-if="spec.shape === 'dolphin'">
      <path d="M54 38 Q62 20 72 36 Z" :fill="spec.secondary" />
      <path d="M20 76 Q10 64 14 58 Q22 68 28 70 Q24 82 14 86 Z" :fill="spec.secondary" />
      <path d="M24 72 C32 42 66 30 92 48 C100 54 108 55 110 59 C105 64 96 63 90 66 C74 75 46 76 24 72 Z" :fill="spec.primary" />
      <path d="M36 69 C52 72 78 69 92 61 C82 58 58 57 36 69 Z" :fill="spec.belly" />
      <path d="M68 62 Q58 76 52 79 Q64 78 74 66 Z" :fill="spec.fin" />
      <circle cx="88" cy="53" r="3.8" fill="#67594A" />
      <circle cx="89.2" cy="51.8" r="1.2" fill="#FFFFFF" />
    </g>

    <!-- 8. MANTA RAY -->
    <g v-else-if="spec.shape === 'manta'">
      <path d="M36 66 L10 92" :stroke="spec.secondary" stroke-width="2" stroke-linecap="round" />
      <path d="M56 54 C46 24 24 14 14 18 C22 36 28 52 38 66 C50 82 72 98 92 104 C88 86 78 68 104 54 C96 42 76 38 56 54 Z" :fill="spec.primary" />
      <path d="M84 52 C92 50 100 44 106 42 C102 50 96 56 88 58 Z" :fill="spec.belly" />
      <circle cx="52" cy="52" r="2.8" :fill="spec.accent" opacity="0.7" />
      <circle cx="44" cy="42" r="2.5" :fill="spec.accent" opacity="0.7" />
      <circle cx="62" cy="64" r="3" :fill="spec.accent" opacity="0.7" />
      <circle cx="91" cy="52" r="3.4" fill="#67594A" />
      <circle cx="92" cy="51" r="1.1" fill="#FFFFFF" />
    </g>

    <!-- 9. WHALE SHARK -->
    <g v-else-if="spec.shape === 'whale_shark'">
      <path d="M52 44 Q62 22 72 42 Z" :fill="spec.secondary" />
      <path d="M24 62 L8 38 Q16 58 10 80 L24 66 Z" :fill="spec.secondary" />
      <path d="M20 62 C36 42 78 40 106 54 C108 62 100 68 86 71 C64 75 38 74 20 62 Z" :fill="spec.primary" />
      <path d="M28 66 C48 74 80 73 98 63 C78 65 48 66 28 66 Z" :fill="spec.belly" />
      <path d="M74 64 Q60 80 52 84 Q66 80 79 67 Z" :fill="spec.fin" />
      <!-- Star Constellation Spots -->
      <circle cx="46" cy="52" r="2.3" :fill="spec.accent" />
      <circle cx="56" cy="49" r="2" :fill="spec.accent" />
      <circle cx="66" cy="53" r="2.4" :fill="spec.accent" />
      <circle cx="76" cy="50" r="2" :fill="spec.accent" />
      <circle cx="52" cy="58" r="1.8" :fill="spec.accent" />
      <circle cx="62" cy="59" r="2.1" :fill="spec.accent" />
      <circle cx="94" cy="55" r="3.4" fill="#67594A" />
      <circle cx="95" cy="54" r="1.1" fill="#FFFFFF" />
    </g>

    <!-- 10. SHRIMP / LOBSTER / CRAYFISH -->
    <g v-else-if="spec.shape === 'shrimp'">
      <!-- Feelers -->
      <path d="M90 48 Q108 30 114 20 M92 52 Q110 42 115 36" :stroke="spec.secondary" stroke-width="2" stroke-linecap="round" />
      <!-- Legs -->
      <path d="M68 68 L62 84 M60 69 L54 85 M52 70 L46 84 M44 70 L38 82" :stroke="spec.secondary" stroke-width="2.4" stroke-linecap="round" />
      <!-- Tail fan -->
      <path d="M24 68 L10 60 L14 72 L10 82 Z" :fill="spec.fin" />
      <!-- Segmented curved body -->
      <path d="M22 68 C26 48 52 40 78 44 C90 46 98 52 96 60 C84 64 58 68 24 72 Z" :fill="spec.primary" />
      <template v-if="spec.pattern === 'bands' || spec.pattern === 'stripes'">
        <path d="M40 48 L43 68 M54 45 L56 66 M68 44 L70 64" :stroke="spec.belly" stroke-width="2" stroke-linecap="round" />
      </template>
      <!-- Claw arm -->
      <path d="M78 58 Q92 68 102 64" :stroke="spec.secondary" stroke-width="2" stroke-linecap="round" />
      <circle cx="104" cy="63" r="5" :fill="spec.fin" />
      <circle cx="88" cy="51" r="3.2" fill="#67594A" />
      <circle cx="89" cy="50" r="1" fill="#FFFFFF" />
    </g>

    <!-- 11. CRAB -->
    <g v-else-if="spec.shape === 'crab'">
      <!-- Legs -->
      <path d="M36 62 L18 54 L14 66 M34 68 L16 68 L12 79 M38 74 L22 82 L19 92" :stroke="spec.secondary" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" />
      <path d="M84 62 L102 54 L106 66 M86 68 L104 68 L108 79 M82 74 L98 82 L101 92" :stroke="spec.secondary" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" />
      <!-- Big Claws -->
      <path d="M42 52 Q32 36 30 30" :stroke="spec.secondary" stroke-width="2" stroke-linecap="round" />
      <path d="M78 52 Q88 36 90 30" :stroke="spec.secondary" stroke-width="2" stroke-linecap="round" />
      <path d="M22 24 C18 16 32 14 36 26 C32 34 22 32 22 24 Z" :fill="spec.fin" />
      <path d="M98 24 C102 16 88 14 84 26 C88 34 98 32 98 24 Z" :fill="spec.fin" />
      <!-- Carapace -->
      <ellipse cx="60" cy="64" rx="28" ry="20" :fill="spec.primary" />
      <ellipse cx="60" cy="70" rx="20" ry="10" :fill="spec.belly" opacity="0.7" />
      <template v-if="spec.pattern === 'spots'">
        <circle cx="50" cy="56" r="3" :fill="spec.accent" />
        <circle cx="62" cy="53" r="2.8" :fill="spec.accent" />
        <circle cx="71" cy="58" r="2.6" :fill="spec.accent" />
      </template>
      <!-- Eyes -->
      <circle cx="48" cy="48" r="4" fill="#67594A" />
      <circle cx="49" cy="47" r="1.3" fill="#FFFFFF" />
      <circle cx="72" cy="48" r="4" fill="#67594A" />
      <circle cx="73" cy="47" r="1.3" fill="#FFFFFF" />
    </g>

    <!-- 12. SQUID -->
    <g v-else-if="spec.shape === 'squid'">
      <path d="M60 18 L40 42 L80 42 Z" :fill="spec.fin" />
      <path d="M46 68 Q40 90 36 98 M54 70 Q52 92 50 102 M66 70 Q68 92 70 102 M74 68 Q80 90 84 98" :stroke="spec.secondary" stroke-width="2" stroke-linecap="round" />
      <path d="M45 40 C45 24 75 24 75 40 L72 72 L48 72 Z" :fill="spec.primary" />
      <circle cx="56" cy="42" r="2.6" :fill="spec.accent" opacity="0.6" />
      <circle cx="66" cy="50" r="3" :fill="spec.accent" opacity="0.6" />
      <circle cx="53" cy="62" r="3.4" fill="#67594A" />
      <circle cx="67" cy="62" r="3.4" fill="#67594A" />
      <circle cx="54" cy="61" r="1.1" fill="#FFFFFF" />
      <circle cx="68" cy="61" r="1.1" fill="#FFFFFF" />
    </g>

    <!-- 13. OCTOPUS -->
    <g v-else-if="spec.shape === 'octopus'">
      <path d="M44 64 Q26 80 18 92 M52 68 Q40 88 34 98 M60 70 Q60 92 58 102 M68 68 Q80 88 86 98 M76 64 Q94 80 102 92" :stroke="spec.primary" stroke-width="2" stroke-linecap="round" />
      <circle cx="60" cy="46" r="24" :fill="spec.primary" />
      <ellipse cx="60" cy="55" rx="16" ry="10" :fill="spec.belly" opacity="0.55" />
      <circle cx="48" cy="34" r="3.2" :fill="spec.accent" opacity="0.55" />
      <circle cx="68" cy="32" r="2.6" :fill="spec.accent" opacity="0.55" />
      <circle cx="51" cy="49" r="3.8" fill="#67594A" />
      <circle cx="69" cy="49" r="3.8" fill="#67594A" />
      <circle cx="52" cy="48" r="1.3" fill="#FFFFFF" />
      <circle cx="70" cy="48" r="1.3" fill="#FFFFFF" />
    </g>

    <!-- 14. JELLYFISH -->
    <g v-else-if="spec.shape === 'jellyfish'">
      <path d="M40 58 Q36 82 42 98 M52 60 Q48 86 52 104 M60 60 Q62 88 58 106 M68 60 Q72 86 68 104 M80 58 Q84 82 78 98" :stroke="spec.fin" stroke-width="2" stroke-linecap="round" opacity="0.85" />
      <path d="M30 58 C30 30 90 30 90 58 Q75 64 60 58 Q45 64 30 58 Z" :fill="spec.primary" />
      <path d="M36 52 C40 36 80 36 84 52 Z" :fill="spec.belly" opacity="0.45" />
      <path v-if="spec.crown" d="M46 31 L50 18 L57 26 L60 15 L63 26 L70 18 L74 31 Z" :fill="spec.accent" />
      <circle cx="51" cy="46" r="3" fill="#67594A" />
      <circle cx="69" cy="46" r="3" fill="#67594A" />
    </g>

    <!-- 15. SEAHORSE -->
    <g v-else-if="spec.shape === 'seahorse'">
      <path d="M46 48 Q28 54 34 68 Q44 68 48 56 Z" :fill="spec.fin" />
      <path d="M58 24 C74 22 76 34 86 36 C88 39 82 42 74 42 C72 50 76 62 66 76 C56 88 58 100 68 96 C74 93 70 86 64 87" :stroke="spec.primary" stroke-width="2" stroke-linecap="round" fill="none" />
      <path d="M58 24 C74 22 76 34 86 36" :stroke="spec.primary" stroke-width="2" stroke-linecap="round" />
      <path d="M66 50 L54 50 M68 60 L54 60 M65 70 L53 70" :stroke="spec.belly" stroke-width="2" stroke-linecap="round" />
      <path v-if="spec.crown" d="M52 17 L64 8 L66 20 Z" :fill="spec.accent" />
      <circle cx="68" cy="31" r="3.4" fill="#67594A" />
      <circle cx="69" cy="30" r="1.1" fill="#FFFFFF" />
    </g>

    <!-- 16. TURTLE -->
    <g v-else-if="spec.shape === 'turtle'">
      <path d="M40 44 Q24 30 22 40 Q30 50 40 52 Z" :fill="spec.fin" />
      <path d="M76 44 Q94 28 96 38 Q88 50 78 52 Z" :fill="spec.fin" />
      <path d="M36 74 Q24 88 30 92 Q40 86 44 76 Z" :fill="spec.secondary" />
      <path d="M80 74 Q92 88 86 92 Q76 86 72 76 Z" :fill="spec.secondary" />
      <path d="M54 34 C54 20 68 20 68 34 L66 42 L56 42 Z" :fill="spec.belly" />
      <ellipse cx="60" cy="60" rx="24" ry="26" :fill="spec.primary" />
      <ellipse cx="60" cy="60" rx="16" ry="18" :fill="spec.secondary" />
      <path d="M52 50 L68 50 L72 62 L60 72 L48 62 Z" :fill="spec.accent" opacity="0.65" />
      <circle cx="57" cy="27" r="2.3" fill="#67594A" />
      <circle cx="65" cy="27" r="2.3" fill="#67594A" />
    </g>

    <!-- 17. SALAMANDER -->
    <g v-else-if="spec.shape === 'salamander'">
      <path d="M32 62 Q10 66 12 80 Q24 72 36 66 Z" :fill="spec.secondary" />
      <path d="M46 66 L38 82 M74 64 L82 80 M52 50 L44 38 M72 48 L80 38" :stroke="spec.fin" stroke-width="2" stroke-linecap="round" />
      <path d="M30 62 C44 52 72 52 94 52 C102 52 104 62 94 64 C74 66 46 68 30 62 Z" :fill="spec.primary" />
      <circle cx="52" cy="57" r="2.8" :fill="spec.accent" />
      <circle cx="66" cy="56" r="3" :fill="spec.accent" />
      <circle cx="92" cy="55" r="2.8" fill="#67594A" />
      <circle cx="92.8" cy="54.2" r="0.9" fill="#FFFFFF" />
    </g>

    <!-- 18. SNAIL -->
    <g v-else-if="spec.shape === 'snail'">
      <path d="M24 82 C36 78 78 78 96 74 C102 74 102 86 90 86 L28 86 Z" :fill="spec.belly" />
      <path d="M90 74 L96 62 M95 75 L103 65" :stroke="spec.belly" stroke-width="2.5" stroke-linecap="round" />
      <circle cx="56" cy="58" r="24" :fill="spec.primary" />
      <path d="M56 58 m-14 0 a 14 14 0 1 0 28 0 a 10 10 0 1 0 -20 0 a 5 5 0 1 0 10 0" :stroke="spec.secondary" stroke-width="2" stroke-linecap="round" fill="none" />
      <ellipse v-if="spec.moss" cx="46" cy="40" rx="8" ry="4" :fill="spec.accent" />
      <circle cx="96" cy="61" r="2.2" fill="#67594A" />
    </g>

    <!-- 19. STARFISH -->
    <g v-else-if="spec.shape === 'starfish'">
      <path d="M60 16 L71 42 L100 45 L78 64 L85 92 L60 77 L35 92 L42 64 L20 45 L49 42 Z" :fill="spec.primary" stroke-linejoin="round" />
      <path d="M60 28 L66 46 L86 48 L72 60 L76 80 L60 70 L44 80 L48 60 L34 48 L54 46 Z" :fill="spec.fin" opacity="0.5" />
      <circle cx="60" cy="56" r="4" :fill="spec.accent" />
      <circle cx="60" cy="40" r="2.5" :fill="spec.accent" />
      <circle cx="46" cy="52" r="2.5" :fill="spec.accent" />
      <circle cx="74" cy="52" r="2.5" :fill="spec.accent" />
      <circle cx="54" cy="54" r="2.4" fill="#67594A" />
      <circle cx="66" cy="54" r="2.4" fill="#67594A" />
    </g>

    <!-- 20. SEA URCHIN -->
    <g v-else-if="spec.shape === 'urchin'">
      <path d="M60 14 L64 38 L86 22 L74 44 L102 42 L80 56 L104 68 L78 70 L94 92 L68 78 L64 104 L56 78 L34 94 L46 72 L18 72 L40 58 L16 44 L44 46 L32 24 L54 38 Z" :fill="spec.secondary" />
      <circle cx="60" cy="58" r="22" :fill="spec.primary" />
      <circle cx="52" cy="56" r="3" fill="#67594A" />
      <circle cx="68" cy="56" r="3" fill="#67594A" />
      <circle cx="53" cy="55" r="1" fill="#FFFFFF" />
      <circle cx="69" cy="55" r="1" fill="#FFFFFF" />
    </g>

    <!-- 21. MYTHIC DRAGON -->
    <g v-else-if="spec.shape === 'dragon'">
      <path d="M22 76 C12 58 28 38 46 50 C60 60 70 42 84 44 C94 46 102 52 96 62 C82 72 68 88 44 84 C32 82 26 84 22 76 Z" :fill="spec.primary" />
      <path d="M40 38 L46 28 L52 40 L60 30 L66 42 L74 30 L78 42" :stroke="spec.accent" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" />
      <path d="M88 42 L102 28 M84 44 L94 26" :stroke="spec.accent" stroke-width="2" stroke-linecap="round" />
      <path d="M96 58 Q108 66 104 78" :stroke="spec.fin" stroke-width="2.2" stroke-linecap="round" />
      <circle cx="88" cy="52" r="3.6" fill="#67594A" />
      <circle cx="89" cy="51" r="1.2" fill="#FFFFFF" />
    </g>

    <!-- 22. LUSH LAYERED SEAWEED / KELP -->
    <g v-else-if="spec.shape === 'seaweed'">
      <ellipse cx="60" cy="99" rx="28" ry="8" fill="#DCE3DC" opacity="0.45" />
      <!-- Shaded river base stones -->
      <ellipse cx="44" cy="95" rx="14" ry="7" fill="#64748B" stroke="none" stroke-width="2.2" />
      <ellipse cx="75" cy="95" rx="13" ry="6.5" fill="#475569" stroke="none" stroke-width="2.2" />
      <ellipse cx="60" cy="97" rx="15" ry="7.5" :fill="spec.accent" stroke="none" stroke-width="2.2" />
      <!-- Outer swaying kelp fronds -->
      <path d="M40 93 Q24 68 38 45 Q47 32 36 22 Q48 28 45 48 Q35 70 47 93 Z" :fill="spec.secondary" stroke="none" stroke-width="2.2" stroke-linejoin="round" />
      <path d="M77 93 Q94 70 81 48 Q73 34 83 24 Q71 30 74 50 Q83 72 70 93 Z" :fill="spec.secondary" stroke="none" stroke-width="2.2" stroke-linejoin="round" />
      <!-- Bright middle fronds -->
      <path d="M51 94 Q38 66 50 42 Q58 26 48 14 Q61 24 57 46 Q48 68 58 94 Z" :fill="spec.belly" stroke="none" stroke-width="2.2" stroke-linejoin="round" />
      <path d="M62 94 Q76 66 64 42 Q56 26 67 13 Q76 28 70 48 Q80 70 67 94 Z" :fill="spec.primary" stroke="none" stroke-width="2.2" stroke-linejoin="round" />
      <!-- Frond highlights & rising tiny oxygen bubbles -->
      <path d="M62 84 Q68 62 63 40 Q60 28 65 20" stroke="#FFFFFF" stroke-width="1.8" stroke-linecap="round" opacity="0.45" fill="none" />
      <circle cx="42" cy="20" r="2.8" fill="#E0F2FE" stroke="none" stroke-width="1.2" opacity="0.85" />
      <circle cx="77" cy="18" r="2.2" fill="#E0F2FE" stroke="none" stroke-width="1.1" opacity="0.85" />
    </g>

    <!-- 23. SCALLOP SHELL -->
    <g v-else-if="spec.shape === 'shell'">
      <ellipse cx="60" cy="98" rx="26" ry="7" fill="#DCE3DC" opacity="0.45" />
      <path d="M44 85 L76 85 L69 97 L51 97 Z" :fill="spec.secondary" stroke="none" stroke-width="2.4" stroke-linejoin="round" />
      <path d="M18 60 C18 32 39 21 60 21 C81 21 102 32 102 60 C97 76 83 89 60 89 C37 89 23 76 18 60 Z" :fill="spec.primary" stroke="none" stroke-width="2.6" stroke-linejoin="round" />
      <path d="M60 87 L32 39 M60 87 L46 27 M60 87 L60 23 M60 87 L74 27 M60 87 L88 39" :stroke="spec.secondary" stroke-width="2.6" stroke-linecap="round" />
      <path d="M27 57 C34 71 86 71 93 57" :stroke="spec.belly" stroke-width="2" stroke-linecap="round" opacity="0.8" fill="none" />
      <path d="M35 39 C44 31 54 28 65 28" stroke="#FFFFFF" stroke-width="2.6" stroke-linecap="round" opacity="0.55" fill="none" />
    </g>

    <!-- 24. PEARL CLAM -->
    <g v-else-if="spec.shape === 'pearl_clam'">
      <ellipse cx="60" cy="95" rx="34" ry="8" fill="#DCE3DC" opacity="0.45" />
      <path d="M20 59 C22 28 41 18 60 18 C79 18 98 28 100 59 Z" :fill="spec.primary" stroke="none" stroke-width="2.6" stroke-linejoin="round" />
      <path d="M60 58 L35 30 M60 58 L48 22 M60 58 L60 20 M60 58 L72 22 M60 58 L85 30" :stroke="spec.fin" stroke-width="2.2" stroke-linecap="round" />
      <ellipse cx="60" cy="72" rx="40" ry="20" :fill="spec.secondary" stroke="none" stroke-width="2.6" />
      <ellipse cx="60" cy="69" rx="31" ry="14" :fill="spec.primary" stroke="none" stroke-width="1.8" />
      <!-- Shining Pearl with specular highlight -->
      <circle cx="60" cy="59" r="15" :fill="spec.belly" stroke="none" stroke-width="2.2" />
      <circle cx="54" cy="53" r="5" fill="#FFFFFF" opacity="0.9" />
      <circle cx="66" cy="63" r="2.2" :fill="spec.accent" opacity="0.85" />
      <path d="M28 32 L30 36 L34 38 L30 40 L28 44 L26 40 L22 38 L26 36 Z" fill="#FEF08A" />
    </g>

    <!-- 25. LUSH CORAL REEF -->
    <g v-else-if="spec.shape === 'coral'">
      <ellipse cx="60" cy="96" rx="34" ry="8" fill="#DCE3DC" opacity="0.45" />
      <path d="M22 92 C23 73 97 73 98 92 Z" fill="#64748B" stroke="none" stroke-width="2.4" stroke-linejoin="round" />
      <path d="M39 83 L34 40 M37 61 L21 44" :stroke="spec.primary" stroke-width="2" stroke-linecap="round" />
      <path d="M39 83 L34 40 M37 61 L21 44" stroke="none" stroke-width="2" stroke-linecap="round" opacity="0.18" />
      <path d="M60 83 L60 24 M60 52 L45 33 M60 46 L76 31" :stroke="spec.secondary" stroke-width="2" stroke-linecap="round" />
      <path d="M81 83 L88 43 M84 60 L99 46" :stroke="spec.fin" stroke-width="2" stroke-linecap="round" />
      <circle cx="34" cy="39" r="3.5" :fill="spec.belly" />
      <circle cx="60" cy="23" r="4" :fill="spec.belly" />
      <circle cx="88" cy="42" r="3" :fill="spec.belly" />
      <path d="M56 75 L60 65 L64 75 L74 77 L66 84 L68 94 L60 88 L52 94 L54 84 L46 77 Z" :fill="spec.accent" stroke="none" stroke-width="2" stroke-linejoin="round" />
    </g>

    <!-- 26. CONCH SHELL -->
    <g v-else-if="spec.shape === 'conch'">
      <ellipse cx="60" cy="95" rx="28" ry="7" fill="#DCE3DC" opacity="0.45" />
      <path d="M46 33 L41 18 L57 27 L66 15 L75 28" :fill="spec.secondary" stroke="none" stroke-width="2.4" stroke-linejoin="round" />
      <path d="M22 72 C22 43 47 25 72 25 C89 25 99 40 95 61 C88 82 62 95 37 93 C27 91 22 83 22 72 Z" :fill="spec.primary" stroke="none" stroke-width="2.6" stroke-linejoin="round" />
      <ellipse cx="70" cy="64" rx="18" ry="22" transform="rotate(-18 70 64)" :fill="spec.belly" stroke="none" stroke-width="2.2" />
      <ellipse cx="72" cy="65" rx="10" ry="14" transform="rotate(-18 72 65)" :fill="spec.fin" opacity="0.85" />
      <path d="M32 56 C42 42 54 37 66 36" stroke="#FFFFFF" stroke-width="2.4" stroke-linecap="round" opacity="0.55" fill="none" />
    </g>

    <!-- 27. ANCHOR -->
    <g v-else-if="spec.shape === 'anchor'">
      <ellipse cx="60" cy="98" rx="26" ry="6.5" fill="#DCE3DC" opacity="0.45" />
      <circle cx="60" cy="22" r="8" :stroke="spec.primary" stroke-width="2" fill="none" />
      <circle cx="60" cy="22" r="8" stroke="none" stroke-width="1.8" fill="none" />
      <line x1="60" y1="30" x2="60" y2="88" stroke="none" stroke-width="2" stroke-linecap="round" />
      <line x1="60" y1="30" x2="60" y2="88" :stroke="spec.primary" stroke-width="6.5" stroke-linecap="round" />
      <line x1="39" y1="43" x2="81" y2="43" stroke="none" stroke-width="9.5" stroke-linecap="round" />
      <line x1="39" y1="43" x2="81" y2="43" :stroke="spec.secondary" stroke-width="2" stroke-linecap="round" />
      <path d="M25 65 C25 95 95 95 95 65" stroke="none" stroke-width="10.5" stroke-linecap="round" fill="none" />
      <path d="M25 65 C25 95 95 95 95 65" :stroke="spec.primary" stroke-width="2" stroke-linecap="round" fill="none" />
      <path d="M18 68 L28 54 L36 69 Z M84 69 L92 54 L102 68 Z" :fill="spec.secondary" stroke="none" stroke-width="2.2" stroke-linejoin="round" />
    </g>

    <!-- 28. OLD SANDAL -->
    <g v-else-if="spec.shape === 'sandal'">
      <ellipse cx="62" cy="96" rx="24" ry="7" fill="#DCE3DC" opacity="0.45" />
      <ellipse cx="60" cy="64" rx="22" ry="38" transform="rotate(-18 60 64)" :fill="spec.secondary" stroke="none" stroke-width="2.5" />
      <ellipse cx="60" cy="59" rx="19" ry="34" transform="rotate(-18 60 59)" :fill="spec.primary" stroke="none" stroke-width="2.2" />
      <path d="M46 46 Q62 37 68 57 M68 57 Q56 71 44 61" :stroke="spec.belly" stroke-width="2" stroke-linecap="round" fill="none" />
      <path d="M46 46 Q62 37 68 57 M68 57 Q56 71 44 61" stroke="none" stroke-width="1.8" stroke-linecap="round" fill="none" opacity="0.45" />
      <ellipse v-if="spec.moss" cx="72" cy="78" rx="9" ry="5" :fill="spec.fin" stroke="none" stroke-width="1.6" />
    </g>

    <!-- 29. RIVER PEBBLE -->
    <g v-else-if="spec.shape === 'pebble'">
      <ellipse cx="62" cy="92" rx="34" ry="8" fill="#DCE3DC" opacity="0.45" />
      <ellipse cx="64" cy="70" rx="34" ry="22" :fill="spec.secondary" stroke="none" stroke-width="2.5" />
      <ellipse cx="56" cy="61" rx="30" ry="19" :fill="spec.primary" stroke="none" stroke-width="2.4" />
      <ellipse cx="48" cy="53" rx="13" ry="6" :fill="spec.belly" opacity="0.85" />
      <circle cx="77" cy="74" r="9" :fill="spec.fin" stroke="none" stroke-width="2" />
    </g>

    <!-- 30. DRIFT BAMBOO / LEAF -->
    <g v-else-if="spec.shape === 'bamboo'">
      <ellipse cx="60" cy="95" rx="24" ry="7" fill="#DCE3DC" opacity="0.45" />
      <path d="M34 92 L78 24" stroke="none" stroke-width="2" stroke-linecap="round" />
      <path d="M34 92 L78 24" :stroke="spec.primary" stroke-width="2" stroke-linecap="round" />
      <path d="M47 71 L55 75 M63 47 L71 51" :stroke="spec.accent" stroke-width="2" stroke-linecap="round" />
      <path d="M58 54 Q87 43 97 60 Q76 73 58 54 Z" :fill="spec.belly" stroke="none" stroke-width="2.2" stroke-linejoin="round" />
      <path d="M68 40 Q95 25 103 42 Q84 55 68 40 Z" :fill="spec.fin" stroke="none" stroke-width="2.2" stroke-linejoin="round" />
    </g>

    <!-- 31. GNARLED MOSSY DRIFTWOOD -->
    <g v-else-if="spec.shape === 'moss_branch'">
      <ellipse cx="58" cy="92" rx="34" ry="7.5" fill="#DCE3DC" opacity="0.45" />
      <!-- Dark wood outline & warm driftwood bark -->
      <path d="M18 82 Q50 70 96 42" stroke="none" stroke-width="2" stroke-linecap="round" fill="none" />
      <path d="M54 65 L73 30 M42 70 L32 42" stroke="none" stroke-width="2" stroke-linecap="round" fill="none" />
      <path d="M18 82 Q50 70 96 42" :stroke="spec.primary" stroke-width="2" stroke-linecap="round" fill="none" />
      <path d="M54 65 L73 30 M42 70 L32 42" :stroke="spec.secondary" stroke-width="2" stroke-linecap="round" fill="none" />
      <!-- Wood grain highlight -->
      <path d="M26 78 Q54 67 88 46" :stroke="spec.belly" stroke-width="2" stroke-linecap="round" opacity="0.65" fill="none" />
      <!-- Lush moss cushions & sprouting leaves -->
      <ellipse cx="52" cy="54" rx="12" ry="6.5" :fill="spec.fin" stroke="none" stroke-width="2" />
      <ellipse cx="74" cy="34" rx="10" ry="6" :fill="spec.accent" stroke="none" stroke-width="2" />
      <ellipse cx="32" cy="43" rx="9" ry="5.5" :fill="spec.fin" stroke="none" stroke-width="2" />
      <circle cx="52" cy="52" r="2.2" fill="#FFFFFF" opacity="0.5" />
    </g>

    <!-- 32. MYTHIC ORB -->
    <g v-else-if="spec.shape === 'orb'">
      <ellipse cx="60" cy="96" rx="25" ry="6.5" fill="#DCE3DC" opacity="0.45" />
      <circle cx="60" cy="58" r="32" :fill="spec.primary" stroke="none" stroke-width="2.6" />
      <circle cx="60" cy="58" r="24" :fill="spec.secondary" opacity="0.4" />
      <path d="M42 52 Q60 34 78 52 Q60 68 42 52 Z" :fill="spec.fin" opacity="0.72" />
      <circle cx="48" cy="44" r="8" :fill="spec.belly" opacity="0.9" />
      <circle cx="44" cy="41" r="3.2" fill="#FFFFFF" />
    </g>

    <!-- 33. HOLYY JADE / FOX SEAL -->
    <g v-else-if="spec.shape === 'jade_seal'">
      <ellipse cx="60" cy="96" rx="26" ry="6.5" fill="#DCE3DC" opacity="0.45" />
      <rect x="33" y="37" width="54" height="54" rx="12" :fill="spec.primary" stroke="none" stroke-width="2.6" />
      <rect x="40" y="44" width="40" height="40" rx="8" :fill="spec.secondary" stroke="none" stroke-width="1.8" />
      <path d="M45 50 L53 56 L67 56 L75 50 L73 68 L60 77 L47 68 Z" :fill="spec.fin" stroke="none" stroke-width="1.6" />
      <path d="M52 60 L60 75 L68 60 Z" :fill="spec.belly" />
      <path d="M60 22 L60 37" :stroke="spec.accent" stroke-width="2" stroke-linecap="round" />
      <circle cx="60" cy="21" r="6" :fill="spec.accent" stroke="none" stroke-width="2.2" />
    </g>

    <!-- 34. HOLYY OCEAN CROWN -->
    <g v-else-if="spec.shape === 'crown'">
      <ellipse cx="60" cy="93" rx="32" ry="7" fill="#DCE3DC" opacity="0.45" />
      <path d="M24 82 L19 37 L44 56 L60 25 L76 56 L101 37 L96 82 Z" :fill="spec.primary" stroke="none" stroke-width="2.6" stroke-linejoin="round" />
      <rect x="23" y="73" width="74" height="15" rx="5" :fill="spec.secondary" stroke="none" stroke-width="2.4" />
      <circle cx="19" cy="35" r="5" :fill="spec.belly" stroke="none" stroke-width="1.8" />
      <circle cx="60" cy="23" r="6" :fill="spec.fin" stroke="none" stroke-width="1.8" />
      <circle cx="101" cy="35" r="5" :fill="spec.belly" stroke="none" stroke-width="1.8" />
      <circle cx="44" cy="80.5" r="4" :fill="spec.fin" stroke="none" stroke-width="1.4" />
      <circle cx="60" cy="80.5" r="5" :fill="spec.accent" stroke="none" stroke-width="1.4" />
      <circle cx="76" cy="80.5" r="4" :fill="spec.fin" stroke="none" stroke-width="1.4" />
    </g>

    <!-- 35. RUBBER DUCK -->
    <g v-else-if="spec.shape === 'rubber_duck'">
      <ellipse cx="58" cy="95" rx="30" ry="7" fill="#DCE3DC" opacity="0.45" />
      <path d="M26 70 C24 54 38 50 56 54 C74 58 86 58 90 66 C94 82 78 92 56 92 C36 92 26 84 26 70 Z" :fill="spec.primary" stroke="none" stroke-width="2.5" />
      <path d="M36 74 C44 84 72 86 86 74 C82 86 70 92 54 92 C40 92 32 84 36 74 Z" :fill="spec.secondary" opacity="0.55" />
      <path d="M40 66 C52 60 66 64 66 74 C56 80 42 78 40 66 Z" :fill="spec.belly" stroke="none" stroke-width="2" />
      <circle cx="70" cy="40" r="18" :fill="spec.primary" stroke="none" stroke-width="2.5" />
      <path d="M62 24 Q68 14 76 22 Q72 26 62 24 Z" :fill="spec.fin" stroke="none" stroke-width="1.8" />
      <circle cx="77" cy="37" r="3.2" fill="#67594A" />
      <circle cx="78" cy="36" r="1.1" fill="#FFFFFF" />
      <path d="M84 39 C96 36 102 42 96 47 C90 48 84 46 84 44 Z" :fill="spec.accent" stroke="none" stroke-width="1.8" />
      <path d="M84 44 L95 45 C92 49 85 48 84 44 Z" fill="#C2410C" />
    </g>

    <!-- 36. CATTAIL REED -->
    <g v-else-if="spec.shape === 'cattail'">
      <ellipse cx="60" cy="97" rx="26" ry="7" fill="#DCE3DC" opacity="0.45" />
      <ellipse cx="60" cy="95" rx="19" ry="6.5" :fill="spec.belly" stroke="none" stroke-width="2.2" />
      <path d="M56 94 Q38 66 26 42 Q44 62 60 94 Z" :fill="spec.primary" stroke="none" stroke-width="2" stroke-linejoin="round" />
      <path d="M64 94 Q84 68 96 46 Q78 66 60 94 Z" :fill="spec.secondary" stroke="none" stroke-width="2" stroke-linejoin="round" />
      <path d="M58 94 Q50 56 44 26 Q56 54 62 94 Z" :fill="spec.primary" stroke="none" stroke-width="2" stroke-linejoin="round" />
      <line x1="56" y1="94" x2="48" y2="20" :stroke="spec.secondary" stroke-width="2" stroke-linecap="round" />
      <line x1="63" y1="94" x2="74" y2="28" :stroke="spec.secondary" stroke-width="2" stroke-linecap="round" />
      <rect x="44" y="24" width="10" height="24" rx="5" transform="rotate(-6 49 36)" :fill="spec.fin" stroke="none" stroke-width="2" />
      <rect x="68" y="30" width="9" height="22" rx="4.5" transform="rotate(8 72 41)" :fill="spec.fin" stroke="none" stroke-width="2" />
    </g>

    <!-- 37. SHIP WHEEL -->
    <g v-else-if="spec.shape === 'ship_wheel'">
      <ellipse cx="60" cy="99" rx="28" ry="7" fill="#DCE3DC" opacity="0.45" />
      <g stroke="none" stroke-width="2" stroke-linecap="round">
        <line x1="60" y1="16" x2="60" y2="102" />
        <line x1="16" y1="60" x2="104" y2="60" />
        <line x1="29" y1="29" x2="91" y2="91" />
        <line x1="91" y1="29" x2="29" y2="91" />
      </g>
      <g :stroke="spec.secondary" stroke-width="2" stroke-linecap="round">
        <line x1="60" y1="16" x2="60" y2="102" />
        <line x1="16" y1="60" x2="104" y2="60" />
        <line x1="29" y1="29" x2="91" y2="91" />
        <line x1="91" y1="29" x2="29" y2="91" />
      </g>
      <circle cx="60" cy="60" r="28" stroke="none" stroke-width="2" fill="none" />
      <circle cx="60" cy="60" r="28" :stroke="spec.primary" stroke-width="2" fill="none" />
      <circle cx="60" cy="60" r="9.5" :fill="spec.accent" stroke="none" stroke-width="2.2" />
      <circle cx="60" cy="60" r="4" :fill="spec.belly" />
      <path v-if="spec.moss" d="M78 70 Q92 66 94 76 Q86 82 76 78 Z" :fill="spec.fin" stroke="none" stroke-width="1.8" />
    </g>

    <!-- 38. WOODEN BARREL / CUP -->
    <g v-else-if="spec.shape === 'barrel'">
      <ellipse cx="62" cy="94" rx="30" ry="7" fill="#DCE3DC" opacity="0.45" />
      <g transform="rotate(-18 60 60)">
        <ellipse cx="60" cy="60" rx="34" ry="26" :fill="spec.primary" stroke="none" stroke-width="2.6" />
        <path d="M36 40 Q60 44 84 40 M32 54 Q60 58 88 54 M32 68 Q60 72 88 68 M36 80 Q60 82 84 80" :stroke="spec.secondary" stroke-width="2.2" fill="none" />
        <path d="M40 36 C36 52 36 68 40 84 M80 36 C84 52 84 68 80 84" :stroke="spec.belly" stroke-width="5.5" stroke-linecap="round" fill="none" />
        <ellipse cx="32" cy="60" rx="7" ry="18" :fill="spec.accent" stroke="none" stroke-width="2" />
        <path v-if="spec.moss" d="M52 48 Q64 42 70 54 Q62 64 50 58 Z" :fill="spec.fin" stroke="none" stroke-width="1.8" />
      </g>
    </g>

    <!-- 39. SNORKEL MASK -->
    <g v-else-if="spec.shape === 'snorkel'">
      <ellipse cx="56" cy="92" rx="28" ry="6.5" fill="#0F172A" opacity="0.2" />
      <path d="M24 58 C18 30 56 18 82 34" stroke="none" stroke-width="5.5" stroke-linecap="round" fill="none" />
      <path d="M22 54 C22 44 74 44 74 54 C74 68 62 74 52 68 C48 65 48 65 44 68 C34 74 22 68 22 54 Z" :fill="spec.primary" stroke="none" stroke-width="2.6" />
      <path d="M27 54 C27 48 69 48 69 54 C69 63 60 68 52 63 C48 60 48 60 44 63 C36 68 27 63 27 54 Z" :fill="spec.belly" stroke="none" stroke-width="1.6" />
      <path d="M32 51 L42 61 M54 51 L62 61" stroke="#FFFFFF" stroke-width="2.5" stroke-linecap="round" opacity="0.75" />
      <path d="M62 84 C74 88 86 78 88 60 L94 26" stroke="none" stroke-width="2" stroke-linecap="round" fill="none" />
      <path d="M62 84 C74 88 86 78 88 60 L94 26" :stroke="spec.secondary" stroke-width="6.5" stroke-linecap="round" fill="none" />
      <path d="M92 34 L95 22" :stroke="spec.fin" stroke-width="2" stroke-linecap="round" />
      <rect x="52" y="79" width="12" height="8" rx="4" :fill="spec.accent" stroke="none" stroke-width="1.8" />
    </g>

    <!-- 40. DIVING HELMET -->
    <g v-else-if="spec.shape === 'diving_helmet'">
      <ellipse cx="60" cy="99" rx="34" ry="7" fill="#DCE3DC" opacity="0.45" />
      <path d="M26 88 C28 74 92 74 94 88 L98 96 C78 102 42 102 22 96 Z" :fill="spec.secondary" stroke="none" stroke-width="2.5" stroke-linejoin="round" />
      <circle cx="60" cy="54" r="30" :fill="spec.primary" stroke="none" stroke-width="2.6" />
      <ellipse cx="60" cy="24" rx="14" ry="5" :fill="spec.fin" stroke="none" stroke-width="2" />
      <circle cx="52" cy="54" r="15" :fill="spec.fin" stroke="none" stroke-width="2.2" />
      <circle cx="52" cy="54" r="11" :fill="spec.belly" stroke="none" stroke-width="1.6" />
      <ellipse cx="49" cy="51" rx="4" ry="2" :fill="spec.accent" />
      <ellipse cx="55" cy="57" rx="3.5" ry="2" fill="#F43F5E" />
      <circle cx="79" cy="54" r="8" :fill="spec.secondary" stroke="none" stroke-width="2" />
      <path d="M74 54 L84 54 M79 49 L79 59" :stroke="spec.fin" stroke-width="2" />
      <circle cx="38" cy="86" r="2.5" :fill="spec.fin" />
      <circle cx="60" cy="88" r="2.5" :fill="spec.fin" />
      <circle cx="82" cy="86" r="2.5" :fill="spec.fin" />
    </g>

    <!-- 41. RAIN BOOT -->
    <g v-else-if="spec.shape === 'boot'">
      <ellipse cx="60" cy="96" rx="28" ry="6.5" fill="#DCE3DC" opacity="0.45" />
      <path v-if="spec.moss" d="M46 34 Q34 18 28 24 Q36 32 46 36 Z" :fill="spec.fin" stroke="none" stroke-width="1.8" />
      <path v-if="spec.moss" d="M50 34 Q54 16 62 20 Q58 30 50 36 Z" :fill="spec.fin" stroke="none" stroke-width="1.8" />
      <rect x="38" y="34" width="28" height="46" rx="5" :fill="spec.primary" stroke="none" stroke-width="2.5" />
      <path d="M38 72 L78 74 C88 75 90 88 78 90 L38 90 Z" :fill="spec.primary" stroke="none" stroke-width="2.5" stroke-linejoin="round" />
      <rect x="36" y="88" width="48" height="7" rx="3.5" :fill="spec.accent" stroke="none" stroke-width="2" />
      <rect x="36" y="32" width="32" height="7" rx="3.5" :fill="spec.secondary" stroke="none" stroke-width="2" />
      <circle cx="48" cy="48" r="3" :fill="spec.belly" opacity="0.9" />
      <circle cx="58" cy="58" r="3" :fill="spec.belly" opacity="0.9" />
      <circle cx="47" cy="68" r="3" :fill="spec.belly" opacity="0.9" />
      <circle cx="68" cy="80" r="2.5" :fill="spec.belly" opacity="0.9" />
    </g>

    <!-- 42. SWORDFISH -->
    <g v-else-if="spec.shape === 'swordfish'">
      <!-- Crescent tail -->
      <path d="M30 60 L12 36 Q22 60 12 84 Z" :fill="spec.secondary" />
      <!-- Tall dorsal fin -->
      <path d="M52 44 L44 16 Q66 28 68 45 Z" :fill="spec.secondary" />
      <!-- Long sword bill -->
      <path d="M84 54 L116 56 L84 62 Z" :fill="spec.secondary" />
      <!-- Sleek body -->
      <path d="M26 60 C38 42 74 42 90 57 C74 74 38 76 26 60 Z" :fill="spec.primary" />
      <path d="M30 61 C44 71 72 71 86 58 C72 64 46 65 30 61 Z" :fill="spec.belly" />
      <!-- Dorsal stripe -->
      <path d="M38 54 Q62 50 80 56" :stroke="spec.fin" stroke-width="2" stroke-linecap="round" fill="none" />
      <!-- Pectoral fin & eye -->
      <path d="M62 63 L48 78 L58 66 Z" :fill="spec.fin" />
      <circle cx="78" cy="55" r="3.2" fill="#67594A" />
      <circle cx="79" cy="54" r="1" fill="#FFFFFF" />
    </g>
    </g>

  </svg>
</template>


