<script setup lang="ts">
import CitrusSpin from '../components/CitrusSpin.vue'
import type HanziWriter from 'hanzi-writer'
import { useWritingTheme } from '../utils/writingTheme'
import {
  ArrowLeft,
  ArrowRight,
  Award,
  BookOpen,
  CheckCircle2,
  Eye,
  EyeOff,
  Mic,
  Pencil,
  RotateCcw,
  RotateCw,
  SkipForward,
  Sparkles,
  Square,
  Volume2,
  XCircle,
} from 'lucide-vue-next'
import { computed, nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { RouterLink } from 'vue-router'
import type { HanziCharacter } from '../api/curriculum'
import { exercisesApi, type DialogueEvaluateResponse } from '../api/exercises'
import { srsApi, type SrsCard } from '../api/srs'
import FoxLogo from '../components/FoxLogo.vue'
import HanziStrokeModal from '../components/HanziStrokeModal.vue'
import { useCurriculumStore } from '../stores/curriculum'
import { useSrsStore } from '../stores/srs'
import { studyExamples } from '../utils/studyExamples'
import { formatDecomposition } from '../utils/hanziFormat'
import { useHolyySpeech } from '../utils/speech'

const { createWriter, chalkboard } = useWritingTheme()

const props = defineProps<{
  lessonId?: number
}>()

interface SessionItem {
  primaryCard: SrsCard
  cardIds: number[]
  hanzi: string
  hanziChars: string[]
  pinyin: string
  meaningVi: string
  targetType: SrsCard['targetType']
  radical: string | null
  strokeCount: number | null
  decomposition: string | null
  mnemonicVi: string | null
  exampleSentenceZh: string | null
  exampleSentencePinyin: string | null
  exampleSentenceVi: string | null
  autoHard: boolean
  totalStrokes: number | null
  difficultyReason: string | null
}

type ReviewPhase = 'study' | 'challenge' | 'summary'
type ChallengeType = 'write' | 'meaning' | 'speak' | 'listen' | 'translate'
type ChallengeOutcome = 'active' | 'passed' | 'skipped'

interface ChallengeEntry {
  item: SessionItem
  mode: ChallengeType
  meaningOptions: string[]
}

interface BrowserSpeechRecognition {
  lang: string
  interimResults: boolean
  continuous: boolean
  onresult: ((ev: { results: ArrayLike<ArrayLike<{ transcript: string }>> }) => void) | null
  onerror: ((ev: { error: string }) => void) | null
  onend: (() => void) | null
  start: () => void
  stop: () => void
}
type SpeechRecognitionCtor = new () => BrowserSpeechRecognition

const FALLBACK_MEANINGS = [
  'xin chào',
  'cảm ơn',
  'tạm biệt',
  'rất tốt',
  'bận rộn',
  'giáo viên',
  'học sinh',
  'bạn bè',
]

const curriculumStore = useCurriculumStore()
const srsStore = useSrsStore()

const phase = ref<ReviewPhase>('study')
const sessionItems = ref<SessionItem[]>([])
const lessonMeaningsPool = ref<string[]>([])
const studyIndex = ref(0)
const flipped = ref(false)
const loading = ref(true)
const submitting = ref(false)
const error = ref<string | null>(null)
const strokeHanzi = ref<HanziCharacter | null>(null)

// Phase 2: Mixed Memory Challenge state (write · meaning · speak)
const challengeEntries = ref<ChallengeEntry[]>([])
const challengeIndex = ref(0)
const activeCharIdx = ref(0)
const completedCharsCount = ref(0)
const itemMistakes = ref(0)
const writingRatings = new Map<string, 1 | 2 | 3>()
const syncWarning = ref('')
const showChallengePinyin = ref(false)
const challengeOutcome = ref<ChallengeOutcome>('active')
const writerStatus = ref('')
const challengeWriterRef = ref<HTMLElement | null>(null)

// Mode 'meaning' state
const selectedMeaningOption = ref<string | null>(null)

// Mode 'speak' state
const speakRecording = ref(false)
const speakEvaluating = ref(false)
const speakRecordSeconds = ref(0)
const liveTranscript = ref('')
const micError = ref<string | null>(null)
const speakEvaluation = ref<DialogueEvaluateResponse | null>(null)
const speakAudioUrl = ref<string | null>(null)

// Tracking remembered vs missed (queued back to FSRS)
const rememberedItems = ref<SessionItem[]>([])
const skippedItems = ref<SessionItem[]>([])

let blindWriter: HanziWriter | null = null
let autoAdvanceTimer: ReturnType<typeof setTimeout> | null = null
let nextCharTimer: ReturnType<typeof setTimeout> | null = null

let mediaRecorder: MediaRecorder | null = null
let activeStream: MediaStream | null = null
let audioChunks: Blob[] = []
let recordTimer: number | null = null
let recognition: BrowserSpeechRecognition | null = null
let transcriptFinal = ''
let cancelEvaluationOnStop = false

const mediaRecorderSupported = computed(
  () => typeof window !== 'undefined' && Boolean(navigator.mediaDevices?.getUserMedia) && typeof MediaRecorder !== 'undefined',
)
const speechRecognitionSupported = computed(() => {
  if (typeof window === 'undefined') return false
  const win = window as unknown as {
    SpeechRecognition?: SpeechRecognitionCtor
    webkitSpeechRecognition?: SpeechRecognitionCtor
  }
  return Boolean(win.SpeechRecognition || win.webkitSpeechRecognition)
})

const currentStudyItem = computed(() => sessionItems.value[studyIndex.value] ?? null)
const examples = computed(() => currentStudyItem.value ? studyExamples(currentStudyItem.value) : [])
const currentEntry = computed(() => challengeEntries.value[challengeIndex.value] ?? null)
const currentChallenge = computed(() => currentEntry.value?.item ?? null)
const currentChallengeMode = computed<ChallengeType>(() => currentEntry.value?.mode ?? 'write')
const choiceAnswer = computed(() => (currentChallengeMode.value === 'translate'
  ? currentChallenge.value?.hanzi : currentChallenge.value?.meaningVi)?.trim() ?? '')
const activeChallengeChar = computed(() => {
  if (!currentChallenge.value) return ''
  return currentChallenge.value.hanziChars[activeCharIdx.value] ?? ''
})

function extractHanziChars(text: string): string[] {
  return Array.from(text).filter((ch) => /\p{Script=Han}/u.test(ch))
}

function buildDeduplicatedItems(rawCards: SrsCard[]): SessionItem[] {
  const byHanzi = new Map<string, SessionItem>()

  for (const card of rawCards) {
    const key = card.hanzi.trim()
    if (!key) continue
    const existing = byHanzi.get(key)
    if (!existing) {
      byHanzi.set(key, {
        primaryCard: card,
        cardIds: [card.cardId],
        hanzi: key,
        hanziChars: extractHanziChars(key),
        pinyin: card.pinyin,
        meaningVi: card.meaningVi,
        targetType: card.targetType,
        radical: card.radical,
        strokeCount: card.strokeCount,
        decomposition: card.decomposition,
        mnemonicVi: card.mnemonicVi,
        exampleSentenceZh: card.exampleSentenceZh,
        exampleSentencePinyin: card.exampleSentencePinyin,
        exampleSentenceVi: card.exampleSentenceVi,
        autoHard: card.autoHard,
        totalStrokes: card.totalStrokes,
        difficultyReason: card.difficultyReason,
      })
    } else {
      if (!existing.cardIds.includes(card.cardId)) {
        existing.cardIds.push(card.cardId)
      }
      // Prefer HANZI metadata (radical/strokeCount/decomposition/mnemonic) + VOCAB example sentence
      if (card.targetType === 'HANZI') {
        existing.radical = card.radical ?? existing.radical
        existing.strokeCount = card.strokeCount ?? existing.strokeCount
        existing.decomposition = card.decomposition ?? existing.decomposition
        existing.mnemonicVi = card.mnemonicVi ?? existing.mnemonicVi
      }
      if (card.exampleSentenceZh && !existing.exampleSentenceZh) {
        existing.exampleSentenceZh = card.exampleSentenceZh
        existing.exampleSentencePinyin = card.exampleSentencePinyin
        existing.exampleSentenceVi = card.exampleSentenceVi
      }
      existing.autoHard = existing.autoHard || card.autoHard
      if (!existing.difficultyReason && card.difficultyReason) {
        existing.difficultyReason = card.difficultyReason
      }
    }
  }

  return Array.from(byHanzi.values())
}

function shuffleItems<T>(list: T[]): T[] {
  const arr = [...list]
  for (let i = arr.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1))
    ;[arr[i], arr[j]] = [arr[j], arr[i]]
  }
  return arr
}

function buildMeaningOptions(target: SessionItem, sourceItems: SessionItem[]): string[] {
  const targetMeaning = target.meaningVi.trim()
  const distractorPool = new Set<string>()

  for (const m of lessonMeaningsPool.value) {
    const trimmed = m.trim()
    if (trimmed && trimmed.toLowerCase() !== targetMeaning.toLowerCase()) {
      distractorPool.add(trimmed)
    }
  }
  for (const item of sourceItems) {
    const trimmed = item.meaningVi.trim()
    if (trimmed && trimmed.toLowerCase() !== targetMeaning.toLowerCase()) {
      distractorPool.add(trimmed)
    }
  }

  const pickedDistractors = shuffleItems(Array.from(distractorPool)).slice(0, 3)
  if (pickedDistractors.length < 3) {
    for (const fb of shuffleItems(FALLBACK_MEANINGS)) {
      if (pickedDistractors.length >= 3) break
      if (fb.toLowerCase() !== targetMeaning.toLowerCase() && !pickedDistractors.includes(fb)) {
        pickedDistractors.push(fb)
      }
    }
  }

  return shuffleItems([targetMeaning, ...pickedDistractors])
}

