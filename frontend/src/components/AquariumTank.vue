<script setup lang="ts">
import RewardIcon from './RewardIcon.vue'
import { computed, nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { ArrowUpCircle, Fish, Maximize2, Plus, X } from 'lucide-vue-next'
import { useTankViewer } from '../utils/useTankViewer'
import FishArtwork from './FishArtwork.vue'
import { advanceStroke, startStroke, type SwimMotion } from '../utils/swimMotion'
import { getFishArtSpec } from '../data/fishArtworkCatalog'
import type { AquariumSlotItem, AquariumState, UnlockedCatchOption } from '../api/social'

const props = defineProps<{
  aquarium: AquariumState
  catchOptions: UnlockedCatchOption[]
  isSelf: boolean
  /** Only the inventory supplies a wallet for tank upgrades. */
  coins?: number
  busy?: boolean
}>()

const emit = defineEmits<{
  upgrade: []
  place: [payload: { slotType: 'CREATURE' | 'ITEM'; slotIndex: number; fishCode: string | null; shiny?: boolean; posX?: number; posY?: number }]
  'move-item': [payload: { slotIndex: number; posX: number; posY: number }]
}>()

const pickerTarget = ref<{ slotType: 'CREATURE' | 'ITEM'; slotIndex: number } | null>(null)

const { mobile, viewing, viewer, scene, launch, close, openViewer, closeViewer, tankPoint } =
  useTankViewer(() => {
    if (!pickerTarget.value) return false
    pickerTarget.value = null
    return true
  })
const preview = computed(() => mobile.value && !viewing.value)

function isCrawler(code: string): boolean {
  const shape = getFishArtSpec(code).shape
  return (shape === 'crab' && code !== 'H2_WATER_STRIDER') ||
    ['shrimp', 'snail', 'starfish', 'urchin'].includes(shape) ||
    code === 'H2_MOSS_TORTOISE'
}

const agitated = ref(false)
const splashRipple = ref<{ x: number; y: number; key: number } | null>(null)
let agitationTimer: number | null = null
let rippleKeySeq = 0

function agitateWater(e: MouseEvent) {
  const rect = tankBoxRef.value?.getBoundingClientRect()
  if (!rect) return
  const point = tankPoint(e, rect)
  splashRipple.value = {
    x: clampPct(point.x * 100, 5, 95),
    y: clampPct(point.y * 100, 5, 85),
    key: ++rippleKeySeq,
  }
  agitated.value = true
  const now = performance.now()
  for (const [idx, phys] of swimPhysicsMap) {
    const { maxX, minY, maxY } = bounds(idx)
    const away = point.x * tankInnerW.value < phys.x + phys.bodyPx/2
    phys.targetX = away ? maxX : 0
    phys.targetY = phys.crawler ? maxY : minY + Math.random() * Math.max(1, maxY - minY)
    phys.nextDecisionAt = now + 450 + Math.random() * 550
    phys.panicUntil = now + 2600 + Math.random() * 800
    phys.panicBoost = 3.2 + (idx % 3) * 0.45
  }

  if (agitationTimer !== null) window.clearTimeout(agitationTimer)
  agitationTimer = window.setTimeout(() => {
    agitated.value = false
    splashRipple.value = null
    agitationTimer = null
  }, 2700)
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
      return 'max-w-full w-[250px] sm:w-[280px] h-[225px] sm:h-[245px]'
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
  const list: PickerEntry[] = []
  const placedCount = (code: string, shiny: boolean) =>
    props.aquarium.slots.filter(
      (s) => !(s.slotType === pickerTarget.value!.slotType && s.slotIndex === pickerTarget.value!.slotIndex) &&
        s.fishCode === code && Boolean(s.shiny) === shiny,
    ).length
  for (const c of props.catchOptions) {
    if (c.isItem !== wantsItem) continue
    if (!c.isItem && c.shinyQuantity > 0) {
      const shinyKey = `${c.code}:1`
      if (placedCount(c.code, true) < c.shinyQuantity) {
        list.push({ ...c, key: shinyKey, isShiny: true })
      }
    }
    const normalKey = `${c.code}:0`
    if (placedCount(c.code, false) < c.quantity) {
      list.push({ ...c, key: normalKey, isShiny: false })
    }
  }
  return list
})

