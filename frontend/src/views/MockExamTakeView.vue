<script setup lang="ts">
import {
  AlertTriangle,
  ArrowLeft,
  ArrowRight,
  Award,
  BookOpen,
  CheckCircle2,
  Clock,
  Eye,
  EyeOff,
  Headphones,
  RotateCcw,
  Send,
  Square,
  Volume2,
  XCircle,
} from 'lucide-vue-next'
import { computed, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { RouterLink, useRoute } from 'vue-router'
import {
  examsApi,
  type ExamQuestionItem,
  type ExamSection,
  type ExamSubmitResponse,
  type MockExamDetail,
} from '../api/exams'
import { useSrsStore } from '../stores/srs'
import { useHolyySpeech } from '../utils/speech'

const props = defineProps<{
  examId?: number
}>()

const route = useRoute()
const srsStore = useSrsStore()

const resolvedExamId = computed(() => props.examId ?? Number(route.params.examId))
const isTimedMode = computed(() => route.query.mode !== 'practice')

const loading = ref(true)
const submitting = ref(false)
const error = ref<string | null>(null)
const exam = ref<MockExamDetail | null>(null)
const result = ref<ExamSubmitResponse | null>(null)

// Exam taking state
const activeSection = ref<ExamSection>('LISTENING')
const currentNumber = ref(1)
const answers = ref<Record<number, string>>({})
const showPinyin = ref(false)
const showTranscriptInPractice = ref(false)
const autoAdvanceAfterAudio = ref(true)
const confirmUnansweredBanner = ref(false)

// Timer state
const phaseSecondsRemaining = ref(900)
const readingTimerStarted = ref(false)
const totalElapsedSeconds = ref(0)
let clockInterval: number | null = null

// Audio playback state (2 repeats per Listening question via Web Speech zh-CN)
const {
  toggleSpeak,
  stopSpeech,
  isPlaying: isReviewPlaying,
  getLabel: getReviewLabel,
  getTitle: getReviewTitle,
} = useHolyySpeech()

const playCountByQuestion = ref<Record<number, number>>({})
const audioPlaybackLabel = ref<string | null>(null)
const isPlayingAudio = ref(false)
let speechSessionId = 0
let pauseTimer: number | null = null

// Review filters
const reviewFilter = ref<'all' | 'wrong' | 'listening' | 'reading'>('all')

const allQuestions = computed<ExamQuestionItem[]>(() => exam.value?.questions ?? [])
const listeningQuestions = computed(() =>
  allQuestions.value.filter((q) => q.section === 'LISTENING'),
)
const readingQuestions = computed(() =>
  allQuestions.value.filter((q) => q.section === 'READING'),
)

const currentQuestion = computed<ExamQuestionItem | null>(
  () => allQuestions.value.find((q) => q.questionNumber === currentNumber.value) ?? null,
)

const answeredCount = computed(() =>
  allQuestions.value.filter((q) => Boolean(answers.value[q.questionNumber])).length,
)

const unansweredCount = computed(() => allQuestions.value.length - answeredCount.value)

const currentPlaysUsed = computed(() => playCountByQuestion.value[currentNumber.value] ?? 0)
const canReplayCurrent = computed(() => {
  if (!isTimedMode.value) return true
  return currentPlaysUsed.value < 2
})

const filteredReviews = computed(() => {
  if (!result.value) return []
  switch (reviewFilter.value) {
    case 'wrong':
      return result.value.reviews.filter((r) => !r.correct)
    case 'listening':
      return result.value.reviews.filter((r) => r.section === 'LISTENING')
    case 'reading':
      return result.value.reviews.filter((r) => r.section === 'READING')
    default:
      return result.value.reviews
  }
})

function formatClock(sec: number) {
  const s = Math.max(0, sec)
  const mins = Math.floor(s / 60)
  const rem = s % 60
  return `${String(mins).padStart(2, '0')}:${String(rem).padStart(2, '0')}`
}

function splitLines(raw: string | null): string[] {
  if (!raw) return []
  return raw
    .split(/\\n|\n/)
    .map((line) => line.trim())
    .filter((line) => line.length > 0)
}

function cleanScriptForReview(raw: string | null): string {
  return splitLines(raw)
    .map((line) => line.replace(/^[男女问]：/, '').trim())
    .filter((line) => line.length > 0)
    .join('。')
}

function stopAudioPlayback() {
  speechSessionId++
  if (pauseTimer !== null) {
    clearTimeout(pauseTimer)
    pauseTimer = null
  }
  stopSpeech()
  if (typeof window !== 'undefined' && 'speechSynthesis' in window) {
    window.speechSynthesis.cancel()
  }
  isPlayingAudio.value = false
  audioPlaybackLabel.value = null
}

function speakLineSequence(
  lines: string[],
  index: number,
  sessionId: number,
  onDone: () => void,
) {
  if (sessionId !== speechSessionId) return
  if (index >= lines.length) {
    onDone()
    return
  }

  const line = lines[index]
  let pitch = 1.0
  let spoken = line
  if (line.startsWith('男：')) {
    pitch = 0.88
    spoken = line.slice(2).trim()
  } else if (line.startsWith('女：')) {
    pitch = 1.14
    spoken = line.slice(2).trim()
  } else if (line.startsWith('问：')) {
    pitch = 1.02
    spoken = line.slice(2).trim()
  }

  const utter = new SpeechSynthesisUtterance(spoken)
  utter.lang = 'zh-CN'
  utter.rate = 0.84
  utter.pitch = pitch

  const next = () => {
    if (sessionId !== speechSessionId) return
    pauseTimer = window.setTimeout(() => {
      speakLineSequence(lines, index + 1, sessionId, onDone)
    }, 320)
  }

  utter.onend = next
  utter.onerror = next
  window.speechSynthesis.speak(utter)
}

function toggleQuestionAudio(script: string | null, questionNumber: number) {
  if (!script || typeof window === 'undefined' || !('speechSynthesis' in window)) return

  if (isPlayingAudio.value) {
    stopAudioPlayback()
    return
  }

  if (isTimedMode.value && (playCountByQuestion.value[questionNumber] ?? 0) >= 2) {
    return
  }

  stopAudioPlayback()
  const sessionId = ++speechSessionId
  const lines = splitLines(script)
  if (lines.length === 0) return

  playCountByQuestion.value = {
    ...playCountByQuestion.value,
    [questionNumber]: (playCountByQuestion.value[questionNumber] ?? 0) + 1,
  }

  isPlayingAudio.value = true
  audioPlaybackLabel.value = 'Đang phát lần 1 / 2'

  speakLineSequence(lines, 0, sessionId, () => {
    if (sessionId !== speechSessionId) return
    audioPlaybackLabel.value = 'Nghỉ 1 giây trước lần 2...'
    pauseTimer = window.setTimeout(() => {
      if (sessionId !== speechSessionId) return
      audioPlaybackLabel.value = 'Đang phát lần 2 / 2'
      speakLineSequence(lines, 0, sessionId, () => {
        if (sessionId !== speechSessionId) return
        isPlayingAudio.value = false
        audioPlaybackLabel.value = 'Đã phát đủ 2 lần'
        if (
          autoAdvanceAfterAudio.value &&
          currentNumber.value === questionNumber &&
          questionNumber < (listeningQuestions.value[listeningQuestions.value.length - 1]?.questionNumber ?? 20)
        ) {
          pauseTimer = window.setTimeout(() => {
            if (sessionId === speechSessionId && !result.value) {
              goToQuestion(questionNumber + 1)
            }
          }, 900)
        }
      })
    }, 1100)
  })
}

function selectOption(questionNumber: number, key: string) {
  answers.value = {
    ...answers.value,
    [questionNumber]: key,
  }
  confirmUnansweredBanner.value = false
}

function goToQuestion(num: number) {
  const target = allQuestions.value.find((q) => q.questionNumber === num)
  if (!target) return
  stopAudioPlayback()
  currentNumber.value = num
  if (activeSection.value !== target.section) {
    switchSection(target.section, false)
  }
}

function switchSection(section: ExamSection, jumpToFirst = true) {
  stopAudioPlayback()
  activeSection.value = section
  if (section === 'READING' && isTimedMode.value && exam.value && !readingTimerStarted.value) {
    // Once moving into Reading section during timed mode, start Reading countdown
    readingTimerStarted.value = true
    phaseSecondsRemaining.value = exam.value.readingDurationSec
  }
  if (jumpToFirst) {
    const first = (section === 'LISTENING' ? listeningQuestions.value : readingQuestions.value)[0]
    if (first) {
      currentNumber.value = first.questionNumber
    }
  }
}

function startClock() {
  stopClock()
  clockInterval = window.setInterval(() => {
    if (result.value || !exam.value) return
    totalElapsedSeconds.value++
    if (!isTimedMode.value) return

    if (phaseSecondsRemaining.value > 0) {
      phaseSecondsRemaining.value--
    }
    if (phaseSecondsRemaining.value === 0) {
      if (activeSection.value === 'LISTENING') {
        activeSection.value = 'READING'
        readingTimerStarted.value = true
        phaseSecondsRemaining.value = exam.value.readingDurationSec
        const firstReading = readingQuestions.value[0]
        if (firstReading) {
          currentNumber.value = firstReading.questionNumber
        }
        stopAudioPlayback()
      } else {
        performSubmit()
      }
    }
  }, 1000)
}

function stopClock() {
  if (clockInterval !== null) {
    clearInterval(clockInterval)
    clockInterval = null
  }
}

function handleRequestSubmit() {
  if (unansweredCount.value > 0 && !confirmUnansweredBanner.value) {
    confirmUnansweredBanner.value = true
    return
  }
  performSubmit()
}

async function performSubmit() {
  if (!exam.value || submitting.value) return
  stopAudioPlayback()
  stopClock()
  confirmUnansweredBanner.value = false
  submitting.value = true
  error.value = null
  try {
    result.value = await examsApi.submitExam(
      exam.value.id,
      answers.value,
      totalElapsedSeconds.value,
    )
    if (result.value.streakDays > 0) {
      await srsStore.loadSummary()
    }
    window.scrollTo({ top: 0, behavior: 'smooth' })
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Không thể nộp bài thi lúc này.'
  } finally {
    submitting.value = false
  }
}

function restartExam() {
  if (!exam.value) return
  stopAudioPlayback()
  result.value = null
  answers.value = {}
  playCountByQuestion.value = {}
  confirmUnansweredBanner.value = false
  activeSection.value = 'LISTENING'
  currentNumber.value = allQuestions.value[0]?.questionNumber ?? 1
  totalElapsedSeconds.value = 0
  readingTimerStarted.value = false
  phaseSecondsRemaining.value = exam.value.listeningDurationSec
  reviewFilter.value = 'all'
  startClock()
}

async function loadExam() {
  loading.value = true
  error.value = null
  result.value = null
  answers.value = {}
  playCountByQuestion.value = {}
  stopAudioPlayback()
  stopClock()
  try {
    const loaded = await examsApi.getExam(resolvedExamId.value)
    exam.value = loaded
    showPinyin.value = !isTimedMode.value
    activeSection.value = 'LISTENING'
    currentNumber.value = loaded.questions[0]?.questionNumber ?? 1
    totalElapsedSeconds.value = 0
    readingTimerStarted.value = false
    phaseSecondsRemaining.value = loaded.listeningDurationSec
    startClock()
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Không thể tải đề thi thử.'
  } finally {
    loading.value = false
  }
}

onMounted(loadExam)
watch(resolvedExamId, loadExam)
onBeforeUnmount(() => {
  stopAudioPlayback()
  stopClock()
})
</script>

<template>
  <div class="no-snow-cap space-y-5">
    <div class="flex flex-wrap items-center justify-between gap-2">
      <RouterLink
        to="/mock-exams"
        class="holyy-btn holyy-btn-ghost px-3 py-1.5 text-xs"
      >
        <ArrowLeft class="h-4 w-4" />
        Quay lại Phòng thi thử HSK 1
      </RouterLink>

      <span
        v-if="exam"
        class="rounded-full px-3 py-1 text-xs font-bold"
        :class="isTimedMode ? 'bg-rose-100 text-rose-800' : 'bg-amber-100 text-amber-900'"
      >
        {{
          isTimedMode
            ? `Chế độ Thi thật (Bấm giờ ${Math.round(exam.listeningDurationSec / 60)}p + ${Math.round(exam.readingDurationSec / 60)}p · Tổng ${Math.round((exam.listeningDurationSec + exam.readingDurationSec) / 60)}p)`
            : 'Chế độ Luyện tập tự do'
        }}
      </span>
    </div>

    <div v-if="loading" class="holyy-card rounded-3xl p-10 text-center text-sm text-stone-500">
      Holyy đang tải đề thi 40 câu HSK 1 chuẩn 3.0...
    </div>

    <div v-else-if="error" class="rounded-2xl border border-rose-200 bg-rose-50 p-5 text-sm text-rose-800">
      {{ error }}
    </div>

    <!-- =================================================================== -->
    <!-- SCORE REPORT & SOLUTION REVIEW (POST-SUBMIT)                         -->
    <!-- =================================================================== -->
    <template v-else-if="exam && result">
      <section class="holyy-hero rounded-3xl p-6 sm:p-8 shadow-sm">
        <div class="flex flex-col gap-6 sm:flex-row sm:items-center sm:justify-between">
          <div class="space-y-2 max-w-xl">
            <div
              class="inline-flex items-center gap-1.5 rounded-full px-3.5 py-1 text-xs font-extrabold ring-1"
              :class="
                result.passed
                  ? 'bg-emerald-400/20 text-emerald-100 ring-emerald-300/40'
                  : 'bg-amber-400/20 text-amber-100 ring-amber-300/40'
              "
            >
              <Award class="h-4 w-4" />
              {{ result.passed ? 'CHÚC MỪNG BẠN ĐÃ ĐẠT CHUẨN HSK 1!' : 'CẦN ÔN THÊM ĐỂ ĐẠT ≥ 120/200 ĐIỂM' }}
            </div>
            <h1 class="text-2xl font-extrabold text-white sm:text-3xl">
              {{ result.totalScore }} / {{ result.maxScore }} điểm
            </h1>
            <p class="text-xs leading-relaxed text-amber-50/90 sm:text-sm">
              Bạn làm đúng <strong>{{ result.correctCount }} / {{ result.totalQuestions }}</strong> câu trong thời gian <strong>{{ formatClock(result.durationSeconds) }}</strong>. Xem phân tích từng phần và lời giải tiếng Việt chi tiết ngay bên dưới.
            </p>
          </div>

          <div class="grid grid-cols-2 gap-3 shrink-0">
            <div class="rounded-2xl bg-white/10 px-4 py-3 text-center ring-1 ring-white/20">
              <div class="text-[11px] font-semibold text-amber-100">Nghe hiểu</div>
              <div class="mt-0.5 text-2xl font-extrabold text-white">{{ result.listeningScore }}</div>
              <div class="text-[10px] text-amber-200/80">/ 100 điểm</div>
            </div>
            <div class="rounded-2xl bg-white/10 px-4 py-3 text-center ring-1 ring-white/20">
              <div class="text-[11px] font-semibold text-amber-100">Đọc hiểu</div>
              <div class="mt-0.5 text-2xl font-extrabold text-white">{{ result.readingScore }}</div>
              <div class="text-[10px] text-amber-200/80">/ 100 điểm</div>
            </div>
          </div>
        </div>

        <div class="mt-5 flex flex-wrap gap-2.5 border-t border-white/15 pt-4">
          <button
            type="button"
            @click="restartExam"
            class="holyy-btn holyy-btn-gold px-4 py-2 text-xs"
          >
            <RotateCcw class="h-3.5 w-3.5" />
            Làm lại đề này
          </button>
          <RouterLink
            to="/mock-exams"
            class="holyy-btn holyy-btn-glass px-4 py-2 text-xs"
          >
            Chọn bộ đề khác
          </RouterLink>
        </div>
      </section>

      <!-- 8-Part Breakdown -->
      <section class="holyy-card rounded-3xl p-5 sm:p-6 space-y-4">
        <h2 class="text-sm font-extrabold text-stone-900">Phân tích chi tiết theo từng dạng bài</h2>
        <div class="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
          <div
            v-for="part in result.partBreakdowns"
            :key="`${part.section}-${part.partNumber}`"
            class="rounded-2xl border border-stone-200 bg-stone-50/70 p-3.5 space-y-2 text-xs"
          >
            <div class="font-bold text-stone-800 line-clamp-1">{{ part.partTitle }}</div>
            <div class="flex items-center justify-between">
              <span class="font-extrabold text-stone-900">{{ part.correctCount }}/{{ part.totalCount }} câu đúng</span>
              <span class="font-semibold text-rose-700">{{ part.score }}/{{ part.maxScore }}đ</span>
            </div>
            <div class="h-1.5 w-full overflow-hidden rounded-full bg-stone-200">
              <div
                class="h-full transition-all"
                :class="
                  part.score / Math.max(1, part.maxScore) >= 0.8
                    ? 'bg-emerald-500'
                    : part.score / Math.max(1, part.maxScore) >= 0.5
                      ? 'bg-amber-500'
                      : 'bg-rose-500'
                "
                :style="{ width: `${Math.round((part.score / Math.max(1, part.maxScore)) * 100)}%` }"
              />
            </div>
          </div>
        </div>
      </section>

      <!-- Detailed 40-Question Solution Review -->
      <section class="holyy-card rounded-3xl p-5 sm:p-6 space-y-4">
        <div class="flex flex-wrap items-center justify-between gap-3">
          <h2 class="text-sm font-extrabold text-stone-900">Đáp án &amp; Giải thích chi tiết tiếng Việt</h2>
          <div class="flex flex-wrap gap-2">
            <button
              type="button"
              @click="reviewFilter = 'all'"
              class="holyy-chip rounded-full px-3 py-1 text-xs"
              :class="{ 'holyy-chip--active': reviewFilter === 'all' }"
            >
              Tất cả ({{ result.reviews.length }})
            </button>
            <button
              type="button"
              @click="reviewFilter = 'wrong'"
              class="holyy-chip rounded-full px-3 py-1 text-xs"
              :class="{ 'holyy-chip--active': reviewFilter === 'wrong' }"
            >
              Câu sai ({{ result.reviews.filter((r) => !r.correct).length }})
            </button>
            <button
              type="button"
              @click="reviewFilter = 'listening'"
              class="holyy-chip rounded-full px-3 py-1 text-xs"
              :class="{ 'holyy-chip--active': reviewFilter === 'listening' }"
            >
              Nghe hiểu
            </button>
            <button
              type="button"
              @click="reviewFilter = 'reading'"
              class="holyy-chip rounded-full px-3 py-1 text-xs"
              :class="reviewFilter === 'reading' ? 'holyy-chip--amber' : ''"
            >
              Đọc hiểu
            </button>
          </div>
        </div>

        <div class="space-y-3">
          <article
            v-for="item in filteredReviews"
            :key="item.questionNumber"
            class="rounded-2xl border p-4 space-y-3"
            :class="item.correct ? 'border-emerald-200 bg-emerald-50/30' : 'border-rose-200 bg-rose-50/40'"
          >
            <div class="flex flex-wrap items-center justify-between gap-2">
              <div class="flex items-center gap-2 text-xs">
                <span class="rounded-lg bg-stone-900 px-2 py-0.5 font-extrabold text-amber-200">
                  Câu {{ item.questionNumber }}
                </span>
                <span class="font-semibold text-stone-600">{{ item.partTitle }}</span>
              </div>
              <div class="flex items-center gap-2 text-xs font-bold">
                <span v-if="item.correct" class="inline-flex items-center gap-1 text-emerald-700">
                  <CheckCircle2 class="h-4 w-4" />
                  Đúng ({{ item.correctAnswer }})
                </span>
                <span v-else class="inline-flex items-center gap-1 text-rose-700">
                  <XCircle class="h-4 w-4" />
                  Bạn chọn: {{ item.userAnswer || 'Bỏ trống' }} · Đáp án: {{ item.correctAnswer }}
                </span>
              </div>
            </div>

            <!-- Visual scene / audio script / prompt -->
            <div v-if="item.visualScene" class="inline-flex items-center gap-2 rounded-xl bg-white px-3 py-2 text-xs ring-1 ring-stone-200">
              <span class="text-xl">{{ item.visualScene.emoji }}</span>
              <span class="font-medium text-stone-700">{{ item.visualScene.captionVi }}</span>
            </div>

            <div v-if="item.audioScriptZh" class="rounded-xl bg-white p-3 text-xs space-y-1 ring-1 ring-stone-200/80">
              <div class="flex items-center justify-between gap-2">
                <span class="font-bold text-stone-500">Nội dung audio:</span>
                <button
                  type="button"
                  @click="toggleSpeak(`mock-review-${item.questionNumber}`, cleanScriptForReview(item.audioScriptZh))"
                  class="holyy-btn px-2.5 py-1 text-[11px]"
                  :class="isReviewPlaying(`mock-review-${item.questionNumber}`) ? 'holyy-btn-ink' : 'holyy-btn-soft'"
                  :title="getReviewTitle(`mock-review-${item.questionNumber}`, 'Nghe lại')"
                >
                  <Square v-if="isReviewPlaying(`mock-review-${item.questionNumber}`)" class="h-3 w-3 fill-current" />
                  <Volume2 v-else class="h-3.5 w-3.5" />
                  {{ getReviewLabel(`mock-review-${item.questionNumber}`, 'Nghe lại') }}
                </button>
              </div>
              <p class="hanzi-font text-sm font-bold text-stone-900 whitespace-pre-line">
                {{ splitLines(item.audioScriptZh).join('\n') }}
              </p>
              <p v-if="item.audioScriptPinyin" class="text-xs text-rose-700">
                {{ item.audioScriptPinyin }}
              </p>
            </div>

            <div v-if="item.promptZh" class="rounded-xl bg-white p-3 text-xs space-y-1 ring-1 ring-stone-200/80">
              <p class="hanzi-font text-base font-bold text-stone-900 whitespace-pre-line">
                {{ splitLines(item.promptZh).join('\n') }}
              </p>
              <p v-if="item.promptPinyin" class="text-xs text-rose-700">{{ item.promptPinyin }}</p>
            </div>

            <div class="rounded-xl bg-amber-50/90 px-3.5 py-2.5 text-xs leading-relaxed text-amber-950">
              <strong>Giải thích:</strong> {{ item.explanationVi }}
            </div>
          </article>
        </div>
      </section>
    </template>

    <!-- =================================================================== -->
    <!-- EXAM TAKING INTERFACE (PRE-SUBMIT)                                   -->
    <!-- =================================================================== -->
    <template v-else-if="exam && currentQuestion">
      <!-- Sticky Top Bar -->
      <section class="holyy-card sticky top-16 z-20 rounded-2xl p-3.5 sm:p-4">
        <div class="flex flex-wrap items-center justify-between gap-3">
          <div class="holyy-tab-bar">
            <button
              type="button"
              @click="switchSection('LISTENING')"
              class="holyy-tab px-3 py-1.5 text-xs"
              :class="{ 'holyy-tab--active': activeSection === 'LISTENING' }"
            >
              <Headphones class="h-3.5 w-3.5" />
              I. Nghe ({{ listeningQuestions.length }} câu)
            </button>
            <button
              type="button"
              @click="switchSection('READING')"
              class="holyy-tab px-3 py-1.5 text-xs"
              :class="{ 'holyy-tab--active': activeSection === 'READING' }"
            >
              <BookOpen class="h-3.5 w-3.5" />
              II. Đọc ({{ readingQuestions.length }} câu)
            </button>
          </div>

          <div class="flex flex-wrap items-center gap-2">
            <button
              v-if="!isTimedMode"
              type="button"
              @click="showPinyin = !showPinyin"
              class="holyy-btn holyy-btn-secondary px-3 py-1.5 text-xs"
            >
              <Eye v-if="showPinyin" class="h-3.5 w-3.5 text-rose-600" />
              <EyeOff v-else class="h-3.5 w-3.5" />
              <span>{{ showPinyin ? 'Ẩn Pinyin' : 'Hiện Pinyin' }}</span>
            </button>

            <div
              class="inline-flex items-center gap-1.5 rounded-xl px-3 py-1.5 text-xs font-extrabold"
              :class="
                isTimedMode && phaseSecondsRemaining <= 90
                  ? 'bg-rose-100 text-rose-800 animate-pulse'
                  : 'bg-stone-900 text-amber-200'
              "
            >
              <Clock class="h-3.5 w-3.5" />
              <span>
                {{
                  isTimedMode
                    ? `${activeSection === 'LISTENING' ? 'Nghe' : 'Đọc'}: ${formatClock(phaseSecondsRemaining)}`
                    : `Thời gian: ${formatClock(totalElapsedSeconds)}`
                }}
              </span>
            </div>

            <span class="text-xs font-bold text-stone-600">
              {{ answeredCount }}/{{ allQuestions.length }}
            </span>

            <button
              type="button"
              :disabled="submitting"
              @click="handleRequestSubmit"
              class="holyy-btn holyy-btn-primary px-4 py-1.5 text-xs"
            >
              <Send class="h-3.5 w-3.5" />
              {{ submitting ? 'Đang chấm...' : 'Nộp bài' }}
            </button>
          </div>
        </div>

        <div
          v-if="confirmUnansweredBanner"
          class="mt-3 flex flex-wrap items-center justify-between gap-2 rounded-xl border border-amber-300 bg-amber-50 px-3.5 py-2 text-xs text-amber-950"
        >
          <span class="inline-flex items-center gap-1.5 font-semibold">
            <AlertTriangle class="h-4 w-4 text-amber-600" />
            Bạn còn {{ unansweredCount }} câu chưa chọn đáp án. Bạn có chắc muốn nộp bài ngay không?
          </span>
          <div class="flex gap-2">
            <button
              type="button"
              @click="confirmUnansweredBanner = false"
              class="holyy-btn holyy-btn-secondary px-3 py-1 text-xs"
            >
              Làm tiếp
            </button>
            <button
              type="button"
              @click="performSubmit"
              class="holyy-btn holyy-btn-primary px-3 py-1 text-xs"
            >
              Xác nhận nộp bài
            </button>
          </div>
        </div>
      </section>

      <!-- Main Question + Navigator Grid -->
      <div class="grid gap-5 lg:grid-cols-12">
        <!-- Question Card -->
        <section class="lg:col-span-8 holyy-card rounded-3xl p-5 sm:p-7 space-y-6">
          <div class="flex flex-wrap items-center justify-between gap-2 border-b border-stone-100 pb-3">
            <div class="flex items-center gap-2">
              <span class="rounded-xl bg-stone-900 px-3 py-1 text-xs font-extrabold text-amber-200">
                Câu {{ currentQuestion.questionNumber }} / {{ allQuestions.length }}
              </span>
              <span class="text-xs font-bold text-rose-700">{{ currentQuestion.partTitle }}</span>
            </div>
            <span class="text-xs font-semibold text-stone-400">{{ currentQuestion.points }} điểm</span>
          </div>

          <!-- LISTENING AUDIO BOX -->
          <div
            v-if="currentQuestion.section === 'LISTENING'"
            class="rounded-2xl border border-rose-200 bg-gradient-to-r from-rose-50/90 via-white to-amber-50/70 p-4 space-y-3"
          >
            <div class="flex flex-wrap items-center justify-between gap-3">
              <div class="flex items-center gap-3">
                <button
                  type="button"
                  :disabled="!isPlayingAudio && !canReplayCurrent"
                  @click="toggleQuestionAudio(currentQuestion.audioScriptZh, currentQuestion.questionNumber)"
                  class="holyy-btn px-4 py-2.5 text-xs"
                  :class="isPlayingAudio ? 'holyy-btn-ink' : 'holyy-btn-primary'"
                >
                  <Square v-if="isPlayingAudio" class="h-3.5 w-3.5 fill-current" />
                  <Volume2 v-else class="h-4 w-4" />
                  {{
                    isPlayingAudio
                      ? 'Dừng'
                      : currentPlaysUsed === 0
                        ? 'Nghe câu này (Đọc 2 lần)'
                        : isTimedMode
                          ? `Nghe lại (${2 - currentPlaysUsed} lượt)`
                          : 'Nghe lại (2 lần)'
                  }}
                </button>

                <span v-if="audioPlaybackLabel" class="text-xs font-bold text-rose-700">
                  {{ audioPlaybackLabel }}
                </span>
              </div>

              <label class="inline-flex items-center gap-1.5 text-xs font-medium text-stone-600 cursor-pointer">
                <input
                  v-model="autoAdvanceAfterAudio"
                  type="checkbox"
                  class="rounded border-stone-300 text-rose-600 focus:ring-rose-500"
                />
                Tự chuyển câu sau khi nghe xong
              </label>
            </div>

            <div v-if="!isTimedMode" class="pt-1">
              <button
                type="button"
                @click="showTranscriptInPractice = !showTranscriptInPractice"
                class="holyy-btn holyy-btn-secondary px-3 py-1.5 text-xs"
              >
                {{ showTranscriptInPractice ? 'Ẩn lời thoại audio' : 'Xem gợi ý lời thoại (chế độ luyện tập)' }}
              </button>
              <div v-if="showTranscriptInPractice && currentQuestion.audioScriptZh" class="mt-2 rounded-xl bg-white p-3 text-xs space-y-1 ring-1 ring-stone-200">
                <p class="hanzi-font text-sm font-bold text-stone-900 whitespace-pre-line">
                  {{ splitLines(currentQuestion.audioScriptZh).join('\n') }}
                </p>
                <p v-if="showPinyin && currentQuestion.audioScriptPinyin" class="text-rose-700">
                  {{ currentQuestion.audioScriptPinyin }}
                </p>
              </div>
            </div>
          </div>

          <!-- VISUAL SCENE (Listening P1, Reading P1) -->
          <div
            v-if="currentQuestion.visualScene"
            class="flex flex-col items-center justify-center rounded-2xl border border-stone-200 bg-stone-50/70 p-6 text-center space-y-2"
          >
            <div class="text-5xl tracking-wider">{{ currentQuestion.visualScene.emoji }}</div>
            <div class="text-sm font-bold text-stone-800">{{ currentQuestion.visualScene.captionVi }}</div>
            <span
              v-if="currentQuestion.visualScene.tagZh"
              class="hanzi-font rounded-full bg-white px-3 py-0.5 text-xs font-semibold text-stone-500 ring-1 ring-stone-200"
            >
              {{ currentQuestion.visualScene.tagZh }}
            </span>
          </div>

          <!-- READING PROMPT -->
          <div v-if="currentQuestion.promptZh" class="rounded-2xl border border-stone-200 bg-white p-5 space-y-2">
            <template v-for="(line, lIdx) in splitLines(currentQuestion.promptZh)" :key="lIdx">
              <p
                class="hanzi-font font-extrabold leading-relaxed"
                :class="
                  line.startsWith('★')
                    ? 'rounded-xl bg-amber-50 px-3.5 py-2 text-base text-rose-800 ring-1 ring-amber-200'
                    : currentQuestion.partNumber === 1
                      ? 'text-center text-4xl text-stone-900'
                      : 'text-xl text-stone-900'
                "
              >
                {{ line }}
              </p>
            </template>
            <p
              v-if="showPinyin && currentQuestion.promptPinyin"
              class="pt-1 text-sm font-semibold text-rose-700 whitespace-pre-line"
              :class="{ 'text-center': currentQuestion.partNumber === 1 }"
            >
              {{ splitLines(currentQuestion.promptPinyin).join('\n') }}
            </p>
          </div>

          <!-- ANSWER OPTIONS -->
          <div
            class="grid gap-3"
            :class="currentQuestion.questionType === 'TRUE_FALSE' ? 'sm:grid-cols-2' : 'grid-cols-1'"
          >
            <button
              v-for="opt in currentQuestion.options"
              :key="opt.key"
              type="button"
              @click="selectOption(currentQuestion.questionNumber, opt.key)"
              class="holyy-choice flex items-center justify-between gap-3 p-4 text-left"
              :class="{ 'holyy-choice--selected': answers[currentQuestion.questionNumber] === opt.key }"
            >
              <div class="flex items-center gap-3.5">
                <span
                  class="flex h-8 w-8 shrink-0 items-center justify-center rounded-xl text-xs font-extrabold"
                  :class="
                    answers[currentQuestion.questionNumber] === opt.key
                      ? 'bg-rose-600 text-white'
                      : 'bg-amber-100/80 text-stone-700'
                  "
                >
                  {{ opt.key === 'TRUE' ? '✓' : opt.key === 'FALSE' ? '✕' : opt.key }}
                </span>

                <span v-if="opt.emoji" class="text-2xl">{{ opt.emoji }}</span>

                <div>
                  <div v-if="opt.labelZh" class="hanzi-font text-base font-bold text-stone-900">
                    {{ opt.labelZh }}
                  </div>
                  <div
                    v-if="opt.labelVi && (showPinyin || currentQuestion.partNumber !== 3 || !opt.labelZh)"
                    class="text-xs font-medium text-stone-600"
                  >
                    {{ opt.labelVi }}
                  </div>
                </div>
              </div>
            </button>
          </div>

          <!-- Bottom Prev / Next Controls -->
          <div class="flex flex-wrap items-center justify-between gap-3 border-t border-stone-100 pt-4">
            <button
              type="button"
              :disabled="currentNumber <= 1"
              @click="goToQuestion(currentNumber - 1)"
              class="holyy-btn holyy-btn-secondary px-4 py-2 text-xs"
            >
              <ArrowLeft class="h-3.5 w-3.5" />
              Câu trước
            </button>

            <button
              v-if="currentNumber < allQuestions.length"
              type="button"
              @click="goToQuestion(currentNumber + 1)"
              class="holyy-btn holyy-btn-ink px-5 py-2 text-xs"
            >
              Câu tiếp theo
              <ArrowRight class="h-3.5 w-3.5" />
            </button>
            <button
              v-else
              type="button"
              :disabled="submitting"
              @click="handleRequestSubmit"
              class="holyy-btn holyy-btn-primary px-5 py-2 text-xs"
            >
              <Send class="h-3.5 w-3.5" />
              Hoàn tất &amp; Nộp bài
            </button>
          </div>
        </section>

        <!-- Question Grid Palette -->
        <aside class="lg:col-span-4 space-y-4">
          <div class="holyy-card rounded-3xl p-5 space-y-4">
            <h2 class="text-xs font-extrabold uppercase tracking-wider text-stone-500">
              Bảng câu hỏi (1–{{ allQuestions.length }})
            </h2>

            <div class="space-y-3">
              <div>
                <div class="mb-1.5 text-[11px] font-bold text-rose-700">I. Nghe hiểu (1–20)</div>
                <div class="grid grid-cols-5 gap-1.5">
                  <button
                    v-for="q in listeningQuestions"
                    :key="q.questionNumber"
                    type="button"
                    @click="goToQuestion(q.questionNumber)"
                    class="holyy-chip h-8 text-xs"
                    :class="
                      currentNumber === q.questionNumber
                        ? 'holyy-chip--active'
                        : answers[q.questionNumber]
                          ? 'holyy-chip--jade'
                          : ''
                    "
                  >
                    {{ q.questionNumber }}
                  </button>
                </div>
              </div>

              <div>
                <div class="mb-1.5 text-[11px] font-bold text-indigo-700">II. Đọc hiểu (21–40)</div>
                <div class="grid grid-cols-5 gap-1.5">
                  <button
                    v-for="q in readingQuestions"
                    :key="q.questionNumber"
                    type="button"
                    @click="goToQuestion(q.questionNumber)"
                    class="holyy-chip h-8 text-xs"
                    :class="
                      currentNumber === q.questionNumber
                        ? 'holyy-chip--active'
                        : answers[q.questionNumber]
                          ? 'holyy-chip--jade'
                          : ''
                    "
                  >
                    {{ q.questionNumber }}
                  </button>
                </div>
              </div>
            </div>

            <div class="flex flex-wrap gap-3 border-t border-stone-100 pt-3 text-[11px] text-stone-500">
              <span class="inline-flex items-center gap-1">
                <span class="h-3 w-3 rounded bg-emerald-100 inline-block" /> Đã chọn ({{ answeredCount }})
              </span>
              <span class="inline-flex items-center gap-1">
                <span class="h-3 w-3 rounded bg-stone-100 inline-block" /> Chưa làm ({{ unansweredCount }})
              </span>
            </div>
          </div>
        </aside>
      </div>
    </template>
  </div>
</template>
