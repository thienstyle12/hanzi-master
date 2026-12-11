<script setup lang="ts">
import {
  ArrowLeftRight,
  BookOpen,
  Camera,
  Check,
  Copy,
  FileAudio,
  History,
  ImagePlus,
  Languages,
  Loader2,
  Mic,
  MicOff,
  PenTool,
  Sparkles,
  Square,
  Trash2,
  Type,
  Volume2,
  X,
} from 'lucide-vue-next'
import { computed, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import type { HanziCharacter } from '../api/curriculum'
import {
  translationApi,
  type TranslationDirection,
  type TranslationResult,
  type TranslationStatus,
} from '../api/translation'
import FoxLogo from '../components/FoxLogo.vue'
import HanziStrokeModal from '../components/HanziStrokeModal.vue'
import { useHolyySpeech } from '../utils/speech'

interface BrowserSpeechRecognitionAlternative {
  transcript: string
}

interface BrowserSpeechRecognitionResult {
  readonly isFinal: boolean
  0: BrowserSpeechRecognitionAlternative
}

interface BrowserSpeechRecognitionEvent {
  results: ArrayLike<BrowserSpeechRecognitionResult>
}

interface BrowserSpeechRecognition {
  lang: string
  interimResults: boolean
  continuous: boolean
  onresult: ((event: BrowserSpeechRecognitionEvent) => void) | null
  onerror: ((event: { error: string }) => void) | null
  onend: (() => void) | null
  start: () => void
  stop: () => void
}

type SpeechRecognitionCtor = new () => BrowserSpeechRecognition

interface HistoryEntry {
  id: string
  createdAt: string
  result: TranslationResult
}

const HISTORY_STORAGE_KEY = 'holyy_translate_history_v1'

const QUICK_SAMPLES = [
  '今天天气非常好，我想去超市买水果。',
  '请问，去北京的火车几点开？',
  'Xin chào, cái cốc này bao nhiêu tiền?',
  'Cảm ơn sự giúp đỡ của bạn, chúc ngủ ngon!',
]

const mode = ref<'text' | 'image' | 'voice'>('text')
const direction = ref<TranslationDirection>('AUTO')
const status = ref<TranslationStatus | null>(null)
const translating = ref(false)
const error = ref<string | null>(null)
const result = ref<TranslationResult | null>(null)
const copiedKey = ref<string | null>(null)
const modalChar = ref<HanziCharacter | null>(null)

// Text mode state
const textInput = ref('')
const dictating = ref(false)
const dictationLang = ref<'zh-CN' | 'vi-VN'>('zh-CN')
let recognition: BrowserSpeechRecognition | null = null

// Image mode state
const selectedImageFile = ref<File | null>(null)
const imagePreviewUrl = ref<string | null>(null)
const dragOverImage = ref(false)
const imageInputRef = ref<HTMLInputElement | null>(null)
const cameraInputRef = ref<HTMLInputElement | null>(null)

// Voice mode state
const recording = ref(false)
const recordSeconds = ref(0)
const recordedAudioBlob = ref<Blob | null>(null)
const recordedFilename = ref('voice-recording.webm')
const audioPreviewUrl = ref<string | null>(null)
const audioFileInputRef = ref<HTMLInputElement | null>(null)
let mediaRecorder: MediaRecorder | null = null
let activeStream: MediaStream | null = null
let audioChunks: Blob[] = []
let recordTimer: number | null = null

// History state
const history = ref<HistoryEntry[]>(loadHistory())

const speechRecognitionSupported = computed(() => {
  if (typeof window === 'undefined') return false
  const win = window as unknown as {
    SpeechRecognition?: SpeechRecognitionCtor
    webkitSpeechRecognition?: SpeechRecognitionCtor
  }
  return Boolean(win.SpeechRecognition || win.webkitSpeechRecognition)
})

const mediaRecorderSupported = computed(
  () => typeof window !== 'undefined' && typeof MediaRecorder !== 'undefined' && Boolean(navigator.mediaDevices?.getUserMedia),
)

const formattedTimer = computed(() => {
  const mins = Math.floor(recordSeconds.value / 60)
  const secs = recordSeconds.value % 60
  return `${String(mins).padStart(2, '0')}:${String(secs).padStart(2, '0')}`
})

function loadHistory(): HistoryEntry[] {
  try {
    const raw = localStorage.getItem(HISTORY_STORAGE_KEY)
    if (!raw) return []
    const parsed = JSON.parse(raw)
    return Array.isArray(parsed) ? (parsed as HistoryEntry[]) : []
  } catch {
    return []
  }
}

function pushHistory(entryResult: TranslationResult) {
  if (!entryResult.sourceText && !entryResult.translatedText) return
  const next: HistoryEntry = {
    id: `${Date.now()}-${Math.random().toString(36).slice(2, 6)}`,
    createdAt: new Date().toISOString(),
    result: entryResult,
  }
  history.value = [next, ...history.value.filter((h) => h.result.sourceText !== entryResult.sourceText)].slice(0, 15)
  try {
    localStorage.setItem(HISTORY_STORAGE_KEY, JSON.stringify(history.value))
  } catch {
    // ignore storage limits
  }
}

function clearHistory() {
  history.value = []
  try {
    localStorage.removeItem(HISTORY_STORAGE_KEY)
  } catch {
    // ignore
  }
}

function swapDirection() {
  if (direction.value === 'ZH_TO_VI') {
    direction.value = 'VI_TO_ZH'
  } else {
    direction.value = 'ZH_TO_VI'
  }
}

function formatLangLabel(code: string) {
  if (code === 'zh') return 'Tiếng Trung'
  if (code === 'vi') return 'Tiếng Việt'
  return code.toUpperCase()
}

function formatEngineBadge(engine: string) {
  switch (engine) {
    case 'GEMINI_AI':
      return 'Gemini AI'
    case 'GEMINI_VISION':
      return 'Gemini Vision OCR'
    case 'GEMINI_AUDIO':
      return 'Gemini Speech AI'
    case 'LOCAL_DICTIONARY':
      return 'Từ điển cục bộ'
    case 'AI_UNAVAILABLE':
      return 'Cần GEMINI_API_KEY'
    default:
      return engine
  }
}

const { toggleSpeak, stopSpeech, isPlaying, getLabel, getTitle } = useHolyySpeech()

function speakText(key: string, text: string, langCode: string, rate = 0.9) {
  toggleSpeak(key, text, {
    lang: langCode === 'zh' ? 'zh-CN' : 'vi-VN',
    rate,
  })
}

async function copyText(text: string, key: string) {
  if (!text || typeof navigator === 'undefined' || !navigator.clipboard) return
  try {
    await navigator.clipboard.writeText(text)
    copiedKey.value = key
    setTimeout(() => {
      if (copiedKey.value === key) copiedKey.value = null
    }, 1800)
  } catch {
    // ignore clipboard block
  }
}

function openStrokeModal(hanziStr: string, pinyin: string, meaningVi: string) {
  const firstHanzi = Array.from(hanziStr).find((c) => /\p{Script=Han}/u.test(c))
  if (!firstHanzi) return
  modalChar.value = {
    charValue: firstHanzi,
    pinyinDefault: pinyin,
    radical: null,
    strokeCount: null,
    decomposition: null,
    meaningVi: `${hanziStr}: ${meaningVi}`,
    mnemonicVi: null,
    confusableChars: [],
  }
}

// =========================================================================
// Mode 1: Text & Live Dictation
// =========================================================================

async function submitTextTranslate() {
  if (!textInput.value.trim()) {
    error.value = 'Vui lòng nhập từ hoặc câu cần dịch.'
    return
  }
  error.value = null
  translating.value = true
  try {
    const res = await translationApi.translateText(textInput.value.trim(), direction.value)
    result.value = res
    pushHistory(res)
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Không thể dịch nội dung lúc này.'
  } finally {
    translating.value = false
  }
}

function useQuickSample(sample: string) {
  textInput.value = sample
  mode.value = 'text'
  submitTextTranslate()
}

function toggleDictation() {
  if (dictating.value && recognition) {
    recognition.stop()
    dictating.value = false
    return
  }

  const win = window as unknown as {
    SpeechRecognition?: SpeechRecognitionCtor
    webkitSpeechRecognition?: SpeechRecognitionCtor
  }
  const Ctor = win.SpeechRecognition || win.webkitSpeechRecognition
  if (!Ctor) {
    error.value = 'Trình duyệt của bạn chưa hỗ trợ nhận diện giọng nói trực tiếp. Hãy chuyển sang tab Giọng nói / Ghi âm.'
    return
  }

  error.value = null
  recognition = new Ctor()
  recognition.lang = dictationLang.value
  recognition.interimResults = true
  recognition.continuous = false

  recognition.onresult = (event) => {
    let combined = ''
    for (let i = 0; i < event.results.length; i++) {
      combined += event.results[i][0].transcript
    }
    textInput.value = combined.trim()
  }

  recognition.onerror = (ev) => {
    dictating.value = false
    if (ev.error === 'not-allowed') {
      error.value = 'Bạn chưa cấp quyền micro cho trình duyệt.'
    } else {
      error.value = `Không nhận diện được giọng nói (${ev.error}).`
    }
  }

  recognition.onend = () => {
    dictating.value = false
  }

  dictating.value = true
  recognition.start()
}

// =========================================================================
// Mode 2: Image / Camera / Clipboard Paste
// =========================================================================

function setSelectedImage(file: File | null) {
  if (imagePreviewUrl.value) {
    URL.revokeObjectURL(imagePreviewUrl.value)
    imagePreviewUrl.value = null
  }
  selectedImageFile.value = file
  error.value = null
  if (file) {
    imagePreviewUrl.value = URL.createObjectURL(file)
  }
}

function onImageFileChange(event: Event) {
  const input = event.target as HTMLInputElement
  const file = input.files?.[0] ?? null
  if (file) setSelectedImage(file)
  input.value = ''
}

function onImageDrop(event: DragEvent) {
  dragOverImage.value = false
  const file = event.dataTransfer?.files?.[0] ?? null
  if (file && file.type.startsWith('image/')) {
    setSelectedImage(file)
  } else {
    error.value = 'Vui lòng kéo thả một file ảnh (JPG, PNG, WebP).'
  }
}

function handlePaste(event: ClipboardEvent) {
  const items = event.clipboardData?.items
  if (!items) return
  for (let i = 0; i < items.length; i++) {
    if (items[i].type.startsWith('image/')) {
      const file = items[i].getAsFile()
      if (file) {
        mode.value = 'image'
        setSelectedImage(file)
        break
      }
    }
  }
}

async function submitImageTranslate() {
  if (!selectedImageFile.value) {
    error.value = 'Vui lòng chọn, chụp hoặc dán một bức ảnh trước khi dịch.'
    return
  }
  error.value = null
  translating.value = true
  try {
    const res = await translationApi.translateImage(selectedImageFile.value, direction.value)
    result.value = res
    pushHistory(res)
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Không thể xử lý dịch ảnh lúc này.'
  } finally {
    translating.value = false
  }
}

// =========================================================================
// Mode 3: Voice Recording & Audio File Upload
// =========================================================================

function clearRecordedAudio() {
  if (audioPreviewUrl.value) {
    URL.revokeObjectURL(audioPreviewUrl.value)
    audioPreviewUrl.value = null
  }
  recordedAudioBlob.value = null
  recordSeconds.value = 0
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

function stopStreamTracks() {
  if (activeStream) {
    activeStream.getTracks().forEach((t) => t.stop())
    activeStream = null
  }
}

async function startRecording() {
  if (!mediaRecorderSupported.value) {
    error.value = 'Trình duyệt của bạn không hỗ trợ ghi âm trực tiếp. Hãy tải file âm thanh lên.'
    return
  }
  error.value = null
  clearRecordedAudio()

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

    mediaRecorder.onstop = () => {
      stopStreamTracks()
      if (recordTimer !== null) {
        clearInterval(recordTimer)
        recordTimer = null
      }
      const actualMime = mediaRecorder?.mimeType || mimeType || 'audio/webm'
      const blob = new Blob(audioChunks, { type: actualMime })
      const ext = actualMime.includes('mp4') ? 'm4a' : actualMime.includes('ogg') ? 'ogg' : 'webm'
      recordedAudioBlob.value = blob
      recordedFilename.value = `holyy-voice.${ext}`
      audioPreviewUrl.value = URL.createObjectURL(blob)
      recording.value = false
      if (blob.size > 0) {
        submitVoiceTranslate()
      }
    }

    recording.value = true
    recordSeconds.value = 0
    recordTimer = window.setInterval(() => {
      recordSeconds.value++
      if (recordSeconds.value >= 45) {
        stopRecording()
      }
    }, 1000)

    mediaRecorder.start()
  } catch {
    stopStreamTracks()
    recording.value = false
    error.value = 'Không thể truy cập micro. Hãy cấp quyền micro trong trình duyệt hoặc tải file âm thanh.'
  }
}

function stopRecording() {
  if (mediaRecorder && mediaRecorder.state !== 'inactive') {
    mediaRecorder.stop()
  } else {
    recording.value = false
    stopStreamTracks()
  }
}

function onAudioFileChange(event: Event) {
  const input = event.target as HTMLInputElement
  const file = input.files?.[0] ?? null
  input.value = ''
  if (!file) return
  clearRecordedAudio()
  recordedAudioBlob.value = file
  recordedFilename.value = file.name
  audioPreviewUrl.value = URL.createObjectURL(file)
}

async function submitVoiceTranslate() {
  if (!recordedAudioBlob.value || recordedAudioBlob.value.size === 0) {
    error.value = 'Chưa có đoạn ghi âm hoặc file âm thanh nào.'
    return
  }
  error.value = null
  translating.value = true
  try {
    const res = await translationApi.translateVoice(
      recordedAudioBlob.value,
      recordedFilename.value,
      direction.value,
    )
    result.value = res
    pushHistory(res)
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Không thể dịch giọng nói lúc này.'
  } finally {
    translating.value = false
  }
}

onMounted(async () => {
  window.addEventListener('paste', handlePaste)
  try {
    status.value = await translationApi.getStatus()
  } catch {
    status.value = null
  }
})

watch(mode, stopSpeech)
watch(result, stopSpeech)

onBeforeUnmount(() => {
  window.removeEventListener('paste', handlePaste)
  if (recognition) {
    recognition.stop()
  }
  stopRecording()
  if (recordTimer !== null) {
    clearInterval(recordTimer)
  }
  if (imagePreviewUrl.value) URL.revokeObjectURL(imagePreviewUrl.value)
  if (audioPreviewUrl.value) URL.revokeObjectURL(audioPreviewUrl.value)
  stopSpeech()
})
</script>

<template>
  <div class="space-y-6">
    <!-- Holyy Hero Header -->
    <section class="holyy-hero rounded-3xl p-6 sm:p-7 shadow-sm">
      <div
        class="pointer-events-none absolute -right-4 -bottom-10 font-brush text-[160px] leading-none text-white/5 select-none"
        aria-hidden="true"
      >
        译
      </div>
      <div class="relative z-10 flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
        <div class="flex items-start gap-4">
          <div class="hidden sm:flex shrink-0 rounded-2xl bg-white/10 p-2.5 ring-1 ring-white/20">
            <FoxLogo :size="56" class="holyy-float" />
          </div>
          <div>
            <div class="inline-flex items-center gap-1.5 rounded-full bg-white/15 px-3 py-1 text-xs font-bold text-amber-200 ring-1 ring-white/15">
              <Languages class="h-3.5 w-3.5 text-amber-300" />
              Phòng dịch đa phương thức · Trung ↔ Việt
            </div>
            <h1 class="mt-2 text-2xl font-extrabold tracking-tight text-white sm:text-3xl">
              Trợ lý Dịch thuật Holyy AI
            </h1>
            <p class="mt-1 text-xs leading-relaxed text-amber-50/90 sm:text-sm">
              Dịch nhanh văn bản, ảnh chụp sách vở / biển hiệu và giọng nói — kèm Pinyin đầy đủ, phân tích từ vựng và bấm tra thứ tự nét ngay lập tức.
            </p>
          </div>
        </div>

        <div class="shrink-0">
          <span
            class="inline-flex items-center gap-1.5 rounded-xl px-3.5 py-2 text-xs font-bold ring-1"
            :class="
              status?.aiEnabled
                ? 'bg-emerald-400/20 text-emerald-100 ring-emerald-300/35'
                : 'bg-amber-400/20 text-amber-100 ring-amber-300/35'
            "
          >
            <Sparkles class="h-3.5 w-3.5" />
            {{
              status?.aiEnabled
                ? `Gemini AI sẵn sàng (${status.model})`
                : 'Từ điển HSK 1 cục bộ (chưa gắn GEMINI_API_KEY)'
            }}
          </span>
        </div>
      </div>
    </section>

    <!-- Controls: Mode Tabs + Direction Selector -->
    <section class="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
      <div class="holyy-tab-bar">
        <button
          type="button"
          @click="mode = 'text'; error = null"
          class="holyy-tab text-xs"
          :class="{ 'holyy-tab--active': mode === 'text' }"
        >
          <Type class="h-4 w-4" />
          Văn bản
        </button>
        <button
          type="button"
          @click="mode = 'image'; error = null"
          class="holyy-tab text-xs"
          :class="{ 'holyy-tab--active': mode === 'image' }"
        >
          <Camera class="h-4 w-4" />
          Hình ảnh / Camera
        </button>
        <button
          type="button"
          @click="mode = 'voice'; error = null"
          class="holyy-tab text-xs"
          :class="{ 'holyy-tab--active': mode === 'voice' }"
        >
          <Mic class="h-4 w-4" />
          Giọng nói / Ghi âm
        </button>
      </div>

      <div class="holyy-tab-bar">
        <button
          type="button"
          @click="direction = 'AUTO'"
          class="holyy-tab px-3 py-1.5 text-xs"
          :class="{ 'holyy-tab--active': direction === 'AUTO' }"
        >
          Tự động
        </button>
        <button
          type="button"
          @click="direction = 'ZH_TO_VI'"
          class="holyy-tab px-3 py-1.5 text-xs"
          :class="{ 'holyy-tab--active': direction === 'ZH_TO_VI' }"
        >
          Trung → Việt
        </button>
        <button
          type="button"
          @click="direction = 'VI_TO_ZH'"
          class="holyy-tab px-3 py-1.5 text-xs"
          :class="{ 'holyy-tab--active': direction === 'VI_TO_ZH' }"
        >
          Việt → Trung
        </button>
        <button
          type="button"
          @click="swapDirection"
          class="holyy-btn-icon p-1.5"
          title="Đảo chiều Trung ↔ Việt"
        >
          <ArrowLeftRight class="h-3.5 w-3.5" />
        </button>
      </div>
    </section>

    <!-- Main Workspace Grid -->
    <div class="grid gap-6 lg:grid-cols-12">
      <!-- Left Column: Input Panel -->
      <div class="lg:col-span-6 space-y-4">
        <!-- TAB 1: TEXT -->
        <section v-if="mode === 'text'" class="holyy-card rounded-3xl p-5 space-y-4">
          <div class="flex items-center justify-between gap-2">
            <h2 class="text-sm font-bold text-stone-900">Nhập chữ Trung hoặc tiếng Việt</h2>
            <div class="flex items-center gap-1.5">
              <template v-if="speechRecognitionSupported">
                <select
                  v-model="dictationLang"
                  class="rounded-lg border border-stone-200 bg-white px-2 py-1 text-[11px] font-semibold text-stone-700"
                  title="Ngôn ngữ đọc chính tả"
                >
                  <option value="zh-CN">Nói tiếng Trung</option>
                  <option value="vi-VN">Nói tiếng Việt</option>
                </select>
                <button
                  type="button"
                  @click="toggleDictation"
                  class="holyy-btn px-2.5 py-1 text-[11px]"
                  :class="dictating ? 'holyy-btn-seal animate-pulse' : 'holyy-btn-soft'"
                >
                  <MicOff v-if="dictating" class="h-3.5 w-3.5" />
                  <Mic v-else class="h-3.5 w-3.5" />
                  {{ dictating ? 'Dừng nói' : 'Đọc vào ô' }}
                </button>
              </template>
              <button
                v-if="textInput"
                type="button"
                @click="textInput = ''"
                class="holyy-btn-icon p-1.5"
                title="Xóa nội dung"
              >
                <X class="h-4 w-4" />
              </button>
            </div>
          </div>

          <textarea
            v-model="textInput"
            rows="6"
            maxlength="3000"
            @keydown.ctrl.enter.prevent="submitTextTranslate"
            placeholder="Nhập câu tiếng Trung (ví dụ: 你好，今天天气怎么样？) hoặc tiếng Việt... (Ctrl+Enter để dịch nhanh)"
            class="hanzi-font w-full rounded-2xl border border-stone-200 bg-white p-4 text-base leading-relaxed text-stone-900 outline-none transition focus:border-rose-500 focus:ring-2 focus:ring-rose-200"
          />

          <div class="flex flex-wrap items-center justify-between gap-2">
            <span class="text-[11px] text-stone-400">{{ textInput.length }} / 3000 ký tự</span>
            <button
              type="button"
              :disabled="translating || !textInput.trim()"
              @click="submitTextTranslate"
              class="holyy-btn holyy-btn-primary px-5 py-2.5 text-xs"
            >
              <Loader2 v-if="translating" class="h-4 w-4 animate-spin" />
              <Languages v-else class="h-4 w-4" />
              {{ translating ? 'Đang dịch...' : 'Dịch ngay' }}
            </button>
          </div>

          <div class="border-t border-stone-100 pt-3 space-y-2">
            <div class="text-[11px] font-semibold uppercase tracking-wider text-stone-400">
              Thử nhanh mẫu câu
            </div>
            <div class="flex flex-wrap gap-2">
              <button
                v-for="sample in QUICK_SAMPLES"
                :key="sample"
                type="button"
                @click="useQuickSample(sample)"
                class="holyy-chip hanzi-font rounded-full px-3 py-1 text-[11px]"
              >
                {{ sample }}
              </button>
            </div>
          </div>
        </section>

        <!-- TAB 2: IMAGE / CAMERA -->
        <section v-else-if="mode === 'image'" class="holyy-card rounded-3xl p-5 space-y-4">
          <div class="flex items-center justify-between">
            <h2 class="text-sm font-bold text-stone-900">Dịch chữ từ hình ảnh / Camera</h2>
            <span class="text-[11px] text-stone-500">Hỗ trợ Ctrl+V dán ảnh</span>
          </div>

          <div
            @dragover.prevent="dragOverImage = true"
            @dragleave.prevent="dragOverImage = false"
            @drop.prevent="onImageDrop"
            class="relative flex min-h-52 flex-col items-center justify-center rounded-2xl border-2 border-dashed p-5 text-center transition"
            :class="
              dragOverImage
                ? 'border-rose-500 bg-rose-50/70'
                : 'border-stone-300 bg-stone-50/60 hover:border-rose-300'
            "
          >
            <template v-if="imagePreviewUrl">
              <img
                :src="imagePreviewUrl"
                alt="Ảnh xem trước cần dịch"
                class="max-h-64 rounded-xl object-contain shadow-xs"
              />
              <button
                type="button"
                @click="setSelectedImage(null)"
                class="holyy-btn holyy-btn-secondary mt-3 px-3 py-1.5 text-xs"
              >
                <X class="h-3.5 w-3.5" />
                Chọn ảnh khác
              </button>
            </template>

            <template v-else>
              <div class="flex h-12 w-12 items-center justify-center rounded-2xl bg-rose-100 text-rose-600">
                <ImagePlus class="h-6 w-6" />
              </div>
              <p class="mt-3 text-sm font-bold text-stone-800">
                Kéo thả ảnh vào đây, dán từ clipboard hoặc chọn file
              </p>
              <p class="mt-1 text-xs text-stone-500">
                Chụp biển hiệu, thực đơn, sách giáo khoa hoặc chữ viết tay (tối đa 8MB).
              </p>
              <div class="mt-4 flex flex-wrap justify-center gap-2.5">
                <button
                  type="button"
                  @click="imageInputRef?.click()"
                  class="holyy-btn holyy-btn-ink px-4 py-2 text-xs"
                >
                  <ImagePlus class="h-3.5 w-3.5 text-amber-300" />
                  Chọn ảnh
                </button>
                <button
                  type="button"
                  @click="cameraInputRef?.click()"
                  class="holyy-btn holyy-btn-soft px-4 py-2 text-xs"
                >
                  <Camera class="h-3.5 w-3.5" />
                  Chụp camera
                </button>
              </div>
            </template>

            <input
              ref="imageInputRef"
              type="file"
              accept="image/jpeg,image/png,image/webp,image/gif"
              class="hidden"
              @change="onImageFileChange"
            />
            <input
              ref="cameraInputRef"
              type="file"
              accept="image/*"
              capture="environment"
              class="hidden"
              @change="onImageFileChange"
            />
          </div>

          <button
            type="button"
            :disabled="translating || !selectedImageFile"
            @click="submitImageTranslate"
            class="holyy-btn holyy-btn-primary w-full px-5 py-3 text-xs"
          >
            <Loader2 v-if="translating" class="h-4 w-4 animate-spin" />
            <Sparkles v-else class="h-4 w-4" />
            {{ translating ? 'AI đang quét & dịch ảnh...' : 'Quét chữ & Dịch ảnh bằng AI' }}
          </button>
        </section>

        <!-- TAB 3: VOICE / RECORDING -->
        <section v-else class="holyy-card rounded-3xl p-5 space-y-4">
          <div class="flex items-center justify-between">
            <h2 class="text-sm font-bold text-stone-900">Dịch giọng nói &amp; File âm thanh</h2>
            <span class="text-[11px] text-stone-500">Tối đa 45s ghi âm / 10MB</span>
          </div>

          <div class="flex flex-col items-center justify-center rounded-2xl border border-stone-200 bg-gradient-to-b from-stone-50 to-white p-6 text-center space-y-4">
            <button
              type="button"
              @click="recording ? stopRecording() : startRecording()"
              class="relative flex h-20 w-20 items-center justify-center rounded-full text-white shadow-md transition cursor-pointer"
              :class="
                recording
                  ? 'bg-rose-600 ring-8 ring-rose-200 animate-pulse'
                  : 'bg-gradient-to-br from-rose-500 to-rose-700 hover:scale-105'
              "
            >
              <Square v-if="recording" class="h-7 w-7 fill-current" />
              <Mic v-else class="h-8 w-8" />
            </button>

            <div>
              <div class="text-sm font-extrabold text-stone-900">
                {{
                  recording
                    ? `Đang ghi âm... ${formattedTimer}`
                    : 'Bấm micro để nói tiếng Trung hoặc tiếng Việt'
                }}
              </div>
              <p class="mt-1 text-xs text-stone-500">
                {{
                  recording
                    ? 'Nói xong hãy bấm nút đỏ để dừng — hệ thống sẽ tự động dịch ngay.'
                    : 'Phù hợp luyện nghe – nói câu giao tiếp ngoài đời thực.'
                }}
              </p>
            </div>

            <div class="flex flex-wrap justify-center gap-2 pt-1">
              <button
                type="button"
                @click="audioFileInputRef?.click()"
                class="holyy-btn holyy-btn-secondary px-3.5 py-2 text-xs"
              >
                <FileAudio class="h-4 w-4 text-amber-600" />
                Tải file âm thanh (.mp3, .wav, .m4a, .webm)
              </button>
              <input
                ref="audioFileInputRef"
                type="file"
                accept="audio/*"
                class="hidden"
                @change="onAudioFileChange"
              />
            </div>
          </div>

          <div
            v-if="audioPreviewUrl"
            class="rounded-2xl border border-stone-200 bg-stone-50 p-3.5 space-y-3"
          >
            <div class="flex items-center justify-between text-xs font-semibold text-stone-700">
              <span>Bản thu: {{ recordedFilename }}</span>
              <button
                type="button"
                @click="clearRecordedAudio"
                class="holyy-btn holyy-btn-ghost px-2.5 py-1 text-[11px]"
              >
                Xóa
              </button>
            </div>
            <audio :src="audioPreviewUrl" controls class="w-full h-9" />
            <button
              type="button"
              :disabled="translating"
              @click="submitVoiceTranslate"
              class="holyy-btn holyy-btn-primary w-full px-4 py-2.5 text-xs"
            >
              <Loader2 v-if="translating" class="h-4 w-4 animate-spin" />
              <Languages v-else class="h-4 w-4" />
              {{ translating ? 'AI đang nghe & dịch...' : 'Dịch lại đoạn âm thanh này' }}
            </button>
          </div>
        </section>

        <!-- Error Box -->
        <div
          v-if="error"
          class="rounded-2xl border border-rose-200 bg-rose-50 px-4 py-3 text-xs font-medium text-rose-800"
        >
          {{ error }}
        </div>
      </div>

      <!-- Right Column: Translation Result -->
      <div class="lg:col-span-6 space-y-4">
        <div
          v-if="translating"
          class="holyy-card flex min-h-64 flex-col items-center justify-center rounded-3xl p-8 text-center"
        >
          <Loader2 class="h-8 w-8 animate-spin text-rose-600" />
          <p class="mt-3 text-sm font-bold text-stone-800">Holyy đang phân tích &amp; dịch...</p>
          <p class="mt-1 text-xs text-stone-500">Đang tạo bản dịch, Pinyin có dấu thanh và phân tích từ vựng.</p>
        </div>

        <section v-else-if="result" class="holyy-card rounded-3xl p-5 sm:p-6 space-y-5">
          <!-- Badges -->
          <div class="flex flex-wrap items-center justify-between gap-2 border-b border-stone-100 pb-3">
            <div class="flex items-center gap-2 text-xs font-bold">
              <span class="rounded-lg bg-stone-900 px-2.5 py-1 text-amber-200">
                {{ formatLangLabel(result.sourceLang) }} → {{ formatLangLabel(result.targetLang) }}
              </span>
              <span class="rounded-full bg-rose-50 px-2.5 py-1 text-[11px] font-semibold text-rose-700">
                {{ formatEngineBadge(result.engine) }}
              </span>
            </div>
          </div>

          <!-- Recognized Source (especially helpful for Image / Voice) -->
          <div v-if="result.sourceText" class="rounded-2xl border border-stone-200/80 bg-stone-50/70 p-3.5">
            <div class="flex items-center justify-between gap-2 text-[11px] font-bold uppercase tracking-wider text-stone-400">
              <span>{{ result.mode === 'TEXT' ? 'Văn bản gốc' : 'Nội dung nhận diện được' }}</span>
              <div class="flex items-center gap-1.5">
                <button
                  type="button"
                  @click="speakText('tr-source', result.sourceText, result.sourceLang, 0.9)"
                  class="p-1.5"
                  :class="isPlaying('tr-source') ? 'holyy-btn-icon-soft' : 'holyy-btn-icon'"
                  :title="getTitle('tr-source', 'Nghe bản gốc')"
                >
                  <Square v-if="isPlaying('tr-source')" class="h-3.5 w-3.5 fill-current" />
                  <Volume2 v-else class="h-3.5 w-3.5" />
                </button>
                <button
                  type="button"
                  @click="copyText(result.sourceText, 'source')"
                  class="holyy-btn-icon p-1.5"
                  title="Sao chép bản gốc"
                >
                  <Check v-if="copiedKey === 'source'" class="h-3.5 w-3.5 text-emerald-600" />
                  <Copy v-else class="h-3.5 w-3.5" />
                </button>
              </div>
            </div>
            <p class="mt-1.5 hanzi-font text-base font-semibold text-stone-800 whitespace-pre-wrap">
              {{ result.sourceText }}
            </p>
          </div>

          <!-- Main Translation -->
          <div v-if="result.translatedText" class="space-y-2">
            <div class="text-[11px] font-bold uppercase tracking-wider text-rose-600">Bản dịch</div>
            <div class="hanzi-font text-2xl font-extrabold leading-relaxed text-stone-950 whitespace-pre-wrap">
              {{ result.translatedText }}
            </div>
            <div v-if="result.pinyin" class="text-sm font-semibold text-rose-700">
              {{ result.pinyin }}
            </div>

            <div class="flex flex-wrap items-center gap-2.5 pt-2">
              <button
                type="button"
                @click="speakText('tr-target-normal', result.targetLang === 'zh' ? result.translatedText : result.sourceText, 'zh', 0.9)"
                class="holyy-btn px-3.5 py-1.5 text-xs"
                :class="isPlaying('tr-target-normal') ? 'holyy-btn-ink' : 'holyy-btn-soft'"
                :title="getTitle('tr-target-normal', 'Nghe chuẩn')"
              >
                <Square v-if="isPlaying('tr-target-normal')" class="h-3.5 w-3.5 fill-current" />
                <Volume2 v-else class="h-3.5 w-3.5" />
                {{ getLabel('tr-target-normal', 'Nghe chuẩn') }}
              </button>
              <button
                type="button"
                @click="speakText('tr-target-slow', result.targetLang === 'zh' ? result.translatedText : result.sourceText, 'zh', 0.65)"
                class="holyy-btn px-3.5 py-1.5 text-xs"
                :class="isPlaying('tr-target-slow') ? 'holyy-btn-ink' : 'holyy-btn-amber'"
                :title="getTitle('tr-target-slow', 'Nghe chậm (0.65x)')"
              >
                <Square v-if="isPlaying('tr-target-slow')" class="h-3.5 w-3.5 fill-current" />
                <Volume2 v-else class="h-3.5 w-3.5" />
                {{ getLabel('tr-target-slow', 'Nghe chậm (0.65x)') }}
              </button>
              <button
                type="button"
                @click="copyText(result.translatedText, 'target')"
                class="holyy-btn holyy-btn-secondary px-3.5 py-1.5 text-xs"
              >
                <Check v-if="copiedKey === 'target'" class="h-3.5 w-3.5 text-emerald-600" />
                <Copy v-else class="h-3.5 w-3.5" />
                {{ copiedKey === 'target' ? 'Đã chép' : 'Sao chép' }}
              </button>
            </div>
          </div>

          <!-- Grammar / Context Note -->
          <div
            v-if="result.grammarNoteVi"
            class="rounded-2xl border border-amber-200 bg-amber-50/80 px-4 py-3 text-xs leading-relaxed text-amber-950"
          >
            <strong>Ghi chú từ Holyy:</strong> {{ result.grammarNoteVi }}
          </div>

          <!-- Vocab Breakdown with Hanzi Stroke Order Modal -->
          <div v-if="result.vocabBreakdown?.length" class="space-y-2.5">
            <div class="flex items-center justify-between">
              <h3 class="inline-flex items-center gap-1.5 text-xs font-bold uppercase tracking-wider text-stone-500">
                <BookOpen class="h-3.5 w-3.5 text-rose-600" />
                Phân tích từ vựng trọng tâm
              </h3>
              <span class="text-[11px] text-stone-400">Bấm vào từ để xem nét viết</span>
            </div>

            <div class="grid gap-2 sm:grid-cols-2">
              <div
                v-for="(item, idx) in result.vocabBreakdown"
                :key="idx"
                class="flex flex-col justify-between rounded-xl border border-stone-200 bg-white p-3 transition hover:border-rose-300"
              >
                <div class="flex items-start justify-between gap-2">
                  <div>
                    <div class="flex items-baseline gap-2">
                      <span class="hanzi-font text-lg font-extrabold text-stone-900">
                        {{ item.hanzi }}
                      </span>
                      <span class="text-xs font-semibold text-rose-700">{{ item.pinyin }}</span>
                    </div>
                    <div class="mt-0.5 text-xs font-medium text-stone-800">{{ item.meaningVi }}</div>
                    <div v-if="item.noteVi" class="mt-1 text-[11px] text-stone-500">
                      {{ item.noteVi }}
                    </div>
                  </div>
                  <div class="flex shrink-0 items-center gap-1.5">
                    <button
                      type="button"
                      @click="speakText(`tr-vocab-${idx}`, item.hanzi, 'zh', 0.85)"
                      class="p-1.5"
                      :class="isPlaying(`tr-vocab-${idx}`) ? 'holyy-btn-icon-soft' : 'holyy-btn-icon'"
                      :title="getTitle(`tr-vocab-${idx}`, 'Nghe từ này')"
                    >
                      <Square v-if="isPlaying(`tr-vocab-${idx}`)" class="h-3.5 w-3.5 fill-current" />
                      <Volume2 v-else class="h-3.5 w-3.5" />
                    </button>
                    <button
                      type="button"
                      @click="openStrokeModal(item.hanzi, item.pinyin, item.meaningVi)"
                      class="holyy-btn-icon-soft p-1.5"
                      title="Xem thứ tự nét & Tập viết"
                    >
                      <PenTool class="h-3.5 w-3.5" />
                    </button>
                  </div>
                </div>
              </div>
            </div>
          </div>

          <!-- Alternatives -->
          <div v-if="result.alternatives?.length" class="space-y-1.5 border-t border-stone-100 pt-3">
            <div class="text-[11px] font-bold uppercase tracking-wider text-stone-400">
              Cách diễn đạt / Gợi ý khác
            </div>
            <ul class="space-y-1">
              <li
                v-for="(alt, idx) in result.alternatives"
                :key="idx"
                class="hanzi-font rounded-lg bg-stone-50 px-3 py-1.5 text-xs text-stone-700"
              >
                {{ alt }}
              </li>
            </ul>
          </div>
        </section>

        <!-- Empty Placeholder -->
        <div
          v-else
          class="holyy-card flex min-h-64 flex-col items-center justify-center rounded-3xl p-8 text-center"
        >
          <FoxLogo :size="60" class="holyy-float opacity-90" />
          <h3 class="mt-3 text-base font-bold text-stone-900">Sẵn sàng dịch cùng Holyy</h3>
          <p class="mt-1 max-w-sm text-xs leading-relaxed text-stone-500">
            Nhập câu bên trái, tải ảnh chụp hoặc bấm micro ghi âm. Kết quả sẽ hiển thị bản dịch, Pinyin chuẩn, từ vựng kèm bút thuận viết chữ Hán.
          </p>
        </div>
      </div>
    </div>

    <!-- Recent Translation History -->
    <section v-if="history.length > 0" class="holyy-card rounded-3xl p-5 space-y-3">
      <div class="flex items-center justify-between">
        <h2 class="inline-flex items-center gap-1.5 text-sm font-bold text-stone-900">
          <History class="h-4 w-4 text-rose-600" />
          Lịch sử dịch gần đây ({{ history.length }})
        </h2>
        <button
          type="button"
          @click="clearHistory"
          class="holyy-btn holyy-btn-ghost px-3 py-1.5 text-xs"
        >
          <Trash2 class="h-3.5 w-3.5" />
          Xóa lịch sử
        </button>
      </div>

      <div class="grid gap-2.5 sm:grid-cols-2 lg:grid-cols-3">
        <button
          v-for="item in history"
          :key="item.id"
          type="button"
          @click="result = item.result"
          class="holyy-choice p-3 text-left"
        >
          <div class="flex items-center justify-between text-[10px] font-bold uppercase text-stone-400">
            <span>{{ item.result.mode }} · {{ item.result.sourceLang }} → {{ item.result.targetLang }}</span>
          </div>
          <div class="mt-1 hanzi-font truncate text-xs font-bold text-stone-900">
            {{ item.result.sourceText }}
          </div>
          <div class="mt-0.5 hanzi-font truncate text-xs text-rose-700">
            {{ item.result.translatedText }}
          </div>
        </button>
      </div>
    </section>

    <HanziStrokeModal :character="modalChar" @close="modalChar = null" />
  </div>
</template>
