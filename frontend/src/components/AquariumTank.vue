<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { ArrowUpCircle, Fish, Plus, Trash2, X } from 'lucide-vue-next'
import FishArtwork from './FishArtwork.vue'
import { getSpriteDefaultFacing } from '../data/fishSpriteCatalog'
import { getFishArtSpec } from '../data/fishArtworkCatalog'
import type { AquariumSlotItem, AquariumState, UnlockedCatchOption } from '../api/social'

const props = defineProps<{
  aquarium: AquariumState
  catchOptions: UnlockedCatchOption[]
  isSelf: boolean
  coins: number
  busy?: boolean
}>()

const emit = defineEmits<{
  upgrade: []
  place: [payload: { slotType: 'CREATURE' | 'ITEM'; slotIndex: number; fishCode: string | null; shiny?: boolean; posX?: number; posY?: number }]
  'move-item': [payload: { slotIndex: number; posX: number; posY: number }]
}>()

const pickerTarget = ref<{ slotType: 'CREATURE' | 'ITEM'; slotIndex: number } | null>(null)

function shouldWiggle(code: string): boolean {
  const shape = getFishArtSpec(code).shape
  return shape !== 'crab' && shape !== 'snail'
}

function isCrawler(code: string): boolean {
  const shape = getFishArtSpec(code).shape
  return shape === 'crab' || shape === 'snail'
}

const sizeCode = computed<'S' | 'M' | 'L'>(() => {
  if (props.aquarium.tier === 'LARGE') return 'L'
  if (props.aquarium.tier === 'MEDIUM') return 'M'
  return 'S'
})

const tankFrameClass = computed(() => {
  switch (sizeCode.value) {
    case 'L':
      return 'w-full max-w-[820px] h-[290px] sm:h-[335px]'
    case 'M':
      return 'w-full max-w-[560px] h-[250px] sm:h-[280px]'
    default:
      return 'w-[300px] sm:w-[350px] h-[225px] sm:h-[245px]'
  }
})

const tankBoxRef = ref<HTMLElement | null>(null)
const tankInnerW = ref(340)
const tankInnerH = ref(200)

function syncDefaultTankDimensions() {
  if (sizeCode.value === 'L') {
    tankInnerW.value = 790
    tankInnerH.value = 285
  } else if (sizeCode.value === 'M') {
    tankInnerW.value = 540
    tankInnerH.value = 235
  } else {
    tankInnerW.value = 340
    tankInnerH.value = 200
  }
}

function measureTankBox() {
  const el = tankBoxRef.value
  if (el && el.clientWidth > 0 && el.clientHeight > 0) {
    tankInnerW.value = el.clientWidth
    tankInnerH.value = el.clientHeight
  } else {
    syncDefaultTankDimensions()
  }
}

const creatureSlots = computed(() => {
  const list: (AquariumSlotItem | null)[] = []
  for (let i = 0; i < props.aquarium.maxCreatures; i++) {
    list.push(
      props.aquarium.slots.find((s) => s.slotType === 'CREATURE' && s.slotIndex === i) ?? null,
    )
  }
  return list
})

const placedItems = computed(() =>
  props.aquarium.slots
    .filter((s) => s.slotType === 'ITEM')
    .slice()
    .sort((a, b) => a.slotIndex - b.slotIndex),
)

const nextItemSlotIndex = computed(() =>
  placedItems.value.length === 0
    ? 0
    : Math.max(...placedItems.value.map((s) => s.slotIndex)) + 1,
)

interface PickerEntry extends UnlockedCatchOption {
  key: string
  isShiny: boolean
}

const activePickerOptions = computed<PickerEntry[]>(() => {
  if (!pickerTarget.value) return []
  const wantsItem = pickerTarget.value.slotType === 'ITEM'
  const placedCreatureKeys = wantsItem
    ? new Set<string>()
    : new Set(
        props.aquarium.slots
          .filter(
            (s) =>
              s.slotType === 'CREATURE' &&
              s.slotIndex !== pickerTarget.value!.slotIndex,
          )
          .map((s) => `${s.fishCode}:${s.shiny ? '1' : '0'}`),
      )
  const list: PickerEntry[] = []
  const placedItemCount = (code: string, shiny: boolean) =>
    props.aquarium.slots.filter(
      (s) => s.slotType === 'ITEM' && s.slotIndex !== pickerTarget.value!.slotIndex &&
        s.fishCode === code && Boolean(s.shiny) === shiny,
    ).length
  for (const c of props.catchOptions) {
    if (c.isItem !== wantsItem) continue
    if (c.shinyDiscovered) {
      const shinyKey = `${c.code}:1`
      const hasShinyAvailable = !wantsItem || placedItemCount(c.code, true) < c.shinyQuantity
      if (!placedCreatureKeys.has(shinyKey) && hasShinyAvailable) {
        list.push({ ...c, key: shinyKey, isShiny: true })
      }
    }
    const normalKey = `${c.code}:0`
    const hasNormalAvailable = !wantsItem || placedItemCount(c.code, false) < c.quantity
    if (!placedCreatureKeys.has(normalKey) && hasNormalAvailable) {
      list.push({ ...c, key: normalKey, isShiny: false })
    }
  }
  return list
})

function formatMeters(cm: number): string {
  return `${(cm / 100).toFixed(2)}m`
}

function creatureArtSize(lengthCm: number): number {
  const maxCm = Math.max(100, props.aquarium.maxLengthCm)
  const physicalRatio = Math.max(0.05, Math.min(1, lengthCm / maxCm))
  const waterH = Math.max(110, tankInnerH.value - 46)
  // In FishArtwork (viewBox 120x120), horizontal fish body fills ~78% of SVG width
  const rawSvg = (tankInnerW.value * physicalRatio) / 0.78
  // Keep horizontal room to swim & stay inside the water band vertically
  const maxByWidth = (tankInnerW.value * 0.74) / 0.78
  const maxByHeight = waterH * 1.15
  return Math.round(Math.max(46, Math.min(rawSvg, maxByWidth, maxByHeight)))
}

