<script setup lang="ts">
import {
  ArrowRight,
  Award,
  Eye,
  EyeOff,
  Gauge,
  MessageCircle,
  Mic,
  RotateCcw,
  Sparkles,
  Square,
  Volume2,
} from 'lucide-vue-next'
import { computed, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import {
  exercisesApi,
  type DialogueEvaluateResponse,
  type DialogueLine,
  type DialoguePractice,
} from '../api/exercises'
import FoxLogo from './FoxLogo.vue'
import { useSrsStore } from '../stores/srs'
import { useHolyySpeech } from '../utils/speech'

const props = defineProps<{
  lessonId: number
}>()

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

const srsStore = useSrsStore()
const { toggleSpeak, stopSpeech, isPlaying, getLabel, getTitle } = useHolyySpeech()

const loading = ref(true)
const error = ref<string | null>(null)
const dialogue = ref<DialoguePractice | null>(null)

const currentIndex = ref(0)
const showPinyin = ref(true)
const speechRate = ref<0.75 | 0.9>(0.9)
const hasListenedCurrent = ref(false)
const dialogueCompleted = ref(false)

// Per-turn recorded evaluations & audio playback URLs
const evaluations = ref<Record<number, DialogueEvaluateResponse>>({})
const audioUrls = ref<Record<number, string>>({})

// Recording + speech recognition state
const recording = ref(false)
const evaluating = ref(false)
const recordSeconds = ref(0)
const liveTranscript = ref('')
const micError = ref<string | null>(null)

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

const lines = computed<DialogueLine[]>(() => dialogue.value?.lines ?? [])
const activeLine = computed<DialogueLine | null>(() => lines.value[currentIndex.value] ?? null)
const activeEvaluation = computed<DialogueEvaluateResponse | null>(() =>
  activeLine.value ? (evaluations.value[activeLine.value.turnIndex] ?? null) : null,
)
const activeAudioUrl = computed<string | null>(() =>
  activeLine.value ? (audioUrls.value[activeLine.value.turnIndex] ?? null) : null,
)

const averageScore = computed(() => {
  const vals = Object.values(evaluations.value)
  if (vals.length === 0) return 0
  return Math.round(vals.reduce((sum, item) => sum + item.score, 0) / vals.length)
})

function pickSupportedAudioMime(): string {
  const candidates = ['audio/webm;codecs=opus', 'audio/webm', 'audio/mp4', 'audio/ogg']
  for (const mime of candidates) {
    if (typeof MediaRecorder !== 'undefined' && MediaRecorder.isTypeSupported(mime)) {
      return mime
    }
  }
  return ''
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

function cleanupRecordingResources() {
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
  recording.value = false
}

function revokeAllAudioUrls() {
  Object.values(audioUrls.value).forEach((url) => URL.revokeObjectURL(url))
  audioUrls.value = {}
}

function playHolyyLine(line: DialogueLine, keyPrefix = 'dlg-active') {
  if (recording.value) return
  toggleSpeak(`${keyPrefix}-${line.turnIndex}`, line.sentenceZh, {
    rate: speechRate.value,
    onEnd: () => {
      if (activeLine.value?.turnIndex === line.turnIndex) {
        hasListenedCurrent.value = true
      }
    },
  })
}

function togglePlayAllDialogue() {
  if (lines.value.length === 0) return
  const fullText = lines.value.map((l) => l.sentenceZh).join('。')
  toggleSpeak(`dlg-all-${props.lessonId}`, fullText, { rate: speechRate.value })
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

async function startLearnerRecording() {
  if (!activeLine.value || recording.value || evaluating.value) return
  stopSpeech()
  micError.value = null
  liveTranscript.value = ''
  transcriptFinal = ''
  cancelEvaluationOnStop = false

  if (!mediaRecorderSupported.value && !speechRecognitionSupported.value) {
    micError.value = 'Trình duyệt hiện tại không hỗ trợ micro. Hãy dùng Chrome/Edge hoặc kiểm tra quyền truy cập micro.'
    return
  }

  const targetLine = activeLine.value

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
        recording.value = false

        if (cancelEvaluationOnStop) {
          return
        }

        const actualMime = mediaRecorder?.mimeType || mimeType || 'audio/webm'
        const blob = new Blob(audioChunks, { type: actualMime })
        if (blob.size > 0) {
          const prevUrl = audioUrls.value[targetLine.turnIndex]
          if (prevUrl) URL.revokeObjectURL(prevUrl)
          audioUrls.value = {
            ...audioUrls.value,
            [targetLine.turnIndex]: URL.createObjectURL(blob),
          }
        }
        await submitTurnEvaluation(targetLine, blob.size > 0 ? blob : null, actualMime)
      }

      recording.value = true
      recordSeconds.value = 0
      recordTimer = window.setInterval(() => {
        recordSeconds.value++
        if (recordSeconds.value >= 20) {
          stopAndEvaluate()
        }
      }, 1000)

      startBrowserRecognition()
      mediaRecorder.start()
      return
    } catch {
      stopStreamTracks()
      stopRecognitionQuietly()
      recording.value = false
      micError.value = 'Không thể mở micro. Hãy cấp quyền sử dụng micro trên trình duyệt rồi thử lại.'
      return
    }
  }

  // Fallback for browsers without MediaRecorder but with SpeechRecognition
  recording.value = true
  recordSeconds.value = 0
  recordTimer = window.setInterval(() => {
    recordSeconds.value++
    if (recordSeconds.value >= 15) {
      stopAndEvaluate()
    }
  }, 1000)
  startBrowserRecognition()
}

