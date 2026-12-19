<script setup lang="ts">
import HanziWriter from 'hanzi-writer'
import {
  ArrowLeft,
  ArrowRight,
  Award,
  BookOpen,
  CheckCircle2,
  Eye,
  EyeOff,
  Lightbulb,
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
import { formatDecomposition } from '../utils/hanziFormat'
import { useHolyySpeech } from '../utils/speech'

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
type ChallengeType = 'write' | 'meaning' | 'speak'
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
const usedHint = ref(false)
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
const currentEntry = computed(() => challengeEntries.value[challengeIndex.value] ?? null)
const currentChallenge = computed(() => currentEntry.value?.item ?? null)
const currentChallengeMode = computed<ChallengeType>(() => currentEntry.value?.mode ?? 'write')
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
  const shuffledWords = shuffleItems(sourceItems)
  const n = shuffledWords.length
  if (n === 0) return []

  // Balanced distribution across 3 modes so every word gets 1 random mode
  const allModes: ChallengeType[] = ['write', 'meaning', 'speak']
  const modePool: ChallengeType[] = []
  const fullCycles = Math.floor(n / 3)
  for (let i = 0; i < fullCycles; i++) {
    modePool.push('write', 'meaning', 'speak')
  }
  const remainder = n % 3
  if (remainder > 0) {
    modePool.push(...shuffleItems(allModes).slice(0, remainder))
  }
  const shuffledModes = shuffleItems(modePool)

  return shuffledWords.map((item, idx) => {
    let mode = shuffledModes[idx] ?? 'meaning'
    if (mode === 'write' && item.hanziChars.length === 0) {
      mode = 'meaning'
    }
    return {
      item,
      mode,
      meaningOptions: mode === 'meaning' ? buildMeaningOptions(item, sourceItems) : [],
    }
  })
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

function prevStudyCard() {
  stopSpeech()
  if (studyIndex.value > 0) {
    studyIndex.value--
    flipped.value = false
  }
}

function nextStudyCard() {
  stopSpeech()
  if (studyIndex.value + 1 < sessionItems.value.length) {
    studyIndex.value++
    flipped.value = false
  } else {
    startMemoryChallenge(sessionItems.value)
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
  usedHint.value = false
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

  blindWriter = HanziWriter.create(challengeWriterRef.value, ch, {
    width: 240,
    height: 240,
    padding: 14,
    showOutline: false,
    strokeAnimationSpeed: 1,
    delayBetweenStrokes: 200,
    strokeColor: '#2f2823',
    outlineColor: '#e8dcc9',
    drawingColor: '#db5410',
    drawingWidth: 16,
    highlightColor: '#f5b73d',
    showHintAfterMisses: 3,
    highlightOnComplete: true,
  })

  blindWriter.quiz({
    showHintAfterMisses: 3,
    onMistake: () => {
      itemMistakes.value++
      writerStatus.value = 'Chưa đúng nét hoặc hướng nét — thử lại nét đó hoặc bấm "Gợi ý 1 nét" nhé!'
    },
    onCorrectStroke: (data) => {
      writerStatus.value = `Đúng nét! Còn ${data.strokesRemaining} nét nữa.`
    },
    onComplete: async () => {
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

      const autoRating: 2 | 3 = itemMistakes.value <= 1 && !usedHint.value ? 3 : 2
      await markChallengePassed(item, `Xuất sắc! Bạn đã viết mù hoàn chỉnh "${item.hanzi}".`, autoRating, true)
    },
  })
}

async function markChallengePassed(item: SessionItem, statusMsg: string, rating: 2 | 3, autoAdvance: boolean) {
  challengeOutcome.value = 'passed'
  writerStatus.value = statusMsg
  rememberedItems.value.push(item)

  submitting.value = true
  try {
    await Promise.all(item.cardIds.map((cardId) => srsApi.submitReview(cardId, rating, false)))
    await srsStore.loadSummary()
  } catch {
    // Keep challenge flow responsive even if network hiccups
  } finally {
    submitting.value = false
  }

  if (autoAdvance) {
    autoAdvanceTimer = setTimeout(() => {
      if (phase.value === 'challenge' && challengeOutcome.value === 'passed') {
        goNextChallenge()
      }
    }, 1150)
  }
}

async function chooseMeaningOption(option: string) {
  const item = currentChallenge.value
  if (!item || selectedMeaningOption.value !== null || challengeOutcome.value !== 'active' || currentChallengeMode.value !== 'meaning') {
    return
  }

  stopSpeech()
  selectedMeaningOption.value = option
  const isCorrect = option.trim().toLowerCase() === item.meaningVi.trim().toLowerCase()

  if (isCorrect) {
    const rating: 2 | 3 = showChallengePinyin.value ? 2 : 3
    await markChallengePassed(item, `Chính xác! "${item.hanzi}" nghĩa là "${item.meaningVi}".`, rating, true)
  } else {
    challengeOutcome.value = 'skipped'
    skippedItems.value.push(item)
    writerStatus.value = `Bạn vừa chọn "${option}". Đáp án đúng của "${item.hanzi}" là "${item.meaningVi}" — đã đưa vào nhắc ôn lại.`
    submitting.value = true
    try {
      await Promise.all(item.cardIds.map((cardId) => srsApi.submitReview(cardId, 1, true)))
      await srsStore.loadSummary()
    } catch (err) {
      error.value = err instanceof Error ? err.message : 'Không thể lưu trạng thái nhắc ôn lại'
    } finally {
      submitting.value = false
    }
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

function hintCurrentStroke() {
  if (!blindWriter || challengeOutcome.value !== 'active') return
  usedHint.value = true
  const internal = blindWriter as unknown as { _quiz?: { _currentStrokeIndex?: number } }
  const strokeIdx = internal._quiz?._currentStrokeIndex ?? 0
  blindWriter.highlightStroke(strokeIdx)
  writerStatus.value = 'Đã gợi ý 1 nét bằng mực vàng — viết theo nhé!'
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
  skippedItems.value.push(item)
  writerStatus.value = `Đã đánh dấu "${item.hanzi}" vào danh sách nhắc ôn lại.`

  submitting.value = true
  try {
    await Promise.all(item.cardIds.map((cardId) => srsApi.submitReview(cardId, 1, true)))
    await srsStore.loadSummary()
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Không thể lưu trạng thái nhắc ôn lại'
  } finally {
    submitting.value = false
  }
}

async function goNextChallenge() {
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

function openStrokeForItem(item: SessionItem, charOverride?: string) {
  const fallbackChar = item.hanziChars[0] ?? Array.from(item.hanzi)[0] ?? item.hanzi
  strokeHanzi.value = {
    charValue: charOverride || fallbackChar,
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
  if (e.code === 'Space') {
    e.preventDefault()
    flipped.value = !flipped.value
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

    <!-- Loading -->
    <div v-if="loading" class="holyy-card rounded-3xl p-10 text-center text-sm text-stone-500">
      Holyy đang chuẩn bị bộ thẻ chữ Hán...
    </div>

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
    <!-- PHASE 1: FLASHCARD STUDY (1 Chinese Card per item, no 4-rating)     -->
    <!-- =================================================================== -->
    <template v-else-if="phase === 'study' && currentStudyItem">
      <div class="h-2 w-full overflow-hidden rounded-full bg-stone-200">
        <div
          class="h-full bg-gradient-to-r from-amber-400 to-rose-600 transition-all duration-300"
          :style="{ width: `${Math.round(((studyIndex + 1) / sessionItems.length) * 100)}%` }"
        />
      </div>

      <div class="holyy-card rounded-3xl p-6 sm:p-8">
        <div class="flex flex-wrap items-center justify-between gap-2 text-xs">
          <div class="flex flex-wrap items-center gap-2">
            <span class="rounded-full bg-sky-50 px-2.5 py-0.5 font-semibold text-sky-700 ring-1 ring-sky-200 dark:text-sky-200">
              Thẻ chữ Hán
            </span>
            <span class="rounded-full bg-stone-100 px-2.5 py-0.5 font-medium text-stone-600">
              {{ currentStudyItem.targetType === 'HANZI' ? 'Chữ đơn' : 'Từ vựng' }}
            </span>
            <span
              v-if="currentStudyItem.autoHard && currentStudyItem.totalStrokes"
              class="rounded-full bg-rose-100 px-2.5 py-0.5 font-semibold text-rose-800"
              :title="currentStudyItem.difficultyReason || undefined"
            >
              Nhiều nét · {{ currentStudyItem.totalStrokes }} nét
            </span>
          </div>

          <div class="flex items-center gap-2">
            <button
              v-if="currentStudyItem.hanziChars.length > 0"
              type="button"
              @click="openStrokeForItem(currentStudyItem)"
              class="holyy-btn holyy-btn-soft px-3 py-1.5 text-xs"
            >
              <Pencil class="h-3.5 w-3.5" />
              Xem nét
            </button>
            <button
              type="button"
              @click="toggleSpeak(`fc-study-${studyIndex}`, currentStudyItem.hanzi)"
              class="holyy-btn px-3 py-1.5 text-xs"
              :class="isPlaying(`fc-study-${studyIndex}`) ? 'holyy-btn-ink' : 'holyy-btn-secondary'"
              :title="getTitle(`fc-study-${studyIndex}`, 'Nghe phát âm')"
            >
              <Square v-if="isPlaying(`fc-study-${studyIndex}`)" class="h-3.5 w-3.5 fill-current" />
              <Volume2 v-else class="h-3.5 w-3.5 text-rose-600" />
              {{ getLabel(`fc-study-${studyIndex}`, 'Nghe') }}
            </button>
          </div>
        </div>

        <!-- Chinese Character Front (single unified card) -->
        <div class="my-8 text-center">
          <div class="hanzi-font text-6xl font-bold text-stone-900 sm:text-7xl">
            {{ currentStudyItem.hanzi }}
          </div>
          <p
            v-if="curriculumStore.showPinyin && !flipped"
            class="mt-3 text-base font-semibold text-rose-600"
          >
            {{ currentStudyItem.pinyin }}
          </p>
          <p v-else-if="!flipped" class="mt-3 text-xs text-stone-400">
            Ghi nhớ mặt chữ, âm đọc và nghĩa rồi bấm “Xem nghĩa” (Space)
          </p>
        </div>

        <!-- Flip CTA -->
        <div v-if="!flipped" class="flex justify-center">
          <button
            type="button"
            @click="flipped = true"
            class="holyy-btn holyy-btn-ink rounded-2xl px-8 py-3 text-sm"
          >
            <Eye class="h-4 w-4 text-amber-300" />
            Xem nghĩa &amp; mẹo nhớ (Space)
          </button>
        </div>

        <!-- Back Details -->
        <div v-else class="space-y-4 border-t border-stone-100 pt-5">
          <div class="text-center space-y-1">
            <div class="text-lg font-extrabold text-rose-600">{{ currentStudyItem.pinyin }}</div>
            <div class="text-lg font-bold text-stone-900">{{ currentStudyItem.meaningVi }}</div>

            <div
              v-if="currentStudyItem.radical || currentStudyItem.strokeCount || currentStudyItem.decomposition"
              class="flex flex-wrap justify-center gap-2 pt-1 text-xs text-stone-500"
            >
              <span v-if="currentStudyItem.radical">
                Bộ: <strong>{{ currentStudyItem.radical }}</strong>
              </span>
              <span v-if="currentStudyItem.strokeCount">· {{ currentStudyItem.strokeCount }} nét</span>
              <span v-if="formatDecomposition(currentStudyItem.decomposition)">
                · {{ formatDecomposition(currentStudyItem.decomposition) }}
              </span>
            </div>
          </div>

          <div v-if="currentStudyItem.mnemonicVi" class="rounded-xl bg-amber-50 p-3 text-xs text-amber-950 dark:text-amber-100">
            <strong>Mẹo nhớ:</strong> {{ currentStudyItem.mnemonicVi }}
          </div>

          <div v-if="currentStudyItem.exampleSentenceZh" class="rounded-xl bg-stone-50 p-3 text-xs space-y-0.5">
            <div class="flex items-center justify-between gap-2">
              <div class="hanzi-font text-sm font-semibold text-stone-900">
                {{ currentStudyItem.exampleSentenceZh }}
              </div>
              <button
                type="button"
                @click="toggleSpeak(`fc-study-ex-${studyIndex}`, currentStudyItem.exampleSentenceZh!)"
                class="p-1.5"
                :class="isPlaying(`fc-study-ex-${studyIndex}`) ? 'holyy-btn-icon-soft' : 'holyy-btn-icon'"
                :title="getTitle(`fc-study-ex-${studyIndex}`, 'Nghe câu ví dụ')"
              >
                <Square v-if="isPlaying(`fc-study-ex-${studyIndex}`)" class="h-3.5 w-3.5 fill-current" />
                <Volume2 v-else class="h-3.5 w-3.5" />
              </button>
            </div>
            <div v-if="currentStudyItem.exampleSentencePinyin" class="text-rose-700 dark:text-amber-200">
              {{ currentStudyItem.exampleSentencePinyin }}
            </div>
            <div v-if="currentStudyItem.exampleSentenceVi" class="text-stone-600">
              {{ currentStudyItem.exampleSentenceVi }}
            </div>
          </div>
        </div>

        <!-- Bottom Prev / Next Card Flow -->
        <div class="mt-6 flex flex-wrap items-center justify-between gap-3 border-t border-stone-100 pt-4">
          <button
            type="button"
            :disabled="studyIndex === 0"
            @click="prevStudyCard"
            class="holyy-btn holyy-btn-secondary px-4 py-2 text-xs"
          >
            <ArrowLeft class="h-3.5 w-3.5" />
            Thẻ trước
          </button>

          <button
            v-if="studyIndex + 1 < sessionItems.length"
            type="button"
            @click="nextStudyCard"
            class="holyy-btn holyy-btn-ink px-5 py-2.5 text-xs"
          >
            Thẻ tiếp theo
            <ArrowRight class="h-3.5 w-3.5 text-amber-300" />
          </button>

          <button
            v-else
            type="button"
            @click="nextStudyCard"
            class="holyy-btn holyy-btn-primary px-5 py-2.5 text-xs"
          >
            <Sparkles class="h-4 w-4" />
            Vào Kiểm tra trí nhớ ({{ sessionItems.length }} từ)
            <ArrowRight class="h-3.5 w-3.5" />
          </button>
        </div>
      </div>

      <p class="text-center text-[11px] text-stone-500">
        Học xong {{ sessionItems.length }} thẻ, Holyy sẽ xáo trộn ngẫu nhiên <strong>Viết chữ · Chọn nghĩa · Đọc phát âm</strong> cho từng từ để kiểm tra trí nhớ.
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
              Kiểu 1/3 · Nhớ nghĩa → Viết mù chữ Hán
            </span>
            <span
              v-else-if="currentChallengeMode === 'meaning'"
              class="inline-flex items-center gap-1.5 rounded-full bg-amber-50 px-2.5 py-0.5 text-[11px] font-bold text-amber-800 dark:text-amber-200"
            >
              <BookOpen class="h-3.5 w-3.5" />
              Kiểu 2/3 · Nhìn chữ Hán → Chọn nghĩa đúng
            </span>
            <span
              v-else
              class="inline-flex items-center gap-1.5 rounded-full bg-indigo-50 px-2.5 py-0.5 text-[11px] font-bold text-indigo-700 dark:text-indigo-200"
            >
              <Mic class="h-3.5 w-3.5" />
              Kiểu 3/3 · Nhìn chữ &amp; nghĩa → Đọc phát âm chuẩn
            </span>

            <!-- Mode-specific main prompt -->
            <template v-if="currentChallengeMode === 'write'">
              <h1 class="text-2xl font-extrabold text-stone-900">
                {{ currentChallenge.meaningVi }}
              </h1>
            </template>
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
              v-if="currentChallengeMode !== 'speak' || challengeOutcome !== 'active'"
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
                style="background-color: #fff8eb"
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
                  @click="hintCurrentStroke"
                  class="holyy-btn holyy-btn-amber px-3.5 py-2 text-xs"
                >
                  <Lightbulb class="h-3.5 w-3.5" />
                  Gợi ý 1 nét
                </button>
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
        <template v-else-if="currentChallengeMode === 'meaning' && challengeOutcome === 'active'">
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
                  : opt.trim().toLowerCase() === currentChallenge.meaningVi.trim().toLowerCase()
                    ? 'holyy-choice--correct'
                    : opt === selectedMeaningOption
                      ? 'holyy-choice--wrong'
                      : 'holyy-choice--muted',
              ]"
            >
              <span>{{ opt }}</span>
              <CheckCircle2
                v-if="selectedMeaningOption !== null && opt.trim().toLowerCase() === currentChallenge.meaningVi.trim().toLowerCase()"
                class="h-4 w-4 shrink-0 text-emerald-600"
              />
              <XCircle
                v-else-if="selectedMeaningOption === opt && opt.trim().toLowerCase() !== currentChallenge.meaningVi.trim().toLowerCase()"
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
            Hệ thống đã tự động ghi nhận kết quả vào lịch ôn tập của bạn.
          </p>
          <div class="pt-1">
            <button
              type="button"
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
              Đã đưa vào danh sách nhắc ôn lại (FSRS)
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

          <p v-if="currentChallengeMode === 'meaning' && selectedMeaningOption" class="text-xs font-semibold text-rose-800 dark:text-rose-200">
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