function formatMeters(cm: number): string {
  return `${(cm / 100).toFixed(2)}m`
}

const profiles = ref<Record<string, { width: number; height: number }>>({})
const swimSizes = computed(() => creatureSlots.value.map(slot => {
  const key = slot ? slot.fishCode + (slot.shiny ? ':shiny' : '') : ''
  const profile = profiles.value[key] ?? { width: .783, height: .783 }
  const shape = slot && getFishArtSpec(slot.fishCode).shape
  const horizontal = shape && (shape.startsWith('fish_') ||
    ['dragon','swordfish','dolphin','whale_shark','salamander','shrimp','turtle','manta'].includes(shape))
  const length = Math.max(16, tankInnerW.value * Math.min(1, (slot?.lengthCm ?? 0) / props.aquarium.maxLengthCm))
  const maxHeight = Math.max(1, (tankInnerH.value - 50) / 1.08)
  // Preserve nose-to-tail length for fish. Upright creatures fit by their longest axis.
  const size = horizontal ? length / profile.width :
    Math.min(length / Math.max(profile.width, profile.height), maxHeight / profile.height)
  const width = size * profile.width
  const height = Math.min(size * profile.height, maxHeight)
  return { width, height, size, crawler: !!slot && isCrawler(slot.fishCode), scaleY: height / (size * profile.height),
    measure(width: number, height: number) {
      if (width !== profile.width || height !== profile.height) profiles.value[key] = { width, height }
    },
  }
}))

interface SwimPhysics {
  motion: SwimMotion
  code: string
  crawler: boolean
  x: number
  y: number
  targetX: number
  targetY: number
  nextDecisionAt: number
  dir: 1 | -1
  speedPx: number
  bodyPx: number
  panicUntil: number
  panicBoost: number
}

interface SwimRenderState {
  x: number
  y: number
  facing: number
  beat: number
  tiltDeg: number
}

const swimStates = ref<Record<number, SwimRenderState>>({})
const swimPhysicsMap = new Map<number, SwimPhysics>()
let swimRaf: number | null = null
let resizeObserver: ResizeObserver | null = null
const reducedMotion = matchMedia('(prefers-reduced-motion: reduce)')

function bounds(idx: number) {
  const { width, height, crawler } = swimSizes.value[idx]
  if (crawler) {
    // Feet stay in the 48px sand band even during a turn or viewport resize.
    const floor = tankInnerH.value - 24 - (idx % 3) * 5 - height
    return { minY: floor, maxY: floor, maxX: Math.max(0, tankInnerW.value - width) }
  }
  const minY = 5 + height*.04
  return { minY, maxY: Math.max(minY, tankInnerH.value - 42 - height*1.04),
    maxX: Math.max(0, tankInnerW.value - width) }
}

function rebuildSwimPhysics() {
  const slots = creatureSlots.value
  for (const idx of swimPhysicsMap.keys()) {
    if (!slots[idx]) {
      swimPhysicsMap.delete(idx)
      delete swimStates.value[idx]
    }
  }
  slots.forEach((slot, idx) => {
    if (!slot) return
    const bodyPx = swimSizes.value[idx].width
    const { maxX, minY, maxY } = bounds(idx)
    const prev = swimPhysicsMap.get(idx)
    if (prev?.code === slot.fishCode) {
      prev.bodyPx = bodyPx
      prev.x = Math.min(maxX, prev.x)
      prev.targetX = Math.min(maxX, prev.targetX)
      prev.y = Math.max(minY, Math.min(maxY, prev.y))
      prev.targetY = Math.max(minY, Math.min(maxY, prev.targetY))
      Object.assign(swimStates.value[idx], { x: prev.x, y: prev.y })
      return
    }
    const { crawler } = swimSizes.value[idx]
    // Stagger swimmers across the water, even when only a few slots are populated.
    const row = Math.floor(idx / 3)
    const column = (idx * 2 + row) % 3
    const x = maxX * (.05 + column * .45)
    const y = crawler ? maxY : minY + (maxY - minY) * (.05 + (row % 3) * .44 + column * .03)
    const dir = column === 2 || (column === 1 && row % 2) ? -1 : 1
    const motion = startStroke(slot.fishCode, idx, dir)
    const slow = ['snail', 'starfish', 'urchin'].includes(getFishArtSpec(slot.fishCode).shape)
    if (crawler) motion.cadence = slow ? 1.2 : 3.6
    swimPhysicsMap.set(idx, {
      motion, code: slot.fishCode, dir, crawler, x, y, bodyPx,
      targetX: dir === 1 ? maxX : 0, targetY: y,
      nextDecisionAt: 0, speedPx: crawler ? (slow ? 4 : 12) : 28 + Math.random()*22,
      panicUntil: 0, panicBoost: 1,
    })
    swimStates.value[idx] = { x, y, facing: dir, beat: motion.beat, tiltDeg: 0 }
  })
}