async function stopAndEvaluate() {
  if (!recording.value) return
  if (recordTimer !== null) {
    clearInterval(recordTimer)
    recordTimer = null
  }
  if (mediaRecorder && mediaRecorder.state !== 'inactive') {
    mediaRecorder.stop()
    return
  }

  // SpeechRecognition-only mode
  stopRecognitionQuietly()
  recording.value = false
  if (activeLine.value) {
    await submitTurnEvaluation(activeLine.value, null, null)
  }
}

async function submitTurnEvaluation(line: DialogueLine, blob: Blob | null, mimeType: string | null) {
  evaluating.value = true
  micError.value = null
  try {
    const fd = new FormData()
    fd.append('expectedZh', line.sentenceZh)
    if (line.pinyin) fd.append('expectedPinyin', line.pinyin)
    if (line.meaningVi) fd.append('meaningVi', line.meaningVi)
    fd.append('lessonId', String(props.lessonId))

    const spoken = (transcriptFinal || liveTranscript.value).trim()
    if (spoken) {
      fd.append('spokenTranscript', spoken)
    }
    if (blob && blob.size > 0) {
      const ext = mimeType?.includes('mp4') ? 'm4a' : mimeType?.includes('ogg') ? 'ogg' : 'webm'
      fd.append('audio', blob, `holyy-dialogue-${line.turnIndex}.${ext}`)
    }

    const res = await exercisesApi.evaluateDialogueLine(fd)
    evaluations.value = {
      ...evaluations.value,
      [line.turnIndex]: res,
    }
    hasListenedCurrent.value = true
    if (res.streakDays > 0) {
      await srsStore.loadSummary()
    }
  } catch (err) {
    micError.value = err instanceof Error ? err.message : 'Holyy chưa nhận xét được lượt đọc này, bạn thử lại nhé.'
  } finally {
    evaluating.value = false
  }
}

function goToNextLine() {
  stopSpeech()
  micError.value = null
  liveTranscript.value = ''
  hasListenedCurrent.value = false

  if (currentIndex.value + 1 < lines.value.length) {
    currentIndex.value++
    const next = lines.value[currentIndex.value]
    if (next) {
      playHolyyLine(next)
    }
  } else {
    dialogueCompleted.value = true
  }
}

function jumpToLine(index: number) {
  if (recording.value || evaluating.value) return
  stopSpeech()
  micError.value = null
  liveTranscript.value = ''
  dialogueCompleted.value = false
  currentIndex.value = index
  hasListenedCurrent.value = Boolean(evaluations.value[lines.value[index]?.turnIndex ?? -1])
}

function restartDialogue() {
  cleanupRecordingResources()
  stopSpeech()
  revokeAllAudioUrls()
  evaluations.value = {}
  currentIndex.value = 0
  dialogueCompleted.value = false
  hasListenedCurrent.value = false
  liveTranscript.value = ''
  micError.value = null
}

async function loadDialogue() {
  cleanupRecordingResources()
  stopSpeech()
  revokeAllAudioUrls()
  loading.value = true
  error.value = null
  evaluations.value = {}
  currentIndex.value = 0
  dialogueCompleted.value = false
  hasListenedCurrent.value = false
  liveTranscript.value = ''
  micError.value = null

  try {
    dialogue.value = await exercisesApi.getDialoguePractice(props.lessonId)
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Không thể tải bài luyện hội thoại.'
  } finally {
    loading.value = false
  }
}

