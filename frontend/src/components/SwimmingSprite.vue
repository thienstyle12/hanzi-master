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
  grounded?: boolean
  measureProfile?: (width: number, height: number) => void
}>()
const emit = defineEmits<{ failed: [url: string] }>()
const canvas = ref<HTMLCanvasElement>()
const sprite = new Image()
const resolution = 240
let lastHeading = props.facing
let turnDirection = -1

// Level diagonal artwork once, then crop transparent margins so the feet
// are anchored to the sand regardless of the source image's padding.
const floorAngles: Record<string, number> = {
  BLUE_CRAYFISH: -25, GRASS_SHRIMP: -19, PHOENIX_LOBSTER: -37,
  TIGER_PRAWN: -21, H2_GIANT_RIVER_LOBSTER: 21, H2_MOUNTAIN_SHRIMP: -8,
  H3_RAINBOW_LOBSTER: -27,
}
let walkingArt: HTMLCanvasElement | undefined
function drawWalker(ctx: CanvasRenderingContext2D, art: HTMLCanvasElement) {
  const { beat, shape, facing } = props
  const sideways = ['crab','starfish','urchin'].includes(shape)
  const scale = resolution * .87 / Math.max(art.width, art.height)
  const span = art.width * scale * (sideways ? 1 : .6 + .4 * Math.abs(facing))
  const h = art.height * scale
  if (!sideways) ctx.scale((facing < 0 ? -1 : 1) * getSpriteDefaultFacing(props.code), 1)
  const stride = shape === 'snail' ? .008 : .024
  const shell = Math.round(h * .72)
  const cut = art.height * shell / h
  ctx.drawImage(art, 0, 0, art.width, cut, -span/2, -h/2, span, shell)
  for (let i = 0; i < 48; i++) {
    const step = Math.sin(beat * 2 + i * Math.PI / 8)
    const x = Math.round(span * (i/48 - .5))
    const end = Math.round(span * ((i+1)/48 - .5))
    ctx.drawImage(art, i * art.width/48, cut, art.width/48, art.height-cut,
      x, shell-h/2, end-x, h-shell - h*stride*Math.max(0, step))
  }
}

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
  if (walkingArt) {
    drawWalker(ctx, walkingArt)
    ctx.restore()
    return
  }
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
  const w = resolution, h = resolution
  ctx.save()
  if (props.grounded) {
    ctx.translate(w/2, h/2)
    ctx.rotate((floorAngles[props.code] ?? 0) * Math.PI / 180)
    const ratio = resolution / Math.hypot(sprite.width, sprite.height)
    ctx.scale(ratio, ratio)
    ctx.drawImage(sprite, -sprite.width/2, -sprite.height/2)
  } else {
    ctx.drawImage(sprite, 0, 0, 2*Math.round(sprite.width*scale/2), 2*Math.round(sprite.height*scale/2))
  }
  ctx.restore()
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
  if (right < left) return
  const width = right - left + 1, height = bottom - top + 1
  if (props.grounded) {
    walkingArt = document.createElement('canvas')
    walkingArt.width = width
    walkingArt.height = height
    walkingArt.getContext('2d')?.drawImage(ctx.canvas, -left, -top)
    const factor = .87 / Math.max(width, height)
    props.measureProfile(width * factor, height * factor)
  } else {
    props.measureProfile(width / resolution, height / resolution)
  }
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