function buildMixedChallenges(sourceItems: SessionItem[]): ChallengeEntry[] {
  const first = shuffleItems(sourceItems)
  const second = shuffleItems(sourceItems)
  if (second.length > 1 && second[0] === first[first.length - 1]) second.push(second.shift()!)
  const modes: ChallengeType[] = ['meaning', 'translate']
  if ('speechSynthesis' in window) modes.push('listen')
  if (mediaRecorderSupported.value || speechRecognitionSupported.value) modes.push('speak')
  const entries: ChallengeEntry[] = first.map(item => ({ item, mode: 'write', meaningOptions: [] }))
  let pool: ChallengeType[] = []
  for (const item of second) {
    if (!pool.length) pool = shuffleItems(modes)
    const mode = pool.pop()!
    let meaningOptions: string[] = []
    if (mode === 'translate') {
      const choices = sourceItems.filter(other => other.meaningVi !== item.meaningVi).map(other => other.hanzi)
      const candidates = [...shuffleItems(choices), ...shuffleItems(['学校', '明天', '吃饭', '朋友', '天气', '老师', '苹果'])]
      const others = [...new Set(candidates)].filter(word => word !== item.hanzi).slice(0, 3)
      meaningOptions = shuffleItems([item.hanzi, ...others])
    } else if (mode !== 'speak') {
      meaningOptions = buildMeaningOptions(item, sourceItems)
    }
    entries.push({ item, mode, meaningOptions })
  }
  return entries
}

function clearTimers() {
  if (autoAdvanceTimer !== null) {
    clearTimeout(autoAdvanceTimer)
    autoAdvanceTimer = null
  }
  if (nextCharTimer !== null) {
    clearTimeout(nextCharTimer)
    nextCharTimer = null
  }
}

function destroyBlindWriter() {
  clearTimers()
  if (challengeWriterRef.value) {
    challengeWriterRef.value.innerHTML = ''
  }
  blindWriter = null
}

function stopStreamTracks() {
  if (activeStream) {
    activeStream.getTracks().forEach((t) => t.stop())
    activeStream = null
  }
}

function stopRecognitionQuietly() {
  if (recognition) {
    try {
      recognition.onresult = null
      recognition.onerror = null
      recognition.onend = null
      recognition.stop()
    } catch {
      // Ignore already-stopped errors
    }
    recognition = null
  }
}

function revokeSpeakAudioUrl() {
  if (speakAudioUrl.value) {
    URL.revokeObjectURL(speakAudioUrl.value)
    speakAudioUrl.value = null
  }
}

function cleanupSpeakResources() {
  cancelEvaluationOnStop = true
  if (recordTimer !== null) {
    clearInterval(recordTimer)
    recordTimer = null
  }
  stopRecognitionQuietly()
  if (mediaRecorder && mediaRecorder.state !== 'inactive') {
    try {
      mediaRecorder.stop()
    } catch {
      // Ignore
    }
  }
  mediaRecorder = null
  stopStreamTracks()
  speakRecording.value = false
  speakEvaluating.value = false
  speakRecordSeconds.value = 0
}

const { toggleSpeak, stopSpeech, isPlaying, getLabel, getTitle } = useHolyySpeech()

async function loadCards() {
  stopSpeech()
  destroyBlindWriter()
  cleanupSpeakResources()
  revokeSpeakAudioUrl()
  loading.value = true
  error.value = null
  phase.value = 'study'
  syncWarning.value = ''
  studyIndex.value = 0
  flipped.value = false
  challengeEntries.value = []
  rememberedItems.value = []
  skippedItems.value = []

  try {
    const raw = await srsApi.getDueCards(props.lessonId, 100)
    const items = buildDeduplicatedItems(raw)
    sessionItems.value = items
    lessonMeaningsPool.value = items.map((i) => i.meaningVi).filter(Boolean)
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Không thể tải danh sách thẻ học'
  } finally {
    loading.value = false
  }
}

const PASTEL_THEMES = [
  {
    name: 'baby-blue',
    bg: 'linear-gradient(150deg, #F5FBFF 0%, #DFEEF4 55%, #AEC6CF 100%)',
    border: '#AEC6CF',
    shadow: '0 22px 48px -12px rgba(130, 168, 182, 0.55), 0 8px 20px -8px rgba(174, 198, 207, 0.65)',
    pillBg: 'rgba(174, 198, 207, 0.38)',
    pillText: '#3A5864',
    accent: '#7BA4B3',
  },
  {
    name: 'millennial-pink',
    bg: 'linear-gradient(150deg, #FFF9F6 0%, #FDE2D6 55%, #F7A583 100%)',
    border: '#F7A583',
    shadow: '0 22px 48px -12px rgba(247, 165, 131, 0.5), 0 8px 20px -8px rgba(247, 165, 131, 0.55)',
    pillBg: 'rgba(247, 165, 131, 0.32)',
    pillText: '#7D422B',
    accent: '#F08E68',
  },
  {
    name: 'mint-green',
    bg: 'linear-gradient(150deg, #F6FFFD 0%, #D9FBF6 55%, #B2F7EF 100%)',
    border: '#9CE9DF',
    shadow: '0 22px 48px -12px rgba(120, 210, 198, 0.5), 0 8px 20px -8px rgba(178, 247, 239, 0.7)',
    pillBg: 'rgba(178, 247, 239, 0.55)',
    pillText: '#2A665E',
    accent: '#68C9BD',
  },
  {
    name: 'lavender',
    bg: 'linear-gradient(150deg, #FCFAFF 0%, #EFEFFF 55%, #E6E6FA 100%)',
    border: '#D1D1F2',
    shadow: '0 22px 48px -12px rgba(168, 160, 218, 0.45), 0 8px 20px -8px rgba(230, 230, 250, 0.75)',
    pillBg: 'rgba(214, 210, 248, 0.55)',
    pillText: '#4F497A',
    accent: '#A9A2DC',
  },
  {
    name: 'cream',
    bg: 'linear-gradient(150deg, #FFFFFF 0%, #FFFDF5 55%, #FFF2D8 100%)',
    border: '#F3DFB8',
    shadow: '0 22px 48px -12px rgba(226, 194, 140, 0.45), 0 8px 20px -8px rgba(255, 242, 216, 0.8)',
    pillBg: 'rgba(247, 224, 178, 0.5)',
    pillText: '#6B5532',
    accent: '#E2BA74',
  },
] as const

function pastelThemeFor(idx: number) {
  const len = PASTEL_THEMES.length
  const total = sessionItems.value.length
  const safeIdx = ((idx % total) + total) % (total || 1)
  let themeIdx = safeIdx % len
  // Prevent the last card from sharing the same color as card #0 when wrapping circularly
  if (total > 1 && safeIdx === total - 1 && themeIdx === 0) {
    const prevThemeIdx = (safeIdx - 1) % len
    themeIdx = prevThemeIdx === 2 ? 3 : 2
  }
  return PASTEL_THEMES[themeIdx]!
}

const carouselDragging = ref(false)
const carouselDragX = ref(0)
let carouselStartX = 0
let carouselStartY = 0
let pressedCard: number | null = null
let carouselPointerId: number | null = null
let carouselMoved = false

function circularDelta(idx: number, activeIdx: number, total: number): number {
  if (total <= 1) return 0
  let d = idx - activeIdx
  if (d > total / 2) d -= total
  if (d < -total / 2) d += total
  return d
}

const visibleCarouselCards = computed(() => {
  const total = sessionItems.value.length
  if (total === 0) return []
  const result: Array<{ item: SessionItem; idx: number; delta: number; style: Record<string, string> }> = []
  const dragShift = carouselDragging.value ? carouselDragX.value * 0.65 : 0
  const maxVisible = total >= 5 ? 2 : total >= 3 ? 1 : total === 2 ? 1 : 0

  for (let i = 0; i < total; i++) {
    const delta = circularDelta(i, studyIndex.value, total)
    if (Math.abs(delta) > maxVisible) continue
    const absD = Math.abs(delta)
    const translateX = delta * 215 + dragShift
    const translateZ = -absD * 115
    const rotateY = -delta * 20 + (carouselDragging.value ? carouselDragX.value * 0.04 : 0)
    const scale = Math.max(0.7, 1 - absD * 0.14)
    const opacity = absD === 0 ? 1 : absD === 1 ? 0.72 : 0.42
    const zIndex = 30 - absD * 10
    const theme = pastelThemeFor(i)

    result.push({
      item: sessionItems.value[i]!,
      idx: i,
      delta,
      style: {
        transform: `translate3d(${translateX}px, ${absD * 14}px, ${translateZ}px) rotateY(${rotateY}deg) scale(${scale})`,
        opacity: String(opacity),
        zIndex: String(zIndex),
        background: theme.bg,
        borderColor: theme.border,
        boxShadow: theme.shadow,
        transition: carouselDragging.value
          ? 'none'
          : 'transform 520ms cubic-bezier(0.22, 1, 0.36, 1), opacity 420ms ease, box-shadow 420ms ease',
      },
    })
  }
  return result
})

function selectCarouselCard(idx: number) {
  stopSpeech()
  if (idx === studyIndex.value) {
    flipped.value = !flipped.value
    return
  }
  studyIndex.value = idx
  flipped.value = false
}

function prevStudyCard() {
  stopSpeech()
  const total = sessionItems.value.length
  if (total === 0) return
  studyIndex.value = (studyIndex.value - 1 + total) % total
  flipped.value = false
}