onMounted(loadDialogue)
watch(() => props.lessonId, loadDialogue)
onBeforeUnmount(() => {
  cleanupRecordingResources()
  stopSpeech()
  revokeAllAudioUrls()
})
</script>

<template>
  <div class="space-y-4">
    <div v-if="loading" class="holyy-card rounded-2xl p-8 text-center text-sm text-stone-500 space-y-2">
      <div class="flex justify-center">
        <FoxLogo :size="44" />
      </div>
      <p>Holyy đang chuẩn bị kịch bản hội thoại theo từ vựng Bài học...</p>
    </div>

    <div v-else-if="error" class="rounded-2xl border border-rose-200 bg-rose-50 p-5 text-sm text-rose-800 dark:text-rose-100">
      {{ error }}
    </div>

    <div v-else-if="!dialogue || lines.length === 0" class="holyy-card rounded-2xl p-6 text-center text-sm text-stone-500">
      Chưa có đủ dữ liệu câu mẫu để tạo hội thoại cho bài học này.
    </div>

    <template v-else>
      <!-- Top Scenario & Controls Bar -->
      <section class="holyy-card rounded-2xl p-5 space-y-3">
        <div class="flex flex-wrap items-start justify-between gap-3">
          <div class="flex items-start gap-3">
            <div class="flex h-11 w-11 shrink-0 items-center justify-center rounded-2xl bg-amber-100 ring-1 ring-amber-200">
              <FoxLogo :size="32" />
            </div>
            <div>
              <div class="inline-flex items-center gap-1.5 rounded-full bg-rose-50 px-2.5 py-0.5 text-[11px] font-bold text-rose-700 dark:text-rose-200">
                <MessageCircle class="h-3 w-3" />
                Holyy đọc mẫu · Bạn đọc theo
              </div>
              <h2 class="mt-1 text-base font-bold text-stone-900">
                {{ dialogue.scenarioTitleVi }}
              </h2>
              <p class="mt-0.5 text-xs text-stone-600">
                {{ dialogue.scenarioDescVi }}
              </p>
            </div>
          </div>

          <div class="flex flex-wrap items-center gap-2">
            <button
              type="button"
              @click="showPinyin = !showPinyin"
              class="holyy-btn holyy-btn-secondary px-3 py-1.5 text-xs"
            >
              <Eye v-if="showPinyin" class="h-3.5 w-3.5" />
              <EyeOff v-else class="h-3.5 w-3.5" />
              {{ showPinyin ? 'Ẩn Pinyin' : 'Hiện Pinyin' }}
            </button>
            <button
              type="button"
              @click="speechRate = speechRate === 0.9 ? 0.75 : 0.9"
              class="holyy-btn holyy-btn-secondary px-3 py-1.5 text-xs"
              title="Đổi tốc độ đọc mẫu của Holyy"
            >
              <Gauge class="h-3.5 w-3.5 text-amber-600" />
              Tốc độ: {{ speechRate === 0.75 ? 'Chậm' : 'Chuẩn' }}
            </button>
          </div>
        </div>

        <!-- Step indicator pills -->
        <div class="flex flex-wrap items-center gap-1.5 pt-1">
          <button
            v-for="(line, idx) in lines"
            :key="line.turnIndex"
            type="button"
            @click="jumpToLine(idx)"
            class="holyy-chip px-2.5 py-1 text-xs"
            :class="
              !dialogueCompleted && idx === currentIndex
                ? 'holyy-chip--active'
                : evaluations[line.turnIndex]
                  ? 'holyy-chip--jade'
                  : ''
            "
          >
            Câu {{ idx + 1 }}
            <span v-if="evaluations[line.turnIndex]" class="ml-1 font-extrabold">
              · {{ evaluations[line.turnIndex].score }}đ
            </span>
          </button>
        </div>
      </section>

      <!-- Completed Summary State -->
      <section v-if="dialogueCompleted" class="holyy-card rounded-3xl p-6 space-y-5">
        <div class="flex flex-col items-center text-center space-y-2">
          <div class="flex h-14 w-14 items-center justify-center rounded-2xl bg-emerald-100 text-emerald-700">
            <Award class="h-7 w-7" />
          </div>
          <h3 class="text-xl font-extrabold text-stone-900">
            Hoàn thành đoạn hội thoại cùng Holyy!
          </h3>
          <p class="text-xs text-stone-600">
            Điểm trung bình phát âm &amp; ngữ điệu:
            <strong class="text-base text-rose-700 dark:text-amber-300">{{ averageScore }} / 100 điểm</strong>
          </p>
        </div>

        <div class="space-y-2.5">
          <div
            v-for="(line, idx) in lines"
            :key="line.turnIndex"
            class="flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-stone-200 bg-stone-50 p-3.5"
          >
            <div class="space-y-0.5">
              <div class="flex items-center gap-2">
                <span class="rounded-md bg-stone-200 px-2 py-0.5 text-[10px] font-bold text-stone-700">
                  Câu {{ idx + 1 }}
                </span>
                <span class="hanzi-font text-base font-bold text-stone-900">{{ line.sentenceZh }}</span>
              </div>
              <div v-if="showPinyin && line.pinyin" class="text-xs text-rose-700 dark:text-amber-200">
                {{ line.pinyin }}
              </div>
              <div v-if="line.meaningVi" class="text-xs text-stone-600">{{ line.meaningVi }}</div>
            </div>

            <div class="flex items-center gap-2">
              <span
                v-if="evaluations[line.turnIndex]"
                class="rounded-full px-2.5 py-0.5 text-xs font-extrabold"
                :class="
                  evaluations[line.turnIndex].score >= 80
                    ? 'bg-emerald-100 text-emerald-800'
                    : 'bg-amber-100 text-amber-800'
                "
              >
                {{ evaluations[line.turnIndex].score }}đ
              </span>
              <button
                type="button"
                @click="playHolyyLine(line, 'dlg-summary')"
                class="holyy-btn holyy-btn-secondary px-2.5 py-1.5 text-xs"
              >
                <Square v-if="isPlaying(`dlg-summary-${line.turnIndex}`)" class="h-3.5 w-3.5 fill-current" />
                <Volume2 v-else class="h-3.5 w-3.5" />
                Nghe
              </button>
            </div>
          </div>
        </div>

        <div class="flex flex-wrap justify-center gap-3 pt-2">
          <button
            type="button"
            @click="togglePlayAllDialogue"
            class="holyy-btn px-4 py-2.5 text-xs"
            :class="isPlaying(`dlg-all-${lessonId}`) ? 'holyy-btn-ink' : 'holyy-btn-soft'"
          >
            <Square v-if="isPlaying(`dlg-all-${lessonId}`)" class="h-3.5 w-3.5 fill-current" />
            <Volume2 v-else class="h-4 w-4" />
            {{ getLabel(`dlg-all-${lessonId}`, 'Nghe lại cả đoạn hội thoại') }}
          </button>
          <button
            type="button"
            @click="restartDialogue"
            class="holyy-btn holyy-btn-primary px-5 py-2.5 text-xs"
          >
            <RotateCcw class="h-3.5 w-3.5" />
            Luyện lại từ đầu
          </button>
        </div>
      </section>

      <!-- Active Conversation Flow -->
      <template v-else-if="activeLine">
        <!-- Active Turn Card -->
        <section class="holyy-card rounded-3xl p-5 sm:p-6 space-y-5">
          <!-- Step 1: Holyy reads first -->
          <div class="space-y-3">
            <div class="flex flex-wrap items-center justify-between gap-2">
              <span class="inline-flex items-center gap-1.5 rounded-full bg-amber-100 px-3 py-1 text-xs font-extrabold text-amber-900">
                <FoxLogo :size="18" />
                Bước 1 · Holyy đọc mẫu
              </span>
              <span class="text-xs font-bold text-stone-500">
                Lượt {{ currentIndex + 1 }} / {{ lines.length }}
              </span>
            </div>

            <div class="rounded-2xl border border-amber-200 bg-amber-50/70 p-4 sm:p-5 space-y-2.5">
              <div class="flex flex-wrap items-center justify-between gap-3">
                <p class="hanzi-font text-2xl font-extrabold leading-relaxed text-stone-900 sm:text-3xl">
                  {{ activeLine.sentenceZh }}
                </p>

                <button
                  type="button"
                  :disabled="recording"
                  @click="playHolyyLine(activeLine)"
                  class="holyy-btn px-4 py-2.5 text-xs shrink-0"
                  :class="isPlaying(`dlg-active-${activeLine.turnIndex}`) ? 'holyy-btn-ink' : 'holyy-btn-primary'"
                  :title="getTitle(`dlg-active-${activeLine.turnIndex}`, 'Holyy đọc mẫu câu này')"
                >
                  <Square v-if="isPlaying(`dlg-active-${activeLine.turnIndex}`)" class="h-3.5 w-3.5 fill-current" />
                  <Volume2 v-else class="h-4 w-4" />
                  {{ getLabel(`dlg-active-${activeLine.turnIndex}`, 'Holyy đọc mẫu') }}
                </button>
              </div>

              <p v-if="showPinyin && activeLine.pinyin" class="text-sm font-semibold text-rose-700 dark:text-amber-200">
                {{ activeLine.pinyin }}
              </p>
              <p v-if="activeLine.meaningVi" class="text-xs font-medium text-stone-700">
                Nghĩa: {{ activeLine.meaningVi }}
              </p>
              <p v-if="activeLine.situationTipVi" class="text-[11px] text-amber-900 dark:text-amber-100">
                💡 <strong>Mẹo ngữ điệu:</strong> {{ activeLine.situationTipVi }}
              </p>
            </div>
          </div>

          <!-- Step 2: Learner repeats aloud -->
          <div class="space-y-3 border-t border-stone-200 pt-4">
            <div class="flex flex-wrap items-center justify-between gap-2">
              <span class="inline-flex items-center gap-1.5 rounded-full bg-rose-100 px-3 py-1 text-xs font-extrabold text-rose-800">
                <Mic class="h-3.5 w-3.5" />
                Bước 2 · Đến lượt bạn đọc theo
              </span>
              <span v-if="hasListenedCurrent && !recording && !activeEvaluation" class="text-xs font-bold text-emerald-700 dark:text-emerald-300">
                Holyy đã đọc xong — mời bạn bấm micro đọc lại!
              </span>
            </div>

            <div class="flex flex-col items-center gap-3 rounded-2xl border border-dashed border-stone-300 bg-stone-50 p-4 text-center">
              <div class="flex flex-wrap items-center justify-center gap-3">
                <button
                  v-if="!recording"
                  type="button"
                  :disabled="evaluating"
                  @click="startLearnerRecording"
                  class="holyy-btn holyy-btn-primary px-6 py-3 text-sm"
                >
                  <Mic class="h-4 w-4" />
                  {{
                    evaluating
                      ? 'Holyy đang nghe & nhận xét...'
                      : activeEvaluation
                        ? 'Đọc lại câu này'
                        : 'Bấm để đọc theo'
                  }}
                </button>

                <button
                  v-else
                  type="button"
                  @click="stopAndEvaluate"
                  class="holyy-btn holyy-btn-ink px-6 py-3 text-sm"
                >
                  <span class="h-2.5 w-2.5 rounded-full bg-rose-500 animate-ping" />
                  Đang thu ({{ recordSeconds }}s) · Bấm dừng &amp; Holyy nhận xét
                </button>
              </div>

              <p v-if="recording && liveTranscript" class="hanzi-font text-sm font-bold text-stone-900">
                Nghe được: “{{ liveTranscript }}”
              </p>
              <p v-else-if="recording" class="text-xs text-stone-500">
                Hãy đọc rõ câu tiếng Trung ở trên rồi bấm dừng để Holyy chấm phát âm...
              </p>
              <p v-else-if="evaluating" class="inline-flex items-center gap-1.5 text-xs font-semibold text-amber-800 dark:text-amber-200">
                <Sparkles class="h-4 w-4 animate-spin" />
                Holyy đang phân tích phát âm và thanh điệu của bạn...
              </p>
            </div>

            <div v-if="micError" class="rounded-xl border border-rose-200 bg-rose-50 p-3 text-xs text-rose-800 dark:text-rose-100">
              {{ micError }}
            </div>
          </div>

          <!-- Step 3: Holyy evaluation & feedback -->
          <div
            v-if="activeEvaluation"
            class="space-y-3.5 rounded-2xl border p-4 sm:p-5"
            :class="
              activeEvaluation.score >= 85
                ? 'border-emerald-200 bg-emerald-50'
                : activeEvaluation.score >= 60
                  ? 'border-amber-200 bg-amber-50/70'
                  : 'border-rose-200 bg-rose-50/70'
            "
          >
            <div class="flex flex-wrap items-center justify-between gap-3">
              <div class="flex items-center gap-3">
                <div
                  class="rounded-2xl px-3.5 py-2 text-center shadow-2xs"
                  :class="
                    activeEvaluation.score >= 85
                      ? 'bg-emerald-600 text-white'
                      : activeEvaluation.score >= 60
                        ? 'bg-amber-500 text-white'
                        : 'bg-rose-600 text-white'
                  "
                >
                  <div class="text-xl font-extrabold">{{ activeEvaluation.score }}</div>
                  <div class="text-[10px] font-semibold opacity-90">/ 100đ</div>
                </div>
                <div>
                  <div class="flex items-center gap-1.5 text-sm font-extrabold text-stone-900">
                    <FoxLogo :size="20" />
                    <span>
                      {{
                        activeEvaluation.verdict === 'EXCELLENT'
                          ? 'Holyy khen: Đọc rất chuẩn & tự nhiên!'
                          : activeEvaluation.verdict === 'GOOD'
                            ? 'Holyy nhận xét: Khá tốt rồi!'
                            : 'Holyy nhắc nhẹ: Luyện thêm lượt nữa nhé!'
                      }}
                    </span>
                  </div>
                  <div class="text-xs text-stone-600">
                    <template v-if="activeEvaluation.recognizedZh">
                      Holyy nghe bạn đọc:
                      <strong class="hanzi-font text-sm text-stone-900">“{{ activeEvaluation.recognizedZh }}”</strong>
                    </template>
                    <template v-else>
                      Chưa nhận rõ chữ tiếng Trung trong đoạn vừa thu.
                    </template>
                  </div>
                </div>
              </div>

              <span class="rounded-full bg-white/80 px-2.5 py-1 text-[10px] font-bold text-stone-600">
                {{ activeEvaluation.evaluationEngine === 'GEMINI_AUDIO' ? 'Holyy nghe trực tiếp (AI)' : 'Phân tích giọng nói' }}
              </span>
            </div>

            <!-- Replay learner's recording -->
            <div v-if="activeAudioUrl" class="rounded-xl bg-white/80 p-2.5">
              <div class="mb-1 text-[11px] font-semibold text-stone-500">Nghe lại giọng đọc của bạn:</div>
              <audio :src="activeAudioUrl" controls class="h-8 w-full" />
            </div>

            <!-- Per-character check -->
            <div v-if="activeEvaluation.charResults.length > 0" class="flex flex-wrap gap-1.5">
              <span
                v-for="(cRes, cIdx) in activeEvaluation.charResults"
                :key="`${cRes.charValue}-${cIdx}`"
                :title="cRes.tipVi"
                class="inline-flex items-center gap-1 rounded-lg border px-2 py-1 text-xs font-bold"
                :class="
                  cRes.status === 'CORRECT'
                    ? 'border-emerald-300 bg-emerald-100 text-emerald-900'
                    : cRes.status === 'NEAR'
                      ? 'border-amber-300 bg-amber-100 text-amber-900'
                      : 'border-rose-300 bg-rose-100 text-rose-900'
                "
              >
                <span class="hanzi-font text-base">{{ cRes.charValue }}</span>
                <span class="text-[10px]">
                  {{ cRes.status === 'CORRECT' ? '✓' : cRes.status === 'NEAR' ? '~' : '✕' }}
                </span>
              </span>
            </div>

            <!-- Detailed Vietnamese coaching from Holyy -->
            <div class="space-y-1.5 rounded-xl bg-white/80 p-3.5 text-xs leading-relaxed text-stone-700">
              <p><strong>Phát âm &amp; thanh điệu:</strong> {{ activeEvaluation.pronunciationNoteVi }}</p>
              <p><strong>Ngữ điệu &amp; nhịp câu:</strong> {{ activeEvaluation.intonationNoteVi }}</p>
              <p class="text-rose-700 dark:text-amber-200">
                <strong>Lời khuyên của Holyy:</strong> {{ activeEvaluation.encouragementVi }}
              </p>
            </div>

            <div class="flex flex-wrap items-center justify-end gap-2 pt-1">
              <button
                type="button"
                @click="goToNextLine"
                class="holyy-btn holyy-btn-primary px-5 py-2.5 text-xs"
              >
                {{ currentIndex + 1 >= lines.length ? 'Hoàn thành hội thoại' : 'Sang câu tiếp theo' }}
                <ArrowRight class="h-3.5 w-3.5" />
              </button>
            </div>
          </div>
        </section>
      </template>
    </template>
  </div>
</template>