function startSwimLoop() {
  if (swimRaf !== null || preview.value) return
  let lastTs = performance.now()
  const step = (now: number) => {
    const dt = Math.min(.05, (now - lastTs) / 1000)
    lastTs = now
    if (!swimPhysicsMap.size) {
      swimRaf = requestAnimationFrame(step)
      return
    }
    const next: Record<number, SwimRenderState> = {}
    for (const [idx, phys] of swimPhysicsMap) {
      const { motion, crawler } = phys
      const { maxX, minY, maxY } = bounds(idx)
      const fleeing = now < phys.panicUntil
      if (reducedMotion.matches && !fleeing) {
        next[idx] = { x: phys.x, y: phys.y, facing: phys.dir, beat: motion.beat, tiltDeg: 0 }
        continue
      }
      // A near-full-length fish may only have a few pixels to travel.
      const arrival = Math.min(9, Math.max(1, maxX * .15))
      if (now >= phys.nextDecisionAt && Math.hypot(phys.targetX-phys.x, phys.targetY-phys.y) < arrival) {
        // Aim into the opposite half of the tank to avoid jitter at the wall.
        const offset = Math.random() * maxX * .38
        phys.targetX = phys.x < maxX/2 ? maxX-offset : offset
        phys.targetY = crawler ? maxY : minY + Math.random() * (maxY-minY)
        if (maxX <= 1 && !crawler) phys.dir = phys.dir === 1 ? -1 : 1
        phys.nextDecisionAt = now + (fleeing ? 300 : (maxX < 30 ? 3500 : 1250) + Math.random()*1600)
      }
      const dx = phys.targetX - phys.x
      const dy = phys.targetY - phys.y
      const distance = Math.hypot(dx,dy)
      if (Math.abs(dx) > 1) phys.dir = dx > 0 ? 1 : -1
      const pitch = crawler ? 0 : Math.max(-30, Math.min(30, Math.atan2(dy, Math.abs(dx)+18)*42))
      const drive = Math.min(1, distance/26) * (fleeing ? 2.3 : .96 + .12*Math.sin(motion.depth))
      const facing = advanceStroke(motion, dt, phys.dir, pitch, drive)
      const speed = phys.speedPx * motion.thrust * (fleeing ? phys.panicBoost / 2.3 : 1)
      const travel = Math.min(1, speed * dt / Math.max(1,distance))
      phys.x = Math.min(maxX, Math.max(0, phys.x + facing * Math.abs(dx)*travel))
      phys.y = crawler ? maxY : phys.y + dy * travel
      const turnLift = crawler ? 0 : Math.sin(motion.yaw) * Math.max(-9, Math.min(9, ((maxY + minY) / 2 - phys.y) * .6))
      const lift = crawler ? 0 : Math.sin(motion.depth + idx) * 4 + turnLift
      next[idx] = {
        x: phys.x, y: Math.max(minY, Math.min(maxY, phys.y + lift)),
        facing, beat: motion.beat, tiltDeg: (motion.pitch + (crawler ? 0 : Math.cos(motion.depth + idx)*3))*facing * Math.min(1, maxX / phys.bodyPx),
      }
    }
    swimStates.value = next
    swimRaf = requestAnimationFrame(step)
  }
  swimRaf = requestAnimationFrame(step)
}