interface SwimPhysics {
  crawler: boolean
  x: number
  y: number
  targetX: number
  targetY: number
  nextDecisionAt: number
  pauseUntil: number
  baseY: number
  dir: 1 | -1
  speedPx: number
  wavePhase: number
  waveSpeed: number
  waveAmp: number
  svgSize: number
}

interface SwimRenderState {
  x: number
  y: number
  dir: 1 | -1
  tiltDeg: number
  rotationDeg: number
}

const swimStates = ref<Record<number, SwimRenderState>>({})
const swimPhysicsMap = new Map<number, SwimPhysics>()
let swimRaf: number | null = null
let resizeObserver: ResizeObserver | null = null

function rebuildSwimPhysics(preservePosition = false) {
  const waterTopMargin = 8
  const sandFloorHeight = 44
  const laneRatios = [0.22, 0.48, 0.35]

  const nextActiveIndices = new Set<number>()
  creatureSlots.value.forEach((slot, idx) => {
    if (!slot) return
    nextActiveIndices.add(idx)
    const svgSize = creatureArtSize(slot.lengthCm)
    const minX = -Math.round(svgSize * 0.06)
    const maxX = Math.max(minX + 16, tankInnerW.value - svgSize + Math.round(svgSize * 0.06))
    const minY = -Math.round(svgSize * 0.14)
    const maxY = Math.max(minY, tankInnerH.value - sandFloorHeight - Math.round(svgSize * 0.78))
    const band = Math.max(8, maxY - minY)
    const baseY = Math.round(minY + waterTopMargin * 0.2 + band * laneRatios[idx % laneRatios.length]!)

    const prev = preservePosition ? swimPhysicsMap.get(idx) : undefined
    const crawler = isCrawler(slot.fishCode)
    const dir: 1 | -1 = prev ? prev.dir : Math.random() < 0.5 ? 1 : -1
    const span = Math.max(12, maxX - minX)
    const initialX = prev
      ? Math.max(minX, Math.min(maxX, prev.x))
      : minX + span * (0.15 + Math.random() * 0.7)
    const initialY = prev?.y ?? minY + Math.random() * band
    const targetX = prev?.targetX ?? minX + Math.random() * span
    const targetY = prev?.targetY ?? minY + Math.random() * band
    const speedPx = 22 + Math.random() * 24

    swimPhysicsMap.set(idx, {
      crawler,
      x: Math.max(minX, Math.min(maxX, initialX)),
      y: Math.max(minY, Math.min(maxY, initialY)),
      targetX,
      targetY,
      nextDecisionAt: prev?.nextDecisionAt ?? performance.now() + 1500 + Math.random() * 3000,
      pauseUntil: prev?.pauseUntil ?? 0,
      baseY: Math.max(minY, Math.min(maxY, baseY)),
      dir,
      speedPx,
      wavePhase: prev ? prev.wavePhase : idx * 2.1,
      waveSpeed: 1.55 + (idx % 3) * 0.35,
      waveAmp: Math.max(3, Math.min(12, band * 0.22)),
      svgSize,
    })

    const phys = swimPhysicsMap.get(idx)!
    swimStates.value[idx] = {
      x: phys.x,
      y: phys.y,
      dir: phys.dir,
      tiltDeg: 0,
      rotationDeg: 0,
    }
  })

  for (const existingIdx of Array.from(swimPhysicsMap.keys())) {
    if (!nextActiveIndices.has(existingIdx)) {
      swimPhysicsMap.delete(existingIdx)
      delete swimStates.value[existingIdx]
    }
  }
}

function startSwimLoop() {
  if (swimRaf !== null) return
  let lastTs = performance.now()
  const step = (now: number) => {
    const dt = Math.min(0.05, Math.max(0.001, (now - lastTs) / 1000))
    lastTs = now
    const tSec = now / 1000

    const sandFloorHeight = 44
    const nextRender: Record<number, SwimRenderState> = {}
    for (const [idx, phys] of swimPhysicsMap.entries()) {
      const slot = creatureSlots.value[idx]
      const svgSize = slot ? creatureArtSize(slot.lengthCm) : phys.svgSize
      phys.svgSize = svgSize
      const minX = -Math.round(svgSize * 0.06)
      const maxX = Math.max(minX + 16, tankInnerW.value - svgSize + Math.round(svgSize * 0.06))
      const minY = -Math.round(svgSize * 0.14)
      const maxY = Math.max(minY, tankInnerH.value - sandFloorHeight - Math.round(svgSize * 0.78))

      if (phys.crawler) {
        phys.targetY = maxY
        const dx = phys.targetX - phys.x
        const distance = Math.abs(dx)
        if (now >= phys.nextDecisionAt && distance < 6) {
          phys.pauseUntil = now + 650 + Math.random() * 1500
          phys.nextDecisionAt = phys.pauseUntil + 1000 + Math.random() * 2400
          phys.targetX = minX + Math.random() * Math.max(1, maxX - minX)
        }
        if (now >= phys.pauseUntil && distance > 1) {
          phys.x += Math.sign(dx) * Math.min(distance, (10 + (idx % 3) * 3) * dt)
          phys.dir = dx > 0 ? 1 : -1
        }
        nextRender[idx] = {
          x: Number(phys.x.toFixed(1)),
          y: Number((maxY + Math.sin(tSec * 1.8 + phys.wavePhase) * 0.5).toFixed(1)),
          dir: phys.dir,
          tiltDeg: 0,
          rotationDeg: 0,
        }
        continue
      }

      phys.targetX = Math.max(minX, Math.min(maxX, phys.targetX))
      phys.targetY = Math.max(minY, Math.min(maxY, phys.targetY))
      const dx = phys.targetX - phys.x
      const dy = phys.targetY - phys.y
      const distance = Math.hypot(dx, dy)
      if (now >= phys.nextDecisionAt && distance < 8) {
        phys.pauseUntil = now + 500 + Math.random() * 1800
        phys.nextDecisionAt = phys.pauseUntil + 1200 + Math.random() * 3200
        phys.targetX = minX + Math.random() * Math.max(1, maxX - minX)
        phys.targetY = minY + Math.random() * Math.max(1, maxY - minY)
      }
      const moving = now >= phys.pauseUntil && distance > 1
      if (moving) {
        const step = Math.min(distance, phys.speedPx * dt)
        phys.x += (dx / distance) * step
        phys.y += (dy / distance) * step
        if (Math.abs(dx) > 1) phys.dir = dx > 0 ? 1 : -1
      }

      const rawY = phys.y + Math.sin(tSec * phys.waveSpeed + phys.wavePhase) * phys.waveAmp * 0.4
      const clampedY = Math.max(minY, Math.min(maxY, rawY))
      const tiltDeg = Number((Math.cos(tSec * phys.waveSpeed + phys.wavePhase) * 3.5).toFixed(2))

      nextRender[idx] = {
        x: Number(phys.x.toFixed(1)),
        y: Number(clampedY.toFixed(1)),
        dir: phys.dir,
        tiltDeg,
        rotationDeg: 0,
      }
    }
    swimStates.value = nextRender
    swimRaf = window.requestAnimationFrame(step)
  }
  swimRaf = window.requestAnimationFrame(step)
}

