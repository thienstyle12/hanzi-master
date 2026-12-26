<script setup lang="ts">
import Cropper from 'cropperjs'
import 'cropperjs/dist/cropper.css'
import {
  ArrowLeft,
  Camera,
  CheckCircle2,
  Contrast,
  ImagePlus,
  RotateCcw,
  RotateCw,
  Send,
  Sparkles,
} from 'lucide-vue-next'
import { computed, nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { RouterLink } from 'vue-router'
import { resolveApiUrl } from '../api/client'
import {
  gradingApi,
  type HandwritingSubmission,
  type QuotaInfo,
} from '../api/grading'
import { useCurriculumStore } from '../stores/curriculum'
import { useSrsStore } from '../stores/srs'

const props = defineProps<{
  lessonId: number
}>()

const curriculumStore = useCurriculumStore()
const srsStore = useSrsStore()

const mode = ref<'HANDWRITING_WORD_LIST' | 'HANDWRITING_ESSAY'>('HANDWRITING_WORD_LIST')
const selectedWords = ref<Set<string>>(new Set())
const quota = ref<QuotaInfo | null>(null)
const history = ref<HandwritingSubmission[]>([])
const activeSubmission = ref<HandwritingSubmission | null>(null)

// Cropper state
const previewObjectUrl = ref<string | null>(null)
const cropImgRef = ref<HTMLImageElement | null>(null)
const enhanceContrast = ref(true)
let cropperInstance: Cropper | null = null

// Self-review text
const selfCorrectionText = ref('')
const correcting = ref(false)
const uploading = ref(false)
const error = ref<string | null>(null)

const lesson = computed(() => curriculumStore.currentLesson)
const lessonVocabWords = computed(() => lesson.value?.vocabularies.map((v) => v.simplified) || [])

function destroyCropper() {
  if (cropperInstance) {
    cropperInstance.destroy()
    cropperInstance = null
  }
  if (previewObjectUrl.value) {
    URL.revokeObjectURL(previewObjectUrl.value)
    previewObjectUrl.value = null
  }
}

async function onFileSelected(event: Event) {
  const input = event.target as HTMLInputElement
  const file = input.files?.[0]
  input.value = ''
  if (!file) return

  error.value = null
  destroyCropper()
  previewObjectUrl.value = URL.createObjectURL(file)
  await nextTick()

  if (cropImgRef.value) {
    cropperInstance = new Cropper(cropImgRef.value, {
      viewMode: 1,
      autoCropArea: 0.9,
      responsive: true,
      background: false,
    })
  }
}

function rotateCropper(degrees: number) {
  cropperInstance?.rotate(degrees)
}

function applyContrastPass(sourceCanvas: HTMLCanvasElement): HTMLCanvasElement {
  const out = document.createElement('canvas')
  out.width = sourceCanvas.width
  out.height = sourceCanvas.height
  const ctx = out.getContext('2d')
  if (!ctx) return sourceCanvas

  ctx.drawImage(sourceCanvas, 0, 0)
  const imgData = ctx.getImageData(0, 0, out.width, out.height)
  const data = imgData.data
  const contrastFactor = 1.45

  for (let i = 0; i < data.length; i += 4) {
    const lum = 0.299 * data[i] + 0.587 * data[i + 1] + 0.114 * data[i + 2]
    const adjusted = Math.max(0, Math.min(255, (lum - 128) * contrastFactor + 135))
    data[i] = adjusted
    data[i + 1] = adjusted
    data[i + 2] = adjusted
  }
  ctx.putImageData(imgData, 0, 0)
  return out
}

async function cropAndUpload() {
  if (!cropperInstance || uploading.value) return
  uploading.value = true
  error.value = null

  try {
    const baseCanvas = cropperInstance.getCroppedCanvas({
      maxWidth: 1600,
      maxHeight: 1600,
      fillColor: '#ffffff',
    })
    const processedCanvas = enhanceContrast.value ? applyContrastPass(baseCanvas) : baseCanvas

    const blob = await new Promise<Blob>((resolve, reject) => {
      processedCanvas.toBlob(
        (b) => (b ? resolve(b) : reject(new Error('Không thể nén ảnh trước khi gửi'))),
        'image/jpeg',
        0.82,
      )
    })

    const formData = new FormData()
    formData.append('lessonId', String(props.lessonId))
    formData.append('mode', mode.value)
    formData.append('file', blob, 'handwriting.jpg')

    if (mode.value === 'HANDWRITING_WORD_LIST') {
      const words = Array.from(selectedWords.value)
      for (const w of words) {
        formData.append('targetWords', w)
      }
    }

    const res = await gradingApi.submitHandwriting(formData)
    activeSubmission.value = res
    selfCorrectionText.value = res.userCorrectedText || res.rawText || ''

    // Refresh history & quota & SRS summary
    const [q, hist] = await Promise.all([
      gradingApi.getQuota(),
      gradingApi.getHandwritingHistory(props.lessonId),
    ])
    quota.value = q
    history.value = hist
    await srsStore.loadSummary()
    destroyCropper()
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Chấm ảnh thất bại'
  } finally {
    uploading.value = false
  }
}

async function handleSelfCorrection() {
  if (!activeSubmission.value || !selfCorrectionText.value.trim() || correcting.value) return
  correcting.value = true
  error.value = null
  try {
    const updated = await gradingApi.selfCorrectSubmission(activeSubmission.value.id, {
      correctedText: selfCorrectionText.value,
    })
    activeSubmission.value = updated
    history.value = await gradingApi.getHandwritingHistory(props.lessonId)
    await srsStore.loadSummary()
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Không thể cập nhật kết quả chấm lại'
  } finally {
    correcting.value = false
  }
}

function toggleTargetWord(word: string) {
  const next = new Set(selectedWords.value)
  if (next.has(word)) {
    if (next.size > 1) next.delete(word)
  } else {
    next.add(word)
  }
  selectedWords.value = next
}

function selectHistoryItem(item: HandwritingSubmission) {
  activeSubmission.value = item
  selfCorrectionText.value = item.userCorrectedText || item.rawText || ''
}

function wordStatusBadge(status: string) {
  switch (status) {
    case 'CORRECT':
      return { label: 'Đúng', cls: 'border-emerald-200 bg-emerald-50 text-emerald-800' }
    case 'WRONG_CHAR':
      return { label: 'Sai nét/chữ', cls: 'border-rose-200 bg-rose-50 text-rose-800' }
    case 'MISSING':
      return { label: 'Thiếu', cls: 'border-amber-200 bg-amber-50 text-amber-800' }
    default:
      return { label: 'Chờ xác nhận', cls: 'border-stone-200 bg-stone-50 text-stone-700' }
  }
}

async function loadData() {
  error.value = null
  await curriculumStore.loadLessonDetail(props.lessonId)
  selectedWords.value = new Set(lessonVocabWords.value.slice(0, 6))
  try {
    const [q, hist] = await Promise.all([
      gradingApi.getQuota(),
      gradingApi.getHandwritingHistory(props.lessonId),
    ])
    quota.value = q
    history.value = hist
    if (hist.length > 0 && !activeSubmission.value) {
      selectHistoryItem(hist[0])
    }
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Không tải được dữ liệu chấm viết tay'
  }
}

onMounted(loadData)
watch(() => props.lessonId, loadData)
onBeforeUnmount(destroyCropper)
</script>

<template>
  <div class="no-snow-cap mx-auto max-w-5xl space-y-5">
    <div class="flex flex-wrap items-center justify-between gap-2">
      <RouterLink
        :to="`/lessons/${lessonId}`"
        class="holyy-btn holyy-btn-ghost px-3 py-1.5 text-xs"
      >
        <ArrowLeft class="h-4 w-4" />
        Quay lại bài học
      </RouterLink>

      <div
        v-if="quota"
        class="rounded-full border border-amber-200 bg-amber-50 px-3 py-1 text-xs font-semibold text-amber-900"
      >
        Còn <strong>{{ quota.remainingToday }}</strong> / {{ quota.dailyLimit }} lượt chấm ảnh hôm nay
      </div>
    </div>

    <section class="rounded-2xl border border-stone-200 bg-white p-5 shadow-xs space-y-4">
      <div>
        <h1 class="text-lg font-bold text-stone-900">
          Chụp ảnh bài viết tay ngoài giấy — {{ lesson?.title }}
        </h1>
        <p class="mt-1 text-xs text-stone-600">
          Viết ra vở ô li, chụp hoặc tải ảnh lên, cắt gọn vùng chữ viết và tăng tương phản trước khi chấm.
        </p>
      </div>

      <!-- Mode tabs -->
      <div class="flex flex-wrap gap-2">
        <button
          type="button"
          @click="mode = 'HANDWRITING_WORD_LIST'"
          class="holyy-btn px-3.5 py-2 text-xs"
          :class="mode === 'HANDWRITING_WORD_LIST' ? 'holyy-btn-primary' : 'holyy-btn-secondary'"
        >
          Chép từ vựng ra giấy
        </button>
        <button
          type="button"
          @click="mode = 'HANDWRITING_ESSAY'"
          class="holyy-btn px-3.5 py-2 text-xs"
          :class="mode === 'HANDWRITING_ESSAY' ? 'holyy-btn-primary' : 'holyy-btn-secondary'"
        >
          Viết đoạn văn ra giấy
        </button>
      </div>

      <!-- Target words or essay hint -->
      <div v-if="mode === 'HANDWRITING_WORD_LIST' && lessonVocabWords.length > 0" class="space-y-2">
        <div class="text-xs font-semibold text-stone-600">Chọn từ vựng bạn đã viết trên giấy:</div>
        <div class="flex flex-wrap gap-2">
          <button
            v-for="word in lessonVocabWords"
            :key="word"
            type="button"
            @click="toggleTargetWord(word)"
            class="holyy-chip hanzi-font px-3 py-1.5 text-base"
            :class="{ 'holyy-chip--active': selectedWords.has(word) }"
          >
            {{ word }}
          </button>
        </div>
      </div>

      <div v-else-if="mode === 'HANDWRITING_ESSAY'" class="rounded-xl bg-stone-50 p-3 text-xs text-stone-700">
        Hãy viết một đoạn văn ngắn (3–5 câu) ra giấy dùng từ vựng của Bài {{ lesson?.lessonNumber }}, chụp rõ nét toàn bộ đoạn văn để hệ thống đọc chữ và chấm ngữ pháp.
      </div>

      <!-- Camera / File inputs -->
      <div class="flex flex-wrap gap-3 pt-1">
        <label class="holyy-btn holyy-btn-ink px-4 py-2.5 text-xs">
          <Camera class="h-4 w-4 text-amber-300" />
          Chụp ảnh bằng Camera
          <input type="file" accept="image/*" capture="environment" class="hidden" @change="onFileSelected" />
        </label>

        <label class="holyy-btn holyy-btn-secondary px-4 py-2.5 text-xs">
          <ImagePlus class="h-4 w-4 text-rose-600" />
          Chọn ảnh từ máy
          <input type="file" accept="image/*" class="hidden" @change="onFileSelected" />
        </label>
      </div>
    </section>

    <div v-if="error" class="rounded-xl border border-rose-200 bg-rose-50 px-4 py-3 text-xs font-medium text-rose-800">
      {{ error }}
    </div>

    <!-- Interactive Cropper Panel -->
    <section v-if="previewObjectUrl" class="rounded-2xl border border-stone-200 bg-white p-5 shadow-xs space-y-4">
      <div class="flex flex-wrap items-center justify-between gap-2">
        <h2 class="text-sm font-bold text-stone-900">Cắt gọn &amp; Xoay thẳng vùng chữ viết</h2>
        <div class="flex flex-wrap items-center gap-2">
          <button
            type="button"
            @click="rotateCropper(-90)"
            class="holyy-btn holyy-btn-secondary px-3 py-1.5 text-xs"
          >
            <RotateCcw class="h-3.5 w-3.5" />
            Xoay trái
          </button>
          <button
            type="button"
            @click="rotateCropper(90)"
            class="holyy-btn holyy-btn-secondary px-3 py-1.5 text-xs"
          >
            <RotateCw class="h-3.5 w-3.5" />
            Xoay phải
          </button>
          <button
            type="button"
            @click="enhanceContrast = !enhanceContrast"
            class="holyy-btn px-3 py-1.5 text-xs"
            :class="enhanceContrast ? 'holyy-btn-amber' : 'holyy-btn-secondary'"
          >
            <Contrast class="h-3.5 w-3.5" />
            {{ enhanceContrast ? 'Đang bật tăng tương phản' : 'Ảnh màu gốc' }}
          </button>
          <button
            type="button"
            @click="destroyCropper"
            class="holyy-btn holyy-btn-ghost px-3 py-1.5 text-xs"
          >
            Hủy
          </button>
        </div>
      </div>

      <div class="max-h-[420px] overflow-hidden rounded-xl bg-stone-900/5">
        <img ref="cropImgRef" :src="previewObjectUrl" alt="Xem trước ảnh viết tay" class="block max-w-full" />
      </div>

      <div class="flex justify-end">
        <button
          type="button"
          :disabled="uploading"
          @click="cropAndUpload"
          class="holyy-btn holyy-btn-primary px-5 py-2.5 text-xs"
        >
          <Send class="h-4 w-4" />
          {{ uploading ? 'Đang nén & chấm bài...' : 'Gửi ảnh & Chấm điểm' }}
        </button>
      </div>
    </section>

    <!-- Side-by-side Result & Self-Review -->
    <section
      v-if="activeSubmission"
      class="grid gap-5 rounded-2xl border border-stone-200 bg-white p-5 shadow-xs lg:grid-cols-2"
    >
      <!-- Left: Paper Image -->
      <div class="space-y-2">
        <div class="flex items-center justify-between text-xs">
          <span class="font-bold text-stone-700">Ảnh bài viết đã gửi</span>
          <span
            v-if="activeSubmission.feedback?.fromCache"
            class="rounded-full bg-sky-50 px-2.5 py-0.5 font-semibold text-sky-700"
          >
            Từ bộ nhớ đệm (không tốn lượt)
          </span>
        </div>
        <div class="overflow-hidden rounded-xl border border-stone-200 bg-stone-50">
          <img
            :src="resolveApiUrl(activeSubmission.imageUrl)"
            alt="Bài viết tay đã nộp"
            class="max-h-[420px] w-full object-contain"
          />
        </div>
      </div>

      <!-- Right: Grading Result + Self-Correction -->
      <div class="space-y-4">
        <div class="flex items-center justify-between border-b border-stone-100 pb-3">
          <div class="flex items-center gap-3">
            <div class="rounded-2xl bg-rose-50 px-4 py-2 text-center">
              <div class="text-2xl font-bold text-rose-700">{{ activeSubmission.score ?? 0 }}</div>
              <div class="text-[11px] text-rose-600">/ 100 điểm</div>
            </div>
            <div>
              <div class="text-sm font-bold text-stone-900">Kết quả chấm bài viết tay</div>
              <div class="text-xs text-stone-500">
                Nguồn: <strong>{{ activeSubmission.feedback?.gradingEngine }}</strong>
              </div>
            </div>
          </div>
        </div>

        <p v-if="activeSubmission.feedback?.summaryVi" class="rounded-xl bg-amber-50 p-3 text-xs leading-relaxed text-amber-950">
          {{ activeSubmission.feedback.summaryVi }}
        </p>

        <!-- Word-by-word results -->
        <div v-if="activeSubmission.feedback?.wordResults?.length" class="space-y-2">
          <div class="text-xs font-bold text-stone-700">Đối chiếu từng từ mục tiêu:</div>
          <div class="grid gap-2 sm:grid-cols-2">
            <div
              v-for="wr in activeSubmission.feedback.wordResults"
              :key="wr.expectedWord"
              class="rounded-xl border p-2.5 text-xs"
              :class="wordStatusBadge(wr.status).cls"
            >
              <div class="flex items-center justify-between">
                <span class="hanzi-font text-lg font-bold">{{ wr.expectedWord }}</span>
                <span class="font-semibold">{{ wordStatusBadge(wr.status).label }}</span>
              </div>
              <div v-if="wr.noteVi" class="mt-1 opacity-90">{{ wr.noteVi }}</div>
            </div>
          </div>
        </div>

        <!-- Essay feedback if essay mode -->
        <div v-if="activeSubmission.feedback?.essayFeedback" class="space-y-2 text-xs">
          <div v-if="activeSubmission.feedback.essayFeedback.grammarErrors.length" class="space-y-1.5">
            <div class="font-bold text-stone-700">Lỗi ngữ pháp / câu chữ:</div>
            <div
              v-for="(ge, idx) in activeSubmission.feedback.essayFeedback.grammarErrors"
              :key="idx"
              class="rounded-xl border border-rose-100 bg-rose-50/50 p-2.5"
            >
              <span class="hanzi-font line-through text-rose-700">{{ ge.originalSegment }}</span>
              →
              <span class="hanzi-font font-bold text-emerald-700">{{ ge.correctedSegment }}</span>
              <div class="mt-0.5 text-stone-700">{{ ge.explanationVi }}</div>
            </div>
          </div>
        </div>

        <!-- Self-Review box -->
        <div class="rounded-xl border border-stone-200 bg-stone-50 p-3.5 space-y-2">
          <div class="flex items-center gap-1.5 text-xs font-bold text-stone-800">
            <Sparkles class="h-3.5 w-3.5 text-rose-600" />
            Sửa chữ nhận diện sai (hoặc nhập chữ vừa viết để chấm ngay)
          </div>
          <textarea
            v-model="selfCorrectionText"
            rows="2"
            placeholder="Nhập đúng các chữ bạn đã viết trên giấy (ví dụ: 学习 汉语 名字)..."
            class="hanzi-font w-full rounded-xl border border-stone-300 bg-white p-2.5 text-base outline-none focus:border-rose-500"
          />
          <div class="flex justify-end">
            <button
              type="button"
              :disabled="correcting || !selfCorrectionText.trim()"
              @click="handleSelfCorrection"
              class="holyy-btn holyy-btn-ink px-4 py-2 text-xs"
            >
              <CheckCircle2 class="h-3.5 w-3.5 text-emerald-400" />
              {{ correcting ? 'Đang chấm lại...' : 'Xác nhận chữ & Chấm lại' }}
            </button>
          </div>
        </div>
      </div>
    </section>

    <!-- History Strip -->
    <section v-if="history.length > 0" class="rounded-2xl border border-stone-200 bg-white p-4 shadow-xs space-y-3">
      <h3 class="text-xs font-bold uppercase tracking-wide text-stone-500">
        Lịch sử bài viết tay của bài này ({{ history.length }})
      </h3>
      <div class="flex gap-3 overflow-x-auto pb-1">
        <button
          v-for="item in history"
          :key="item.id"
          type="button"
          @click="selectHistoryItem(item)"
          class="holyy-choice flex w-36 shrink-0 flex-col overflow-hidden text-left"
          :class="{ 'holyy-choice--selected': activeSubmission?.id === item.id }"
        >
          <img :src="resolveApiUrl(item.imageUrl)" alt="Ảnh cũ" class="h-20 w-full object-cover bg-stone-100" />
          <div class="p-2 text-[11px]">
            <div class="font-bold text-stone-900">{{ item.score ?? 0 }} điểm</div>
            <div class="truncate text-stone-500">
              {{ item.mode === 'HANDWRITING_WORD_LIST' ? 'Chép từ' : 'Đoạn văn' }}
            </div>
          </div>
        </button>
      </div>
    </section>
  </div>
</template>