function getSwimRender(idx: number): SwimRenderState {
  return swimStates.value[idx] ?? { x: 12, y: 20, facing: 1, beat: 0, tiltDeg: 0 }
}

onMounted(async () => {
  await nextTick()
  measureTankBox()
  rebuildSwimPhysics()
  startSwimLoop()

  if (typeof ResizeObserver !== 'undefined' && tankBoxRef.value) {
    resizeObserver = new ResizeObserver(measureTankBox)
    resizeObserver.observe(tankBoxRef.value)
  }
})

watch(swimSizes, rebuildSwimPhysics)
watch(preview, paused => {
  if (paused && swimRaf !== null) {
    cancelAnimationFrame(swimRaf)
    swimRaf = null
  } else if (!paused) startSwimLoop()
})
watch(viewing, measureTankBox, { flush: 'post' })
watch(sizeCode, measureTankBox, { flush: 'post' })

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
  if (agitationTimer !== null) {
    window.clearTimeout(agitationTimer)
    agitationTimer = null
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
  const point = tankPoint(e, rect)
  const x = clampPct(point.x * 100, 6, 94)
  const y = clampPct(point.y * 100, 14, 92)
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
    <!-- Serene 2D Flat Aquarium Stage inside Bauhaus Frame -->
    <div
      :class="{ 'aq-preview': preview || viewing }"
      class="relative w-full border-2 border-[#14110F] dark:border-[#FED7AA] bg-gradient-to-b from-[#EBF2F0] via-[#EFF4F2] to-[#E3ECEA] dark:from-[#1B2B2F] dark:via-[#172428] dark:to-[#121D21] px-3 py-12 sm:px-6 sm:py-14 flex items-center justify-center overflow-hidden shadow-[5px_5px_0_#14110F] dark:shadow-[5px_5px_0_#000000]"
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

      <!-- Minimal Top-Left Size Badge (S / M / L) -->
      <div class="aq-size pointer-events-none absolute top-3.5 left-3.5 z-20 inline-flex items-center gap-1.5 border-2 border-[#14110F] dark:border-[#FED7AA] bg-white dark:bg-[#1A1511] px-3 py-1 text-xs font-black uppercase tracking-wide text-[#14110F] dark:text-white shadow-[2px_2px_0_#F97316]">
        <span>Size {{ sizeCode }} · {{ aquarium.maxLengthCm / 100 }}m</span>
      </div>

      <button
        v-if="isSelf && coins !== undefined && aquarium.upgradeCost"
        type="button"
        :disabled="busy || coins < aquarium.upgradeCost"
        @click="emit('upgrade')"
        class="absolute top-3.5 right-3.5 z-20 inline-flex items-center gap-1.5 border-2 border-[#14110F] bg-[#FDBA74] hover:bg-[#FB923C] px-3.5 py-1.5 text-xs font-black uppercase text-[#14110F] shadow-[3px_3px_0_#14110F] transition disabled:opacity-45 cursor-pointer"
      >
        <ArrowUpCircle class="h-3.5 w-3.5" />
        Nâng lên Size {{ sizeCode === 'S' ? 'M' : 'L' }} ({{ aquarium.upgradeCost.toLocaleString('vi-VN') }} <RewardIcon />)
      </button>

      <button v-if="preview" ref="launch" type="button" class="aq-launch" @click="openViewer">
        <span><Maximize2 :size="18" /> Xem Bể Cá</span>
      </button>

      <Teleport to="body" :disabled="!viewing">
        <div ref="viewer" :class="viewing ? 'aq-viewer no-snow-cap' : 'contents'"
          :role="viewing ? 'dialog' : undefined" :aria-modal="viewing || undefined"
          :aria-label="viewing ? 'Bể cá' : undefined">
          <div ref="scene" :class="viewing ? 'aq-scene' : 'contents'">
            <button v-if="viewing" ref="close" class="aq-close" type="button"
              aria-label="Đóng bể cá" @click="closeViewer"><X :size="24" /></button>
      <div class="relative mx-auto flow-root select-none" :inert="preview"
        :class="viewing ? 'aq-frame aq-' + sizeCode : tankFrameClass">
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

        <!-- Main Tank Glass Box (Click anywhere to shake water & startle creatures!) -->
        <div
          ref="tankBoxRef"
          @click="agitateWater"
          class="aq-water relative mt-[24px] h-[calc(100%-30px)] w-full overflow-hidden cursor-pointer"
          :class="{ 'aq-tank-slosh': agitated }"
          style="background: linear-gradient(180deg, #B3C7C1 0%, #8CA8A2 52%, #627F7C 100%)"
          title="Nhấn vào mặt nước để khuấy động bể cá!"
        >
          <!-- Animated Moving Water Surface Wave (double smooth crest, violent slosh when clicked) -->
          <div class="pointer-events-none absolute inset-x-0 top-0 h-8 z-20 overflow-hidden">
            <svg
              viewBox="0 0 800 32"
              class="aq-wave-strip aq-wave-back absolute top-0 left-0 h-8 w-[200%]"
              :class="{ 'aq-wave-agitated': agitated }"
              preserveAspectRatio="none"
            >
              <path d="M0 10 Q50 2 100 10 T200 10 T300 10 T400 10 T500 10 T600 10 T700 10 T800 10 L800 0 L0 0 Z" fill="rgba(255,255,255,0.48)" />
              <path d="M0 12 Q50 3 100 12 T200 12 T300 12 T400 12 T500 12 T600 12 T700 12 T800 12" fill="none" stroke="rgba(255,255,255,0.68)" stroke-width="1.5" />
            </svg>
            <svg
              viewBox="0 0 800 32"
              class="aq-wave-strip aq-wave-front absolute top-0 left-0 h-8 w-[200%]"
              :class="{ 'aq-wave-agitated': agitated }"
              preserveAspectRatio="none"
            >
              <path d="M0 14 Q40 4 80 14 T160 14 T240 14 T320 14 T400 14 T480 14 T560 14 T640 14 T720 14 T800 14 L800 0 L0 0 Z" fill="rgba(232,248,255,0.38)" />
            </svg>
          </div>

          <!-- Expanding click ripple burst -->
          <span
            v-if="splashRipple"
            :key="splashRipple.key"
            class="aq-click-ripple pointer-events-none absolute z-30 rounded-full border-2 border-white/85"
            :style="{ left: `${splashRipple.x}%`, top: `${splashRipple.y}%` }"
          />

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
              class="tank-swimmer absolute top-0 left-0 z-20 group cursor-pointer will-change-transform"
              :style="{ width: swimSizes[idx].width + 'px', height: swimSizes[idx].height + 'px', transform: `translate3d(${getSwimRender(idx).x}px, ${getSwimRender(idx).y}px, 0)` }"
              @click.stop="openPicker('CREATURE', idx)"
            >
              <FishArtwork :code="slot.fishCode" :shiny="Boolean(slot.shiny)" :size="swimSizes[idx].size" :measure-profile="swimSizes[idx].measure" class="absolute left-1/2 top-1/2 pointer-events-none"
                :grounded="swimSizes[idx].crawler"
                :beat="getSwimRender(idx).beat" :facing="getSwimRender(idx).facing"
                :style="{ transform: `translate(-50%, -50%) rotate(${getSwimRender(idx).tiltDeg}deg) scaleY(${swimSizes[idx].scaleY})` }" />
              <div
                class="pointer-events-none absolute left-1/2 -translate-x-1/2 opacity-0 group-hover:opacity-100 transition-opacity whitespace-nowrap rounded-full bg-black/65 px-2.5 py-0.5 text-[10px] font-semibold text-white backdrop-blur-[2px]"
                :style="{ top: Math.max(-20, 3 - getSwimRender(idx).y) + 'px' }"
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
                {{ isSelf && !viewing ? 'Chọn ô bên dưới để thả cá vào bể' : 'Bể cá đang trống' }}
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
        </div>
      </Teleport>
    </div>

    <!-- Minimal Compact Square Slot Controls (+ to add, small x to remove) -->
    <div v-if="isSelf" class="grid grid-cols-1 md:grid-cols-2 gap-4">
      <!-- Creature Slots -->
      <div class="border-2 border-[#14110F] dark:border-[#FED7AA] bg-white dark:bg-[#1A1511] p-4 space-y-3 shadow-[4px_4px_0_#14110F] dark:shadow-[4px_4px_0_#000000]">
        <div class="flex items-center justify-between gap-2">
          <span class="text-xs font-black uppercase tracking-wider text-[#C2410C] dark:text-[#FDBA74] flex items-center gap-1.5">
            <Fish class="h-4 w-4" /> {{ creatureSlots.filter(Boolean).length }}/{{ aquarium.maxCreatures }}
          </span>
          <span class="text-[11px] font-bold opacity-65">≤ {{ aquarium.maxLengthCm / 100 }}m</span>
        </div>

        <div class="flex flex-wrap gap-2.5">
          <div
            v-for="(slot, idx) in creatureSlots"
            :key="`c-slot-${idx}`"
            class="relative h-16 w-16 shrink-0"
          >
            <button
              type="button"
              @click.stop="openPicker('CREATURE', idx)"
              class="flex h-full w-full items-center justify-center border-2 transition cursor-pointer"
              :class="
                slot
                  ? 'border-[#14110F] bg-[#FFF7ED] hover:bg-[#FFEDD5] dark:border-[#FED7AA] dark:bg-[#2A2018]'
                  : 'border-dashed border-[#14110F]/50 bg-transparent text-[#14110F]/60 hover:border-[#EA580C] hover:text-[#EA580C] dark:border-white/45 dark:text-white/60 dark:hover:border-[#FDBA74] dark:hover:text-[#FDBA74]'
              "
              :title="slot ? `${slot.nameVi} (${formatMeters(slot.lengthCm)})` : `Thêm sinh vật #${idx + 1}`"
            >
              <FishArtwork v-if="slot" :code="slot.fishCode" :shiny="Boolean(slot.shiny)" :size="48" />
              <Plus v-else class="h-6 w-6" />
            </button>
            <button
              v-if="slot"
              type="button"
              @click.stop="emit('place', { slotType: 'CREATURE', slotIndex: idx, fishCode: null })"
              class="absolute -top-1.5 -right-1.5 flex h-5 w-5 items-center justify-center border border-[#14110F] bg-[#C2410C] text-white hover:bg-[#14110F] transition cursor-pointer dark:border-white"
              aria-label="Xóa sinh vật"
              title="Xóa"
            >
              <X class="h-3 w-3" />
            </button>
          </div>
        </div>
      </div>

      <!-- Unlimited Decorative Item Slots -->
      <div class="border-2 border-[#14110F] dark:border-[#FED7AA] bg-white dark:bg-[#1A1511] p-4 space-y-3 shadow-[4px_4px_0_#14110F] dark:shadow-[4px_4px_0_#000000]">
        <div class="flex items-center justify-between gap-2">
          <span class="text-xs font-black uppercase tracking-wider text-[#14110F] dark:text-[#FED7AA] flex items-center gap-1.5">
            🦪 {{ placedItems.length }}
          </span>
          <span class="text-[11px] font-bold opacity-65">∞</span>
        </div>

        <div class="flex flex-wrap gap-2.5 max-h-40 overflow-y-auto hide-scrollbar pt-1.5 pr-1.5">
          <div
            v-for="slot in placedItems"
            :key="`i-slot-${slot.slotIndex}`"
            class="relative h-16 w-16 shrink-0"
          >
            <button
              type="button"
              @click="openPicker('ITEM', slot.slotIndex)"
              class="flex h-full w-full items-center justify-center border-2 border-[#14110F] bg-[#FFEDD5] hover:bg-[#FED7AA] transition cursor-pointer dark:border-[#FED7AA] dark:bg-[#2A2018]"
              :title="slot.nameVi"
            >
              <FishArtwork :code="slot.fishCode" :shiny="Boolean(slot.shiny)" :size="48" />
            </button>
            <button
              type="button"
              @click.stop="emit('place', { slotType: 'ITEM', slotIndex: slot.slotIndex, fishCode: null })"
              class="absolute -top-1.5 -right-1.5 flex h-5 w-5 items-center justify-center border border-[#14110F] bg-[#C2410C] text-white hover:bg-[#14110F] transition cursor-pointer dark:border-white"
              aria-label="Xóa vật phẩm"
              title="Xóa"
            >
              <X class="h-3 w-3" />
            </button>
          </div>

          <!-- Always-available compact square + button -->
          <button
            type="button"
            @click="openPicker('ITEM', nextItemSlotIndex)"
            class="flex h-16 w-16 shrink-0 items-center justify-center border-2 border-dashed border-[#14110F]/50 bg-transparent text-[#14110F]/60 hover:border-[#EA580C] hover:bg-[#FFEDD5] hover:text-[#14110F] transition cursor-pointer dark:border-white/45 dark:text-white/60 dark:hover:border-[#FDBA74] dark:hover:text-[#FDBA74]"
            aria-label="Thêm vật phẩm"
            title="Thêm vật phẩm"
          >
            <Plus class="h-6 w-6" />
          </button>
        </div>
      </div>
    </div>

    <!-- Picker Modal -->
    <Teleport :to="viewing && scene ? scene : 'body'">
      <div
        v-if="pickerTarget"
        class="fixed inset-0 z-[60] flex items-center justify-center bg-black/60 backdrop-blur-sm p-4"
        @click.self="pickerTarget = null"
      >
        <div class="no-snow-cap w-full max-w-lg max-h-full overflow-y-auto border-3 border-[#14110F] dark:border-[#FED7AA] bg-white dark:bg-[#1A1511] p-5 shadow-[8px_8px_0_#EA580C] space-y-4">
          <div class="flex items-center justify-between border-b-2 border-[#14110F] dark:border-[#FED7AA] pb-2.5">
            <h3 class="text-base font-black uppercase tracking-wide text-[#14110F] dark:text-white">
              {{ pickerTarget.slotType === 'CREATURE' ? 'Chọn sinh vật' : 'Chọn vật phẩm' }}
            </h3>
            <button
              type="button"
              @click="pickerTarget = null"
              class="no-snow-cap border-2 border-[#14110F] dark:border-[#FED7AA] p-1 text-[#14110F] dark:text-white hover:bg-[#EA580C] hover:text-white transition cursor-pointer"
              aria-label="Đóng"
            >
              <X class="h-4 w-4" />
            </button>
          </div>

          <div v-if="activePickerOptions.length === 0" class="border-2 border-dashed border-[#14110F]/40 dark:border-white/40 bg-[#FFF7ED] dark:bg-[#120E0B] p-6 text-center text-xs font-bold text-[#14110F]/70 dark:text-white/70">
            Bạn chưa câu được {{ pickerTarget.slotType === 'CREATURE' ? 'sinh vật' : 'vật phẩm' }} mới nào để thả vào ô này. Hãy đi câu cá ngay!
          </div>

          <div v-else class="grid max-h-80 grid-cols-1 sm:grid-cols-2 gap-2.5 overflow-y-auto hide-scrollbar pr-1">
            <button
              v-for="opt in activePickerOptions"
              :key="opt.key"
              type="button"
              :disabled="!opt.fitsCurrentTank"
              @click="chooseOption(opt.code, opt.isShiny)"
              class="flex items-center gap-3 border-2 p-2.5 text-left transition cursor-pointer disabled:opacity-45 disabled:cursor-not-allowed"
              :class="
                !opt.fitsCurrentTank
                  ? 'border-[#C2410C] bg-[#C2410C]/10 dark:bg-[#C2410C]/20'
                  : opt.isShiny
                    ? 'border-[#14110F] dark:border-[#FDBA74] bg-[#FDBA74]/30 dark:bg-[#F97316]/20 hover:bg-[#FDBA74]/50'
                    : 'border-[#14110F] dark:border-[#FED7AA] hover:bg-[#FFEDD5] dark:hover:bg-[#2A2018]'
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
.aq-preview {
  padding: 0;
  min-height: 230px;
  background: #15292b;
}
.aq-preview .aq-size { z-index: 41; }
.aq-preview > button:not(.aq-launch) {
  top: auto;
  bottom: 10px;
  right: 10px;
  z-index: 42;
  font-size: 10px;
  padding: 7px;
}
.aq-launch {
  position: absolute;
  inset: 0;
  z-index: 40;
  display: grid;
  place-items: center;
  background: rgb(5 19 24 / 57%);
  cursor: pointer;
}
.aq-launch span, .aq-close {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 10px;
  border-radius: 100px;
  border: 2px solid #fff4d7;
  box-shadow: 0 4px 14px #00191e55;
  background: #ffb65f;
  color: #361b0c;
  font-weight: 800;
  padding: 12px 22px;
}
.aq-viewer {
  position: fixed;
  inset: 0;
  z-index: 100000;
  overflow: hidden;
  overscroll-behavior: none;
  background: rgb(2 18 24 / 72%);
  backdrop-filter: blur(18px);
}
.aq-viewer:fullscreen::backdrop { background: transparent; }
.aq-scene {
  position: absolute;
  top: 50%;
  left: 50%;
  width: 100%;
  height: 100%;
  transform: translate(-50%, -50%);
  display: grid;
  place-items: center;
  background: radial-gradient(ellipse, #65968b70, #031c25a8);
}
@media (orientation: portrait) {
  .aq-scene {
    width: 100vh;
    height: 100vw;
    width: 100dvh;
    height: 100dvw;
    transform: translate(-50%, -50%) rotate(90deg);
  }
}
.aq-close {
  position: absolute;
  z-index: 50;
  top: max(10px, env(safe-area-inset-top));
  right: max(12px, env(safe-area-inset-right));
  width: 44px;
  height: 44px;
  padding: 0;
  color: white;
  background: #0b2838c9;
  cursor: pointer;
}
.aq-frame { box-shadow: 0 16px 40px #00151d66; }
.aq-S { width: min(66%, 121vmin); height: 82%; }
.aq-M { width: min(86%, 186vmin); height: 90%; }
.aq-L { width: 100%; height: 100%; }
.aq-frame > .aq-water { touch-action: none; }

/* === Water Surface Motion & Click Slosh === */
@keyframes aqWaveScroll {
  0% { transform: translateX(0); }
  100% { transform: translateX(-50%); }
}

@keyframes aqTankSlosh {
  0%, 100% { transform: translate(0, 0) rotate(0deg); }
  12% { transform: translate(-4px, 1px) rotate(-0.8deg); }
  25% { transform: translate(4px, -1px) rotate(0.9deg); }
  38% { transform: translate(-3px, 1px) rotate(-0.6deg); }
  52% { transform: translate(3px, 0) rotate(0.5deg); }
  68% { transform: translate(-2px, 0) rotate(-0.3deg); }
  84% { transform: translate(1px, 0) rotate(0.2deg); }
}

@keyframes aqClickRipple {
  0% { width: 10px; height: 10px; margin-left: -5px; margin-top: -5px; opacity: 0.9; }
  100% { width: 140px; height: 140px; margin-left: -70px; margin-top: -70px; opacity: 0; }
}

.aq-wave-back {
  animation: aqWaveScroll 9s linear infinite;
}

.aq-wave-front {
  animation: aqWaveScroll 6.5s linear infinite reverse;
}

.aq-wave-agitated {
  animation-duration: 1.4s !important;
  filter: drop-shadow(0 2px 4px rgba(255, 255, 255, 0.55));
}

.aq-tank-slosh {
  animation: aqTankSlosh 0.72s ease-out;
}

.aq-click-ripple {
  animation: aqClickRipple 0.78s cubic-bezier(0.22, 1, 0.36, 1) forwards;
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

.aq-snow-drop {
  animation-name: aqSnowDrop;
  animation-timing-function: linear;
  animation-iteration-count: infinite;
}
</style>