function getSwimRender(idx: number): SwimRenderState {
  return swimStates.value[idx] ?? { x: 12, y: 20, dir: 1, tiltDeg: 0, rotationDeg: 0 }
}

onMounted(async () => {
  await nextTick()
  measureTankBox()
  rebuildSwimPhysics(false)
  startSwimLoop()

  if (typeof ResizeObserver !== 'undefined' && tankBoxRef.value) {
    resizeObserver = new ResizeObserver(() => {
      measureTankBox()
      rebuildSwimPhysics(true)
    })
    resizeObserver.observe(tankBoxRef.value)
  }
})

watch(
  () => [props.aquarium.tier, props.aquarium.slots.map((s) => `${s.slotType}:${s.slotIndex}:${s.fishCode}:${s.lengthCm}`).join('|')],
  async () => {
    await nextTick()
    measureTankBox()
    rebuildSwimPhysics(true)
  },
)

function openPicker(slotType: 'CREATURE' | 'ITEM', slotIndex: number) {
  if (!props.isSelf) return
  pickerTarget.value = { slotType, slotIndex }
}

watch(
  () => props.aquarium.slots.map((s) => `${s.slotType}:${s.slotIndex}:${s.posX}:${s.posY}`).join('|'),
  () => {
    if (draggingSlotIndex.value === null) {
      dragOverride.value = {}
    }
  },
)

onBeforeUnmount(() => {
  if (swimRaf !== null) {
    window.cancelAnimationFrame(swimRaf)
    swimRaf = null
  }
  if (resizeObserver) {
    resizeObserver.disconnect()
    resizeObserver = null
  }
})

// Free 2D drag-and-drop for unlimited aquarium decorative items
const draggingSlotIndex = ref<number | null>(null)
const dragOverride = ref<Record<number, { x: number; y: number }>>({})
let dragStartClientX = 0
let dragStartClientY = 0
let dragHasMoved = false

function clampPct(v: number, min: number, max: number): number {
  return Math.max(min, Math.min(max, Math.round(v * 10) / 10))
}

const itemArtSize = computed(() =>
  Math.round(Math.max(68, Math.min(98, tankInnerH.value * 0.38))),
)

function itemPosition(slot: AquariumSlotItem, fallbackIdx: number): { x: number; y: number } {
  const active = dragOverride.value[slot.slotIndex]
  if (active) return active
  const fallbackX = clampPct(18 + ((fallbackIdx * 19) % 66), 8, 92)
  return {
    x: typeof slot.posX === 'number' ? clampPct(slot.posX, 6, 94) : fallbackX,
    y: typeof slot.posY === 'number' ? clampPct(slot.posY, 14, 92) : 82,
  }
}

function itemStyle(slot: AquariumSlotItem, fallbackIdx: number) {
  const pos = itemPosition(slot, fallbackIdx)
  return {
    width: `${itemArtSize.value}px`,
    height: `${itemArtSize.value}px`,
    left: `${pos.x}%`,
    top: `${pos.y}%`,
    transform: 'translate(-50%, -50%)',
  }
}

function onItemPointerDown(e: PointerEvent, slotIndex: number) {
  if (!props.isSelf || !tankBoxRef.value) return
  e.preventDefault()
  const targetEl = e.currentTarget as HTMLElement | null
  targetEl?.setPointerCapture?.(e.pointerId)
  draggingSlotIndex.value = slotIndex
  dragStartClientX = e.clientX
  dragStartClientY = e.clientY
  dragHasMoved = false
}

function onItemPointerMove(e: PointerEvent, slotIndex: number) {
  if (draggingSlotIndex.value !== slotIndex || !tankBoxRef.value) return
  const dist = Math.hypot(e.clientX - dragStartClientX, e.clientY - dragStartClientY)
  if (!dragHasMoved && dist < 4) return
  dragHasMoved = true

  const rect = tankBoxRef.value.getBoundingClientRect()
  if (rect.width <= 0 || rect.height <= 0) return
  const x = clampPct(((e.clientX - rect.left) / rect.width) * 100, 6, 94)
  const y = clampPct(((e.clientY - rect.top) / rect.height) * 100, 14, 92)
  dragOverride.value = { ...dragOverride.value, [slotIndex]: { x, y } }
}