function nextStudyCard() {
  stopSpeech()
  const total = sessionItems.value.length
  if (total === 0) return
  studyIndex.value = (studyIndex.value + 1) % total
  flipped.value = false
}

function onCarouselPointerDown(e: PointerEvent) {
  const target = e.target as HTMLElement | null
  if (!e.isPrimary || e.button !== 0 || target?.closest('button')) return
  const card = target?.closest<HTMLElement>('[data-card-idx]')
  pressedCard = card ? Number(card.dataset.cardIdx) : null
  carouselStartY = e.clientY
  carouselPointerId = e.pointerId
  carouselStartX = e.clientX
  carouselDragging.value = true
  carouselDragX.value = 0
  carouselMoved = false
  ;(e.currentTarget as HTMLElement | null)?.setPointerCapture?.(e.pointerId)
}

function onCarouselPointerMove(e: PointerEvent) {
  if (!carouselDragging.value || e.pointerId !== carouselPointerId) return
  const dx = e.clientX - carouselStartX
  carouselDragX.value = Math.max(-220, Math.min(220, dx))
  if (Math.abs(dx) > 8 || Math.abs(e.clientY - carouselStartY) > 8) carouselMoved = true
}

function onCarouselPointerUp(e: PointerEvent) {
  if (!carouselDragging.value || e.pointerId !== carouselPointerId) return
  const dx = e.clientX - carouselStartX
  const dy = e.clientY - carouselStartY
  const idx = pressedCard
  pressedCard = null
  carouselDragging.value = false
  carouselDragX.value = 0
  carouselPointerId = null
  try {
    ;(e.currentTarget as HTMLElement | null)?.releasePointerCapture?.(e.pointerId)
  } catch {
    // ignore release errors
  }
  if (e.type === 'pointercancel' || (Math.abs(dy) > 12 && Math.abs(dy) > Math.abs(dx))) return
  if (dx <= -55) {
    nextStudyCard()
  } else if (dx >= 55) {
    prevStudyCard()
  } else if (!carouselMoved && Math.abs(dx) < 9 && idx !== null) {
    selectCarouselCard(idx)
  }
}

async function startMemoryChallenge(sourceItems: SessionItem[]) {
  stopSpeech()
  destroyBlindWriter()
  cleanupSpeakResources()
  revokeSpeakAudioUrl()
  if (sourceItems.length === 0) {
    phase.value = 'summary'
    return
  }

  writingRatings.clear()
  syncWarning.value = ''
  challengeEntries.value = buildMixedChallenges(sourceItems)
  challengeIndex.value = 0
  rememberedItems.value = []
  skippedItems.value = []
  phase.value = 'challenge'
  await setupCurrentChallengeItem()
}

async function setupCurrentChallengeItem() {
  destroyBlindWriter()
  cleanupSpeakResources()
  revokeSpeakAudioUrl()
  const entry = currentEntry.value
  if (!entry) {
    phase.value = 'summary'
    return
  }

  const item = entry.item
  activeCharIdx.value = 0
  completedCharsCount.value = 0
  itemMistakes.value = 0
  showChallengePinyin.value = false
  challengeOutcome.value = 'active'
  selectedMeaningOption.value = null
  liveTranscript.value = ''
  transcriptFinal = ''
  micError.value = null
  speakEvaluation.value = null

  if (entry.mode === 'write') {
    writerStatus.value =
      item.hanziChars.length > 1
        ? `Chữ 1/${item.hanziChars.length}: Tự nhớ mặt chữ và viết mù bằng chuột hoặc ngón tay.`
        : 'Tự nhớ mặt chữ và viết mù bằng chuột hoặc ngón tay.'
    await nextTick()
    mountBlindWriterForChar()
  } else if (entry.mode === 'listen') {
    writerStatus.value = 'Bấm Nghe rồi chọn nghĩa tiếng Việt.'
  } else if (entry.mode === 'translate') {
    writerStatus.value = 'Chọn từ tiếng Trung tương ứng.'
  } else if (entry.mode === 'meaning') {
    writerStatus.value = 'Chọn đúng nghĩa tiếng Việt của từ đang hiển thị.'
  } else {
    writerStatus.value = 'Bấm nút micro bên dưới và đọc to từ tiếng Trung bằng giọng của bạn.'
  }
}

function mountBlindWriterForChar() {
  if (nextCharTimer !== null) {
    clearTimeout(nextCharTimer)
    nextCharTimer = null
  }
  if (challengeWriterRef.value) {
    challengeWriterRef.value.innerHTML = ''
  }
  blindWriter = null

  const item = currentChallenge.value
  const ch = activeChallengeChar.value
  if (!item || !ch || !challengeWriterRef.value || challengeOutcome.value !== 'active' || currentChallengeMode.value !== 'write') return

  blindWriter = createWriter(challengeWriterRef.value, ch, {
    width: 240,
    height: 240,
    padding: 14,
    showOutline: false,
    showCharacter: false,
    strokeAnimationSpeed: 1,
    delayBetweenStrokes: 200,
    showHintAfterMisses: false,
    highlightOnComplete: true,
  })

  blindWriter.quiz({
    showHintAfterMisses: false,
    onMistake: () => {
      itemMistakes.value++
      writerStatus.value = 'Chưa đúng nét hoặc hướng nét. Hãy thử lại.'
    },
    onCorrectStroke: (data) => {
      writerStatus.value = `Đúng nét! Còn ${data.strokesRemaining} nét nữa.`
    },
    onComplete: async () => {
      if (currentChallenge.value !== item || challengeOutcome.value !== 'active') return
      completedCharsCount.value = Math.max(completedCharsCount.value, activeCharIdx.value + 1)
      if (activeCharIdx.value + 1 < item.hanziChars.length) {
        writerStatus.value = `Chuẩn chữ "${ch}"! Chuẩn bị sang chữ tiếp theo...`
        nextCharTimer = setTimeout(async () => {
          activeCharIdx.value++
          writerStatus.value = `Chữ ${activeCharIdx.value + 1}/${item.hanziChars.length}: Viết tiếp nét đầu tiên nhé.`
          await nextTick()
          mountBlindWriterForChar()
        }, 380)
        return
      }

      const autoRating: 2 | 3 = itemMistakes.value <= 1 ? 3 : 2
      await markChallengePassed(item, `Xuất sắc! Bạn đã viết mù hoàn chỉnh "${item.hanzi}".`, autoRating, true)
    },
  })
}

// One FSRS update per card. A missed first round is final even if round two passes.
async function recordResult(item: SessionItem, rating: 1 | 2 | 3) {
  const first = writingRatings.get(item.hanzi)
  if (currentChallengeMode.value === 'write') {
    writingRatings.set(item.hanzi, rating)
    if (rating !== 1) return
  } else if (first === 1) {
    return
  }
  const finalRating = Math.min(first ?? rating, rating) as 1 | 2 | 3
  if (finalRating === 1) skippedItems.value.push(item)
  else rememberedItems.value.push(item)
  submitting.value = true
  try {
    await Promise.all(item.cardIds.map(id => srsApi.submitReview(id, finalRating, finalRating === 1)))
    await srsStore.loadSummary()
  } catch {
    syncWarning.value = 'Chưa đồng bộ được một số kết quả FSRS. Hãy kiểm tra kết nối.'
  } finally {
    submitting.value = false
  }
}

async function markChallengePassed(item: SessionItem, statusMsg: string, rating: 2 | 3, autoAdvance: boolean) {
  if (challengeOutcome.value !== 'active' || currentChallenge.value !== item) return
  challengeOutcome.value = 'passed'
  writerStatus.value = statusMsg
  await recordResult(item, rating)
  if (autoAdvance) {
    autoAdvanceTimer = setTimeout(() => {
      if (phase.value === 'challenge' && challengeOutcome.value === 'passed') goNextChallenge()
    }, 1150)
  }
}

async function chooseMeaningOption(option: string) {
  const item = currentChallenge.value
  if (!item || selectedMeaningOption.value !== null || challengeOutcome.value !== 'active') return
  stopSpeech()
  selectedMeaningOption.value = option
  if (option === choiceAnswer.value) {
    await markChallengePassed(item, item.hanzi + ' · ' + item.meaningVi, showChallengePinyin.value ? 2 : 3, true)
  } else {
    await skipChallengeToReview()
    writerStatus.value = 'Bạn đã chọn “' + option + '”. Đáp án đúng là “' + choiceAnswer.value + '”.'
  }
}

function pickSupportedAudioMime(): string {
  const candidates = ['audio/webm;codecs=opus', 'audio/webm', 'audio/mp4', 'audio/ogg']
  for (const mime of candidates) {
    if (typeof MediaRecorder !== 'undefined' && MediaRecorder.isTypeSupported(mime)) {
      return mime
    }
  }
  return ''
}

function startBrowserRecognition() {
  const win = window as unknown as {
    SpeechRecognition?: SpeechRecognitionCtor
    webkitSpeechRecognition?: SpeechRecognitionCtor
  }
  const Ctor = win.SpeechRecognition || win.webkitSpeechRecognition
  if (!Ctor) return

  try {
    recognition = new Ctor()
    recognition.lang = 'zh-CN'
    recognition.interimResults = true
    recognition.continuous = true

    recognition.onresult = (event) => {
      let combined = ''
      for (let i = 0; i < event.results.length; i++) {
        combined += event.results[i][0].transcript
      }
      transcriptFinal = combined.trim()
      liveTranscript.value = transcriptFinal
    }
    recognition.onerror = () => {
      // Non-fatal: audio blob can still be graded by backend/Gemini Audio
    }
    recognition.start()
  } catch {
    recognition = null
  }
}

