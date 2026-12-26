<script setup lang="ts">
import { computed, ref } from 'vue'
import { ChevronDown } from 'lucide-vue-next'

const headerCollapsed = ref(false)
const headerRow = ref<HTMLElement | null>(null)
const headerDrag = ref<number | null>(null)
const headerProgress = computed(() => headerDrag.value ?? (headerCollapsed.value ? 0 : 1))
let handleStartY = 0
let handlePointer: number | null = null
let handleMoved = false

function startHeaderDrag(event: PointerEvent) {
  if (event.button !== 0 || !event.isPrimary) return
  handlePointer = event.pointerId
  handleStartY = event.clientY
  handleMoved = false
  const button = event.currentTarget as HTMLButtonElement
  button.setPointerCapture(event.pointerId)
}

function moveHeader(event: PointerEvent) {
  if (event.pointerId !== handlePointer || !headerRow.value) return
  const delta = event.clientY - handleStartY
  if (!handleMoved && Math.abs(delta) < 5) return
  handleMoved = true
  const start = headerCollapsed.value ? 0 : 1
  headerDrag.value = Math.max(0, Math.min(1, start + delta / headerRow.value.offsetHeight))
}

function finishHeaderDrag(event: PointerEvent) {
  if (event.pointerId !== handlePointer) return
  if (event.type === 'pointerup' && headerDrag.value !== null) {
    headerCollapsed.value = headerDrag.value < .5
  }
  handlePointer = null
  headerDrag.value = null
}

function toggleHeader(event: MouseEvent) {
  // Ignore the synthetic click after dragging, but always accept keyboard clicks.
  if (!handleMoved || event.detail === 0) headerCollapsed.value = !headerCollapsed.value
}
</script>

<template>
  <header class="xmas-header no-snow-cap sticky top-0 z-30 border-b border-[#D8CBB8]/80 bg-stone-50/92 backdrop-blur-md">
    <div id="header-controls" class="header-fold" :class="{ dragging: headerDrag !== null }"
      :style="{ gridTemplateRows: headerProgress + 'fr' }" :inert="headerCollapsed">
      <div class="header-slide" :style="{ opacity: headerProgress }">
        <div ref="headerRow" class="mx-auto flex w-full max-w-6xl shrink-0 flex-col gap-2.5 px-4 py-2.5 sm:flex-row sm:items-center sm:justify-between sm:gap-3 sm:px-6">
          <slot />
        </div>
      </div>
    </div>

    <!-- Bauhaus White & Orange graduated bottom accent bar -->
    <div class="pointer-events-none flex h-1.5 w-full" aria-hidden="true">
      <span class="flex-1 bg-[#9A3412]" />
      <span class="flex-1 bg-[#EA580C]" />
      <span class="flex-1 bg-[#F97316]" />
      <span class="flex-1 bg-[#FDBA74]" />
    </div>
    <button
      type="button"
      class="header-handle"
      aria-controls="header-controls"
      :aria-expanded="!headerCollapsed"
      :aria-label="headerCollapsed ? 'Mở rộng thanh đầu trang' : 'Thu gọn thanh đầu trang'"
      :title="headerCollapsed ? 'Bấm hoặc kéo xuống để mở rộng' : 'Bấm hoặc kéo lên để thu gọn'"
      @pointerdown="startHeaderDrag"
      @pointermove="moveHeader"
      @pointerup="finishHeaderDrag"
      @pointercancel="finishHeaderDrag"
      @lostpointercapture="finishHeaderDrag"
      @click="toggleHeader"
    >
      <ChevronDown :size="18" :stroke-width="3" aria-hidden="true" />
    </button>
  </header>
</template>

<style scoped>
.header-fold { display: grid; }
.header-slide {
  min-height: 0;
  display: flex;
  flex-direction: column;
  justify-content: flex-end;
}
.header-handle {
  position: absolute;
  left: 50%;
  bottom: -21px;
  transform: translateX(-50%);
  display: grid;
  place-items: center;
  width: 52px;
  height: 26px;
  touch-action: none;
  user-select: none;
  cursor: grab;
  border: 2px solid #27180f;
  border-radius: 7px;
  background: #ffac51;
  color: #301907;
  box-shadow: 0 2px #27180f;
}
.header-handle::before { content: ""; position: absolute; inset: -5px 0; }
.header-handle:hover { background: #ffc783; }
.header-handle:active { cursor: grabbing; }
.header-handle:focus-visible { outline: 3px solid #0284c7; outline-offset: 3px; }
.header-handle[aria-expanded="true"] svg { transform: rotate(180deg); }
@media (prefers-reduced-motion: no-preference) {
  .header-fold:not(.dragging) { transition: grid-template-rows .24s ease; }
  .header-fold:not(.dragging) .header-slide { transition: opacity .2s ease; }
  .header-handle svg { transition: transform .24s ease; }
}
</style>