function onItemPointerUp(e: PointerEvent, slotIndex: number) {
  if (draggingSlotIndex.value !== slotIndex) return
  const targetEl = e.currentTarget as HTMLElement | null
  try {
    targetEl?.releasePointerCapture?.(e.pointerId)
  } catch {
    // ignore release errors
  }
  const moved = dragHasMoved
  const finalCoords = dragOverride.value[slotIndex]
  draggingSlotIndex.value = null
  dragHasMoved = false

  if (moved && finalCoords) {
    emit('move-item', { slotIndex, posX: finalCoords.x, posY: finalCoords.y })
  } else {
    openPicker('ITEM', slotIndex)
  }
}

function chooseOption(fishCode: string | null, shiny = false) {
  if (!pickerTarget.value) return
  const isNewItem =
    pickerTarget.value.slotType === 'ITEM' &&
    !placedItems.value.some((s) => s.slotIndex === pickerTarget.value!.slotIndex)
  const defaultX = isNewItem
    ? clampPct(20 + ((placedItems.value.length * 17) % 64), 10, 90)
    : undefined
  const defaultY = isNewItem ? clampPct(78 - (placedItems.value.length % 3) * 10, 20, 88) : undefined
  emit('place', {
    slotType: pickerTarget.value.slotType,
    slotIndex: pickerTarget.value.slotIndex,
    fishCode,
    shiny,
    posX: defaultX,
    posY: defaultY,
  })
  pickerTarget.value = null
}
</script>

