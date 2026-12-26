<script setup lang="ts">
import { computed } from 'vue'
import type { FishArtSpec } from '../data/fishArtworkCatalog'

const props = defineProps<{ code: string; spec: FishArtSpec; beat: number; uid: string; facing: number }>()
const form = computed(() => {
  const { code, spec: { shape } } = props
  const fan = code.includes('BETTA') || code === 'SUNSET_GOLDFISH'
  const eel = code === 'GOLDEN_EEL'
  const tadpole = code === 'TINY_TADPOLE'
  const sun = code.endsWith('SUNFISH_OCEAN')
  const puff = shape === 'fish_puffer'
  const long = shape === 'fish_sturgeon' || shape === 'dragon'
  const big = shape === 'whale_shark' || shape === 'dolphin'
  const lion = code.endsWith('LIONFISH_CORAL')
  const tall = shape === 'fish_round' || lion
  const height = sun ? 32 : puff ? 30 : tall ? 23 : eel ? 7 : long ? 11 : tadpole ? 14 : big ? 14 : 16
  return {
    fan, eel, tadpole, sun, puff, long, big, lion, tall, height,
    crest: shape === 'dragon' && !eel,
    nose: shape === 'swordfish' ? 91 : shape === 'dolphin' ? 98 : puff ? 102 : 112,
    base: fan ? 42 : eel || tadpole ? 12 : puff ? 33 : 26,
    blunt: puff || tall || code.endsWith('SHARK_WHALE') || tadpole || code === 'POND_CATFISH',
  }
})

// Coordinates follow the spine from snout (u=0) to peduncle (u=1).
// The head stays steady while the travelling wave grows towards the tail.
const pose = computed(() => {
  const f = form.value
  const { beat, facing } = props
  const h = f.height
  const length = f.nose - f.base
  const turn = 1 - Math.abs(facing)
  const bend = (u: number) => {
    const amp = f.crest || f.eel ? 15 : f.long || f.tadpole ? 8 : f.puff ? 2 : f.big ? 6 : 5
    return amp * u * (.24 + u * .76) * Math.sin(beat - u * (f.long ? 6.8 : 3.6)) + turn * u * u * 9
  }
  const p = (u: number, v: number) =>
    (f.nose - u * length).toFixed(2) + ' ' + (60 + v * h + bend(u)).toFixed(2)
  const neck = f.blunt ? .02 : .19
  const waist = f.tadpole ? .26 : f.puff ? .8 : f.long ? .66 : .55
  const base = f.eel || f.tadpole ? .04 : .23
  let body = `M${p(0,0)} C${p(neck,-1.1)} ${p(waist,-1.45)} ${p(.74,f.tadpole ? -.23 : -.61)}
    Q${p(.91,-.25)} ${p(1,-base)} L${p(1,base)}
    Q${p(.9,.19)} ${p(.74,f.tadpole ? .22 : .54)} C${p(waist,1.25)} ${p(neck,.99)} ${p(0,0)}Z`
  if (f.long || f.tadpole) {
    // Flexible trunks need more joints than a short, deep-bodied fish.
    const tailWidth = f.eel || f.tadpole ? .04 : .24
    const mid = f.tadpole ? .3 : .73
    body = `M${p(0,0)} C${p(neck,-1.24)} ${p(.25,-1.06)} ${p(.43,-mid)}
      S${p(.63,-mid*.83)} ${p(.73,-mid*.65)}
      Q${p(.9,-.28)} ${p(1,-tailWidth)} L${p(1,tailWidth)}
      Q${p(.9,.28)} ${p(.73,mid*.65)}
      C${p(.63,mid*.83)} ${p(.54,mid)} ${p(.43,mid)}
      S${p(neck,1.24)} ${p(0,0)}Z`
  }
  const back = `M${p(0,-.12)} Q${p(.2,-.67)} ${p(.37,-.56)} T${p(.73,-.32)} L${p(1,0)}V0H120Z`
  const belly = `M${p(0,.08)} Q${p(.12,.42)} ${p(.24,.31)} C${p(.54,.26)} ${p(.57,.8)} ${p(.97,.1)}V120H120Z`
  const tailAngle = Math.sin(beat - (f.long ? 7.45 : 4.35)) * (f.puff ? 11 : f.long ? 24 : 16) - turn * 18
  const tail = `translate(${p(1,0)}) rotate(${tailAngle}) scale(${.94 + Math.cos(beat - 4) * .09} 1)`
  return { body, back, belly, tail, p }
})
const clip = computed(() => 'url(#' + props.uid + '-skin)')
const eye = computed(() => form.value.nose - (form.value.tadpole ? 10 : form.value.puff ? 15 : 12))
</script>

