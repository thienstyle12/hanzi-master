<script setup lang="ts">
import { onMounted, ref, watch } from 'vue'
import type { FishShape } from '../data/fishArtworkCatalog'
import { getSpriteDefaultFacing } from '../data/fishSpriteCatalog'

const props = defineProps<{
  src: string
  code: string
  shape: FishShape
  beat: number
  facing: number
  reverse: number
  measureProfile?: (width: number, height: number) => void
}>()
const emit = defineEmits<{ failed: [url: string] }>()
const canvas = ref<HTMLCanvasElement>()
const sprite = new Image()
const resolution = 240
let lastHeading = props.facing
let turnDirection = -1

// Draw narrow adjoining strips of the original art. Work in screen pixels so
// the edges stay on integer coordinates, including halfway through a turn.
function draw() {
  const ctx = canvas.value?.getContext('2d')
  if (!ctx || !sprite.naturalWidth) return
  const { beat, shape, facing } = props
  const vertical = ['jellyfish','octopus','squid','seahorse'].includes(shape)
  const radial = ['starfish','urchin','crab','octopus','jellyfish'].includes(shape)
  const swimmer = shape.startsWith('fish_') || ['dragon','swordfish','dolphin','whale_shark','salamander','shrimp'].includes(shape)
  const side = Math.abs(facing)
  const width = radial || swimmer ? 1 : .28 + .72 * side
  const direction = (facing < 0 ? -1 : 1) * getSpriteDefaultFacing(props.code)
  const scale = resolution * .87 / Math.max(sprite.naturalWidth, sprite.naturalHeight)
  const w = 2 * Math.round(sprite.naturalWidth * scale * width / 2)
  const h = 2 * Math.round(sprite.naturalHeight * scale / 2)
  ctx.clearRect(0, 0, resolution, resolution)
  ctx.save()
  ctx.translate(resolution / 2, resolution / 2)
  ctx.scale(radial || swimmer ? 1 : direction, 1)
  if (vertical) {
    // A bell contracts across its crown. The arms follow a beat later.
    for (let y = 0; y < h; y += 2) {
      const t = y / h
      const sway = 14 * t * t * Math.sin(beat - 4 * t)
      const span = w * (1 + .065 * Math.sin(beat - 3 * t))
      ctx.drawImage(sprite, 0, y / h * sprite.height, sprite.width, 2 / h * sprite.height,
        sway - span / 2, y - h / 2, span, 2)
    }
  } else if (swimmer) {
    // Project a curved spine, with the head leading and the tail still
    // pointing along the previous heading. Paint the nearer head last.
    if (lastHeading !== facing) turnDirection = Math.sign(facing - lastHeading)
    lastHeading = facing
    const bend = turnDirection * (1 - facing * facing) ** 3
    const left = getSpriteDefaultFacing(props.code) < 0
    const long = ['dragon','salamander','fish_slender','shrimp'].includes(shape)
    // Round the outside of the bend where the two flanks overlap.
    const curve = 1.24 * bend
    const pivot = curve ? .5 + facing / (2 * curve) : -1
    const radius = .13 * Math.max(0, 1 - (2 * pivot - 1) ** 2)
    const distance = (t: number) => Math.abs(curve) * (t - pivot) ** 2
    const project = (t: number) => {
      const arc = radius ? radius * Math.exp(-distance(t) / radius) : 0
      return Math.round(w * ((.5 - t) * facing + curve * ((.5 - t) ** 2 - .08) - turnDirection * arc))
    }
    let edge = project(1)
    for (let i = w - 1; i >= 0; i--) {
      const t = i / w
      const next = project(t)
      if (next === edge) continue
      const wave = Math.sin(beat - (long ? 5 : 3.8) * t)
      const flutter = Math.exp(-52 * (t - .43) ** 2) * Math.sin(beat + .7)
      const lift = (long ? 16 : 10) * t * t * wave + 15 * Math.abs(bend) * (t - .4)
      const cap = radius ? Math.sqrt(1 - Math.exp(-3 * distance((i + .5) / w) / radius)) : 1
      const span = h * cap * (1 + .045 * flutter + .06 * t * t * wave)
      const source = left ? i : w - i - 1
      ctx.drawImage(sprite, source / w * sprite.width, 0, 1 / w * sprite.width, sprite.height,
        Math.min(edge, next), lift - span / 2, Math.abs(next - edge), span)
      edge = next
    }
  } else {
    const left = getSpriteDefaultFacing(props.code) < 0
    for (let x = 0; x < w; x += 2) {
      const t = left ? x / w : 1 - x / w
      // Short stroke at the head, travelling wave through the spine and tail.
      const stroke = Math.sin(beat - 3.6 * t)
      const fin = Math.exp(-50 * (t - .43) ** 2) * Math.sin(beat + .7)
      let offset = 11 * stroke * t * t + 6 * (1 - side) * t
      let span = h * (1 + .065 * fin + .07 * t * t * stroke)
      if (radial || shape === 'manta' || shape === 'turtle') {
        const edge = (2 * t - 1) ** 2
        offset = 10 * edge * Math.sin(beat - edge)
        span = h * (1 + .06 * Math.cos(beat - edge))
      }
      ctx.drawImage(sprite, x / w * sprite.width, 0, 2 / w * sprite.width, sprite.height,
        x - w / 2, offset - span / 2, 2, span)
    }
  }
  ctx.restore()
  // Blend the opposite profile as non-finfish turn through the camera plane.
  if (!swimmer && props.reverse > 0 && canvas.value) {
    ctx.save()
    ctx.translate(resolution, 0)
    ctx.scale(-1, 1)
    ctx.globalAlpha = props.reverse
    ctx.drawImage(canvas.value, 0, 0)
    ctx.restore()
  }
}

// Measure the resting silhouette once, before the spine is bent or foreshortened.
function measureProfile() {
  const ctx = canvas.value?.getContext('2d')
  if (!props.measureProfile || !ctx) return
  const scale = resolution * .87 / Math.max(sprite.naturalWidth, sprite.naturalHeight)
  const w = 2 * Math.round(sprite.naturalWidth * scale / 2)
  const h = 2 * Math.round(sprite.naturalHeight * scale / 2)
  ctx.drawImage(sprite, 0, 0, w, h)
  const pixels = ctx.getImageData(0, 0, w, h).data
  let left = w, right = -1, top = h, bottom = -1
  for (let y = 0; y < h; y++) {
    for (let x = 0; x < w; x++) {
      if (pixels[(y * w + x) * 4 + 3] < 40) continue
      left = Math.min(left, x)
      right = Math.max(right, x)
      top = Math.min(top, y)
      bottom = Math.max(bottom, y)
    }
  }
  if (right >= left) props.measureProfile((right - left + 1) / resolution, (bottom - top + 1) / resolution)
}

onMounted(() => {
  sprite.onload = () => {
    measureProfile()
    draw()
  }
  sprite.onerror = () => emit('failed', props.src)
  sprite.src = props.src
})
watch(() => [props.beat, props.facing], draw, { flush: 'post' })
</script>

<template>
  <canvas ref="canvas" :width="resolution" :height="resolution" role="img" :aria-label="code" />
</template>