async function startSpeakRecording() {
  const item = currentChallenge.value
  if (!item || speakRecording.value || speakEvaluating.value || challengeOutcome.value !== 'active') return

  stopSpeech()
  micError.value = null
  liveTranscript.value = ''
  transcriptFinal = ''
  speakEvaluation.value = null
  cancelEvaluationOnStop = false

  if (!mediaRecorderSupported.value && !speechRecognitionSupported.value) {
    micError.value = 'Trình duyệt hiện tại không hỗ trợ micro. Hãy dùng Chrome/Edge hoặc kiểm tra quyền micro.'
    return
  }

  if (mediaRecorderSupported.value) {
    try {
      activeStream = await navigator.mediaDevices.getUserMedia({ audio: true })
      const mimeType = pickSupportedAudioMime()
      mediaRecorder = mimeType
        ? new MediaRecorder(activeStream, { mimeType })
        : new MediaRecorder(activeStream)
      audioChunks = []

      mediaRecorder.ondataavailable = (ev) => {
        if (ev.data.size > 0) {
          audioChunks.push(ev.data)
        }
      }

      mediaRecorder.onstop = async () => {
        stopStreamTracks()
        if (recordTimer !== null) {
          clearInterval(recordTimer)
          recordTimer = null
        }
        stopRecognitionQuietly()
        speakRecording.value = false

        if (cancelEvaluationOnStop) {
          return
        }

        const actualMime = mediaRecorder?.mimeType || mimeType || 'audio/webm'
        const blob = new Blob(audioChunks, { type: actualMime })
        if (blob.size > 0) {
          revokeSpeakAudioUrl()
          speakAudioUrl.value = URL.createObjectURL(blob)
        }
        await submitSpeakEvaluation(item, blob.size > 0 ? blob : null, actualMime)
      }

      speakRecording.value = true
      speakRecordSeconds.value = 0
      recordTimer = window.setInterval(() => {
        speakRecordSeconds.value++
        if (speakRecordSeconds.value >= 15) {
          stopAndEvaluateSpeak()
        }
      }, 1000)

      startBrowserRecognition()
      mediaRecorder.start()
      return
    } catch {
      stopStreamTracks()
      stopRecognitionQuietly()
      speakRecording.value = false
      micError.value = 'Không thể mở micro. Hãy cấp quyền sử dụng micro trên trình duyệt rồi thử lại.'
      return
    }
  }

  // Fallback for browsers without MediaRecorder but with SpeechRecognition
  speakRecording.value = true
  speakRecordSeconds.value = 0
  recordTimer = window.setInterval(() => {
    speakRecordSeconds.value++
    if (speakRecordSeconds.value >= 15) {
      stopAndEvaluateSpeak()
    }
  }, 1000)
  startBrowserRecognition()
}

async function stopAndEvaluateSpeak() {
  if (!speakRecording.value) return
  if (recordTimer !== null) {
    clearInterval(recordTimer)
    recordTimer = null
  }
  if (mediaRecorder && mediaRecorder.state !== 'inactive') {
    mediaRecorder.stop()
    return
  }

  stopRecognitionQuietly()
  speakRecording.value = false
  if (currentChallenge.value) {
    await submitSpeakEvaluation(currentChallenge.value, null, null)
  }
}

async function submitSpeakEvaluation(item: SessionItem, blob: Blob | null, mimeType: string | null) {
  speakEvaluating.value = true
  micError.value = null
  try {
    const fd = new FormData()
    fd.append('expectedZh', item.hanzi)
    if (item.pinyin) fd.append('expectedPinyin', item.pinyin)
    if (item.meaningVi) fd.append('meaningVi', item.meaningVi)
    if (props.lessonId != null) fd.append('lessonId', String(props.lessonId))

    const spoken = (transcriptFinal || liveTranscript.value).trim()
    if (spoken) {
      fd.append('spokenTranscript', spoken)
    }
    if (blob && blob.size > 0) {
      const ext = mimeType?.includes('mp4') ? 'm4a' : mimeType?.includes('ogg') ? 'ogg' : 'webm'
      fd.append('audio', blob, `holyy-flashcard-${item.hanzi}.${ext}`)
    }

    const res = await exercisesApi.evaluateDialogueLine(fd)
    speakEvaluation.value = res

    if (res.score >= 70) {
      const autoRating: 2 | 3 = res.score >= 85 && !showChallengePinyin.value ? 3 : 2
      await markChallengePassed(
        item,
        `Chuẩn xác! Holyy chấm bạn đọc "${item.hanzi}" đạt ${res.score}/100 điểm.`,
        autoRating,
        false,
      )
    } else {
      writerStatus.value = `Đạt ${res.score}/100 điểm — bạn hãy thử nói lại rõ thanh điệu hơn hoặc bấm Bỏ qua nếu chưa nhớ nhé.`
    }
  } catch (err) {
    micError.value = err instanceof Error ? err.message : 'Holyy chưa nhận xét được lượt đọc này, bạn thử lại nhé.'
  } finally {
    speakEvaluating.value = false
  }
}

function retrySpeakWord() {
  if (challengeOutcome.value !== 'active' || speakRecording.value || speakEvaluating.value) return
  speakEvaluation.value = null
  liveTranscript.value = ''
  transcriptFinal = ''
  micError.value = null
  revokeSpeakAudioUrl()
  startSpeakRecording()
}

function retryCurrentChar() {
  if (challengeOutcome.value !== 'active') return
  writerStatus.value = 'Đã xóa bảng — thử viết lại chữ này nhé!'
  mountBlindWriterForChar()
}

async function skipChallengeToReview() {
  const item = currentChallenge.value
  if (!item || submitting.value || challengeOutcome.value !== 'active') return

  stopSpeech()
  destroyBlindWriter()
  cleanupSpeakResources()
  challengeOutcome.value = 'skipped'
  await recordResult(item, 1)
}

async function goNextChallenge() {
  if (submitting.value || challengeOutcome.value === 'active') return
  stopSpeech()
  clearTimers()
  cleanupSpeakResources()
  revokeSpeakAudioUrl()
  if (challengeIndex.value + 1 < challengeEntries.value.length) {
    challengeIndex.value++
    await setupCurrentChallengeItem()
  } else {
    destroyBlindWriter()
    phase.value = 'summary'
  }
}

function replaySkippedDeck() {
  const toReplay = [...skippedItems.value]
  if (toReplay.length === 0) return
  destroyBlindWriter()
  cleanupSpeakResources()
  revokeSpeakAudioUrl()
  sessionItems.value = toReplay
  studyIndex.value = 0
  flipped.value = false
  challengeEntries.value = []
  rememberedItems.value = []
  skippedItems.value = []
  phase.value = 'study'
}

function openStrokeForItem(item: SessionItem) {
  if (!item.hanziChars.length) return
  strokeHanzi.value = {
    charValue: item.hanzi,
    pinyinDefault: item.pinyin,
    radical: item.radical,
    strokeCount: item.strokeCount,
    decomposition: item.decomposition,
    meaningVi: item.meaningVi,
    mnemonicVi: item.mnemonicVi,
    confusableChars: item.primaryCard.confusableChars || [],
  }
}

function handleKeydown(e: KeyboardEvent) {
  if (strokeHanzi.value || phase.value !== 'study' || !currentStudyItem.value) return
  if (e.target instanceof HTMLElement && e.target.closest('button, input, textarea, a')) return
  if (e.code === 'Space') {
    e.preventDefault()
    selectCarouselCard(studyIndex.value)
  } else if (e.code === 'ArrowRight' || e.code === 'Enter') {
    e.preventDefault()
    nextStudyCard()
  } else if (e.code === 'ArrowLeft') {
    e.preventDefault()
    prevStudyCard()
  }
}

onMounted(() => {
  loadCards()
  window.addEventListener('keydown', handleKeydown)
})

onBeforeUnmount(() => {
  destroyBlindWriter()
  cleanupSpeakResources()
  revokeSpeakAudioUrl()
  stopSpeech()
  window.removeEventListener('keydown', handleKeydown)
})

watch(() => props.lessonId, loadCards)
</script>