<template>
  <g>
    <defs><clipPath :id="uid + '-skin'"><path :d="pose.body" /></clipPath></defs>
    <!-- Tail lobes turn about the moving end of the spine. -->
    <g :transform="pose.tail" :fill="spec.fin">
      <path v-if="form.fan" d="M3 -4C-16 -12 -18 -36 -34 -34Q-29 -26 -37 -21Q-31 -14 -38 -8Q-30 0 -37 8Q-29 14 -33 21Q-25 24 -28 31Q-13 30 3 4Z" />
      <path v-else-if="form.big || spec.shape === 'swordfish'" d="M4 -3Q-7 -22 -21 -29Q-12 -9 -10 -1Q-11 7 -20 19Q-7 15 4 3Z" :fill="spec.secondary"/>
      <path v-else-if="form.sun" d="M4 -11Q-6 -19 -11 -12L-15 -7L-13 -2L-16 4L-13 10Q-10 16 4 12Z" />
      <path v-else-if="form.eel || form.tadpole" d="M9 -3Q1 -5 -9 -10Q-6 2 9 3Z" />
      <path v-else-if="form.puff || form.tall" d="M4 -4L-14 -17Q-25 -2 -17 16L4 4Z" />
      <path v-else d="M4 -3Q-6 -13 -21 -18L-13 -2Q-12 3 -20 17Q-6 13 4 3Z" />
      <path v-if="form.fan" d="M0 0Q-18 -12 -29 -28L-12 -6L-34 -11L-12 0L-30 7L-11 4L-24 23Z" :fill="spec.secondary" opacity=".62"/>
      <path v-else-if="!form.eel && !form.tadpole" d="M2 0L-13 -8L-6 0L-14 9Z" :fill="spec.secondary" opacity=".48"/>
    </g>

    <g :fill="spec.secondary" :transform="`rotate(${Math.sin(beat - 1) * 3} 63 58)`">
      <path v-if="form.sun" d="M37 45Q30 30 45 6Q56 23 63 41L65 82Q46 109 32 114L45 77Z"/>
      <path v-else-if="form.fan" d="M44 52Q48 35 24 24Q61 16 82 47L84 64Q68 104 30 100Q51 80 44 68Z"/>
      <path v-else-if="form.crest" :d="`M${pose.p(.9,0)} l-7 -12 l14 6 l-5 -16 L${pose.p(.59,-.48)} l-5 -18 l16 11 L${pose.p(.47,-2.3)} L${pose.p(.28,-.45)} L${pose.p(.25,-1.67)} L${pose.p(.14,0)} Z`"/>
      <path v-else-if="form.lion" d="M29 58L19 41L37 49L31 29L52 43L48 23L65 41L68 21L81 46L91 34L94 57Z"/>
      <path v-else-if="form.big || spec.shape === 'swordfish'" d="M44 52Q55 42 47 22Q65 26 76 51ZM35 58L28 49L48 55ZM42 65L33 76L54 66Z"/>
      <path v-else-if="form.long && !form.eel" :d="`M${pose.p(.75,.1)}Q${pose.p(.55,-.99)} ${pose.p(.68,-1.85)}L${pose.p(.35,-.4)}Z`" />
      <path v-else-if="!form.tadpole && !form.puff && !form.eel" :d="form.tall ? 'M29 57L38 31L44 34L52 27L57 30L69 24L87 46L84 71Q64 95 35 81L41 63Z' : 'M37 59Q45 48 38 39L48 41L58 32Q72 36 78 54ZM46 63L37 79L67 68Z'"/>
    </g>
    <path v-if="spec.shape === 'swordfish'" d="M76 53L119 54L79 64Z" :fill="spec.primary"/>
    <path v-if="spec.shape === 'dolphin'" d="M66 45Q87 36 96 54L111 56Q121 60 104 63L84 66Z" :fill="spec.primary"/>
    <path v-if="form.crest" d="M89 50Q81 35 66 28L80 30L77 21L96 46L97 29L102 49Z" :fill="spec.accent"/>
    <path v-if="form.puff && !form.sun" d="M47 42L40 30L56 33L59 21L70 32L82 25L84 37L97 34L93 48M48 76L41 89L55 86L62 96L71 87L80 93L83 82L93 82L88 73" :fill="spec.fin"/>
    <path :d="pose.body" :fill="spec.primary"/>
    <path v-if="form.crest" :d="`M${pose.p(.28,.35)} Q${pose.p(.45,2.6)} ${pose.p(.62,2.2)} Q${pose.p(.44,1.6)} ${pose.p(.4,.5)}Z`" :fill="spec.secondary"/>
    <g :clip-path="clip">
      <path :d="pose.back" :fill="spec.secondary" opacity=".76"/>
      <path :d="pose.belly" :fill="spec.belly"/>
      <path v-if="code.endsWith('CLOWNFISH')" d="M38 39Q50 58 38 83H47Q58 58 48 39ZM57 31Q72 55 56 93H71Q81 63 75 57L80 31ZM87 32Q93 51 82 86H94Q103 64 97 32Z" fill="#fff1d6" stroke="#503e41" stroke-width="2"/>
      <path v-else-if="code.endsWith('NEON_TETRA')" d="M25 57L104 54L88 60H25Z" :fill="spec.secondary" stroke="#a5f7f1" stroke-width="1.3"/>
      <path v-else-if="code.endsWith('BLUE_TANG')" d="M27 63Q43 58 49 35Q74 21 104 52Q82 44 69 50Q88 70 56 65Q49 61 27 63Z" :fill="spec.secondary"/>
      <g v-else-if="spec.pattern === 'koi'">
        <path d="M28 44Q39 49 47 46Q58 59 44 64L38 71L27 60ZM63 28Q82 48 73 60Q65 69 60 58L52 56L48 41ZM76 30L111 33L99 46Q95 60 83 56L77 51Z" :fill="spec.secondary"/>
        <path d="M48 60Q54 54 56 61T46 65ZM70 39L84 43L79 49L71 47Z" :fill="spec.accent"/>
      </g>
      <g v-else-if="spec.pattern === 'stripes' || spec.pattern === 'bands'">
        <path v-for="n in 5" :key="n" d="M-5 -31L6 -28Q-3 -8 3 14Q-8 1 -5 -31" :transform="`translate(${pose.p(.15 + n*.122,0)})`" :fill="spec.accent" opacity=".76"/>
      </g>
      <g v-else-if="spec.pattern === 'spots' || spec.pattern === 'constellation'">
        <circle v-for="n in 22" :key="n" :transform="`translate(${pose.p(.24 + (n*7%22)*.027, -.66+(n*5%13)*.076)})`" :r=".65+n%4*.3" :fill="spec.accent" opacity=".84"/>
      </g>
      <g v-else-if="spec.pattern === 'scales'">
        <path v-for="n in 8" :key="n" :transform="`translate(${pose.p(.29+n*.068, -.21+.1*Math.cos(n))})`" d="M0 -2L-4 1L0 2L2 0Z" :fill="spec.accent" opacity=".74"/>
      </g>
      <path v-if="form.big && spec.shape !== 'dolphin'" d="M78 53Q75 58 78 64M82 53Q79 58 82 64M86 53Q83 58 86 64" stroke="#1c3544" opacity=".6" stroke-width="1.4"/>
      <path v-else-if="!form.tadpole" :d="`M${eye-8} 52q-6 8 -1 14`" stroke="#193741" opacity=".28" stroke-width="1.3"/>
      <path :d="`M${form.nose+1} 60q-7 4 -12 2`" stroke="#17333e" stroke-width="1.1" opacity=".68"/>
    </g>
    <g v-if="!form.tadpole && !form.eel" :transform="`translate(${pose.p(.34,.16)}) rotate(${Math.sin(beat+.6) * (form.big ? 17 : 12)})`">
      <path :d="spec.shape === 'fish_flying' ? 'M0 0Q-29 -36 -67 -26Q-40 3 -7 6Z' : form.big || form.crest ? 'M3 0Q-9 21 -34 25Q-20 14 -12 -2Z' : form.lion ? 'M0 0L-39 18L-21 17L-32 31L-12 20L-11 31Z' : 'M2 0Q-9 14 -22 13L-13 -2Z'" :fill="spec.fin"/>
      <path d="M0 0L-17 10L-11 0Z" :fill="spec.secondary" opacity=".57"/>
    </g>
    <path v-if="form.crest" d="M94 46L114 51L106 54L116 58L108 63L110 66L92 66Z" :fill="spec.primary"/>
    <path v-if="spec.whiskers || form.crest" :d="`M106 62q10 ${8+Math.sin(beat)*4} -10 19M107 63q-6 13 -23 16`" :stroke="spec.secondary" stroke-width="1.6" stroke-linecap="round"/>
    <circle :cx="eye" cy="56" :r="form.puff ? 4 : 2.85" fill="#183443" :stroke="spec.belly" stroke-width=".85"/>
    <circle :cx="eye+.8" cy="55.25" r=".85" fill="#fff6da"/>
  </g>
</template>