<template>
  <div class="no-snow-cap space-y-5">
    <!-- Serene 2D Flat Minimalist Aquarium Stage with Snowfall & Resting Surface Snow -->
    <div
      class="relative w-full rounded-3xl border border-[#CFE0E5] dark:border-white/15 bg-gradient-to-b from-[#EBF2F0] via-[#EFF4F2] to-[#E3ECEA] dark:from-[#1B2B2F] dark:via-[#172428] dark:to-[#121D21] px-3 py-12 sm:px-6 sm:py-14 flex items-center justify-center overflow-hidden"
    >
      <!-- Gentle Falling Snowflakes inside Aquarium Stage (drift down onto the water surface) -->
      <div class="pointer-events-none absolute inset-0 z-30 overflow-hidden" aria-hidden="true">
        <svg
          v-for="sf in [
            { x: 12, d: 7.5, dl: -1, s: 8 },
            { x: 26, d: 9, dl: -4, s: 10 },
            { x: 39, d: 6.8, dl: -2.5, s: 7 },
            { x: 52, d: 8.4, dl: -6, s: 9 },
            { x: 64, d: 7.2, dl: -3.2, s: 8 },
            { x: 77, d: 9.6, dl: -5.5, s: 10 },
            { x: 88, d: 8, dl: -0.8, s: 7 },
          ]"
          :key="`aq-sf-${sf.x}`"
          viewBox="0 0 24 24"
          class="aq-snow-drop absolute -top-3"
          :style="{
            left: `${sf.x}%`,
            width: `${sf.s}px`,
            height: `${sf.s}px`,
            animationDuration: `${sf.d}s`,
            animationDelay: `${sf.dl}s`,
          }"
          fill="none"
          stroke="#FFFFFF"
          stroke-width="2"
          stroke-linecap="round"
        >
          <line x1="12" y1="3" x2="12" y2="21" />
          <line x1="4.2" y1="7.5" x2="19.8" y2="16.5" />
          <line x1="19.8" y1="7.5" x2="4.2" y2="16.5" />
          <circle cx="12" cy="12" r="1.6" fill="#FFFFFF" stroke="none" />
        </svg>
      </div>

      <!-- Minimal Top-Left Size Pill (S / M / L) -->
      <div class="pointer-events-none absolute top-3.5 left-3.5 z-20 inline-flex items-center gap-1.5 rounded-full bg-white/75 dark:bg-white/10 backdrop-blur-[2px] px-3 py-1 text-xs font-bold text-[#495754] dark:text-white/85">
        <span>Size {{ sizeCode }} · {{ aquarium.maxLengthCm / 100 }}m</span>
      </div>

      <!-- Top-Right Upgrade Pill (Only self when upgradeable) -->
      <button
        v-if="isSelf && aquarium.upgradeCost"
        type="button"
        :disabled="busy || coins < aquarium.upgradeCost"
        @click="emit('upgrade')"
        class="absolute top-3.5 right-3.5 z-20 inline-flex items-center gap-1.5 rounded-full bg-[#C4933E] hover:bg-[#B38332] px-3.5 py-1.5 text-xs font-bold text-white transition disabled:opacity-45 cursor-pointer"
      >
        <ArrowUpCircle class="h-3.5 w-3.5" />
        Nâng lên Size {{ sizeCode === 'S' ? 'M' : 'L' }} ({{ aquarium.upgradeCost.toLocaleString('vi-VN') }} Xu)
      </button>

      <!-- Centered Minimalist Flat Lineless Glass Aquarium Tank -->
      <div class="relative mx-auto transition-all duration-500 select-none" :class="tankFrameClass">
        <!-- Soft Back Top Glass Waterline Rim -->
        <div
          class="pointer-events-none absolute inset-x-0 top-0 h-[24px] z-10"
          style="
            background: linear-gradient(180deg, rgba(164,191,185,0.48) 0%, rgba(129,161,155,0.58) 100%);
            clip-path: polygon(3% 0%, 97% 0%, 100% 100%, 0% 100%);
          "
        >
          <div
            class="absolute inset-x-[3.5%] top-[3px] bottom-[2px]"
            style="
              background: linear-gradient(180deg, rgba(226,238,234,0.42) 0%, rgba(165,193,187,0.35) 100%);
              clip-path: polygon(2% 0%, 98% 0%, 100% 100%, 0% 100%);
            "
          />
        </div>

        <!-- Subtle Side Glass Edge Tints -->
        <div
          class="pointer-events-none absolute left-0 top-[24px] bottom-[6px] w-[10px] z-20 border-r border-white/20"
          style="background: linear-gradient(180deg, rgba(255,255,255,0.18) 0%, rgba(74,98,95,0.22) 100%)"
        />
        <div
          class="pointer-events-none absolute right-0 top-[24px] bottom-[6px] w-[10px] z-20 border-l border-white/20"
          style="background: linear-gradient(180deg, rgba(255,255,255,0.18) 0%, rgba(74,98,95,0.22) 100%)"
        />

        <!-- Main Tank Glass Box (Muted Sage-Teal Depth Gradient matching Fishing Game) -->
        <div
          ref="tankBoxRef"
          class="relative mt-[24px] h-[calc(100%-30px)] w-full overflow-hidden rounded-b-xl border-x border-t border-b-[3px] border-white/45 border-b-[#5F726F]/60 shadow-[0_14px_30px_rgba(40,56,54,0.14)]"
          style="background: linear-gradient(180deg, #B3C7C1 0%, #8CA8A2 52%, #627F7C 100%)"
        >
          <!-- Soft Translucent Water Surface Strip + Resting Snow Accumulation -->
          <div
            class="pointer-events-none absolute inset-x-0 top-0 h-5 opacity-45"
            style="background: linear-gradient(180deg, rgba(244,248,246,0.75) 0%, transparent 100%)"
          />
          <!-- Snow resting gently on top of the aquarium water surface -->
          <div class="pointer-events-none absolute inset-x-0 top-0 z-20 flex items-start justify-around px-2">
            <span class="aq-surface-snow h-2 w-10 rounded-b-full bg-white/88 shadow-[0_1px_4px_rgba(255,255,255,0.7)]" />
            <span class="aq-surface-snow h-2.5 w-14 rounded-b-full bg-white/92 shadow-[0_1px_5px_rgba(255,255,255,0.75)]" style="animation-delay: -1.4s" />
            <span class="aq-surface-snow h-1.5 w-8 rounded-b-full bg-white/82 shadow-[0_1px_3px_rgba(255,255,255,0.65)]" style="animation-delay: -2.8s" />
            <span class="aq-surface-snow h-2.5 w-12 rounded-b-full bg-white/90 shadow-[0_1px_4px_rgba(255,255,255,0.7)]" style="animation-delay: -0.7s" />
            <span v-if="sizeCode !== 'S'" class="aq-surface-snow h-2 w-11 rounded-b-full bg-white/86 shadow-[0_1px_4px_rgba(255,255,255,0.68)]" style="animation-delay: -2.1s" />
            <span v-if="sizeCode === 'L'" class="aq-surface-snow h-2.5 w-14 rounded-b-full bg-white/90 shadow-[0_1px_5px_rgba(255,255,255,0.72)]" style="animation-delay: -3.2s" />
          </div>

          <!-- Soft Diagonal Sun Shafts (Fishing and Life style) -->
          <svg
            viewBox="0 0 400 260"
            class="pointer-events-none absolute inset-0 h-full w-full"
            preserveAspectRatio="none"
          >
            <defs>
              <linearGradient id="aq-ray-flat" x1="0" y1="0" x2="0" y2="1">
                <stop offset="0%" stop-color="#F6FBF8" stop-opacity="0.28" />
                <stop offset="100%" stop-color="#F6FBF8" stop-opacity="0" />
              </linearGradient>
            </defs>
            <polygon points="245,0 315,0 210,255 118,255" fill="url(#aq-ray-flat)" />
            <polygon points="110,0 156,0 64,230 14,230" fill="url(#aq-ray-flat)" opacity="0.7" />
          </svg>

          <!-- Minimal Floating White Bubbles -->
          <span
            v-for="b in 8"
            :key="b"
            class="holyy-bubble pointer-events-none absolute bottom-10 rounded-full bg-white/45 z-10"
            :style="{
              left: `${10 + b * 10.5}%`,
              width: `${3 + (b % 3) * 1.5}px`,
              height: `${3 + (b % 3) * 1.5}px`,
              animationDelay: `${b * 0.65}s`,
              animationDuration: `${4.2 + (b % 3) * 1.2}s`,
            }"
          />

          <!-- Calm Muted Flat Sand Floor Trapezoid -->
          <div
            class="pointer-events-none absolute inset-x-0 bottom-0 h-[48px]"
            style="
              background: linear-gradient(180deg, #E2DAC4 0%, #CFC5AA 62%, #B8AD90 100%);
              clip-path: polygon(3% 0%, 97% 0%, 100% 100%, 0% 100%);
            "
          />
          <div
            class="pointer-events-none absolute inset-x-0 bottom-0 h-[4px] bg-[#9E947A]/65"
          />

          <!-- Minimalist Flat Lineless Left Kelp + Smooth Stones -->
          <svg class="pointer-events-none absolute bottom-[12px] left-5 h-16 w-14 z-10 opacity-85 holyy-kelp-sway" viewBox="0 0 60 70">
            <ellipse cx="18" cy="58" rx="11" ry="6" fill="#7D8C89" />
            <ellipse cx="15" cy="56" rx="7" ry="4" fill="#99A8A4" />
            <path d="M32 60 Q25 38 35 16 Q42 36 36 60 Z" fill="#6F947E" />
            <path d="M41 60 Q48 42 40 26 Q34 42 39 60 Z" fill="#89AC95" />
          </svg>
          <!-- Minimalist Flat Lineless Right Kelp + Smooth Stones (M & L) -->
          <svg
            v-if="sizeCode !== 'S'"
            class="pointer-events-none absolute bottom-[12px] right-6 h-16 w-14 z-10 opacity-85 holyy-kelp-sway"
            viewBox="0 0 60 70"
          >
            <ellipse cx="42" cy="58" rx="12" ry="6" fill="#7D8C89" />
            <ellipse cx="40" cy="56" rx="8" ry="4" fill="#99A8A4" />
            <path d="M22 60 Q15 40 24 18 Q31 38 26 60 Z" fill="#6F947E" />
            <path d="M31 60 Q38 44 29 27 Q23 44 29 60 Z" fill="#95B59F" />
          </svg>

          <!-- SWIMMING CREATURES (Proportional physical sizing + smooth rAF swim & turnaround flip) -->
          <template v-for="(slot, idx) in creatureSlots" :key="`c-anim-${idx}`">
            <div
              v-if="slot"
              class="absolute top-0 left-0 z-20 group cursor-pointer will-change-transform"
              :style="{ transform: `translate3d(${getSwimRender(idx).x}px, ${getSwimRender(idx).y}px, 0)` }"
              @click="openPicker('CREATURE', idx)"
            >
              <div
                style="transition: transform 0.32s ease"
                :style="{ transform: `scaleX(${getSwimRender(idx).dir * getSpriteDefaultFacing(slot.fishCode)})` }"
              >
                <div :style="{ transform: `rotate(${getSwimRender(idx).rotationDeg + getSwimRender(idx).tiltDeg}deg)` }">
                  <div
                    :class="{ 'aq-fish-waggle': shouldWiggle(slot.fishCode) }"
                    :style="{ animationDelay: `${(idx % 4) * -0.17}s` }"
                  >
                    <FishArtwork :code="slot.fishCode" :shiny="Boolean(slot.shiny)" :size="creatureArtSize(slot.lengthCm)" />
                  </div>
                </div>
              </div>
              <div
                class="pointer-events-none absolute bottom-[calc(100%-6px)] left-1/2 -translate-x-1/2 opacity-0 group-hover:opacity-100 transition-opacity whitespace-nowrap rounded-full bg-black/65 px-2.5 py-0.5 text-[10px] font-semibold text-white backdrop-blur-[2px]"
              >
                {{ slot.shiny ? '✨ ' : '' }}{{ slot.nameVi }} ({{ formatMeters(slot.lengthCm) }})
              </div>
            </div>
          </template>

          <!-- FREELY DRAGGABLE UNLIMITED DECORATIVE ITEMS -->
          <div
            v-for="(slot, idx) in placedItems"
            :key="`i-anim-${slot.slotIndex}`"
            class="absolute z-20 group flex items-center justify-center select-none touch-none"
            :class="[
              isSelf ? 'cursor-grab active:cursor-grabbing' : 'cursor-default',
              draggingSlotIndex === slot.slotIndex
                ? 'scale-110 z-40 ring-2 ring-white/80 rounded-2xl bg-white/10'
                : 'hover:scale-105 hover:z-30 transition-transform',
            ]"
            :style="itemStyle(slot, idx)"
            @pointerdown="(e) => onItemPointerDown(e, slot.slotIndex)"
            @pointermove="(e) => onItemPointerMove(e, slot.slotIndex)"
            @pointerup="(e) => onItemPointerUp(e, slot.slotIndex)"
            @pointercancel="(e) => onItemPointerUp(e, slot.slotIndex)"
          >
            <FishArtwork :code="slot.fishCode" :shiny="Boolean(slot.shiny)" :size="itemArtSize" />
            <div
              v-if="draggingSlotIndex === null"
              class="pointer-events-none absolute bottom-[calc(100%+4px)] left-1/2 -translate-x-1/2 opacity-0 group-hover:opacity-100 transition-opacity whitespace-nowrap rounded-full bg-black/65 px-2.5 py-0.5 text-[10px] font-semibold text-white backdrop-blur-[2px]"
            >
              {{ slot.shiny ? '✨ ' : '' }}{{ slot.nameVi }}{{ isSelf ? ' · Kéo để di chuyển' : '' }}
            </div>
          </div>

          <!-- Subtle Empty State -->
          <div
            v-if="aquarium.slots.length === 0"
            class="absolute inset-0 flex items-center justify-center p-4 pointer-events-none"
          >
            <div class="rounded-full bg-black/18 backdrop-blur-[2px] px-4 py-1.5 text-center text-white/95">
              <p class="text-xs font-semibold">
                {{ isSelf ? 'Chọn ô bên dưới để thả cá vào bể' : 'Bể cá đang trống' }}
              </p>
            </div>
          </div>
        </div>

        <!-- Minimal Soft Base Shadow -->
        <div
          class="mx-auto h-[5px] w-[94%] rounded-b-full bg-[#4A5A57]/35"
        />
      </div>
    </div>

    <!-- Self Slot Controls -->
    <div v-if="isSelf" class="grid grid-cols-1 md:grid-cols-2 gap-4">
      <!-- Creature Slots -->
      <div class="rounded-2xl border border-stone-200 dark:border-stone-700 bg-white/80 dark:bg-stone-900/70 p-4 space-y-2.5">
        <div class="flex items-center justify-between">
          <span class="text-xs font-black uppercase tracking-wider text-cyan-700 dark:text-cyan-300 flex items-center gap-1.5">
            <Fish class="h-4 w-4" /> Ô Sinh vật ({{ creatureSlots.filter(Boolean).length }}/{{ aquarium.maxCreatures }})
          </span>
          <span class="text-[11px] text-stone-500">Tối đa {{ aquarium.maxLengthCm / 100 }}m</span>
        </div>

        <div class="space-y-2">
          <div
            v-for="(slot, idx) in creatureSlots"
            :key="`c-slot-${idx}`"
            class="flex items-center justify-between rounded-xl border border-stone-200 dark:border-stone-700 bg-stone-50/80 dark:bg-stone-800/70 px-3 py-2"
          >
            <div v-if="slot" class="flex items-center gap-2.5 min-w-0">
              <FishArtwork :code="slot.fishCode" :shiny="Boolean(slot.shiny)" :size="38" />
              <div class="min-w-0">
                <div class="truncate text-xs font-extrabold text-stone-900 dark:text-stone-100">
                  <span v-if="slot.shiny" class="text-amber-500">✨ </span>{{ slot.nameVi }}
                </div>
                <div class="text-[11px] text-cyan-700 dark:text-cyan-300 font-semibold">
                  {{ slot.rarityLabel }}{{ slot.shiny ? ' · Shiny' : '' }} · Dài {{ formatMeters(slot.lengthCm) }}
                </div>
              </div>
            </div>
            <div v-else class="text-xs font-semibold text-stone-400">
              Ô sinh vật #{{ idx + 1 }} (Trống)
            </div>

            <div class="flex items-center gap-1.5 shrink-0">
              <button
                type="button"
                @click="openPicker('CREATURE', idx)"
                class="rounded-lg bg-cyan-600/15 text-cyan-700 dark:text-cyan-300 hover:bg-cyan-600/25 px-2.5 py-1 text-xs font-extrabold cursor-pointer"
              >
                {{ slot ? 'Đổi' : '+ Thả' }}
              </button>
              <button
                v-if="slot"
                type="button"
                @click="emit('place', { slotType: 'CREATURE', slotIndex: idx, fishCode: null })"
                class="rounded-lg bg-rose-500/15 text-rose-600 dark:text-rose-300 hover:bg-rose-500/25 p-1.5 cursor-pointer"
                title="Tháo khỏi bể"
              >
                <Trash2 class="h-3.5 w-3.5" />
              </button>
            </div>
          </div>
        </div>
      </div>

      <!-- Unlimited Draggable Item Slots -->
      <div class="rounded-2xl border border-stone-200 dark:border-stone-700 bg-white/80 dark:bg-stone-900/70 p-4 space-y-2.5">
        <div class="flex flex-wrap items-center justify-between gap-2">
          <div>
            <span class="text-xs font-black uppercase tracking-wider text-amber-700 dark:text-amber-300 flex items-center gap-1.5">
              🦪 Vật phẩm trang trí ({{ placedItems.length }})
            </span>
            <p class="text-[11px] text-stone-500 mt-0.5">
              Đặt không giới hạn · Kéo thả trực tiếp trong bể
            </p>
          </div>
          <button
            type="button"
            @click="openPicker('ITEM', nextItemSlotIndex)"
            class="inline-flex items-center gap-1 rounded-xl bg-amber-500/15 text-amber-700 dark:text-amber-300 hover:bg-amber-500/25 px-3 py-1.5 text-xs font-black cursor-pointer"
          >
            <Plus class="h-3.5 w-3.5" /> Thêm vật phẩm
          </button>
        </div>

        <div
          v-if="placedItems.length === 0"
          class="rounded-xl border border-dashed border-stone-200 dark:border-stone-700 px-3 py-3 text-center text-xs font-semibold text-stone-400"
        >
          Chưa có vật phẩm nào. Bấm <strong>+ Thêm vật phẩm</strong> để trang trí tự do!
        </div>

        <div v-else class="space-y-2 max-h-56 overflow-y-auto hide-scrollbar pr-1">
          <div
            v-for="slot in placedItems"
            :key="`i-slot-${slot.slotIndex}`"
            class="flex items-center justify-between rounded-xl border border-stone-200 dark:border-stone-700 bg-stone-50/80 dark:bg-stone-800/70 px-3 py-2"
          >
            <div class="flex items-center gap-2.5 min-w-0">
              <FishArtwork :code="slot.fishCode" :shiny="Boolean(slot.shiny)" :size="38" />
              <div class="min-w-0">
                <div class="truncate text-xs font-extrabold text-stone-900 dark:text-stone-100">
                  <span v-if="slot.shiny" class="text-amber-500">✨ </span>{{ slot.nameVi }}
                </div>
                <div class="text-[11px] text-amber-700 dark:text-amber-300 font-semibold">
                  {{ slot.rarityLabel }}{{ slot.shiny ? ' · Shiny' : '' }}
                </div>
              </div>
            </div>

            <div class="flex items-center gap-1.5 shrink-0">
              <button
                type="button"
                @click="openPicker('ITEM', slot.slotIndex)"
                class="rounded-lg bg-amber-500/15 text-amber-700 dark:text-amber-300 hover:bg-amber-500/25 px-2.5 py-1 text-xs font-extrabold cursor-pointer"
              >
                Đổi
              </button>
              <button
                type="button"
                @click="emit('place', { slotType: 'ITEM', slotIndex: slot.slotIndex, fishCode: null })"
                class="rounded-lg bg-rose-500/15 text-rose-600 dark:text-rose-300 hover:bg-rose-500/25 p-1.5 cursor-pointer"
                title="Tháo khỏi bể"
              >
                <Trash2 class="h-3.5 w-3.5" />
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- Picker Modal -->
    <Teleport to="body">
      <div
        v-if="pickerTarget"
        class="fixed inset-0 z-[60] flex items-center justify-center bg-black/60 backdrop-blur-sm p-4"
        @click.self="pickerTarget = null"
      >
        <div class="w-full max-w-lg rounded-3xl border border-stone-200 dark:border-stone-700 bg-white dark:bg-stone-900 p-5 shadow-2xl space-y-4">
          <div class="flex items-center justify-between">
            <h3 class="text-base font-black text-stone-900 dark:text-stone-100">
              {{ pickerTarget.slotType === 'CREATURE' ? '🐠 Chọn sinh vật thả vào bể' : '🦪 Chọn vật phẩm đặt đáy bể' }}
            </h3>
            <button
              type="button"
              @click="pickerTarget = null"
              class="no-snow-cap rounded-full p-1 text-stone-500 hover:bg-stone-100 dark:hover:bg-stone-800 cursor-pointer"
            >
              <X class="h-4 w-4" />
            </button>
          </div>

          <div v-if="activePickerOptions.length === 0" class="rounded-2xl bg-stone-50 dark:bg-stone-800 p-6 text-center text-xs text-stone-500">
            Bạn chưa câu được {{ pickerTarget.slotType === 'CREATURE' ? 'sinh vật' : 'vật phẩm' }} mới nào để thả vào ô này. Hãy đi câu cá ngay!
          </div>

          <div v-else class="grid max-h-80 grid-cols-1 sm:grid-cols-2 gap-2.5 overflow-y-auto hide-scrollbar pr-1">
            <button
              v-for="opt in activePickerOptions"
              :key="opt.key"
              type="button"
              :disabled="!opt.fitsCurrentTank"
              @click="chooseOption(opt.code, opt.isShiny)"
              class="flex items-center gap-3 rounded-2xl border p-2.5 text-left transition cursor-pointer disabled:opacity-45 disabled:cursor-not-allowed"
              :class="
                !opt.fitsCurrentTank
                  ? 'border-rose-200 dark:border-rose-900/50 bg-rose-50/30 dark:bg-rose-950/20'
                  : opt.isShiny
                    ? 'border-amber-400 bg-gradient-to-br from-amber-50/90 via-fuchsia-50/60 to-cyan-50/80 dark:from-amber-950/40 dark:via-purple-950/30 dark:to-cyan-950/40 hover:brightness-105 shadow-xs'
                    : 'border-stone-200 dark:border-stone-700 hover:border-cyan-400 hover:bg-cyan-50/40 dark:hover:bg-cyan-950/30'
              "
            >
              <FishArtwork :code="opt.code" :shiny="opt.isShiny" :size="46" />
              <div class="min-w-0 flex-1">
                <div class="flex items-center gap-1 min-w-0">
                  <span class="truncate text-xs font-black text-stone-900 dark:text-stone-100">
                    {{ opt.nameVi }}
                  </span>
                  <span
                    v-if="opt.isShiny"
                    class="shrink-0 rounded-full bg-gradient-to-r from-fuchsia-600 to-amber-500 px-1.5 py-0.5 text-[9px] font-black text-white"
                  >
                    ✨ SHINY
                  </span>
                </div>
                <div class="text-[11px] font-semibold text-stone-500 dark:text-stone-400">
                  {{ opt.rarityLabel }}
                </div>
                <div
                  v-if="!opt.isItem"
                  class="text-[11px] font-bold mt-0.5"
                  :class="opt.fitsCurrentTank ? 'text-cyan-700 dark:text-cyan-300' : 'text-rose-600 dark:text-rose-400'"
                >
                  {{ opt.fitsCurrentTank ? `Vừa bể (${formatMeters(opt.minLengthCm)})` : `Quá dài (${formatMeters(opt.minLengthCm)} > ${formatMeters(aquarium.maxLengthCm)})` }}
                </div>
              </div>
            </button>
          </div>
        </div>
      </div>
    </Teleport>
  </div>