<template>
  <div class="no-snow-cap mx-auto max-w-2xl space-y-5">
    <!-- Top Header -->
    <div class="flex flex-wrap items-center justify-between gap-2">
      <RouterLink
        v-if="lessonId"
        :to="`/lessons/${lessonId}`"
        class="holyy-btn holyy-btn-ghost px-3 py-1.5 text-xs"
      >
        <ArrowLeft class="h-4 w-4" />
        Quay lại bài học
      </RouterLink>

      <div v-if="phase === 'study' && sessionItems.length > 0" class="flex items-center gap-2 text-xs">
        <span class="rounded-full bg-rose-100 px-2.5 py-0.5 font-bold text-rose-800">
          Bước 1/2 · Học thẻ chữ Hán
        </span>
        <span class="font-semibold text-stone-600">
          Thẻ {{ studyIndex + 1 }} / {{ sessionItems.length }}
        </span>
      </div>

      <div v-else-if="phase === 'challenge' && challengeEntries.length > 0" class="flex items-center gap-2 text-xs">
        <span class="rounded-full bg-amber-100 px-2.5 py-0.5 font-bold text-amber-900">
          Bước 2/2 · Kiểm tra trí nhớ
        </span>
        <span class="font-semibold text-stone-600">
          Câu {{ challengeIndex + 1 }} / {{ challengeEntries.length }}
        </span>
      </div>
    </div>

    <p v-if="syncWarning" role="alert" class="text-sm text-rose-600">{{ syncWarning }}</p>

    <!-- Loading -->
    <CitrusSpin v-if="loading" page />

    <!-- Error -->
    <div v-else-if="error" class="rounded-2xl border border-rose-200 bg-rose-50 p-5 text-sm text-rose-800 dark:text-rose-100">
      {{ error }}
    </div>

    <!-- Empty Queue -->
    <div
      v-else-if="phase === 'study' && sessionItems.length === 0"
      class="holyy-card rounded-3xl border-emerald-200 p-8 text-center space-y-4"
    >
      <CheckCircle2 class="mx-auto h-12 w-12 text-emerald-600" />
      <h1 class="text-xl font-bold text-stone-900">Chưa có thẻ nào cần ôn lúc này</h1>
      <p class="text-sm text-stone-600">
        Bạn đã hoàn tất các thẻ đến hạn. Hãy mở một bài học mới hoặc luyện phản xạ mặt chữ nhé!
      </p>
      <div class="flex flex-wrap justify-center gap-3 pt-2">
        <RouterLink
          :to="lessonId ? `/lessons/${lessonId}` : '/'"
          class="holyy-btn holyy-btn-primary px-5 py-2.5 text-xs"
        >
          {{ lessonId ? 'Về bài học' : 'Về lộ trình bài học' }}
        </RouterLink>
        <button
          type="button"
          @click="loadCards"
          class="holyy-btn holyy-btn-secondary px-4 py-2.5 text-xs"
        >
          <RotateCw class="h-3.5 w-3.5" />
          Kiểm tra lại
        </button>
      </div>
    </div>

    <!-- =================================================================== -->
    <!-- PHASE 1: SOFT PASTEL CIRCULAR 3D CAROUSEL FLASHCARDS                -->
    <!-- =================================================================== -->
    <template v-else-if="phase === 'study' && currentStudyItem">
      <!-- Soft pastel rounded progress pill -->
      <div class="mx-auto max-w-md h-3 w-full overflow-hidden rounded-full bg-[#E6E6FA]/70 p-0.5 shadow-inner">
        <div
          class="h-full rounded-full bg-gradient-to-r from-[#AEC6CF] via-[#F7A583] to-[#B2F7EF] transition-all duration-500"
          :style="{ width: `${Math.round(((studyIndex + 1) / sessionItems.length) * 100)}%` }"
        />
      </div>

      <!-- Circular 3D Carousel Stage with left < and right > controls -->
      <div class="relative mx-auto w-full max-w-4xl py-4 sm:py-6">
        <!-- Left < Arrow Button -->
        <button
          type="button"
          @click="prevStudyCard"
          class="sp-arrow-btn absolute left-1 sm:left-3 top-1/2 -translate-y-1/2 z-40 flex h-11 w-11 sm:h-12 sm:w-12 items-center justify-center rounded-full bg-white/90 text-[#5C5368] shadow-[0_8px_22px_rgba(174,198,207,0.55)] border-2 border-[#E6E6FA] hover:bg-[#FFFDF5] hover:scale-110 active:scale-95 transition cursor-pointer"
          aria-label="Thẻ trước"
          title="Thẻ trước (←)"
        >
          <ArrowLeft class="h-5 w-5" />
        </button>

        <!-- Right > Arrow Button -->
        <button
          type="button"
          @click="nextStudyCard"
          class="sp-arrow-btn absolute right-1 sm:right-3 top-1/2 -translate-y-1/2 z-40 flex h-11 w-11 sm:h-12 sm:w-12 items-center justify-center rounded-full bg-white/90 text-[#5C5368] shadow-[0_8px_22px_rgba(247,165,131,0.5)] border-2 border-[#FDE2D6] hover:bg-[#FFFDF5] hover:scale-110 active:scale-95 transition cursor-pointer"
          aria-label="Thẻ tiếp theo"
          title="Thẻ tiếp theo (→)"
        >
          <ArrowRight class="h-5 w-5" />
        </button>

        <!-- Drag/Swipe 3D Circular Track -->
        <div
          class="sp-carousel-stage relative mx-auto flex min-h-[430px] sm:min-h-[465px] w-full items-center justify-center overflow-hidden select-none touch-pan-y cursor-grab active:cursor-grabbing"
          @pointerdown="onCarouselPointerDown"
          @pointermove="onCarouselPointerMove"
          @pointerup="onCarouselPointerUp"
          @pointercancel="onCarouselPointerUp"
        >
          <div
            v-for="entry in visibleCarouselCards"
            :key="`sp-card-${entry.idx}-${entry.item.hanzi}`"
            :data-card-idx="entry.idx"
            class="sp-card w-[285px] sm:w-[355px] min-h-[385px] sm:min-h-[420px] rounded-[36px] border-2 text-[#4A4150]"
            :class="entry.delta === 0 ? 'relative ring-4 ring-white/70' : 'absolute cursor-pointer'"
            :style="entry.style"
          >
            <div class="study-turn" :class="{ turned: entry.delta === 0 && flipped }">
              <div class="study-face study-front p-5 sm:p-7" :inert="entry.delta !== 0 || flipped">
                <!-- Translucent soft white glossy overlay + cute doodle icons -->
                <div class="pointer-events-none absolute inset-0 rounded-[34px] bg-gradient-to-br from-white/55 via-white/10 to-transparent" />
                <Sparkles
                  class="pointer-events-none absolute top-4 right-5 h-5 w-5 opacity-45"
                  :style="{ color: pastelThemeFor(entry.idx).accent }"
                  aria-hidden="true"
                />
                <span
                  class="pointer-events-none absolute bottom-5 left-5 text-base opacity-40 select-none"
                  :style="{ color: pastelThemeFor(entry.idx).accent }"
                  aria-hidden="true"
                >
                  ♡
                </span>
                <span
                  class="pointer-events-none absolute bottom-7 right-6 text-sm opacity-40 select-none"
                  :style="{ color: pastelThemeFor(entry.idx).accent }"
                  aria-hidden="true"
                >
                  ✦
                </span>

                <!-- Top Pill Badges & Actions -->
                <div class="relative z-10 flex flex-wrap items-center justify-between gap-2 text-[11px]">
                  <div class="flex flex-wrap items-center gap-1.5">
                    <span
                      class="rounded-full px-3 py-1 font-extrabold"
                      :style="{ background: pastelThemeFor(entry.idx).pillBg, color: pastelThemeFor(entry.idx).pillText }"
                    >
                      {{ entry.idx + 1 }}/{{ sessionItems.length }} · {{ entry.item.targetType === 'HANZI' ? 'Chữ đơn' : 'Từ vựng' }}
                    </span>
                    <span
                      v-if="entry.item.autoHard && entry.item.totalStrokes"
                      class="rounded-full bg-white/80 px-2.5 py-0.5 font-bold text-[#9F5A45]"
                    >
                      {{ entry.item.totalStrokes }} nét
                    </span>
                  </div>

                  <div v-if="entry.delta === 0" class="flex items-center gap-1.5">
                    <button
                      v-if="entry.item.hanziChars.length > 0"
                      type="button"
                      @click.stop="openStrokeForItem(entry.item)"
                      class="inline-flex items-center gap-1 rounded-full bg-white/85 px-2.5 py-1 text-[11px] font-bold text-[#5A4E60] shadow-xs hover:bg-white transition cursor-pointer"
                    >
                      <Pencil class="h-3 w-3" />
                      Nét
                    </button>
                    <button
                      type="button"
                      @click.stop="toggleSpeak(`fc-study-${entry.idx}`, entry.item.hanzi)"
                      class="inline-flex items-center gap-1 rounded-full bg-white/85 px-2.5 py-1 text-[11px] font-bold text-[#5A4E60] shadow-xs hover:bg-white transition cursor-pointer"
                      :title="getTitle(`fc-study-${entry.idx}`, 'Nghe phát âm')"
                    >
                      <Square v-if="isPlaying(`fc-study-${entry.idx}`)" class="h-3 w-3 fill-current" />
                      <Volume2 v-else class="h-3 w-3" />
                      {{ getLabel(`fc-study-${entry.idx}`, 'Nghe') }}
                    </button>
                  </div>
                </div>

                <!-- Main Character Body (fluffy soft typography) -->
                <div class="relative z-10 my-4 text-center flex-1 flex flex-col items-center justify-center">
                  <div :class="entry.item.hanzi.length > 3 ? 'text-3xl' : 'text-6xl sm:text-7xl'" class="hanzi-font font-bold text-[#3D3545] drop-shadow-[0_2px_0_rgba(255,255,255,0.9)]">
                    {{ entry.item.hanzi }}
                  </div>

                  <template v-if="entry.delta === 0">
                    <p
                      v-if="curriculumStore.showPinyin"
                      class="mt-3 text-base font-extrabold text-[#6E5C7A]"
                    >
                      {{ entry.item.pinyin }}
                    </p>
                    <p v-else class="mt-3 text-xs font-semibold text-[#6F6575]/80">
                      Bấm để lật thẻ · Vuốt để đổi thẻ
                    </p>
                  </template>

                </div>
                <button v-if="entry.delta === 0" type="button" class="flip-label"
                  @click.stop="selectCarouselCard(entry.idx)">
                  <Eye class="h-4 w-4" /> Xem nghĩa &amp; ví dụ (Space)
                </button>
              </div>

              <div v-if="entry.delta === 0" class="study-face study-back" :inert="!flipped">
                <div class="text-center">
                  <div class="hanzi-font text-3xl font-bold">{{ entry.item.hanzi }}</div>
                  <div class="text-sm font-bold text-[#854066]">{{ entry.item.pinyin }}</div>
                  <div class="font-extrabold">{{ entry.item.meaningVi }}</div>
                  <div class="text-xs">
                    <span v-if="entry.item.radical">Bộ {{ entry.item.radical }} · </span>
                    <span v-if="entry.item.strokeCount">{{ entry.item.strokeCount }} nét </span>
                    {{ formatDecomposition(entry.item.decomposition) }}
                  </div>
                </div>
                <div v-for="(ex, i) in examples" :key="ex.zh" class="example">
                  <button type="button" class="float-right ml-1 rounded-full p-1.5 cursor-pointer"
                    :aria-label="'Nghe ví dụ ' + (i + 1)"
                    @click.stop="toggleSpeak('example-' + entry.idx + '-' + i, ex.zh)">
                    <Square v-if="isPlaying('example-' + entry.idx + '-' + i)" class="h-4 w-4 fill-current" />
                    <Volume2 v-else class="h-4 w-4" />
                  </button>
                  <p class="hanzi-font text-base leading-relaxed">
                    <template v-for="(part, k) in ex.parts" :key="k"><strong v-if="part.bold">{{ part.text }}</strong><template v-else>{{ part.text }}</template></template>
                  </p>
                  <p v-if="ex.pinyin" class="text-[#775075]">{{ ex.pinyin }}</p>
                  <p>{{ ex.vi }}</p>
                </div>
                <p v-if="entry.item.mnemonicVi" class="text-xs leading-relaxed">
                  <strong>Mẹo nhớ:</strong> {{ entry.item.mnemonicVi }}
                </p>
                <button type="button" class="flip-label" @click.stop="selectCarouselCard(entry.idx)">
                  <RotateCcw class="h-4 w-4" /> Lật lại (Space)
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Bottom Quick Action to Jump into Memory Challenge -->
      <div class="flex flex-wrap items-center justify-center gap-3">
        <button
          type="button"
          @click="startMemoryChallenge(sessionItems)"
          class="inline-flex items-center gap-2 rounded-full bg-gradient-to-r from-[#F7A583] via-[#E6E6FA] to-[#B2F7EF] px-6 py-2.5 text-xs font-extrabold text-[#3D3545] shadow-[0_10px_24px_rgba(247,165,131,0.4)] hover:brightness-105 hover:-translate-y-0.5 transition cursor-pointer"
        >
          <Sparkles class="h-4 w-4" />
          Kiểm tra trí nhớ · {{ sessionItems.length }} từ · {{ sessionItems.length * 2 }} câu
          <ArrowRight class="h-3.5 w-3.5" />
        </button>
      </div>

      <p class="text-center text-[11px] text-stone-500">
        Mỗi từ có hai lượt. Lượt đầu viết mù, lượt sau nghe, nói hoặc chọn nghĩa Việt ↔ Trung.
      </p>
    </template>

    <!-- =================================================================== -->
    <!-- PHASE 2: MIXED MEMORY CHALLENGE (WRITE · MEANING · SPEAK)          -->
    <!-- =================================================================== -->
    <template v-else-if="phase === 'challenge' && currentChallenge">
      <div class="space-y-2">
        <div class="flex items-center justify-between text-xs font-semibold">
          <span class="text-emerald-700 dark:text-emerald-300">Đã nhớ: {{ rememberedItems.length }}</span>
          <span class="text-rose-700 dark:text-rose-300">Chưa nhớ (ôn lại): {{ skippedItems.length }}</span>
        </div>
        <div class="h-2 w-full overflow-hidden rounded-full bg-stone-200">
          <div
            class="h-full bg-gradient-to-r from-amber-400 to-emerald-500 transition-all duration-300"
            :style="{ width: `${Math.round(((challengeIndex + 1) / challengeEntries.length) * 100)}%` }"
          />
        </div>
      </div>

      <section class="holyy-card rounded-3xl p-6 sm:p-8 space-y-5">
        <!-- Challenge Header & Prompt -->
        <div class="flex flex-wrap items-start justify-between gap-3 border-b border-stone-100 pb-4">
          <div class="space-y-1.5">
            <span
              v-if="currentChallengeMode === 'write'"
              class="inline-flex items-center gap-1.5 rounded-full bg-rose-50 px-2.5 py-0.5 text-[11px] font-bold text-rose-700 dark:text-rose-200"
            >
              <EyeOff class="h-3.5 w-3.5" />
              Lượt 1/2 · Viết mù từ nghĩa tiếng Việt
            </span>
            <span
              v-else-if="currentChallengeMode !== 'speak'"
              class="inline-flex items-center gap-1.5 rounded-full bg-amber-50 px-2.5 py-0.5 text-[11px] font-bold text-amber-800 dark:text-amber-200"
            >
              <BookOpen class="h-3.5 w-3.5" />
              Lượt 2/2 · {{ currentChallengeMode === 'listen' ? 'Nghe → Chọn nghĩa'
                : currentChallengeMode === 'translate' ? 'Việt → Trung' : 'Trung → Việt' }}
            </span>
            <span
              v-else
              class="inline-flex items-center gap-1.5 rounded-full bg-indigo-50 px-2.5 py-0.5 text-[11px] font-bold text-indigo-700 dark:text-indigo-200"
            >
              <Mic class="h-3.5 w-3.5" />
              Lượt 2/2 · Đọc thành tiếng
            </span>

            <!-- Mode-specific main prompt -->
            <template v-if="currentChallengeMode === 'write' || currentChallengeMode === 'translate'">
              <h1 class="text-2xl font-extrabold text-stone-900">
                {{ currentChallenge.meaningVi }}
              </h1>
            </template>
            <h1 v-else-if="currentChallengeMode === 'listen'" class="text-xl font-bold">Nghe và chọn nghĩa tiếng Việt</h1>
            <template v-else-if="currentChallengeMode === 'meaning'">
              <div class="hanzi-font text-5xl font-extrabold text-stone-900 sm:text-6xl pt-1">
                {{ currentChallenge.hanzi }}
              </div>
            </template>
            <template v-else>
              <div class="hanzi-font text-5xl font-extrabold text-stone-900 sm:text-6xl pt-1">
                {{ currentChallenge.hanzi }}
              </div>
              <div class="text-sm font-semibold text-stone-600">
                Nghĩa: {{ currentChallenge.meaningVi }}
              </div>
            </template>

            <p v-if="showChallengePinyin || challengeOutcome !== 'active'" class="text-sm font-bold text-rose-600 dark:text-amber-200">
              Pinyin: {{ currentChallenge.pinyin }}
            </p>
          </div>

          <div class="flex flex-wrap items-center gap-2">
            <button
              v-if="currentChallengeMode === 'listen' || currentChallengeMode === 'meaning' || challengeOutcome !== 'active'"
              type="button"
              @click="toggleSpeak(`fc-challenge-${challengeIndex}`, currentChallenge.hanzi)"
              class="holyy-btn px-3 py-1.5 text-xs"
              :class="isPlaying(`fc-challenge-${challengeIndex}`) ? 'holyy-btn-ink' : 'holyy-btn-soft'"
              :title="getTitle(`fc-challenge-${challengeIndex}`, 'Nghe phát âm')"
            >
              <Square v-if="isPlaying(`fc-challenge-${challengeIndex}`)" class="h-3.5 w-3.5 fill-current" />
              <Volume2 v-else class="h-3.5 w-3.5" />
              {{ getLabel(`fc-challenge-${challengeIndex}`, 'Nghe') }}
            </button>
            <button
              type="button"
              v-if="challengeOutcome === 'active' && (currentChallengeMode === 'meaning' || currentChallengeMode === 'speak')"
              @click="showChallengePinyin = !showChallengePinyin"
              class="holyy-btn holyy-btn-secondary px-3 py-1.5 text-xs"
            >
              {{ showChallengePinyin ? 'Ẩn Pinyin' : 'Gợi ý Pinyin' }}
            </button>
          </div>
        </div>

        <!-- =============================================================== -->
        <!-- MODE A: BLIND WRITE                                             -->
        <!-- =============================================================== -->
        <template v-if="currentChallengeMode === 'write'">
          <div class="flex items-center justify-center gap-2.5">
            <div
              v-for="(ch, idx) in currentChallenge.hanziChars"
              :key="`${challengeIndex}-${idx}`"
              class="flex h-12 w-12 items-center justify-center rounded-xl border-2 hanzi-font text-2xl font-bold transition"
              :class="
                challengeOutcome === 'skipped'
                  ? 'border-rose-300 bg-rose-50 text-rose-700'
                  : idx < completedCharsCount
                    ? 'border-emerald-400 bg-emerald-50 text-emerald-700'
                    : idx === activeCharIdx
                      ? 'border-rose-500 bg-amber-50/70 text-rose-600 ring-2 ring-rose-200'
                      : 'border-dashed border-stone-300 bg-stone-50 text-stone-300'
              "
            >
              <span v-if="challengeOutcome === 'skipped' || idx < completedCharsCount">
                {{ ch }}
              </span>
              <span v-else class="font-sans text-lg font-extrabold">?</span>
            </div>
          </div>

          <template v-if="challengeOutcome === 'active'">
            <div class="flex flex-col items-center">
              <div
                class="relative flex h-[244px] w-[244px] items-center justify-center rounded-2xl border-2 border-dashed border-stone-300 shadow-inner"
                :class="{ 'chalkboard-surface': chalkboard }" style="background-color: #fff8eb"
              >
                <div class="pointer-events-none absolute inset-0">
                  <div class="absolute left-1/2 top-0 h-full w-px bg-stone-200/80" />
                  <div class="absolute left-0 top-1/2 h-px w-full bg-stone-200/80" />
                </div>
                <div ref="challengeWriterRef" class="relative z-10" />
              </div>

              <p class="mt-3 min-h-[1.75rem] text-center text-xs font-medium text-stone-600">
                {{ writerStatus }}
              </p>
            </div>

            <div class="flex flex-wrap items-center justify-between gap-2.5 border-t border-stone-100 pt-4">
              <div class="flex flex-wrap items-center gap-2">
                <button
                  type="button"
                  @click="retryCurrentChar"
                  class="holyy-btn holyy-btn-secondary px-3.5 py-2 text-xs"
                >
                  <RotateCcw class="h-3.5 w-3.5" />
                  Viết lại chữ này
                </button>
              </div>

              <button
                type="button"
                :disabled="submitting"
                @click="skipChallengeToReview"
                class="holyy-btn holyy-btn-seal-soft px-4 py-2 text-xs"
              >
                <SkipForward class="h-3.5 w-3.5" />
                Chưa nhớ · Bỏ qua (Đưa vào ôn lại)
              </button>
            </div>
          </template>
        </template>

        <!-- =============================================================== -->
        <!-- MODE B: MEANING SELECTION                                       -->
        <!-- =============================================================== -->
        <template v-else-if="currentChallengeMode !== 'speak' && challengeOutcome === 'active'">
          <div class="grid gap-3 sm:grid-cols-2">
            <button
              v-for="opt in currentEntry?.meaningOptions || []"
              :key="opt"
              type="button"
              :disabled="selectedMeaningOption !== null || submitting"
              @click="chooseMeaningOption(opt)"
              class="holyy-choice flex items-center justify-between gap-2 p-4 text-left text-sm font-bold"
              :class="[
                selectedMeaningOption === null
                  ? ''
                  : opt === choiceAnswer
                    ? 'holyy-choice--correct'
                    : opt === selectedMeaningOption
                      ? 'holyy-choice--wrong'
                      : 'holyy-choice--muted',
              ]"
            >
              <span :class="{ 'hanzi-font text-2xl': currentChallengeMode === 'translate' }">{{ opt }}</span>
              <CheckCircle2
                v-if="selectedMeaningOption !== null && opt === choiceAnswer"
                class="h-4 w-4 shrink-0 text-emerald-600"
              />
              <XCircle
                v-else-if="selectedMeaningOption === opt && opt !== choiceAnswer"
                class="h-4 w-4 shrink-0 text-rose-600"
              />
            </button>
          </div>

          <div class="flex flex-wrap items-center justify-between gap-2.5 border-t border-stone-100 pt-4">
            <span class="text-xs text-stone-500">{{ writerStatus }}</span>
            <button
              type="button"
              :disabled="submitting || selectedMeaningOption !== null"
              @click="skipChallengeToReview"
              class="holyy-btn holyy-btn-seal-soft px-4 py-2 text-xs"
            >
              <SkipForward class="h-3.5 w-3.5" />
              Chưa nhớ · Bỏ qua (Đưa vào ôn lại)
            </button>
          </div>
        </template>

        <!-- =============================================================== -->
        <!-- MODE C: SPEAK / PRONUNCIATION CHECK                             -->
        <!-- =============================================================== -->
        <template v-else-if="currentChallengeMode === 'speak' && challengeOutcome === 'active'">
          <div class="flex flex-col items-center gap-3 rounded-2xl border border-dashed border-stone-300 bg-stone-50 p-5 text-center">
            <div class="flex flex-wrap items-center justify-center gap-3">
              <button
                v-if="!speakRecording"
                type="button"
                :disabled="speakEvaluating || submitting"
                @click="startSpeakRecording"
                class="holyy-btn holyy-btn-primary px-6 py-3 text-sm"
              >
                <Mic class="h-4 w-4" />
                {{
                  speakEvaluating
                    ? 'Holyy đang nghe & nhận xét...'
                    : speakEvaluation
                      ? 'Thử nói lại'
                      : 'Bấm để đọc từ này'
                }}
              </button>

              <button
                v-else
                type="button"
                @click="stopAndEvaluateSpeak"
                class="holyy-btn holyy-btn-ink px-6 py-3 text-sm"
              >
                <span class="h-2.5 w-2.5 rounded-full bg-rose-500 animate-ping" />
                Đang thu ({{ speakRecordSeconds }}s) · Bấm dừng &amp; Kiểm tra
              </button>
            </div>

            <p v-if="speakRecording && liveTranscript" class="hanzi-font text-sm font-bold text-stone-900">
              Nghe được: “{{ liveTranscript }}”
            </p>
            <p v-else-if="speakRecording" class="text-xs text-stone-500">
              Hãy đọc rõ từ tiếng Trung ở trên rồi bấm dừng để Holyy chấm...
            </p>
            <p v-else-if="speakEvaluating" class="inline-flex items-center gap-1.5 text-xs font-semibold text-amber-800 dark:text-amber-200">
              <Sparkles class="h-4 w-4 animate-spin" />
              Holyy đang phân tích phát âm và thanh điệu của bạn...
            </p>
            <p v-else class="text-xs text-stone-500">
              {{ writerStatus }}
            </p>
          </div>

          <div v-if="micError" class="rounded-xl border border-rose-200 bg-rose-50 p-3 text-xs text-rose-800 dark:text-rose-100">
            {{ micError }}
          </div>

          <!-- Feedback when score < 70 (still active for retry or skip) -->
          <div
            v-if="speakEvaluation && speakEvaluation.score < 70"
            class="space-y-3 rounded-2xl border border-amber-200 bg-amber-50/70 p-4 text-xs"
          >
            <div class="flex flex-wrap items-center justify-between gap-2">
              <div class="flex items-center gap-2.5">
                <span class="rounded-xl bg-amber-500 px-3 py-1 text-sm font-extrabold text-white">
                  {{ speakEvaluation.score }}đ
                </span>
                <div>
                  <div class="flex items-center gap-1.5 font-bold text-stone-900">
                    <FoxLogo :size="18" />
                    Holyy nghe thấy:
                    <span class="hanzi-font text-sm">
                      {{ speakEvaluation.recognizedZh ? `“${speakEvaluation.recognizedZh}”` : '(Chưa rõ)' }}
                    </span>
                  </div>
                  <div class="text-stone-600">{{ speakEvaluation.pronunciationNoteVi }}</div>
                </div>
              </div>
            </div>

            <div v-if="speakAudioUrl" class="rounded-xl bg-white/80 p-2">
              <audio :src="speakAudioUrl" controls class="h-8 w-full" />
            </div>

            <div v-if="speakEvaluation.charResults.length > 0" class="flex flex-wrap gap-1.5">
              <span
                v-for="(cRes, cIdx) in speakEvaluation.charResults"
                :key="`${cRes.charValue}-${cIdx}`"
                class="inline-flex items-center gap-1 rounded-lg border px-2 py-0.5 text-xs font-bold"
                :class="
                  cRes.status === 'CORRECT'
                    ? 'border-emerald-300 bg-emerald-100 text-emerald-900'
                    : cRes.status === 'NEAR'
                      ? 'border-amber-300 bg-amber-100 text-amber-900'
                      : 'border-rose-300 bg-rose-100 text-rose-900'
                "
              >
                <span class="hanzi-font text-sm">{{ cRes.charValue }}</span>
                <span>{{ cRes.status === 'CORRECT' ? '✓' : cRes.status === 'NEAR' ? '~' : '✕' }}</span>
              </span>
            </div>

            <div class="flex flex-wrap items-center justify-between gap-2 pt-1">
              <button
                type="button"
                @click="retrySpeakWord"
                class="holyy-btn holyy-btn-amber px-4 py-2 text-xs"
              >
                <Mic class="h-3.5 w-3.5" />
                Nói lại từ này
              </button>
              <button
                type="button"
                :disabled="submitting"
                @click="skipChallengeToReview"
                class="holyy-btn holyy-btn-seal-soft px-4 py-2 text-xs"
              >
                <SkipForward class="h-3.5 w-3.5" />
                Chưa nhớ · Bỏ qua (Đưa vào ôn lại)
              </button>
            </div>
          </div>

          <div
            v-else
            class="flex flex-wrap items-center justify-end border-t border-stone-100 pt-4"
          >
            <button
              type="button"
              :disabled="submitting || speakRecording || speakEvaluating"
              @click="skipChallengeToReview"
              class="holyy-btn holyy-btn-seal-soft px-4 py-2 text-xs"
            >
              <SkipForward class="h-3.5 w-3.5" />
              Chưa nhớ · Bỏ qua (Đưa vào ôn lại)
            </button>
          </div>
        </template>

        <!-- =============================================================== -->
        <!-- PASSED BANNER (shared across write / meaning / speak)           -->
        <!-- =============================================================== -->
        <div
          v-if="challengeOutcome === 'passed'"
          class="rounded-2xl border border-emerald-200 bg-emerald-50 p-5 text-center space-y-3 dark:text-emerald-100"
        >
          <CheckCircle2 class="mx-auto h-10 w-10 text-emerald-600" />
          <div class="hanzi-font text-4xl font-bold text-stone-900">{{ currentChallenge.hanzi }}</div>
          <p class="text-sm font-bold text-emerald-900 dark:text-emerald-100">{{ writerStatus }}</p>

          <!-- Extra Holyy feedback when passed via speak -->
          <div
            v-if="currentChallengeMode === 'speak' && speakEvaluation"
            class="mx-auto max-w-md space-y-2 rounded-xl bg-white/80 p-3 text-left text-xs text-stone-700"
          >
            <div class="flex items-center justify-between font-bold text-stone-900">
              <span class="inline-flex items-center gap-1.5">
                <FoxLogo :size="18" />
                Holyy nghe thấy: “{{ speakEvaluation.recognizedZh }}”
              </span>
              <span class="text-emerald-700 dark:text-emerald-300">{{ speakEvaluation.score }}/100đ</span>
            </div>
            <p>{{ speakEvaluation.pronunciationNoteVi }}</p>
            <div v-if="speakAudioUrl">
              <audio :src="speakAudioUrl" controls class="h-8 w-full" />
            </div>
          </div>

          <p class="text-xs text-emerald-700 dark:text-emerald-200">
            {{ currentChallengeMode === 'write' ? 'Đã viết đúng. Còn một lượt kiểm tra từ này.'
              : writingRatings.get(currentChallenge.hanzi) === 1 ? 'Từ này vẫn cần ôn lại vì bạn đã bỏ qua lượt viết.'
              : 'Bạn đã vượt qua cả hai lượt.' }}
          </p>
          <div class="pt-1">
            <button
              type="button"
              :disabled="submitting"
              @click="goNextChallenge"
              class="holyy-btn holyy-btn-jade px-5 py-2 text-xs"
            >
              {{ challengeIndex + 1 >= challengeEntries.length ? 'Xem tổng kết' : 'Câu tiếp theo' }}
              <ArrowRight class="h-3.5 w-3.5" />
            </button>
          </div>
        </div>

        <!-- =============================================================== -->
        <!-- SKIPPED / WRONG REVEAL & QUEUED FOR REVIEW                      -->
        <!-- =============================================================== -->
        <div
          v-else-if="challengeOutcome === 'skipped'"
          class="rounded-2xl border border-rose-200 bg-rose-50/70 p-5 space-y-4 dark:text-rose-100"
        >
          <div class="flex flex-wrap items-center justify-between gap-2">
            <span class="rounded-full bg-rose-100 px-3 py-1 text-xs font-bold text-rose-800">
              Cần ôn lại
            </span>
            <div class="flex items-center gap-2">
              <button
                type="button"
                @click="toggleSpeak(`fc-skipped-${challengeIndex}`, currentChallenge.hanzi)"
                class="holyy-btn px-3 py-1.5 text-xs"
                :class="isPlaying(`fc-skipped-${challengeIndex}`) ? 'holyy-btn-ink' : 'holyy-btn-secondary'"
                :title="getTitle(`fc-skipped-${challengeIndex}`, 'Nghe phát âm')"
              >
                <Square v-if="isPlaying(`fc-skipped-${challengeIndex}`)" class="h-3.5 w-3.5 fill-current" />
                <Volume2 v-else class="h-3.5 w-3.5 text-rose-600" />
                {{ getLabel(`fc-skipped-${challengeIndex}`, 'Nghe') }}
              </button>
              <button
                v-if="currentChallenge.hanziChars.length > 0"
                type="button"
                @click="openStrokeForItem(currentChallenge)"
                class="holyy-btn holyy-btn-soft px-3 py-1.5 text-xs"
              >
                <Pencil class="h-3.5 w-3.5" />
                Xem thứ tự nét
              </button>
            </div>
          </div>

          <p v-if="selectedMeaningOption" class="text-xs font-semibold text-rose-800 dark:text-rose-200">
            {{ writerStatus }}
          </p>

          <div class="text-center space-y-1">
            <div class="text-xs font-semibold uppercase tracking-wide text-stone-500">Đáp án cần ghi nhớ</div>
            <div class="hanzi-font text-5xl font-bold text-stone-900">{{ currentChallenge.hanzi }}</div>
            <div class="text-base font-bold text-rose-700 dark:text-amber-200">{{ currentChallenge.pinyin }}</div>
            <div class="text-sm font-semibold text-stone-700">{{ currentChallenge.meaningVi }}</div>
          </div>

          <div v-if="currentChallenge.mnemonicVi" class="rounded-xl bg-amber-50 p-3 text-xs text-amber-950 dark:text-amber-100">
            <strong>Mẹo nhớ:</strong> {{ currentChallenge.mnemonicVi }}
          </div>

          <div class="flex justify-end pt-1">
            <button
              type="button"
              :disabled="submitting"
              @click="goNextChallenge"
              class="holyy-btn holyy-btn-primary px-5 py-2.5 text-xs"
            >
              {{ challengeIndex + 1 >= challengeEntries.length ? 'Xem tổng kết phiên học' : 'Câu tiếp theo' }}
              <ArrowRight class="h-3.5 w-3.5" />
            </button>
          </div>
        </div>
      </section>
    </template>

    <!-- =================================================================== -->
    <!-- PHASE 3: CHALLENGE SUMMARY & MISSED ITEMS RE-PRACTICE               -->
    <!-- =================================================================== -->
    <template v-else>
      <section class="holyy-card rounded-3xl p-6 sm:p-8 space-y-5">
        <div class="text-center space-y-2">
          <div class="mx-auto flex h-14 w-14 items-center justify-center rounded-2xl bg-gradient-to-br from-amber-400 to-rose-500 text-white shadow-sm">
            <Award class="h-7 w-7" />
          </div>
          <h1 class="text-xl font-extrabold text-stone-900 sm:text-2xl">
            Hoàn thành Flashcard &amp; Kiểm tra trí nhớ!
          </h1>
          <p class="text-xs text-stone-600 sm:text-sm">
            {{
              skippedItems.length === 0
                ? 'Xuất sắc! Bạn đã hoàn thành chính xác toàn bộ thẻ vừa học qua cả Viết · Chọn nghĩa · Đọc phát âm.'
                : `Bạn nhớ ${rememberedItems.length} từ và có ${skippedItems.length} từ chưa nhớ đã được Holyy đưa vào lịch nhắc ôn lại.`
            }}
          </p>
        </div>

        <div class="grid grid-cols-2 gap-3 text-center">
          <div class="rounded-2xl border border-emerald-200 bg-emerald-50 p-4">
            <div class="text-2xl font-extrabold text-emerald-700 dark:text-emerald-200">{{ rememberedItems.length }}</div>
            <div class="text-xs font-semibold text-emerald-900 dark:text-emerald-100">Nhớ thành công</div>
          </div>
          <div class="rounded-2xl border border-rose-200 bg-rose-50/70 p-4">
            <div class="text-2xl font-extrabold text-rose-700 dark:text-rose-200">{{ skippedItems.length }}</div>
            <div class="text-xs font-semibold text-rose-900 dark:text-rose-100">Đưa vào nhắc ôn lại</div>
          </div>
        </div>

        <!-- Skipped items list for instant review -->
        <div v-if="skippedItems.length > 0" class="rounded-2xl border border-amber-200 bg-amber-50/70 p-4 space-y-3">
          <div class="flex flex-wrap items-center justify-between gap-2">
            <span class="text-xs font-extrabold text-amber-950 dark:text-amber-100">
              Các chữ cần ôn lại (bấm vào chữ để xem lại nét viết):
            </span>
            <button
              type="button"
              @click="replaySkippedDeck"
              class="holyy-btn holyy-btn-primary px-4 py-1.5 text-xs"
            >
              <RotateCw class="h-3.5 w-3.5" />
              Ôn lại ngay {{ skippedItems.length }} thẻ này
            </button>
          </div>

          <div class="grid gap-2 sm:grid-cols-2">
            <button
              v-for="item in skippedItems"
              :key="item.hanzi"
              type="button"
              @click="openStrokeForItem(item)"
              class="holyy-choice flex items-center justify-between gap-2 p-3 text-left"
            >
              <div class="flex items-center gap-3">
                <span class="hanzi-font text-2xl font-bold text-stone-900">{{ item.hanzi }}</span>
                <div>
                  <div class="text-xs font-bold text-rose-700 dark:text-amber-200">{{ item.pinyin }}</div>
                  <div class="text-xs text-stone-600">{{ item.meaningVi }}</div>
                </div>
              </div>
              <Pencil class="h-4 w-4 shrink-0 text-rose-600" />
            </button>
          </div>
        </div>

        <div class="flex flex-wrap justify-center gap-3 pt-2">
          <RouterLink
            :to="lessonId ? `/lessons/${lessonId}` : '/'"
            class="holyy-btn holyy-btn-ink px-5 py-2.5 text-xs"
          >
            {{ lessonId ? 'Về bài học' : 'Về lộ trình học' }}
          </RouterLink>
          <button
            type="button"
            @click="loadCards"
            class="holyy-btn holyy-btn-secondary px-4 py-2.5 text-xs"
          >
            <RotateCw class="h-3.5 w-3.5" />
            Kiểm tra thẻ đến hạn khác
          </button>
        </div>
      </section>
    </template>

    <HanziStrokeModal :character="strokeHanzi" @close="strokeHanzi = null" />
  </div>
