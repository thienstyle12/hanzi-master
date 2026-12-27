<script setup lang="ts">
import CitrusSpin from '../components/CitrusSpin.vue'
import type HanziWriter from 'hanzi-writer'
import { useWritingTheme } from '../utils/writingTheme'
import {
  AlertCircle,
  ArrowLeft,
  ArrowRight,
  Award,
  Check,
  CheckCircle2,
  Eraser,
  Eye,
  EyeOff,
  Lightbulb,
  Loader2,
  PenTool,
  Play,
  RotateCcw,
  Sparkles,
  Square,
  Undo2,
  Volume2,
  XCircle,
} from 'lucide-vue-next'
import { computed, nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { RouterLink, useRoute } from 'vue-router'
import type { HanziCharacter } from '../api/curriculum'
import {
  exercisesApi,
  type CharacterStrokeStat,
  type SentenceWriteItem,
  type SentenceWriteSubmitResponse,
} from '../api/exercises'
import { gradingApi, type SentenceCanvasGradeResponse } from '../api/grading'
import HanziStrokeModal from '../components/HanziStrokeModal.vue'
import { useAuthStore } from '../stores/auth'
import { useCurriculumStore } from '../stores/curriculum'
import { useSrsStore } from '../stores/srs'
import { useHolyySpeech } from '../utils/speech'

interface NormalizedPoint {
  x: number
  y: number
}

interface CanvasStroke {
  points: NormalizedPoint[]
}

interface CharSlot {
  charValue: string
  isHanzi: boolean
  hanziIndex: number
  status: 'pending' | 'active' | 'done'
  mistakes: number
  blindUsed: boolean
}

const { createWriter, chalkboard, palette } = useWritingTheme()

const props = defineProps<{ lessonId?: number }>()

const route = useRoute()
const auth = useAuthStore()
const curriculumStore = useCurriculumStore()
const srsStore = useSrsStore()

const lessonId = computed(() => props.lessonId ?? Number(route.params.lessonId))

const loading = ref(true)
const error = ref<string | null>(null)
const items = ref<SentenceWriteItem[]>([])
const currentIndex = ref(0)

// Default mode: write the whole sentence at once in blind mode to train memory
const practiceMode = ref<'sentence-canvas' | 'char-by-char'>('sentence-canvas')
const blindMode = ref(true)
const completedCount = ref(0)

// Full-sentence canvas state
const canvasWrapperRef = ref<HTMLElement | null>(null)
const canvasRef = ref<HTMLCanvasElement | null>(null)
const strokes = ref<CanvasStroke[]>([])
const activeStroke = ref<CanvasStroke | null>(null)
const activePointerId = ref<number | null>(null)
const canvasCols = ref(6)
const canvasRows = ref(1)
const cellSize = ref(100)
const revealReference = ref(false)

const gradingLoading = ref(false)
const canvasError = ref<string | null>(null)
const canvasResult = ref<SentenceCanvasGradeResponse | null>(null)
const selfWrongIndices = ref<Set<number>>(new Set())
const selfSyncing = ref(false)
const selfSyncResult = ref<SentenceWriteSubmitResponse | null>(null)

// Secondary Hanzi Writer char-by-char state
const writerTargetRef = ref<HTMLElement | null>(null)
let writer: HanziWriter | null = null
const slots = ref<CharSlot[]>([])
const activeHanziPos = ref(0)
const slotMistakes = ref<Record<number, number>>({})
const hintMessage = ref<string | null>(null)
const submitting = ref(false)
const submitResult = ref<SentenceWriteSubmitResponse | null>(null)

const modalChar = ref<HanziCharacter | null>(null)
let resizeObserver: ResizeObserver | null = null

const currentItem = computed<SentenceWriteItem | null>(
  () => items.value[currentIndex.value] ?? null
)

const isLastSentence = computed(
  () => items.value.length > 0 && currentIndex.value >= items.value.length - 1
)

const hanziSlots = computed(() => slots.value.filter((s) => s.isHanzi))

const sentenceHanziChars = computed<string[]>(() => {
  const s = currentItem.value?.sentenceZh ?? ''
  return Array.from(s).filter((ch) => /\p{Script=Han}/u.test(ch))
})

const activeSlot = computed<CharSlot | null>(
  () => hanziSlots.value[activeHanziPos.value] ?? null
)

const allCharsFinished = computed(
  () => hanziSlots.value.length > 0 && hanziSlots.value.every((s) => s.status === 'done')
)

const showReferenceText = computed(
  () => !blindMode.value || canvasResult.value !== null || revealReference.value
)

function buildFallbackHanzi(charValue: string): HanziCharacter {
  const existing = curriculumStore.currentLesson?.newHanziCharacters.find(
    (c) => c.charValue === charValue
  )
  if (existing) return existing
  return {
    charValue,
    pinyinDefault: '',
    radical: null,
    strokeCount: null,
    decomposition: null,
    meaningVi: `Chữ Hán "${charValue}" trong câu`,
    mnemonicVi: null,
    confusableChars: [],
  }
}

function openStrokeModal(charValue: string) {
  modalChar.value = buildFallbackHanzi(charValue)
}

const { toggleSpeak, stopSpeech, isPlaying, getLabel, getTitle } = useHolyySpeech()

function speakSentence() {
  if (!currentItem.value) return
  toggleSpeak(`sw-sentence-${currentIndex.value}`, currentItem.value.sentenceZh)
}

// =========================================================================
// Full-Sentence HTML5 Pointer Canvas
// =========================================================================

function updateCanvasGeometry() {
  const count = Math.max(sentenceHanziChars.value.length, 1)
  const cols = count <= 7 ? Math.max(count, 3) : 7
  const rows = Math.max(1, Math.ceil(count / cols))
  canvasCols.value = cols
  canvasRows.value = rows

  const containerWidth = canvasWrapperRef.value?.clientWidth || 680
  const maxWidth = Math.max(280, containerWidth - 8)
  const computedCell = Math.floor(maxWidth / cols)
  cellSize.value = Math.max(68, Math.min(116, computedCell))

  nextTick(() => {
    redrawCanvas()
  })
}

function drawSmoothStroke(
  ctx: CanvasRenderingContext2D,
  points: NormalizedPoint[],
  width: number,
  height: number
) {
  if (points.length === 0) return
  ctx.beginPath()
  if (points.length === 1) {
    const p = points[0]
    ctx.arc(p.x * width, p.y * height, ctx.lineWidth / 2, 0, Math.PI * 2)
    ctx.fill()
    return
  }

  ctx.moveTo(points[0].x * width, points[0].y * height)
  for (let i = 1; i < points.length - 1; i++) {
    const currX = points[i].x * width
    const currY = points[i].y * height
    const nextX = points[i + 1].x * width
    const nextY = points[i + 1].y * height
    const midX = (currX + nextX) / 2
    const midY = (currY + nextY) / 2
    ctx.quadraticCurveTo(currX, currY, midX, midY)
  }
  const last = points[points.length - 1]
  ctx.lineTo(last.x * width, last.y * height)
  ctx.stroke()
}

watch(chalkboard, () => redrawCanvas())

function redrawCanvas() {
  const board = chalkboard.value
  const canvas = canvasRef.value
  if (!canvas) return
  const cssWidth = canvasCols.value * cellSize.value
  const cssHeight = canvasRows.value * cellSize.value
  const dpr = typeof window !== 'undefined' ? window.devicePixelRatio || 1 : 1

  if (canvas.width !== Math.round(cssWidth * dpr) || canvas.height !== Math.round(cssHeight * dpr)) {
    canvas.width = Math.round(cssWidth * dpr)
    canvas.height = Math.round(cssHeight * dpr)
  }

  const ctx = canvas.getContext('2d')
  if (!ctx) return
  ctx.save()
  ctx.scale(dpr, dpr)

  // Warm xuan-paper background
  ctx.fillStyle = '#fffdf9'
  ctx.fillRect(0, 0, cssWidth, cssHeight)

  const chars = sentenceHanziChars.value
  const totalSlots = Math.max(chars.length, canvasCols.value)

  // Draw 米字格 grid boxes + optional faint guide characters
  for (let idx = 0; idx < canvasCols.value * canvasRows.value; idx++) {
    const col = idx % canvasCols.value
    const row = Math.floor(idx / canvasCols.value)
    const x = col * cellSize.value
    const y = row * cellSize.value
    const s = cellSize.value
    const isActiveSlot = idx < chars.length

    ctx.fillStyle = board ? (isActiveSlot ? '#154c3e' : '#113d34') : isActiveSlot ? '#fffdf9' : '#f4ecdf'
    ctx.fillRect(x, y, s, s)

    // Outer cell border
    ctx.strokeStyle = board ? '#598579' : isActiveSlot ? '#d6c6ad' : '#e8dcc9'
    ctx.lineWidth = 1
    ctx.setLineDash([])
    ctx.strokeRect(x + 0.5, y + 0.5, s - 1, s - 1)

    if (idx < totalSlots) {
      // Crosshair + diagonal 米字格 guidelines
      ctx.strokeStyle = board ? '#ffffff38' : 'rgba(169, 154, 132, 0.34)'
      ctx.lineWidth = 1
      ctx.setLineDash([4, 4])
      ctx.beginPath()
      ctx.moveTo(x + s / 2, y)
      ctx.lineTo(x + s / 2, y + s)
      ctx.moveTo(x, y + s / 2)
      ctx.lineTo(x + s, y + s / 2)
      ctx.moveTo(x, y)
      ctx.lineTo(x + s, y + s)
      ctx.moveTo(x + s, y)
      ctx.lineTo(x, y + s)
      ctx.stroke()
      ctx.setLineDash([])
    }

    if (isActiveSlot) {
      // Subtle slot index number
      ctx.fillStyle = board ? '#ddf2daaa' : 'rgba(125, 111, 93, 0.7)'
      ctx.font = '600 10px "Be Vietnam Pro", system-ui, sans-serif'
      ctx.textAlign = 'left'
      ctx.textBaseline = 'top'
      ctx.fillText(String(idx + 1), x + 5, y + 4)

      // Faint watermark character ONLY when blindMode is OFF
      if (!blindMode.value) {
        ctx.fillStyle = board ? '#fffef52e' : 'rgba(31, 25, 21, 0.13)'
        ctx.font = `${Math.round(s * 0.66)}px "KaiTi", "STKaiti", "Noto Serif SC", "Songti SC", serif`
        ctx.textAlign = 'center'
        ctx.textBaseline = 'middle'
        ctx.fillText(chars[idx], x + s / 2, y + s / 2 + 2)
      }
    }
  }

  // Draw all committed strokes + current active stroke
  const lineWidth = Math.max(3.5, cellSize.value * 0.056)
  ctx.strokeStyle = palette.value.drawingColor
  ctx.fillStyle = palette.value.drawingColor
  ctx.lineWidth = lineWidth
  ctx.lineCap = 'round'
  ctx.lineJoin = 'round'

  for (const stroke of strokes.value) {
    drawSmoothStroke(ctx, stroke.points, cssWidth, cssHeight)
  }
  if (activeStroke.value) {
    drawSmoothStroke(ctx, activeStroke.value.points, cssWidth, cssHeight)
  }

  ctx.restore()
}

function getNormalizedPoint(event: PointerEvent): NormalizedPoint | null {
  const canvas = canvasRef.value
  if (!canvas) return null
  const rect = canvas.getBoundingClientRect()
  if (rect.width <= 0 || rect.height <= 0) return null
  return {
    x: Math.max(0, Math.min(1, (event.clientX - rect.left) / rect.width)),
    y: Math.max(0, Math.min(1, (event.clientY - rect.top) / rect.height)),
  }
}

function handlePointerDown(event: PointerEvent) {
  if (event.button !== 0 && event.pointerType === 'mouse') return
  const canvas = canvasRef.value
  const pt = getNormalizedPoint(event)
  if (!canvas || !pt) return

  canvas.setPointerCapture(event.pointerId)
  activePointerId.value = event.pointerId
  activeStroke.value = { points: [pt] }
  redrawCanvas()
}

function handlePointerMove(event: PointerEvent) {
  if (activePointerId.value !== event.pointerId || !activeStroke.value) return
  const pt = getNormalizedPoint(event)
  if (!pt) return
  const pts = activeStroke.value.points
  const prev = pts[pts.length - 1]
  // Skip tiny jitter < 0.002 normalized units
  if (prev && Math.hypot(pt.x - prev.x, pt.y - prev.y) < 0.002) return
  pts.push(pt)
  redrawCanvas()
}

function handlePointerUp(event: PointerEvent) {
  if (activePointerId.value !== event.pointerId || !activeStroke.value) return
  strokes.value = [...strokes.value, activeStroke.value]
  activeStroke.value = null
  activePointerId.value = null
  redrawCanvas()
}

function undoCanvasStroke() {
  if (strokes.value.length === 0) return
  strokes.value = strokes.value.slice(0, -1)
  redrawCanvas()
}

function clearCanvas() {
  strokes.value = []
  activeStroke.value = null
  activePointerId.value = null
  canvasResult.value = null
  canvasError.value = null
  selfWrongIndices.value = new Set()
  selfSyncResult.value = null
  redrawCanvas()
}

async function exportCleanCanvasBlob(): Promise<Blob | null> {
  const cssWidth = canvasCols.value * cellSize.value
  const cssHeight = canvasRows.value * cellSize.value
  const scale = 2
  const offscreen = document.createElement('canvas')
  offscreen.width = cssWidth * scale
  offscreen.height = cssHeight * scale
  const ctx = offscreen.getContext('2d')
  if (!ctx) return null

  ctx.scale(scale, scale)
  ctx.fillStyle = '#fffdf9'
  ctx.fillRect(0, 0, cssWidth, cssHeight)

  // Very subtle light border separators help Vision AI align wrapped multi-char grids without polluting ink
  ctx.strokeStyle = 'rgba(214, 198, 173, 0.9)'
  ctx.lineWidth = 1
  for (let idx = 0; idx < sentenceHanziChars.value.length; idx++) {
    const col = idx % canvasCols.value
    const row = Math.floor(idx / canvasCols.value)
    ctx.strokeRect(col * cellSize.value + 0.5, row * cellSize.value + 0.5, cellSize.value - 1, cellSize.value - 1)
  }

  const lineWidth = Math.max(4, cellSize.value * 0.06)
  ctx.strokeStyle = '#1f1915'
  ctx.fillStyle = '#1f1915'
  ctx.lineWidth = lineWidth
  ctx.lineCap = 'round'
  ctx.lineJoin = 'round'

  for (const stroke of strokes.value) {
    drawSmoothStroke(ctx, stroke.points, cssWidth, cssHeight)
  }

  return new Promise((resolve) => {
    offscreen.toBlob((blob) => resolve(blob), 'image/jpeg', 0.92)
  })
}

async function gradeFullSentenceCanvas() {
  if (!currentItem.value || strokes.value.length === 0) return
  gradingLoading.value = true
  canvasError.value = null
  selfSyncResult.value = null

  try {
    const blob = await exportCleanCanvasBlob()
    if (!blob) {
      throw new Error('Không thể xuất ảnh từ bảng viết.')
    }

    if (!auth.isAuthenticated) {
      // Guest fallback -> instant self-check review
      canvasResult.value = {
        score: 0,
        recognizedSentence: '',
        charResults: sentenceHanziChars.value.map((ch) => ({
          expectedChar: ch,
          status: 'SELF_CHECK',
          commentVi: 'Chế độ khách — hãy tự đối chiếu với đáp án chuẩn bên trên.',
        })),
        wrongChars: [],
        overallCommentVi:
          'Đăng nhập để chấm tự động từng chữ và lưu tiến độ FSRS.',
        gradingSource: 'CANVAS_SELF_CHECK',
        blindMode: blindMode.value,
        masteryPercent: 0,
        streakDays: 0,
      }
      revealReference.value = true
      return
    }

    const formData = new FormData()
    formData.append('lessonId', String(lessonId.value))
    formData.append('expectedSentence', currentItem.value.sentenceZh)
    formData.append('blindMode', String(blindMode.value))
    formData.append('file', blob, 'sentence-canvas.jpg')

    const res = await gradingApi.gradeSentenceCanvas(formData)
    canvasResult.value = res
    revealReference.value = true

    if (res.gradingSource === 'GEMINI_VISION') {
      completedCount.value++
      const courseId = curriculumStore.currentLesson?.courseId
      await Promise.all([
        srsStore.loadSummary(),
        courseId ? srsStore.loadCourseProgress(courseId) : Promise.resolve(),
      ])
    } else {
      selfWrongIndices.value = new Set()
    }
  } catch (err) {
    canvasError.value =
      err instanceof Error
        ? err.message
        : 'Không thể chấm bài lúc này. Hãy tự đối chiếu với đáp án.'
    revealReference.value = true
  } finally {
    gradingLoading.value = false
  }
}

function toggleSelfWrongChar(idx: number) {
  const next = new Set(selfWrongIndices.value)
  if (next.has(idx)) {
    next.delete(idx)
  } else {
    next.add(idx)
  }
  selfWrongIndices.value = next
}

async function submitSelfCheckToFsrs() {
  if (!currentItem.value || !auth.isAuthenticated) return
  selfSyncing.value = true
  try {
    const charStats: CharacterStrokeStat[] = sentenceHanziChars.value.map((ch, idx) => ({
      charValue: ch,
      mistakes: selfWrongIndices.value.has(idx) ? 2 : 0,
      blindMode: blindMode.value,
    }))
    selfSyncResult.value = await exercisesApi.submitSentenceWrite({
      lessonId: lessonId.value,
      sentenceZh: currentItem.value.sentenceZh,
      charStats,
    })
    completedCount.value++
    const courseId = curriculumStore.currentLesson?.courseId
    await Promise.all([
      srsStore.loadSummary(),
      courseId ? srsStore.loadCourseProgress(courseId) : Promise.resolve(),
    ])
  } finally {
    selfSyncing.value = false
  }
}

// =========================================================================
// Optional Secondary Tab: Character-by-character Hanzi Writer
// =========================================================================

function destroyWriter() {
  if (writerTargetRef.value) {
    writerTargetRef.value.innerHTML = ''
  }
  writer = null
}

function buildSlots(sentence: string) {
  const list: CharSlot[] = []
  let hIdx = 0
  for (const ch of Array.from(sentence)) {
    const isHanzi = /\p{Script=Han}/u.test(ch)
    list.push({
      charValue: ch,
      isHanzi,
      hanziIndex: isHanzi ? hIdx++ : -1,
      status: isHanzi && hIdx === 1 ? 'active' : 'pending',
      mistakes: 0,
      blindUsed: blindMode.value,
    })
  }
  slots.value = list
  activeHanziPos.value = 0
  slotMistakes.value = {}
  submitResult.value = null
  hintMessage.value = null
}

function mountWriterForActiveSlot() {
  destroyWriter()
  if (practiceMode.value !== 'char-by-char') return
  const slot = activeSlot.value
  if (!slot || !writerTargetRef.value) return

  writer = createWriter(writerTargetRef.value, slot.charValue, {
    width: 240,
    height: 240,
    padding: 16,
    showOutline: !blindMode.value,
    strokeAnimationSpeed: 1,
    delayBetweenStrokes: 200,
    showHintAfterMisses: 2,
    highlightOnComplete: true,
  })

  writer.quiz({
    showHintAfterMisses: 2,
    onMistake: () => {
      const idx = slot.hanziIndex
      slotMistakes.value[idx] = (slotMistakes.value[idx] ?? 0) + 1
      slot.mistakes = slotMistakes.value[idx]
      hintMessage.value = 'Nét chưa đúng thứ tự hoặc hình dạng — thử viết lại nét đó nhé!'
    },
    onComplete: (summary) => {
      const idx = slot.hanziIndex
      const mistakes = Math.max(summary.totalMistakes, slotMistakes.value[idx] ?? 0)
      slot.mistakes = mistakes
      slot.blindUsed = blindMode.value
      slot.status = 'done'
      hintMessage.value =
        mistakes === 0
          ? `Xuất sắc! Hoàn thành chữ "${slot.charValue}" không lỗi.`
          : `Hoàn thành chữ "${slot.charValue}" (${mistakes} lỗi nhỏ).`

      const nextPos = hanziSlots.value.findIndex((s) => s.status !== 'done')
      if (nextPos !== -1) {
        setTimeout(() => {
          selectHanziSlot(nextPos)
        }, 480)
      } else {
        destroyWriter()
        if (auth.isAuthenticated) {
          submitSentenceResult()
        }
      }
    },
  })
}

function selectHanziSlot(hanziPos: number) {
  const target = hanziSlots.value[hanziPos]
  if (!target) return
  for (const s of slots.value) {
    if (s.isHanzi && s.status === 'active') {
      s.status = 'pending'
    }
  }
  target.status = 'active'
  activeHanziPos.value = hanziPos
  hintMessage.value = null
  nextTick(() => {
    mountWriterForActiveSlot()
  })
}

function toggleBlindMode() {
  blindMode.value = !blindMode.value
  if (practiceMode.value === 'sentence-canvas') {
    redrawCanvas()
  } else if (activeSlot.value && !allCharsFinished.value) {
    activeSlot.value.blindUsed = blindMode.value
    mountWriterForActiveSlot()
  }
}

function triggerHintStroke() {
  if (!writer) return
  const strokeIdx = writer._quiz?._currentStrokeIndex ?? 0
  writer.highlightStroke(strokeIdx)
}

function previewCharacterAnimation() {
  if (!writer || !activeSlot.value) return
  writer.showOutline()
  writer.animateCharacter({
    onComplete: () => {
      if (blindMode.value) {
        writer?.hideOutline()
      }
    },
  })
}

function resetActiveChar() {
  if (!activeSlot.value) return
  slotMistakes.value[activeSlot.value.hanziIndex] = 0
  activeSlot.value.mistakes = 0
  activeSlot.value.status = 'active'
  hintMessage.value = null
  mountWriterForActiveSlot()
}

async function submitSentenceResult() {
  if (!currentItem.value || submitting.value) return
  submitting.value = true
  try {
    const charStats: CharacterStrokeStat[] = hanziSlots.value.map((s) => ({
      charValue: s.charValue,
      mistakes: s.mistakes,
      blindMode: s.blindUsed,
    }))
    submitResult.value = await exercisesApi.submitSentenceWrite({
      lessonId: lessonId.value,
      sentenceZh: currentItem.value.sentenceZh,
      charStats,
    })
    completedCount.value++
    const courseId = curriculumStore.currentLesson?.courseId
    await Promise.all([
      srsStore.loadSummary(),
      courseId ? srsStore.loadCourseProgress(courseId) : Promise.resolve(),
    ])
  } catch (err) {
    hintMessage.value =
      err instanceof Error ? err.message : 'Không thể lưu kết quả lên hệ thống SRS.'
  } finally {
    submitting.value = false
  }
}

function resetCurrentSentence() {
  stopSpeech()
  if (!currentItem.value) return
  revealReference.value = false
  canvasResult.value = null
  canvasError.value = null
  selfWrongIndices.value = new Set()
  selfSyncResult.value = null
  strokes.value = []
  activeStroke.value = null
  buildSlots(currentItem.value.sentenceZh)
  nextTick(() => {
    updateCanvasGeometry()
    if (practiceMode.value === 'char-by-char') {
      mountWriterForActiveSlot()
    }
  })
}

function goToSentence(index: number) {
  if (index < 0 || index >= items.value.length) return
  currentIndex.value = index
  resetCurrentSentence()
}

function switchPracticeMode(mode: 'sentence-canvas' | 'char-by-char') {
  practiceMode.value = mode
  if (mode === 'sentence-canvas') {
    destroyWriter()
    nextTick(() => updateCanvasGeometry())
  } else {
    nextTick(() => mountWriterForActiveSlot())
  }
}

async function loadData() {
  loading.value = true
  error.value = null
  try {
    const [, loadedItems] = await Promise.all([
      curriculumStore.loadLessonDetail(lessonId.value),
      exercisesApi.getSentenceWriteItems(lessonId.value),
    ])
    items.value = loadedItems
    currentIndex.value = 0
    if (loadedItems.length > 0) {
      resetCurrentSentence()
    }
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Không thể tải bài luyện viết câu.'
  } finally {
    loading.value = false
  }
}

onMounted(() => {
  loadData()
  if (typeof ResizeObserver !== 'undefined') {
    resizeObserver = new ResizeObserver(() => {
      if (practiceMode.value === 'sentence-canvas') {
        updateCanvasGeometry()
      }
    })
  }
})

watch(
  canvasWrapperRef,
  (el, oldEl) => {
    if (resizeObserver && oldEl) resizeObserver.unobserve(oldEl)
    if (resizeObserver && el) {
      resizeObserver.observe(el)
      updateCanvasGeometry()
    }
  },
  { flush: 'post' }
)

watch(lessonId, () => {
  destroyWriter()
  loadData()
})

onBeforeUnmount(() => {
  stopSpeech()
  destroyWriter()
  resizeObserver?.disconnect()
})
</script>

<template>
  <div class="no-snow-cap mx-auto max-w-4xl px-4 py-6 sm:px-6 lg:px-8">
    <!-- Top bar -->
    <div class="mb-6 flex flex-wrap items-center justify-between gap-3">
      <RouterLink
        :to="`/lessons/${lessonId}`"
        class="holyy-btn holyy-btn-ghost px-3 py-1.5 text-xs"
      >
        <ArrowLeft class="h-4 w-4" />
        Quay lại Bài {{ curriculumStore.currentLesson?.lessonNumber || '' }}
      </RouterLink>

      <div class="flex flex-wrap items-center gap-2">
        <span
          v-if="items.length > 0"
          class="rounded-full bg-stone-100 px-3 py-1 text-xs font-medium text-stone-600"
        >
          Câu {{ currentIndex + 1 }} / {{ items.length }}
        </span>
        <span
          v-if="completedCount > 0"
          class="rounded-full bg-emerald-50 px-3 py-1 text-xs font-semibold text-emerald-700"
        >
          Đã hoàn thành {{ completedCount }} câu
        </span>
      </div>
    </div>

    <!-- Mode Switcher Tabs -->
    <div
      v-if="!loading && !error && currentItem"
      class="holyy-tab-bar mb-4"
    >
      <button
        type="button"
        @click="switchPracticeMode('sentence-canvas')"
        class="holyy-tab text-xs sm:text-sm"
        :class="{ 'holyy-tab--active': practiceMode === 'sentence-canvas' }"
      >
        <PenTool class="h-4 w-4" />
        Viết cả câu (Bảng tự do)
      </button>
      <button
        type="button"
        @click="switchPracticeMode('char-by-char')"
        class="holyy-tab text-xs sm:text-sm"
        :class="{ 'holyy-tab--active': practiceMode === 'char-by-char' }"
      >
        <Sparkles class="h-4 w-4" />
        Tập nét từng chữ (Hanzi Writer)
      </button>
    </div>

    <!-- Loading -->
    <CitrusSpin v-if="loading" page />

    <!-- Error -->
    <div v-else-if="error" class="rounded-2xl border border-rose-200 bg-rose-50 p-6 text-center text-rose-700">
      <p class="font-medium">{{ error }}</p>
    </div>

    <!-- Empty -->
    <div
      v-else-if="!currentItem"
      class="rounded-2xl border border-stone-200 bg-white p-10 text-center shadow-sm"
    >
      <p class="text-stone-600">Bài học này chưa có câu luyện viết mẫu.</p>
      <RouterLink
        :to="`/lessons/${lessonId}`"
        class="holyy-btn holyy-btn-primary mt-4 px-5 py-2.5 text-sm"
      >
        Quay lại bài học
      </RouterLink>
    </div>

    <div v-else class="space-y-6">
      <!-- Sentence Prompt Card -->
      <section class="rounded-2xl border border-stone-200 bg-white p-6 shadow-sm">
        <div class="flex flex-wrap items-start justify-between gap-4">
          <div class="space-y-1.5">
            <span class="text-xs font-bold tracking-wider text-rose-600 uppercase">
              Viết lại câu bằng tay trên web
            </span>
            <h1 class="text-xl font-bold text-stone-900">
              {{ currentItem.meaningVi || 'Nghe và viết lại câu hoàn chỉnh' }}
            </h1>

            <!-- Reference details: hidden during blind recall unless revealed/graded -->
            <template v-if="practiceMode === 'char-by-char' || showReferenceText">
              <p v-if="currentItem.pinyin" class="font-mono text-sm font-medium text-stone-600">
                {{ currentItem.pinyin }}
              </p>
              <div v-if="currentItem.highlightVocab.length > 0" class="flex flex-wrap items-center gap-1.5 pt-1">
                <span class="text-xs text-stone-400">Từ trọng tâm:</span>
                <span
                  v-for="word in currentItem.highlightVocab"
                  :key="word"
                  class="rounded-md bg-amber-50 px-2 py-0.5 font-serif text-sm font-semibold text-amber-800"
                >
                  {{ word }}
                </span>
              </div>
            </template>
            <div v-else class="flex flex-wrap items-center gap-2 pt-1">
              <span class="inline-flex items-center gap-1.5 rounded-lg bg-rose-50 px-2.5 py-1 text-xs font-medium text-rose-700">
                <EyeOff class="h-3.5 w-3.5" />
                Đang ẩn Pinyin & chữ mẫu ({{ sentenceHanziChars.length }} chữ Hán) để rèn trí nhớ
              </span>
              <button
                type="button"
                @click="revealReference = true"
                class="holyy-chip px-2.5 py-1 text-[11px]"
              >
                Xem gợi ý Pinyin
              </button>
            </div>
          </div>

          <button
            type="button"
            @click="speakSentence"
            class="holyy-btn px-3.5 py-2 text-xs"
            :class="isPlaying(`sw-sentence-${currentIndex}`) ? 'holyy-btn-ink' : 'holyy-btn-soft'"
            :title="getTitle(`sw-sentence-${currentIndex}`, 'Nghe cả câu')"
          >
            <Square v-if="isPlaying(`sw-sentence-${currentIndex}`)" class="h-3.5 w-3.5 fill-current" />
            <Volume2 v-else class="h-4 w-4" />
            {{ getLabel(`sw-sentence-${currentIndex}`, 'Nghe cả câu') }}
          </button>
        </div>

        <!-- Reference sentence display in full-sentence mode when revealed or graded -->
        <div
          v-if="practiceMode === 'sentence-canvas' && showReferenceText"
          class="mt-4 flex flex-wrap items-center justify-between gap-3 rounded-xl border border-stone-100 bg-stone-50 px-4 py-3"
        >
          <div>
            <p class="text-[11px] font-semibold tracking-wide text-stone-400 uppercase">Câu chuẩn</p>
            <p class="mt-0.5 font-serif text-2xl font-bold tracking-wider text-stone-900">
              {{ currentItem.sentenceZh }}
            </p>
          </div>
          <span class="text-xs text-stone-500">
            {{ sentenceHanziChars.length }} chữ Hán
          </span>
        </div>

        <!-- Character Progress Strip (only in Hanzi Writer char-by-char mode) -->
        <div
          v-if="practiceMode === 'char-by-char'"
          class="mt-5 flex flex-wrap items-center gap-2 rounded-xl border border-stone-100 bg-stone-50 p-4"
        >
          <template v-for="(slot, sIdx) in slots" :key="sIdx">
            <button
              v-if="slot.isHanzi"
              type="button"
              @click="selectHanziSlot(slot.hanziIndex)"
              :class="[
                'holyy-choice flex h-12 w-12 items-center justify-center font-serif text-2xl font-bold',
                slot.status === 'done'
                  ? slot.mistakes === 0
                    ? 'holyy-choice--correct'
                    : 'bg-amber-50 border-amber-400 text-amber-900'
                  : slot.status === 'active'
                    ? 'holyy-choice--selected'
                    : 'text-stone-400',
              ]"
            >
              <span v-if="slot.status === 'done' || !blindMode || slot.status === 'active'">
                {{ slot.charValue }}
              </span>
              <span v-else class="text-base font-sans font-semibold text-stone-300">?</span>
            </button>
            <span v-else class="px-1 font-serif text-2xl font-bold text-stone-500">
              {{ slot.charValue }}
            </span>
          </template>
        </div>

        <div
          v-if="practiceMode === 'char-by-char'"
          class="mt-3 flex items-center justify-between text-xs text-stone-500"
        >
          <span>
            Tiến độ câu:
            <strong class="text-stone-700">
              {{ hanziSlots.filter((s) => s.status === 'done').length }} / {{ hanziSlots.length }}
            </strong>
            chữ Hán
          </span>
        </div>
      </section>

      <!-- ================================================================= -->
      <!-- MODE 1 (DEFAULT): Full-Sentence Interactive Pointer Canvas        -->
      <!-- ================================================================= -->
      <section
        v-if="practiceMode === 'sentence-canvas'"
        class="rounded-2xl border border-stone-200 bg-white p-5 shadow-sm sm:p-6"
      >
        <!-- Top row inside writing section: instructions + top-right blind mode toggle -->
        <div class="mb-4 flex flex-wrap items-center justify-between gap-3 border-b border-stone-100 pb-3">
          <div>
            <p class="text-sm font-semibold text-stone-800">
              Viết liền mạch cả câu ({{ sentenceHanziChars.length }} ô chữ Hán)
            </p>
            <p class="text-xs text-stone-500">
              Viết từ ô 1 đến ô {{ sentenceHanziChars.length }} bằng chuột, bút hoặc ngón tay rồi bấm “Chấm cả câu”.
            </p>
          </div>
          <button
            type="button"
            @click="toggleBlindMode"
            class="holyy-btn rounded-full px-3.5 py-1.5 text-xs"
            :class="blindMode ? 'holyy-btn-soft' : 'holyy-btn-jade-soft'"
            title="Chuyển đổi giữa viết mù (ẩn chữ mẫu) và viết có nét mờ gợi ý"
          >
            <EyeOff v-if="blindMode" class="h-3.5 w-3.5" />
            <Eye v-else class="h-3.5 w-3.5" />
            {{ blindMode ? 'Đang viết mù (ẩn chữ mẫu)' : 'Đang hiện nét mờ gợi ý' }}
          </button>
        </div>

        <!-- Gridded Canvas Area -->
        <div ref="canvasWrapperRef" class="flex justify-center">
          <div :class="{ 'chalkboard-surface': chalkboard }" class="overflow-hidden rounded-xl border border-stone-200 bg-white shadow-inner">
            <canvas
              ref="canvasRef"
              :style="{
                width: `${canvasCols * cellSize}px`,
                height: `${canvasRows * cellSize}px`,
                touchAction: 'none',
              }"
              class="block cursor-crosshair select-none"
              @pointerdown="handlePointerDown"
              @pointermove="handlePointerMove"
              @pointerup="handlePointerUp"
              @pointercancel="handlePointerUp"
            />
          </div>
        </div>

        <!-- Canvas Action Toolbar -->
        <div class="mt-4 flex flex-wrap items-center justify-between gap-3">
          <div class="flex flex-wrap items-center gap-2">
            <button
              type="button"
              :disabled="strokes.length === 0 || gradingLoading"
              @click="undoCanvasStroke"
              class="holyy-btn holyy-btn-secondary rounded-full px-3.5 py-2 text-xs"
            >
              <Undo2 class="h-3.5 w-3.5" />
              Hoàn tác nét
            </button>
            <button
              type="button"
              :disabled="(strokes.length === 0 && !canvasResult) || gradingLoading"
              @click="clearCanvas"
              class="holyy-btn holyy-btn-secondary rounded-full px-3.5 py-2 text-xs"
            >
              <Eraser class="h-3.5 w-3.5" />
              Xóa bảng
            </button>
          </div>

          <div class="flex flex-wrap items-center gap-2">
            <button
              type="button"
              :disabled="strokes.length === 0 || gradingLoading"
              @click="gradeFullSentenceCanvas"
              class="holyy-btn holyy-btn-primary px-5 py-2.5 text-sm"
            >
              <Loader2 v-if="gradingLoading" class="h-4 w-4 animate-spin" />
              <CheckCircle2 v-else class="h-4 w-4" />
              {{ gradingLoading ? 'Đang chấm cả câu...' : 'Chấm cả câu' }}
            </button>

            <button
              v-if="!isLastSentence"
              type="button"
              @click="goToSentence(currentIndex + 1)"
              class="holyy-btn holyy-btn-ink px-4 py-2.5 text-sm"
            >
              Câu tiếp theo
              <ArrowRight class="h-4 w-4" />
            </button>
          </div>
        </div>

        <p v-if="canvasError" class="mt-3 rounded-xl bg-rose-50 px-4 py-2.5 text-xs font-medium text-rose-700">
          {{ canvasError }}
        </p>

        <!-- Canvas Grading Result Panel -->
        <div
          v-if="canvasResult"
          class="mt-6 rounded-2xl border border-stone-200 bg-stone-50/70 p-5"
        >
          <div class="flex flex-wrap items-center justify-between gap-3">
            <div class="flex items-center gap-3">
              <div
                :class="[
                  'flex h-12 w-12 items-center justify-center rounded-2xl text-lg font-extrabold',
                  canvasResult.gradingSource === 'CANVAS_SELF_CHECK'
                    ? 'bg-amber-100 text-amber-800'
                    : canvasResult.score >= 80
                      ? 'bg-emerald-100 text-emerald-700'
                      : 'bg-rose-100 text-rose-700',
                ]"
              >
                {{ canvasResult.gradingSource === 'CANVAS_SELF_CHECK' ? 'Tự kiểm' : `${canvasResult.score}đ` }}
              </div>
              <div>
                <div class="flex flex-wrap items-center gap-2">
                  <span class="text-sm font-bold text-stone-900">
                    {{
                      canvasResult.gradingSource === 'GEMINI_VISION'
                        ? 'Kết quả chấm chữ viết'
                        : 'Chế độ tự đối chiếu đáp án'
                    }}
                  </span>
                  <span
                    class="rounded-full bg-white px-2.5 py-0.5 text-[11px] font-semibold text-stone-600 ring-1 ring-stone-200"
                  >
                    {{ canvasResult.blindMode ? 'Viết mù' : 'Có nét mờ' }}
                  </span>
                </div>
                <p v-if="canvasResult.recognizedSentence" class="mt-0.5 text-xs text-stone-600">
                  Chữ nhận diện được:
                  <span class="font-serif text-sm font-bold text-stone-900">
                    {{ canvasResult.recognizedSentence }}
                  </span>
                </p>
              </div>
            </div>

            <div
              v-if="canvasResult.gradingSource === 'GEMINI_VISION'"
              class="text-xs font-medium text-stone-500"
            >
              Streak: <strong class="text-stone-800">{{ canvasResult.streakDays }} ngày</strong>
              • Bài học: <strong class="text-emerald-700">{{ canvasResult.masteryPercent }}%</strong>
            </div>
          </div>

          <p class="mt-3 text-sm text-stone-700">
            {{ canvasResult.overallCommentVi }}
          </p>

          <!-- Per-character clickable result pills -->
          <div class="mt-4 grid gap-2 sm:grid-cols-2 lg:grid-cols-3">
            <button
              v-for="(chRes, idx) in canvasResult.charResults"
              :key="`${idx}-${chRes.expectedChar}`"
              type="button"
              @click="openStrokeModal(chRes.expectedChar)"
              :class="[
                'holyy-choice flex items-start gap-2.5 p-3 text-left',
                chRes.status === 'CORRECT'
                  ? 'holyy-choice--correct'
                  : chRes.status === 'SELF_CHECK'
                    ? ''
                    : 'holyy-choice--wrong',
              ]"
            >
              <span
                :class="[
                  'flex h-10 w-10 shrink-0 items-center justify-center rounded-lg font-serif text-2xl font-bold',
                  chRes.status === 'CORRECT'
                    ? 'bg-emerald-100 text-emerald-800'
                    : chRes.status === 'SELF_CHECK'
                      ? 'bg-amber-100 text-amber-900'
                      : 'bg-rose-100 text-rose-800',
                ]"
              >
                {{ chRes.expectedChar }}
              </span>
              <div class="min-w-0 flex-1">
                <div class="flex items-center gap-1.5 text-xs font-bold">
                  <CheckCircle2 v-if="chRes.status === 'CORRECT'" class="h-3.5 w-3.5 text-emerald-600" />
                  <AlertCircle v-else-if="chRes.status === 'SELF_CHECK'" class="h-3.5 w-3.5 text-amber-600" />
                  <XCircle v-else class="h-3.5 w-3.5 text-rose-600" />
                  <span
                    :class="
                      chRes.status === 'CORRECT'
                        ? 'text-emerald-800'
                        : chRes.status === 'SELF_CHECK'
                          ? 'text-amber-800'
                          : 'text-rose-800'
                    "
                  >
                    {{
                      chRes.status === 'CORRECT'
                        ? 'Đúng nét'
                        : chRes.status === 'MISSING'
                          ? 'Chưa viết'
                          : chRes.status === 'SELF_CHECK'
                            ? 'Xem thứ tự nét'
                            : 'Cần sửa'
                    }}
                  </span>
                </div>
                <p class="mt-0.5 text-xs text-stone-600">
                  {{ chRes.commentVi }}
                </p>
              </div>
            </button>
          </div>

          <!-- Optional self-check marking for CANVAS_SELF_CHECK -->
          <div
            v-if="canvasResult.gradingSource === 'CANVAS_SELF_CHECK' && auth.isAuthenticated"
            class="mt-4 rounded-xl border border-amber-200 bg-amber-50/60 p-4"
          >
            <p class="text-xs font-semibold text-amber-900">
              Chọn các chữ bạn bị quên hoặc viết sai để hệ thống tự đưa vào lịch ôn FSRS:
            </p>
            <div class="mt-2.5 flex flex-wrap gap-2">
              <button
                v-for="(ch, idx) in sentenceHanziChars"
                :key="`self-${idx}`"
                type="button"
                @click="toggleSelfWrongChar(idx)"
                class="holyy-chip h-10 w-10 font-serif text-xl"
                :class="{ 'holyy-chip--active': selfWrongIndices.has(idx) }"
              >
                {{ ch }}
              </button>
            </div>
            <div class="mt-3 flex flex-wrap items-center gap-3">
              <button
                type="button"
                :disabled="selfSyncing"
                @click="submitSelfCheckToFsrs"
                class="holyy-btn holyy-btn-gold px-4 py-2 text-xs"
              >
                <Check class="h-3.5 w-3.5" />
                {{ selfSyncing ? 'Đang lưu...' : 'Lưu đánh giá vào FSRS' }}
              </button>
              <span v-if="selfSyncResult" class="text-xs font-semibold text-emerald-700">
                Đã lưu! Độ chính xác {{ selfSyncResult.accuracyPercent }}% • Bài học {{ selfSyncResult.lessonMasteryPercent }}%
              </span>
            </div>
          </div>

          <!-- Bottom action bar after grading -->
          <div class="mt-4 flex flex-wrap items-center justify-between gap-3 border-t border-stone-200 pt-4">
            <button
              type="button"
              @click="clearCanvas"
              class="holyy-btn holyy-btn-secondary px-4 py-2 text-xs"
            >
              <RotateCcw class="h-3.5 w-3.5" />
              Viết lại câu này
            </button>
            <RouterLink
              v-if="isLastSentence"
              :to="`/lessons/${lessonId}`"
              class="holyy-btn holyy-btn-primary px-5 py-2 text-xs"
            >
              <Check class="h-4 w-4" />
              Hoàn thành bài học
            </RouterLink>
          </div>
        </div>
      </section>

      <!-- ================================================================= -->
      <!-- MODE 2 (OPTIONAL): Character-by-character Hanzi Writer            -->
      <!-- ================================================================= -->
      <section
        v-else-if="activeSlot && !allCharsFinished"
        class="rounded-2xl border border-stone-200 bg-white p-6 shadow-sm"
      >
        <div class="mb-4 flex flex-wrap items-center justify-between gap-2 border-b border-stone-100 pb-3">
          <p class="text-sm text-stone-600">
            Đang viết chữ thứ {{ activeHanziPos + 1 }}:
            <span class="font-serif text-xl font-bold text-rose-600">
              {{ blindMode ? '?' : activeSlot.charValue }}
            </span>
          </p>
          <button
            type="button"
            @click="toggleBlindMode"
            class="holyy-btn rounded-full px-3.5 py-1.5 text-xs"
            :class="blindMode ? 'holyy-btn-soft' : 'holyy-btn-jade-soft'"
            title="Chuyển đổi giữa viết mù và viết theo nét mờ"
          >
            <EyeOff v-if="blindMode" class="h-3.5 w-3.5" />
            <Eye v-else class="h-3.5 w-3.5" />
            {{ blindMode ? 'Đang viết mù (không nét mờ)' : 'Đang hiện nét mờ' }}
          </button>
        </div>

        <div class="text-center">
          <div class="mx-auto flex w-fit flex-col items-center">
            <div :class="{ 'chalkboard-surface': chalkboard }" class="hanzi-grid relative h-[240px] w-[240px] overflow-hidden rounded-2xl border-2 border-dashed border-stone-300 bg-stone-50/40">
              <div ref="writerTargetRef" class="h-full w-full" />
            </div>
            <p class="mt-2 text-xs text-stone-400">
              {{
                blindMode
                  ? `Tự nhớ lại và viết chữ thứ ${activeHanziPos + 1}`
                  : `Viết chữ "${activeSlot.charValue}" theo nét mờ`
              }}
            </p>
          </div>

          <div class="mt-4 flex flex-wrap items-center justify-center gap-2.5">
            <button
              type="button"
              @click="triggerHintStroke"
              class="holyy-btn holyy-btn-amber rounded-full px-3.5 py-2 text-xs"
            >
              <Lightbulb class="h-3.5 w-3.5" />
              Gợi ý 1 nét
            </button>
            <button
              type="button"
              @click="previewCharacterAnimation"
              class="holyy-btn holyy-btn-secondary rounded-full px-3.5 py-2 text-xs"
            >
              <Play class="h-3.5 w-3.5 text-rose-600" />
              Xem mẫu chữ
            </button>
            <button
              type="button"
              @click="resetActiveChar"
              class="holyy-btn holyy-btn-secondary rounded-full px-3.5 py-2 text-xs"
            >
              <RotateCcw class="h-3.5 w-3.5" />
              Viết lại chữ này
            </button>
          </div>

          <p
            v-if="hintMessage"
            class="mx-auto mt-3 max-w-md rounded-xl bg-stone-100 px-4 py-2 text-xs font-medium text-stone-700"
          >
            {{ hintMessage }}
          </p>
        </div>
      </section>

      <!-- Completion Summary Card (Hanzi Writer mode) -->
      <section
        v-else-if="practiceMode === 'char-by-char'"
        class="rounded-2xl border border-emerald-200 bg-emerald-50/70 p-6 text-center shadow-sm"
      >
        <div class="mx-auto flex h-12 w-12 items-center justify-center rounded-2xl bg-emerald-600 text-white">
          <Award class="h-6 w-6" />
        </div>
        <h2 class="mt-3 text-lg font-bold text-stone-900">
          Bạn đã viết xong cả câu:
          <span class="font-serif text-2xl text-emerald-700">{{ currentItem.sentenceZh }}</span>
        </h2>

        <div v-if="submitResult" class="mt-4 flex flex-wrap items-center justify-center gap-3 text-xs">
          <span class="rounded-full bg-white px-3 py-1 font-semibold text-emerald-700 shadow-xs">
            Độ chính xác: {{ submitResult.accuracyPercent }}%
          </span>
          <span class="rounded-full bg-white px-3 py-1 font-semibold text-stone-700 shadow-xs">
            {{ submitResult.perfectChars }} / {{ submitResult.totalChars }} chữ viết chuẩn ngay
          </span>
          <span class="rounded-full bg-white px-3 py-1 font-semibold text-amber-700 shadow-xs">
            Độ thành thạo bài: {{ submitResult.lessonMasteryPercent }}%
          </span>
        </div>

        <div
          v-if="submitResult && submitResult.weakChars.length > 0"
          class="mx-auto mt-4 max-w-md rounded-xl border border-amber-200 bg-white p-3 text-xs text-stone-700"
        >
          <p class="font-semibold text-amber-800">
            Chữ cần luyện thêm (đã đưa vào hàng đợi FSRS):
          </p>
          <div class="mt-2 flex flex-wrap justify-center gap-2">
            <button
              v-for="ch in submitResult.weakChars"
              :key="ch"
              type="button"
              @click="openStrokeModal(ch)"
              class="holyy-chip holyy-chip--amber px-3 py-1 font-serif text-lg"
            >
              {{ ch }}
            </button>
          </div>
        </div>

        <div class="mt-6 flex flex-wrap items-center justify-center gap-3">
          <button
            type="button"
            @click="resetCurrentSentence"
            class="holyy-btn holyy-btn-secondary px-4 py-2.5 text-sm"
          >
            <RotateCcw class="h-4 w-4" />
            Viết lại câu này
          </button>

          <button
            v-if="!isLastSentence"
            type="button"
            @click="goToSentence(currentIndex + 1)"
            class="holyy-btn holyy-btn-jade px-5 py-2.5 text-sm"
          >
            Câu tiếp theo
            <ArrowRight class="h-4 w-4" />
          </button>

          <RouterLink
            v-else
            :to="`/lessons/${lessonId}`"
            class="holyy-btn holyy-btn-primary px-5 py-2.5 text-sm"
          >
            <Check class="h-4 w-4" />
            Hoàn thành bài học
          </RouterLink>
        </div>
      </section>
    </div>

    <HanziStrokeModal :character="modalChar" @close="modalChar = null" />
  </div>
</template>

<style scoped>
.hanzi-grid::before,
.hanzi-grid::after {
  content: '';
  position: absolute;
  background-color: rgba(148, 163, 184, 0.25);
  pointer-events: none;
}

.hanzi-grid::before {
  top: 50%;
  left: 0;
  right: 0;
  height: 1px;
}

.hanzi-grid::after {
  left: 50%;
  top: 0;
  bottom: 0;
  width: 1px;
}
</style>
