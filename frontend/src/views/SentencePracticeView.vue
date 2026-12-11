<script setup lang="ts">
import {
  ArrowLeft,
  BookOpenCheck,
  CheckCircle2,
  Eye,
  EyeOff,
  FileText,
  ListOrdered,
  PenTool,
  RotateCcw,
  Sparkles,
  Square,
  Volume2,
  XCircle,
} from 'lucide-vue-next'
import { computed, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { RouterLink, useRoute } from 'vue-router'
import {
  exercisesApi,
  type CheckAnswerResponse,
  type ExerciseItem,
  type PassageTranslationGradeResponse,
} from '../api/exercises'
import { gradingApi, type SubmissionItem } from '../api/grading'
import { useAuthStore } from '../stores/auth'
import { useCurriculumStore } from '../stores/curriculum'
import { useHolyySpeech } from '../utils/speech'

const props = defineProps<{
  lessonId: number
}>()

const auth = useAuthStore()
const curriculumStore = useCurriculumStore()
const route = useRoute()

type PracticeTab = 'reorder' | 'cloze_trans' | 'passage' | 'essay'

function resolveTabParam(raw: unknown): PracticeTab {
  if (raw === 'cloze_trans' || raw === 'passage' || raw === 'essay' || raw === 'reorder') {
    return raw
  }
  return 'reorder'
}

const activeTab = ref<PracticeTab>(resolveTabParam(route.query.tab))
const exercises = ref<ExerciseItem[]>([])
const submissions = ref<SubmissionItem[]>([])
const loading = ref(true)
const error = ref<string | null>(null)

// Reorder state keyed by exercise id
const reorderSelected = ref<Record<number, number[]>>({})
const checkResults = ref<Record<number, CheckAnswerResponse>>({})

// Cloze & Translation inputs keyed by exercise id
const textInputs = ref<Record<number, string>>({})

// Cumulative passage translation (Chinese -> Vietnamese) state keyed by exercise id
interface SentencePair {
  zh: string
  pinyin?: string
  vi: string
}
const passageTranslations = ref<Record<number, string>>({})
const passageResults = ref<Record<number, PassageTranslationGradeResponse>>({})
const passageGradingIds = ref<Record<number, boolean>>({})
const passageShowPinyin = ref<Record<number, boolean>>({})
const passageShowBreakdown = ref<Record<number, boolean>>({})
const passageErrors = ref<Record<number, string>>({})

// Essay state
const essayText = ref('')
const grading = ref(false)
const latestSubmission = ref<SubmissionItem | null>(null)
const essayError = ref<string | null>(null)

const reorderExercises = computed(() => exercises.value.filter((e) => e.type === 'REORDER'))
const clozeAndTransExercises = computed(() =>
  exercises.value.filter((e) => e.type === 'CLOZE' || e.type === 'TRANSLATION'),
)
const passageExercises = computed(() =>
  exercises.value.filter((e) => e.type === 'PASSAGE_TRANSLATION'),
)
const essayExercise = computed(() => exercises.value.find((e) => e.type === 'ESSAY') ?? null)

const requiredWords = computed<string[]>(() => {
  if (!essayExercise.value) return []
  return essayExercise.value.requiredVocabWords || []
})

function isWordUsedInEssay(word: string) {
  return essayText.value.includes(word)
}

const { toggleSpeak, stopSpeech, isPlaying, getLabel, getTitle } = useHolyySpeech()

function getTokens(ex: ExerciseItem): string[] {
  const raw = ex.prompt?.tokens
  return Array.isArray(raw) ? raw.map(String) : []
}

function getOptions(ex: ExerciseItem): string[] {
  const raw = ex.prompt?.options
  return Array.isArray(raw) ? raw.map(String) : []
}

function getSentencePairs(ex: ExerciseItem): SentencePair[] {
  const raw = ex.prompt?.sentencePairs
  if (!Array.isArray(raw)) return []
  return raw
    .filter((item): item is Record<string, unknown> => Boolean(item) && typeof item === 'object')
    .map((item) => ({
      zh: String(item.zh ?? ''),
      pinyin: item.pinyin ? String(item.pinyin) : undefined,
      vi: String(item.vi ?? ''),
    }))
    .filter((p) => p.zh.length > 0)
}

function getVocabFocus(ex: ExerciseItem): string[] {
  const raw = ex.prompt?.vocabFocus
  return Array.isArray(raw) ? raw.map(String) : []
}

async function gradePassage(ex: ExerciseItem) {
  if (ex.id == null) return
  const translation = (passageTranslations.value[ex.id] || '').trim()
  if (!translation) return
  passageGradingIds.value[ex.id] = true
  delete passageErrors.value[ex.id]
  try {
    passageResults.value[ex.id] = await exercisesApi.gradePassageTranslation(ex.id, translation)
  } catch (err) {
    passageErrors.value[ex.id] =
      err instanceof Error ? err.message : 'Chấm bản dịch thất bại'
  } finally {
    passageGradingIds.value[ex.id] = false
  }
}

function toggleReorderToken(exerciseId: number, tokenIdx: number) {
  const current = reorderSelected.value[exerciseId] || []
  if (current.includes(tokenIdx)) {
    reorderSelected.value[exerciseId] = current.filter((i) => i !== tokenIdx)
  } else {
    reorderSelected.value[exerciseId] = [...current, tokenIdx]
  }
}

function resetReorder(exerciseId: number) {
  reorderSelected.value[exerciseId] = []
  delete checkResults.value[exerciseId]
}

function builtReorderSentence(ex: ExerciseItem): string {
  if (ex.id == null) return ''
  const tokens = getTokens(ex)
  const indices = reorderSelected.value[ex.id] || []
  return indices.map((i) => tokens[i]).join('')
}

async function checkReorder(ex: ExerciseItem) {
  if (ex.id == null) return
  const answer = builtReorderSentence(ex)
  if (!answer) return
  checkResults.value[ex.id] = await exercisesApi.checkAnswer(ex.id, answer)
}

async function checkTextExercise(ex: ExerciseItem, customValue?: string) {
  if (ex.id == null) return
  const val = customValue ?? textInputs.value[ex.id] ?? ''
  if (!val.trim()) return
  textInputs.value[ex.id] = val
  checkResults.value[ex.id] = await exercisesApi.checkAnswer(ex.id, val)
}

async function submitEssay() {
  if (!essayText.value.trim()) return
  grading.value = true
  essayError.value = null
  try {
    const sub = await gradingApi.submitEssay({
      lessonId: props.lessonId,
      exerciseId: essayExercise.value?.id ?? null,
      content: essayText.value,
      requiredVocab: requiredWords.value,
    })
    latestSubmission.value = sub
    submissions.value = [sub, ...submissions.value]
  } catch (err) {
    essayError.value = err instanceof Error ? err.message : 'Chấm bài thất bại'
  } finally {
    grading.value = false
  }
}

async function loadAll() {
  stopSpeech()
  loading.value = true
  error.value = null
  try {
    await curriculumStore.loadLessonDetail(props.lessonId)
    exercises.value = await exercisesApi.getLessonExercises(props.lessonId)
    if (auth.isAuthenticated) {
      submissions.value = await gradingApi.getSubmissions(props.lessonId)
      latestSubmission.value = submissions.value[0] ?? null
    } else {
      submissions.value = []
      latestSubmission.value = null
    }
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Không thể tải bài tập câu và đoạn văn'
  } finally {
    loading.value = false
  }
}

onMounted(() => {
  loadAll()
})
onBeforeUnmount(() => {
  stopSpeech()
})
watch(() => props.lessonId, loadAll)
watch(activeTab, stopSpeech)
watch(
  () => route.query.tab,
  (newTab) => {
    if (newTab) {
      activeTab.value = resolveTabParam(newTab)
    }
  },
)
watch(passageExercises, (list) => {
  if (activeTab.value === 'passage' && list.length === 0) {
    activeTab.value = 'reorder'
  }
})
</script>

<template>
  <div class="mx-auto max-w-4xl space-y-5">
    <div class="flex flex-wrap items-center justify-between gap-2">
      <RouterLink
        :to="`/lessons/${lessonId}`"
        class="holyy-btn holyy-btn-ghost px-3 py-1.5 text-xs"
      >
        <ArrowLeft class="h-4 w-4" />
        Quay lại bài học
      </RouterLink>

      <RouterLink
        :to="`/lessons/${lessonId}/sentence-write`"
        class="holyy-btn holyy-btn-soft px-3.5 py-1.5 text-xs"
      >
        <PenTool class="h-3.5 w-3.5" />
        Sang luyện viết câu bằng tay
      </RouterLink>
    </div>

    <div v-if="loading" class="rounded-2xl border border-stone-200 bg-white p-8 text-center text-sm text-stone-500">
      Đang tải bài tập câu &amp; đoạn văn...
    </div>

    <div v-else-if="error" class="rounded-2xl border border-rose-200 bg-rose-50 p-5 text-sm text-rose-800">
      {{ error }}
    </div>

    <template v-else>
      <section class="rounded-2xl border border-stone-200 bg-white p-5 shadow-xs">
        <h1 class="text-lg font-bold text-stone-900">
          Luyện câu &amp; Viết đoạn văn — {{ curriculumStore.currentLesson?.title }}
        </h1>
        <p class="mt-1 text-xs text-stone-600">
          Tất cả câu hỏi được giới hạn đúng trong phạm vi từ vựng Bài 1–{{ curriculumStore.currentLesson?.lessonNumber }}.
        </p>

        <div class="holyy-tab-bar mt-4">
          <button
            type="button"
            @click="activeTab = 'reorder'"
            class="holyy-tab text-xs whitespace-nowrap"
            :class="{ 'holyy-tab--active': activeTab === 'reorder' }"
          >
            <ListOrdered class="h-4 w-4" />
            Sắp xếp câu ({{ reorderExercises.length }})
          </button>

          <button
            type="button"
            @click="activeTab = 'cloze_trans'"
            class="holyy-tab text-xs whitespace-nowrap"
            :class="{ 'holyy-tab--active': activeTab === 'cloze_trans' }"
          >
            <FileText class="h-4 w-4" />
            Điền từ &amp; Dịch câu ({{ clozeAndTransExercises.length }})
          </button>

          <button
            v-if="passageExercises.length > 0"
            type="button"
            @click="activeTab = 'passage'"
            class="holyy-tab text-xs whitespace-nowrap"
            :class="{ 'holyy-tab--active': activeTab === 'passage' }"
          >
            <BookOpenCheck class="h-4 w-4" />
            Đọc dịch đoạn văn ({{ passageExercises.length }})
            <span
              class="rounded-full px-1.5 py-0.5 text-[10px] font-bold"
              :class="activeTab === 'passage' ? 'bg-white/25 text-white' : 'bg-indigo-100 text-indigo-700'"
            >
              Mốc 3 bài
            </span>
          </button>

          <button
            type="button"
            @click="activeTab = 'essay'"
            class="holyy-tab text-xs whitespace-nowrap"
            :class="{ 'holyy-tab--active': activeTab === 'essay' }"
          >
            <Sparkles class="h-4 w-4" />
            Viết đoạn văn (AI chấm)
          </button>
        </div>
      </section>

      <!-- Tab 1: REORDER -->
      <section v-if="activeTab === 'reorder'" class="space-y-4">
        <div
          v-if="reorderExercises.length === 0"
          class="rounded-2xl border border-stone-200 bg-white p-6 text-center text-sm text-stone-500"
        >
          Chưa có bài tập sắp xếp câu cho bài này.
        </div>

        <article
          v-for="(ex, idx) in reorderExercises"
          :key="ex.id ?? idx"
          class="rounded-2xl border border-stone-200 bg-white p-5 shadow-xs space-y-4"
        >
          <div class="flex items-start justify-between gap-2">
            <div>
              <span class="text-xs font-bold uppercase text-stone-400">Câu {{ idx + 1 }}</span>
              <h3 class="text-sm font-bold text-stone-900">
                {{ ex.prompt.instructionVi || 'Sắp xếp các thẻ từ thành câu đúng' }}
              </h3>
              <p v-if="ex.prompt.meaningVi" class="mt-0.5 text-xs text-stone-500">
                Nghĩa: {{ ex.prompt.meaningVi }}
              </p>
            </div>
            <button
              v-if="ex.id != null"
              type="button"
              @click="resetReorder(ex.id)"
              class="holyy-btn holyy-btn-ghost px-2.5 py-1 text-xs"
            >
              <RotateCcw class="h-3.5 w-3.5" />
              Làm lại
            </button>
          </div>

          <!-- Answer slots -->
          <div class="min-h-[3.25rem] flex flex-wrap items-center gap-2 rounded-xl border border-dashed border-stone-300 bg-stone-50 p-3">
            <span
              v-if="ex.id != null && !(reorderSelected[ex.id]?.length)"
              class="text-xs text-stone-400"
            >
              Bấm các thẻ từ bên dưới theo đúng thứ tự...
            </span>
            <button
              v-for="tokenIdx in (ex.id != null ? reorderSelected[ex.id] || [] : [])"
              :key="'sel-' + tokenIdx"
              type="button"
              @click="ex.id != null && toggleReorderToken(ex.id, tokenIdx)"
              class="holyy-chip holyy-chip--active hanzi-font px-3.5 py-1.5 text-lg"
            >
              {{ getTokens(ex)[tokenIdx] }}
            </button>
          </div>

          <!-- Available word chips -->
          <div class="flex flex-wrap gap-2">
            <button
              v-for="(tok, tIdx) in getTokens(ex)"
              :key="'pool-' + tIdx"
              type="button"
              :disabled="ex.id != null && (reorderSelected[ex.id] || []).includes(tIdx)"
              @click="ex.id != null && toggleReorderToken(ex.id, tIdx)"
              class="holyy-chip hanzi-font px-3.5 py-1.5 text-lg"
            >
              {{ tok }}
            </button>
          </div>

          <div class="flex items-center justify-between pt-1">
            <button
              type="button"
              :disabled="ex.id == null || !(reorderSelected[ex.id]?.length)"
              @click="checkReorder(ex)"
              class="holyy-btn holyy-btn-ink px-4 py-2 text-xs"
            >
              Kiểm tra
            </button>
          </div>

          <div
            v-if="ex.id != null && checkResults[ex.id]"
            class="rounded-xl border p-3 text-xs space-y-1"
            :class="
              checkResults[ex.id].correct
                ? 'border-emerald-200 bg-emerald-50 text-emerald-900'
                : 'border-rose-200 bg-rose-50 text-rose-900'
            "
          >
            <div class="flex items-center justify-between">
              <span class="inline-flex items-center gap-1.5 font-bold">
                <CheckCircle2 v-if="checkResults[ex.id].correct" class="h-4 w-4" />
                <XCircle v-else class="h-4 w-4" />
                {{ checkResults[ex.id].correct ? 'Chính xác!' : 'Chưa chính xác' }}
              </span>
              <button
                v-if="checkResults[ex.id].acceptedAnswers[0]"
                type="button"
                @click="toggleSpeak(`sp-reorder-${ex.id}`, checkResults[ex.id].acceptedAnswers[0])"
                class="holyy-btn px-2.5 py-1 text-[11px]"
                :class="isPlaying(`sp-reorder-${ex.id}`) ? 'holyy-btn-ink' : 'holyy-btn-secondary'"
                :title="getTitle(`sp-reorder-${ex.id}`, 'Nghe mẫu câu')"
              >
                <Square v-if="isPlaying(`sp-reorder-${ex.id}`)" class="h-3.5 w-3.5 fill-current" />
                <Volume2 v-else class="h-3.5 w-3.5 text-rose-600" />
                {{ getLabel(`sp-reorder-${ex.id}`, 'Nghe mẫu') }}
              </button>
            </div>
            <div>Đáp án chấp nhận: <strong class="hanzi-font text-sm">{{ checkResults[ex.id].acceptedAnswers.join(' / ') }}</strong></div>
            <div v-if="checkResults[ex.id].explanationPinyin">{{ checkResults[ex.id].explanationPinyin }}</div>
          </div>
        </article>
      </section>

      <!-- Tab 2: CLOZE & TRANSLATION -->
      <section v-else-if="activeTab === 'cloze_trans'" class="space-y-4">
        <div
          v-if="clozeAndTransExercises.length === 0"
          class="rounded-2xl border border-stone-200 bg-white p-6 text-center text-sm text-stone-500"
        >
          Chưa có bài tập điền từ hoặc dịch câu cho bài này.
        </div>

        <article
          v-for="(ex, idx) in clozeAndTransExercises"
          :key="ex.id ?? idx"
          class="rounded-2xl border border-stone-200 bg-white p-5 shadow-xs space-y-4"
        >
          <template v-if="ex.type === 'CLOZE'">
            <div class="text-xs font-bold uppercase text-sky-700">Điền từ vào chỗ trống</div>
            <div class="hanzi-font text-2xl font-bold text-stone-900">{{ ex.prompt.sentenceTemplate }}</div>
            <p v-if="ex.prompt.meaningVi" class="text-xs text-stone-500">Nghĩa: {{ ex.prompt.meaningVi }}</p>
            <div class="flex flex-wrap gap-2.5">
              <button
                v-for="opt in getOptions(ex)"
                :key="opt"
                type="button"
                @click="checkTextExercise(ex, opt)"
                class="holyy-choice hanzi-font px-4 py-2 text-base font-bold"
                :class="{ 'holyy-choice--selected': ex.id != null && textInputs[ex.id] === opt }"
              >
                {{ opt }}
              </button>
            </div>
          </template>

          <template v-else>
            <div class="text-xs font-bold uppercase text-amber-700">Dịch câu Việt → Trung</div>
            <div class="text-base font-bold text-stone-900">{{ ex.prompt.meaningVi }}</div>
            <div class="flex flex-col gap-2 sm:flex-row">
              <input
                v-if="ex.id != null"
                v-model="textInputs[ex.id]"
                type="text"
                placeholder="Nhập câu tiếng Trung (chữ Hán)..."
                class="hanzi-font flex-1 rounded-xl border border-stone-300 px-3.5 py-2 text-base outline-none focus:border-rose-500"
              />
              <button
                type="button"
                @click="checkTextExercise(ex)"
                class="holyy-btn holyy-btn-ink px-4 py-2 text-xs"
              >
                Kiểm tra
              </button>
            </div>
          </template>

          <div
            v-if="ex.id != null && checkResults[ex.id]"
            class="rounded-xl border p-3 text-xs space-y-1"
            :class="
              checkResults[ex.id].correct
                ? 'border-emerald-200 bg-emerald-50 text-emerald-900'
                : 'border-rose-200 bg-rose-50 text-rose-900'
            "
          >
            <div class="font-bold">
              {{ checkResults[ex.id].correct ? 'Chính xác!' : 'Chưa đúng' }}
            </div>
            <div>Đáp án: <strong class="hanzi-font text-sm">{{ checkResults[ex.id].acceptedAnswers.join(' / ') }}</strong></div>
            <div v-if="checkResults[ex.id].explanationPinyin">{{ checkResults[ex.id].explanationPinyin }}</div>
          </div>
        </article>
      </section>

      <!-- Tab 3: CUMULATIVE PASSAGE TRANSLATION (Chinese -> Vietnamese) -->
      <section v-else-if="activeTab === 'passage'" class="space-y-5">
        <div
          v-if="passageExercises.length === 0"
          class="rounded-2xl border border-stone-200 bg-white p-6 text-center text-sm text-stone-500"
        >
          Bài tổng hợp đọc dịch đoạn văn xuất hiện sau mỗi 3 bài học (Bài 3, Bài 6...).
        </div>

        <article
          v-for="(ex, idx) in passageExercises"
          :key="ex.id ?? idx"
          class="rounded-2xl border border-indigo-100 bg-white p-5 shadow-xs space-y-4 sm:p-6"
        >
          <div class="flex flex-wrap items-start justify-between gap-3">
            <div>
              <span class="inline-flex items-center gap-1.5 rounded-full bg-indigo-50 px-2.5 py-1 text-[11px] font-bold text-indigo-700">
                <BookOpenCheck class="h-3.5 w-3.5" />
                {{ ex.prompt.milestoneLabel || `Tổng hợp sau Bài ${curriculumStore.currentLesson?.lessonNumber}` }}
              </span>
              <h2 class="mt-2 text-base font-bold text-stone-900">
                {{ ex.prompt.titleVi || `Đoạn văn tổng hợp #${idx + 1}` }}
              </h2>
            </div>

            <div class="flex flex-wrap items-center gap-2">
              <button
                v-if="ex.id != null"
                type="button"
                @click="passageShowPinyin[ex.id] = !passageShowPinyin[ex.id]"
                class="holyy-btn holyy-btn-secondary px-3 py-1.5 text-xs"
              >
                <Eye v-if="!passageShowPinyin[ex.id]" class="h-3.5 w-3.5" />
                <EyeOff v-else class="h-3.5 w-3.5" />
                {{ passageShowPinyin[ex.id] ? 'Ẩn Pinyin' : 'Hiện Pinyin' }}
              </button>
              <button
                v-if="ex.prompt.passageZh"
                type="button"
                @click="toggleSpeak(`sp-passage-${ex.id ?? idx}`, String(ex.prompt.passageZh))"
                class="holyy-btn px-3 py-1.5 text-xs"
                :class="isPlaying(`sp-passage-${ex.id ?? idx}`) ? 'holyy-btn-ink' : 'holyy-btn-soft'"
                :title="getTitle(`sp-passage-${ex.id ?? idx}`, 'Nghe cả đoạn')"
              >
                <Square v-if="isPlaying(`sp-passage-${ex.id ?? idx}`)" class="h-3.5 w-3.5 fill-current" />
                <Volume2 v-else class="h-3.5 w-3.5" />
                {{ getLabel(`sp-passage-${ex.id ?? idx}`, 'Nghe cả đoạn') }}
              </button>
            </div>
          </div>

          <!-- Chinese Passage Box -->
          <div class="rounded-2xl border border-stone-200 bg-stone-50/70 p-4 sm:p-5 space-y-2.5">
            <p class="hanzi-font text-xl leading-loose font-medium tracking-wide text-stone-900 sm:text-2xl">
              {{ ex.prompt.passageZh }}
            </p>
            <p
              v-if="ex.id != null && passageShowPinyin[ex.id] && ex.prompt.passagePinyin"
              class="border-t border-stone-200 pt-2.5 font-mono text-xs leading-relaxed text-stone-600"
            >
              {{ ex.prompt.passagePinyin }}
            </p>
          </div>

          <div v-if="getVocabFocus(ex).length > 0" class="flex flex-wrap items-center gap-1.5">
            <span class="text-xs text-stone-500">Từ trọng tâm trong đoạn:</span>
            <span
              v-for="word in getVocabFocus(ex)"
              :key="word"
              class="hanzi-font rounded-lg bg-amber-50 px-2 py-0.5 text-xs font-semibold text-amber-800"
            >
              {{ word }}
            </span>
          </div>

          <!-- Learner Translation Input -->
          <div v-if="ex.id != null" class="space-y-2">
            <label class="block text-xs font-semibold text-stone-700">
              Dịch đoạn văn trên sang tiếng Việt:
            </label>
            <textarea
              v-model="passageTranslations[ex.id]"
              rows="4"
              placeholder="Ví dụ: Xin chào! Tôi là học sinh Việt Nam, tôi học tiếng Hán..."
              class="w-full rounded-2xl border border-stone-300 p-3.5 text-sm leading-relaxed outline-none focus:border-indigo-500"
            />

            <p v-if="passageErrors[ex.id]" class="rounded-xl bg-rose-50 p-3 text-xs text-rose-700">
              {{ passageErrors[ex.id] }}
            </p>

            <div class="flex flex-wrap items-center justify-between gap-2 pt-1">
              <button
                type="button"
                @click="passageShowBreakdown[ex.id] = !passageShowBreakdown[ex.id]"
                class="holyy-btn holyy-btn-secondary px-3.5 py-2 text-xs"
              >
                <Eye class="h-3.5 w-3.5" />
                {{ passageShowBreakdown[ex.id] ? 'Ẩn đáp án đối chiếu từng câu' : 'Xem đáp án đối chiếu từng câu' }}
              </button>

              <button
                type="button"
                :disabled="passageGradingIds[ex.id] || !(passageTranslations[ex.id] || '').trim()"
                @click="gradePassage(ex)"
                class="holyy-btn holyy-btn-indigo px-5 py-2.5 text-xs"
              >
                <Sparkles class="h-4 w-4" />
                {{ passageGradingIds[ex.id] ? 'Đang chấm bản dịch...' : 'Chấm bản dịch (AI)' }}
              </button>
            </div>
          </div>

          <!-- Passage Grading Result -->
          <div
            v-if="ex.id != null && passageResults[ex.id]"
            class="rounded-2xl border border-stone-200 bg-stone-50/70 p-4 space-y-3"
          >
            <div class="flex flex-wrap items-center justify-between gap-3 border-b border-stone-200 pb-3">
              <div class="flex items-center gap-3">
                <div
                  :class="[
                    'rounded-2xl px-3.5 py-2 text-center',
                    passageResults[ex.id].score >= 80
                      ? 'bg-emerald-100 text-emerald-800'
                      : passageResults[ex.id].score >= 60
                        ? 'bg-amber-100 text-amber-800'
                        : 'bg-rose-100 text-rose-800',
                  ]"
                >
                  <div class="text-xl font-extrabold">{{ passageResults[ex.id].score }}</div>
                  <div class="text-[10px] font-semibold">/ 100đ</div>
                </div>
                <div>
                  <div class="text-sm font-bold text-stone-900">
                    {{
                      passageResults[ex.id].verdict === 'EXCELLENT'
                        ? 'Dịch xuất sắc!'
                        : passageResults[ex.id].verdict === 'GOOD'
                          ? 'Khá tốt!'
                          : 'Cần bổ sung thêm ý'
                    }}
                  </div>
                  <div class="text-xs text-stone-500">
                    Bộ chấm:
                    <strong>
                      {{ passageResults[ex.id].gradingEngine === 'GEMINI_AI' ? 'Gemini AI' : 'Kiểm tra ý chính nội bộ' }}
                    </strong>
                  </div>
                </div>
              </div>
            </div>

            <p class="rounded-xl bg-amber-50 p-3 text-xs leading-relaxed text-amber-950">
              {{ passageResults[ex.id].feedbackVi }}
            </p>

            <div
              v-if="passageResults[ex.id].missingPointsVi.length > 0"
              class="rounded-xl border border-amber-200 bg-white p-3 text-xs space-y-1"
            >
              <div class="font-bold text-amber-800">Ý chưa thấy rõ trong bản dịch của bạn:</div>
              <ul class="list-disc pl-4 text-stone-700 space-y-0.5">
                <li v-for="(pt, pIdx) in passageResults[ex.id].missingPointsVi" :key="pIdx">{{ pt }}</li>
              </ul>
            </div>

            <div
              v-if="passageResults[ex.id].mistranslationsVi.length > 0"
              class="rounded-xl border border-rose-200 bg-rose-50/70 p-3 text-xs space-y-1"
            >
              <div class="font-bold text-rose-800">Điểm dịch nhầm nghĩa cần lưu ý:</div>
              <ul class="list-disc pl-4 text-rose-900 space-y-0.5">
                <li v-for="(errMsg, mIdx) in passageResults[ex.id].mistranslationsVi" :key="mIdx">{{ errMsg }}</li>
              </ul>
            </div>

            <div class="rounded-xl border border-emerald-200 bg-emerald-50/80 p-3 text-xs space-y-1">
              <div class="font-bold text-emerald-900">Bản dịch tiếng Việt tham khảo:</div>
              <p class="leading-relaxed text-emerald-950">{{ passageResults[ex.id].referenceVi }}</p>
            </div>
          </div>

          <!-- Sentence-by-sentence breakdown -->
          <div
            v-if="ex.id != null && passageShowBreakdown[ex.id] && getSentencePairs(ex).length > 0"
            class="rounded-2xl border border-indigo-100 bg-indigo-50/40 p-4 space-y-2.5"
          >
            <div class="text-xs font-bold uppercase text-indigo-900">Đối chiếu từng câu</div>
            <div
              v-for="(pair, sIdx) in getSentencePairs(ex)"
              :key="sIdx"
              class="rounded-xl border border-white bg-white p-3 text-xs shadow-2xs space-y-1"
            >
              <div class="flex items-start justify-between gap-2">
                <span class="hanzi-font text-base font-bold text-stone-900">{{ pair.zh }}</span>
                <button
                  type="button"
                  @click="toggleSpeak(`sp-pair-${ex.id ?? idx}-${sIdx}`, pair.zh)"
                  class="shrink-0 p-1.5"
                  :class="isPlaying(`sp-pair-${ex.id ?? idx}-${sIdx}`) ? 'holyy-btn-icon-soft' : 'holyy-btn-icon'"
                  :title="getTitle(`sp-pair-${ex.id ?? idx}-${sIdx}`, 'Nghe câu này')"
                >
                  <Square v-if="isPlaying(`sp-pair-${ex.id ?? idx}-${sIdx}`)" class="h-3.5 w-3.5 fill-current" />
                  <Volume2 v-else class="h-3.5 w-3.5" />
                </button>
              </div>
              <div v-if="pair.pinyin" class="font-mono text-[11px] text-stone-500">{{ pair.pinyin }}</div>
              <div class="font-medium text-emerald-800">→ {{ pair.vi }}</div>
            </div>
          </div>
        </article>
      </section>

      <!-- Tab 4: ESSAY -->
      <section v-else class="space-y-5">
        <div class="rounded-2xl border border-stone-200 bg-white p-5 shadow-xs space-y-4">
          <div class="flex items-start justify-between gap-2">
            <div>
              <h2 class="text-base font-bold text-stone-900">
                {{ essayExercise?.prompt?.topicVi || 'Viết đoạn văn ngắn sử dụng từ vựng và ngữ pháp của bài.' }}
              </h2>
              <p class="mt-1 text-xs text-stone-500">
                Gõ tiếng Trung (chữ Hán). Checklist bên dưới tự động tích xanh khi bạn dùng đúng từ bắt buộc.
              </p>
            </div>
          </div>

          <!-- Realtime Required Vocab Checklist -->
          <div v-if="requiredWords.length > 0" class="space-y-1.5">
            <div class="text-xs font-semibold text-stone-600">Từ vựng bắt buộc:</div>
            <div class="flex flex-wrap gap-2">
              <span
                v-for="word in requiredWords"
                :key="word"
                class="inline-flex items-center gap-1 rounded-lg border px-2.5 py-1 text-xs font-semibold transition"
                :class="
                  isWordUsedInEssay(word)
                    ? 'border-emerald-300 bg-emerald-50 text-emerald-800'
                    : 'border-stone-200 bg-stone-50 text-stone-600'
                "
              >
                <CheckCircle2 v-if="isWordUsedInEssay(word)" class="h-3.5 w-3.5 text-emerald-600" />
                <span class="hanzi-font text-sm">{{ word }}</span>
              </span>
            </div>
          </div>

          <textarea
            v-model="essayText"
            rows="5"
            placeholder="Ví dụ: 你好！我姓王，我的名字叫小王。我是越南人，我学习汉语。我的汉语老师很好。"
            class="hanzi-font w-full rounded-2xl border border-stone-300 p-4 text-base outline-none focus:border-rose-500"
          />

          <div v-if="essayError" class="rounded-xl bg-rose-50 p-3 text-xs text-rose-700">
            {{ essayError }}
          </div>

          <div class="flex flex-wrap items-center justify-between gap-3">
            <span class="text-xs text-stone-500">
              Đã dùng {{ requiredWords.filter(isWordUsedInEssay).length }} / {{ requiredWords.length }} từ bắt buộc
            </span>

            <button
              v-if="auth.isAuthenticated"
              type="button"
              :disabled="grading || essayText.trim().length < 2"
              @click="submitEssay"
              class="holyy-btn holyy-btn-primary px-5 py-2.5 text-xs"
            >
              <Sparkles class="h-4 w-4" />
              {{ grading ? 'Đang chấm bài...' : 'Nộp bài & Chấm điểm' }}
            </button>
            <RouterLink
              v-else
              :to="{ name: 'login', query: { redirect: `/lessons/${lessonId}/sentences` } }"
              class="holyy-btn holyy-btn-ink px-4 py-2 text-xs"
            >
              Đăng nhập để nộp &amp; chấm đoạn văn
            </RouterLink>
          </div>
        </div>

        <!-- Latest Feedback -->
        <div v-if="latestSubmission?.feedback" class="rounded-2xl border border-stone-200 bg-white p-5 shadow-xs space-y-4">
          <div class="flex flex-wrap items-center justify-between gap-2 border-b border-stone-100 pb-3">
            <div class="flex items-center gap-3">
              <div class="rounded-2xl bg-rose-50 px-4 py-2 text-center">
                <div class="text-2xl font-bold text-rose-700">{{ latestSubmission.feedback.score }}</div>
                <div class="text-[11px] text-rose-600">/ 100 điểm</div>
              </div>
              <div>
                <div class="text-sm font-bold text-stone-900">Nhận xét chi tiết</div>
                <div class="text-xs text-stone-500">
                  Bộ chấm:
                  <strong>{{ latestSubmission.feedback.gradingEngine === 'GEMINI_AI' ? 'Gemini AI' : 'Kiểm tra tự động nội bộ' }}</strong>
                </div>
              </div>
            </div>
          </div>

          <p class="rounded-xl bg-amber-50 p-3 text-xs leading-relaxed text-amber-950">
            {{ latestSubmission.feedback.encouragementVi }}
          </p>

          <div v-if="latestSubmission.feedback.grammarErrors.length > 0" class="space-y-2">
            <h4 class="text-xs font-bold uppercase text-stone-600">Điểm cần sửa</h4>
            <div
              v-for="(err, idx) in latestSubmission.feedback.grammarErrors"
              :key="idx"
              class="rounded-xl border border-rose-100 bg-rose-50/50 p-3 text-xs space-y-1"
            >
              <div class="flex flex-wrap items-center gap-2">
                <span class="rounded bg-rose-100 px-1.5 py-0.5 text-[10px] font-bold text-rose-700">{{ err.errorType }}</span>
                <span class="hanzi-font line-through text-rose-700">{{ err.originalSegment }}</span>
                <span>→</span>
                <span class="hanzi-font font-bold text-emerald-700">{{ err.correctedSegment }}</span>
              </div>
              <p class="text-stone-700">{{ err.explanationVi }}</p>
            </div>
          </div>

          <div v-if="latestSubmission.feedback.naturalVersionZh" class="rounded-xl bg-emerald-50 p-3 text-xs space-y-1">
            <div class="flex items-center justify-between">
              <strong class="text-emerald-900">Gợi ý viết tự nhiên hơn:</strong>
              <button
                type="button"
                @click="toggleSpeak('sp-essay-natural', latestSubmission.feedback.naturalVersionZh!)"
                class="holyy-btn px-2.5 py-1 text-[11px]"
                :class="isPlaying('sp-essay-natural') ? 'holyy-btn-ink' : 'holyy-btn-jade-soft'"
                :title="getTitle('sp-essay-natural', 'Nghe gợi ý')"
              >
                <Square v-if="isPlaying('sp-essay-natural')" class="h-3.5 w-3.5 fill-current" />
                <Volume2 v-else class="h-3.5 w-3.5" />
                {{ getLabel('sp-essay-natural', 'Nghe') }}
              </button>
            </div>
            <div class="hanzi-font text-base font-bold text-stone-900">{{ latestSubmission.feedback.naturalVersionZh }}</div>
            <div v-if="latestSubmission.feedback.naturalVersionPinyin" class="text-emerald-800">
              {{ latestSubmission.feedback.naturalVersionPinyin }}
            </div>
          </div>
        </div>
      </section>
    </template>
  </div>
</template>