</template>

<style scoped>
.study-turn {
  display: grid;
  min-height: inherit;
  transform-style: preserve-3d;
  transition: transform .46s cubic-bezier(.2,.65,.25,1);
}
.study-turn.turned { transform: rotateY(180deg); }
.study-face {
  grid-area: 1 / 1;
  display: flex;
  flex-direction: column;
  justify-content: space-between;
  gap: 10px;
  backface-visibility: hidden;
  border-radius: 34px;
  min-width: 0;
}
.study-back {
  transform: rotateY(180deg);
  padding: 16px 20px;
  background: rgb(255 255 255 / 38%);
}
.example {
  background: rgb(255 255 255 / 82%);
  border-radius: 15px;
  font-size: 12px;
  line-height: 1.5;
  padding: 9px 12px;
}
.example strong { color: #a83509; font-weight: 900; background: #ffe5bd; border-radius: 4px; }
.flip-label {
  position: relative;
  align-self: center;
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 9px 14px;
  border-radius: 30px;
  background: #ffffffed;
  font-size: 12px;
  font-weight: 800;
  cursor: pointer;
}
@media (max-width: 480px) {
  .sp-arrow-btn { top: auto; bottom: 0; transform: none; translate: none; }
  .sp-carousel-stage { padding-bottom: 46px; }
}
@media (prefers-reduced-motion: reduce) {
  .study-turn, .sp-card { transition: none !important; }
}
</style>