</template>

<style scoped>
@keyframes aq-fish-waggle {
  0%, 100% { transform: rotate(0deg) scaleX(1); }
  25% { transform: rotate(-1.7deg) scaleX(0.985); }
  75% { transform: rotate(1.7deg) scaleX(1.015); }
}

.aq-fish-waggle {
  transform-origin: 18% 50%;
  animation: aq-fish-waggle 0.72s ease-in-out infinite;
}

@keyframes holyy-kelp-sway {
  0%,
  100% {
    transform: rotate(-3deg);
    transform-origin: bottom center;
  }
  50% {
    transform: rotate(3deg);
    transform-origin: bottom center;
  }
}

.holyy-kelp-sway {
  animation: holyy-kelp-sway 4.2s ease-in-out infinite;
}

@keyframes holyy-bubble-rise {
  0% {
    transform: translateY(0) scale(0.8);
    opacity: 0;
  }
  20% {
    opacity: 0.7;
  }
  100% {
    transform: translateY(-200px) scale(1.15);
    opacity: 0;
  }
}

.holyy-bubble {
  animation: holyy-bubble-rise 4.5s ease-in infinite;
}

@keyframes aqSnowDrop {
  0% {
    transform: translate3d(0, -10px, 0) rotate(0deg);
    opacity: 0;
  }
  15% {
    opacity: 0.9;
  }
  80% {
    opacity: 0.85;
  }
  100% {
    transform: translate3d(42px, 118px, 0) rotate(180deg);
    opacity: 0;
  }
}

@keyframes aqSurfaceSnowBob {
  0%,
  100% {
    transform: translateY(0) scaleX(1);
    opacity: 0.86;
  }
  50% {
    transform: translateY(1.5px) scaleX(1.06);
    opacity: 0.96;
  }
}

.aq-snow-drop {
  animation-name: aqSnowDrop;
  animation-timing-function: linear;
  animation-iteration-count: infinite;
}

.aq-surface-snow {
  background: rgba(255, 255, 255, 0.92) !important;
  animation: aqSurfaceSnowBob 3.8s ease-in-out infinite;
}
</style>
