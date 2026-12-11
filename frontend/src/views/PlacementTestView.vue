<script setup lang="ts">
import {
  ArrowRight,
  Award,
  BookOpen,
  CheckCircle2,
  Compass,
  HelpCircle,
  Layers,
  RotateCcw,
  Sparkles,
  Square,
  Volume2,
} from 'lucide-vue-next'
import { computed, onBeforeUnmount, ref } from 'vue'
import { useRouter } from 'vue-router'
import FoxLogo from '../components/FoxLogo.vue'
import {
  drawPlacementExam,
  PLACEMENT_QUESTION_BANK,
  QUESTIONS_PER_TIER,
  TOTAL_EXAM_QUESTIONS,
  type PlacementQuestion,
} from '../data/placementQuestionBank'
import {
  HSK_LEVEL_CATALOG,
  usePlacementStore,
  type HskLevelCode,
  type PlacementTierBreakdown,
} from '../stores/placement'
import { useHolyySpeech } from '../utils/speech'

const router = useRouter()
const placement = usePlacementStore()

type Stage = 'welcome' | 'quiz' | 'result'
const stage = ref<Stage>(placement.completed ? 'result' : 'welcome')
const cameFromQuiz = ref(false)
const activeQuestions = ref<PlacementQuestion[]>(drawPlacementExam())
const currentQIndex = ref(0)
const answers = ref<Record<string, string | null>>({})
const draftSelectedLevel = ref<HskLevelCode>(placement.selectedLevel)

const currentQuestion = computed(() => activeQuestions.value[currentQIndex.value])
const progressPercent = computed(() =>
  Math.round(((currentQIndex.value + 1) / activeQuestions.value.length) * 100),
)

const computedAssessment = computed(() => {
  const breakdown: PlacementTierBreakdown = {
    hsk1Basic: 0,
    hsk1Upper: 0,
    hsk2: 0,
    hsk3: 0,
  }
  let total = 0
  for (const q of activeQuestions.value) {
    if (answers.value[q.id] === q.correctValue) {
      total++
      breakdown[q.tier]++
    }
  }

  let level: HskLevelCode = 'HSK1'
  let startLesson = 1
  let titleVi = 'Người mới nhập môn — Bắt đầu từ HSK 1 Bài 1'
  let adviceVi =
    'Holyy khuyên bạn đi trọn lộ trình từ Bài 1 để nắm vững bộ thủ, quy tắc nét viết và nền tảng 300 từ HSK 1 chuẩn 3.0.'

  if (total >= 16) {
    level = 'HSK3'
    startLesson = 16
    titleVi = 'Nền tảng vững (tương đương HSK 2–3)'
    adviceVi =
      'Bạn đã nắm chắc Hán tự và ngữ pháp sơ trung cấp! Holyy đề xuất bạn chọn mục tiêu HSK 3 hoặc vào thẳng chặng nâng cao HSK 2 (Bài 16–27) để hoàn tất trọn bộ 277 mục từ vựng 3.0 và câu bổ ngữ.'
  } else if (total >= 11) {
    level = 'HSK2'
    startLesson = 1
    titleVi = 'Đã vững HSK 1 — Sẵn sàng chinh phục HSK 2'
    adviceVi =
      'Bạn nhận diện tốt mặt chữ và cấu trúc HSK 1 chuẩn 3.0! Holyy đã mở đầy đủ trọn bộ HSK 2 (27 bài học · 330 từ phủ 100% HSK 2 ver 3.0) — hãy bắt đầu từ HSK 2 Bài 1 ngay nhé.'
  } else if (total >= 6) {
    level = 'HSK1'
    startLesson = breakdown.hsk1Basic >= 4 ? 19 : 10
    titleVi =
      breakdown.hsk1Basic >= 4
        ? 'HSK 1 Nâng cao — Ôn nhanh nhóm từ Chuẩn 3.0'
        : 'HSK 1 Trung cấp — Đã biết từ vựng cơ bản'
    adviceVi =
      breakdown.hsk1Basic >= 4
        ? 'Bạn đã nắm chắc phần nhập môn HSK 1. Hãy bắt đầu từ Bài 19–27 để phủ 100% từ vựng HSK 1 chuẩn 3.0 rồi tiến thẳng lên HSK 2.'
        : 'Bạn đã có vốn chữ nhập môn. Holyy gợi ý bạn bắt đầu từ Bài 10 trở đi và luyện viết câu mù để nhớ chắc mặt chữ.'
  }

  return { total, breakdown, level, startLesson, titleVi, adviceVi }
})

const { toggleSpeak, stopSpeech, isPlaying, getLabel, getTitle } = useHolyySpeech()

function beginQuiz() {
  stopSpeech()
  activeQuestions.value = drawPlacementExam()
  answers.value = {}
  currentQIndex.value = 0
  cameFromQuiz.value = true
  stage.value = 'quiz'
}

function openManualPicker() {
  stopSpeech()
  cameFromQuiz.value = false
  draftSelectedLevel.value = placement.selectedLevel
  stage.value = 'result'
}

async function chooseStartFromZero() {
  stopSpeech()
  placement.startFromZero()
  await router.push('/')
}

function answerQuestion(val: string | null) {
  stopSpeech()
  answers.value[currentQuestion.value.id] = val
  if (currentQIndex.value < activeQuestions.value.length - 1) {
    currentQIndex.value++
  } else {
    const res = computedAssessment.value
    draftSelectedLevel.value = res.level
    placement.saveAssessment({
      assessedLevel: res.level,
      selectedLevel: res.level,
      recommendedStartLesson: res.startLesson,
      score: res.total,
      maxScore: activeQuestions.value.length,
      tierBreakdown: res.breakdown,
    })
    stage.value = 'result'
  }
}

function goPrevQuestion() {
  stopSpeech()
  if (currentQIndex.value > 0) {
    currentQIndex.value--
  }
}

onBeforeUnmount(stopSpeech)

async function confirmAndEnterRoadmap() {
  const startLesson =
    cameFromQuiz.value && draftSelectedLevel.value === computedAssessment.value.level
      ? computedAssessment.value.startLesson
      : 1
  placement.selectLevel(draftSelectedLevel.value, startLesson)
  await router.push('/')
}

async function skipForNow() {
  placement.skipOnboarding()
  await router.push('/')
}
</script>

<template>
  <div class="mx-auto max-w-4xl space-y-6 py-2">
    <!-- STAGE 1: WELCOME -->
    <template v-if="stage === 'welcome'">
      <section class="holyy-hero rounded-3xl p-6 sm:p-10 shadow-sm">
        <div
          class="pointer-events-none absolute -right-6 -bottom-10 font-brush text-[180px] leading-none text-white/5 select-none"
          aria-hidden="true"
        >
          狐
        </div>

        <div class="relative z-10 flex flex-col items-start gap-6 md:flex-row md:items-center md:justify-between">
          <div class="max-w-xl space-y-4">
            <div class="inline-flex items-center gap-2 rounded-full bg-white/10 px-3.5 py-1 text-xs font-semibold text-amber-200 ring-1 ring-white/15">
              <Sparkles class="h-3.5 w-3.5 text-amber-300" />
              Chào mừng đến với Holyy 狐
            </div>

            <h1 class="text-2xl font-extrabold tracking-tight text-white sm:text-4xl leading-tight">
              Đo trình độ tiếng Trung &amp; Chọn lộ trình HSK cùng Holyy
            </h1>

            <p class="text-sm leading-relaxed text-amber-50/90 sm:text-base">
              Chỉ mất <strong>3 phút</strong> với {{ TOTAL_EXAM_QUESTIONS }} câu hỏi rút ngẫu nhiên từ ngân hàng {{ PLACEMENT_QUESTION_BANK.length }} câu (HSK 1 → HSK 3) để Holyy xếp đúng điểm xuất phát — hoặc chọn bắt đầu ngay từ con số 0.
            </p>

            <div class="flex flex-wrap gap-2 pt-1 text-xs text-amber-100">
              <span class="rounded-lg bg-white/10 px-3 py-1.5 ring-1 ring-white/15">
                HSK 1 (27 bài · 300 mục 3.0)
              </span>
              <span class="rounded-lg bg-white/10 px-3 py-1.5 ring-1 ring-white/15">
                HSK 2 (27 bài · 277 mục 3.0)
              </span>
              <span class="rounded-lg bg-white/10 px-3 py-1.5 ring-1 ring-white/15">
                Viết tay + Luyện nhớ FSRS
              </span>
            </div>
          </div>

          <div class="flex shrink-0 flex-col items-center self-center rounded-3xl bg-white/10 p-5 backdrop-blur-xs ring-1 ring-white/20">
            <FoxLogo :size="92" class="holyy-float" />
            <div class="mt-2 flex items-center gap-1.5">
              <span class="text-base font-extrabold tracking-tight text-white">Holyy</span>
              <span class="holyy-seal h-5 w-5 text-xs">狐</span>
            </div>
            <span class="mt-0.5 text-[11px] text-amber-200/90">Người dẫn đường Hán tự</span>
          </div>
        </div>
      </section>

      <section class="grid gap-4 md:grid-cols-3">
        <button
          type="button"
          @click="beginQuiz"
          class="holyy-choice holyy-choice--selected group flex flex-col justify-between p-5 text-left"
        >
          <div>
            <div class="flex items-center justify-between">
              <span class="inline-flex h-10 w-10 items-center justify-center rounded-xl bg-rose-600 text-white shadow-2xs">
                <Compass class="h-5 w-5" />
              </span>
              <span class="rounded-full bg-rose-100 px-2.5 py-0.5 text-[11px] font-bold text-rose-800">
                Khuyên dùng
              </span>
            </div>
            <h2 class="mt-4 text-base font-bold text-stone-900 group-hover:text-rose-700">
              Làm bài test trình độ ({{ TOTAL_EXAM_QUESTIONS }} câu)
            </h2>
            <p class="mt-1.5 text-xs leading-relaxed text-stone-600">
              Bộ đề rút ngẫu nhiên &amp; xáo trộn đáp án từ {{ PLACEMENT_QUESTION_BANK.length }} câu hỏi từ HSK 1 đến HSK 3 (~3 phút).
            </p>
          </div>
          <div class="mt-4 inline-flex items-center gap-1.5 text-xs font-bold text-rose-700">
            Bắt đầu kiểm tra
            <ArrowRight class="h-3.5 w-3.5 transition group-hover:translate-x-0.5" />
          </div>
        </button>

        <button
          type="button"
          @click="chooseStartFromZero"
          class="holyy-choice group flex flex-col justify-between p-5 text-left"
        >
          <div>
            <span class="inline-flex h-10 w-10 items-center justify-center rounded-xl bg-amber-100 text-amber-800">
              <BookOpen class="h-5 w-5" />
            </span>
            <h2 class="mt-4 text-base font-bold text-stone-900 group-hover:text-rose-700">
              Mình mới học từ con số 0
            </h2>
            <p class="mt-1.5 text-xs leading-relaxed text-stone-600">
              Chưa biết chữ Hán nào? Vào thẳng <strong>HSK 1 Bài 1</strong> để học phát âm, bộ thủ và nét viết cơ bản.
            </p>
          </div>
          <div class="mt-4 inline-flex items-center gap-1.5 text-xs font-bold text-stone-700 group-hover:text-rose-700">
            Học từ Bài 1 ngay
            <ArrowRight class="h-3.5 w-3.5 transition group-hover:translate-x-0.5" />
          </div>
        </button>

        <button
          type="button"
          @click="openManualPicker"
          class="holyy-choice group flex flex-col justify-between p-5 text-left"
        >
          <div>
            <span class="inline-flex h-10 w-10 items-center justify-center rounded-xl bg-indigo-100 text-indigo-700">
              <Layers class="h-5 w-5" />
            </span>
            <h2 class="mt-4 text-base font-bold text-stone-900 group-hover:text-rose-700">
              Tự chọn cấp độ HSK
            </h2>
            <p class="mt-1.5 text-xs leading-relaxed text-stone-600">
              Đã biết sẵn trình độ của mình? Chọn trực tiếp cấp HSK mục tiêu và bài học muốn bắt đầu.
            </p>
          </div>
          <div class="mt-4 inline-flex items-center gap-1.5 text-xs font-bold text-stone-700 group-hover:text-rose-700">
            Chọn cấp HSK
            <ArrowRight class="h-3.5 w-3.5 transition group-hover:translate-x-0.5" />
          </div>
        </button>
      </section>

      <div class="text-center">
        <button
          type="button"
          @click="skipForNow"
          class="holyy-btn holyy-btn-ghost px-4 py-2 text-xs"
        >
          Bỏ qua bước này và xem toàn bộ lộ trình
        </button>
      </div>
    </template>

    <!-- STAGE 2: QUIZ -->
    <template v-else-if="stage === 'quiz'">
      <section class="holyy-card rounded-3xl p-6 sm:p-8 space-y-6">
        <div class="flex flex-wrap items-center justify-between gap-3">
          <div class="flex items-center gap-2.5">
            <FoxLogo :size="34" />
            <div>
              <div class="text-xs font-bold uppercase tracking-wider text-rose-600">
                {{ currentQuestion.tierLabel }}
              </div>
              <div class="text-xs text-stone-500">{{ currentQuestion.category }}</div>
            </div>
          </div>

          <div class="text-xs font-semibold text-stone-600">
            Câu <strong class="text-stone-900">{{ currentQIndex + 1 }}</strong> / {{ activeQuestions.length }}
          </div>
        </div>

        <div class="h-2 w-full overflow-hidden rounded-full bg-stone-200">
          <div
            class="h-full rounded-full bg-gradient-to-r from-amber-400 to-rose-600 transition-all duration-300"
            :style="{ width: `${progressPercent}%` }"
          />
        </div>

        <div class="space-y-4">
          <h2 class="text-base font-bold text-stone-900 sm:text-lg">
            {{ currentQuestion.promptVi }}
          </h2>

          <div
            v-if="currentQuestion.promptZh"
            class="flex items-center justify-between gap-3 rounded-2xl border border-stone-200 bg-stone-50 px-5 py-4"
          >
            <div class="hanzi-font text-2xl font-bold tracking-wide text-stone-900 sm:text-3xl">
              {{ currentQuestion.promptZh }}
            </div>
            <button
              v-if="currentQuestion.audioText"
              type="button"
              @click="toggleSpeak(`placement-q-${currentQuestion.id}`, currentQuestion.audioText)"
              class="holyy-btn shrink-0 px-3.5 py-2 text-xs"
              :class="isPlaying(`placement-q-${currentQuestion.id}`) ? 'holyy-btn-ink' : 'holyy-btn-soft'"
              :title="getTitle(`placement-q-${currentQuestion.id}`, 'Nghe phát âm tiếng Trung')"
            >
              <Square v-if="isPlaying(`placement-q-${currentQuestion.id}`)" class="h-3.5 w-3.5 fill-current" />
              <Volume2 v-else class="h-4 w-4" />
              {{ getLabel(`placement-q-${currentQuestion.id}`, 'Nghe') }}
            </button>
          </div>
        </div>

        <div class="grid gap-3 sm:grid-cols-2">
          <button
            v-for="opt in currentQuestion.options"
            :key="opt.value"
            type="button"
            @click="answerQuestion(opt.value)"
            class="holyy-choice flex items-center justify-between gap-3 p-4 text-left"
            :class="{ 'holyy-choice--selected': answers[currentQuestion.id] === opt.value }"
          >
            <div>
              <div class="hanzi-font text-sm font-semibold text-stone-900 sm:text-base">
                {{ opt.label }}
              </div>
            </div>
            <span
              class="flex h-6 w-6 shrink-0 items-center justify-center rounded-full text-[11px] font-bold uppercase"
              :class="answers[currentQuestion.id] === opt.value ? 'bg-rose-600 text-white' : 'bg-stone-200/70 text-stone-600'"
            >
              {{ opt.value }}
            </span>
          </button>
        </div>

        <div class="flex flex-wrap items-center justify-between gap-3 border-t border-stone-100 pt-4">
          <button
            type="button"
            :disabled="currentQIndex === 0"
            @click="goPrevQuestion"
            class="holyy-btn holyy-btn-secondary px-4 py-2 text-xs"
          >
            ← Câu trước
          </button>

          <button
            type="button"
            @click="answerQuestion(null)"
            class="holyy-btn holyy-btn-amber px-4 py-2 text-xs"
          >
            <HelpCircle class="h-3.5 w-3.5" />
            Mình chưa biết câu này
          </button>
        </div>
      </section>
    </template>

    <!-- STAGE 3: RESULT & HSK LEVEL SELECTOR -->
    <template v-else>
      <section class="holyy-hero rounded-3xl p-6 sm:p-8 shadow-sm">
        <div class="flex flex-col gap-5 sm:flex-row sm:items-center sm:justify-between">
          <div class="space-y-2 max-w-2xl">
            <div class="inline-flex items-center gap-2 rounded-full bg-white/10 px-3 py-1 text-xs font-semibold text-amber-200 ring-1 ring-white/15">
              <Award class="h-3.5 w-3.5 text-amber-300" />
              {{ cameFromQuiz || placement.assessedLevel ? 'Kết quả đánh giá trình độ cùng Holyy' : 'Chọn cấp độ HSK mục tiêu' }}
            </div>

            <h1 class="text-xl font-extrabold text-white sm:text-2xl">
              {{
                cameFromQuiz
                  ? computedAssessment.titleVi
                  : placement.assessedLevel
                    ? `Trình độ hiện tại của bạn: ${placement.assessedLevel}`
                    : 'Chọn lộ trình HSK phù hợp với bạn'
              }}
            </h1>

            <p class="text-xs leading-relaxed text-amber-50/90 sm:text-sm">
              {{
                cameFromQuiz
                  ? computedAssessment.adviceVi
                  : 'Bạn có thể chọn cấp HSK bên dưới bất cứ lúc nào. Hiện tại Holyy đã mở đầy đủ trọn bộ HSK 1 (27 bài · 300 mục 3.0) và HSK 2 (27 bài · 277 mục 3.0).'
              }}
            </p>
          </div>

          <div
            v-if="cameFromQuiz"
            class="flex shrink-0 items-center gap-3 rounded-2xl bg-white/10 px-5 py-4 ring-1 ring-white/20"
          >
            <FoxLogo :size="48" />
            <div>
              <div class="text-2xl font-extrabold text-amber-300">
                {{ computedAssessment.total }} / {{ activeQuestions.length }}
              </div>
              <div class="text-[11px] text-amber-100">Số câu trả lời đúng</div>
            </div>
          </div>
          <FoxLogo v-else :size="60" class="holyy-float shrink-0" />
        </div>

        <div
          v-if="cameFromQuiz"
          class="mt-5 grid grid-cols-2 gap-3 border-t border-white/15 pt-4 sm:grid-cols-4"
        >
          <div class="rounded-xl bg-white/10 px-3 py-2 text-xs">
            <div class="text-amber-100/80">HSK 1 Nhập môn</div>
            <div class="mt-0.5 font-bold text-white">{{ computedAssessment.breakdown.hsk1Basic }} / {{ QUESTIONS_PER_TIER }}</div>
          </div>
          <div class="rounded-xl bg-white/10 px-3 py-2 text-xs">
            <div class="text-amber-100/80">HSK 1 Chuẩn 3.0</div>
            <div class="mt-0.5 font-bold text-white">{{ computedAssessment.breakdown.hsk1Upper }} / {{ QUESTIONS_PER_TIER }}</div>
          </div>
          <div class="rounded-xl bg-white/10 px-3 py-2 text-xs">
            <div class="text-amber-100/80">HSK 2</div>
            <div class="mt-0.5 font-bold text-white">{{ computedAssessment.breakdown.hsk2 }} / {{ QUESTIONS_PER_TIER }}</div>
          </div>
          <div class="rounded-xl bg-white/10 px-3 py-2 text-xs">
            <div class="text-amber-100/80">HSK 3</div>
            <div class="mt-0.5 font-bold text-white">{{ computedAssessment.breakdown.hsk3 }} / {{ QUESTIONS_PER_TIER }}</div>
          </div>
        </div>
      </section>

      <!-- HSK Level Cards -->
      <section class="space-y-3">
        <div class="flex items-center justify-between">
          <h2 class="text-base font-bold text-stone-900">Chọn cấp độ HSK bạn muốn học</h2>
          <span class="text-xs text-stone-500">Chuẩn HSK phiên bản 3.0</span>
        </div>

        <div class="grid gap-3.5 sm:grid-cols-2">
          <button
            v-for="item in Object.values(HSK_LEVEL_CATALOG)"
            :key="item.code"
            type="button"
            @click="draftSelectedLevel = item.code"
            class="holyy-choice relative flex flex-col justify-between p-5 text-left"
            :class="{ 'holyy-choice--selected': draftSelectedLevel === item.code }"
          >
            <div>
              <div class="flex flex-wrap items-center justify-between gap-2">
                <span class="text-base font-extrabold text-stone-900">{{ item.label }}</span>
                <div class="flex items-center gap-1.5">
                  <span
                    v-if="(cameFromQuiz && computedAssessment.level === item.code) || (!cameFromQuiz && placement.assessedLevel === item.code)"
                    class="rounded-full bg-amber-100 px-2.5 py-0.5 text-[11px] font-bold text-amber-900"
                  >
                    Holyy đề xuất
                  </span>
                  <FoxLogo
                    v-if="item.status === 'available'"
                    :size="26"
                    class="shrink-0"
                  />
                  <span
                    v-else
                    class="rounded-full bg-stone-100 px-2.5 py-0.5 text-[11px] font-semibold text-stone-600"
                  >
                    {{ item.badge }}
                  </span>
                </div>
              </div>

              <div class="mt-1 text-xs font-semibold text-rose-700">{{ item.vocabTarget }}</div>
              <p class="mt-2 text-xs leading-relaxed text-stone-600">{{ item.description }}</p>
            </div>

            <div class="mt-4 flex items-center justify-between border-t border-stone-100 pt-3 text-xs">
              <span
                class="font-semibold"
                :class="draftSelectedLevel === item.code ? 'text-rose-700' : 'text-stone-400'"
              >
                {{ draftSelectedLevel === item.code ? 'Đang chọn cấp độ này' : 'Bấm để chọn' }}
              </span>
              <CheckCircle2
                v-if="draftSelectedLevel === item.code"
                class="h-4 w-4 text-rose-600"
              />
            </div>
          </button>
        </div>

        <div
          v-if="draftSelectedLevel !== 'HSK1' && draftSelectedLevel !== 'HSK2'"
          class="rounded-2xl border border-amber-200 bg-amber-50 px-4 py-3 text-xs leading-relaxed text-amber-950"
        >
          <strong>Lưu ý từ Holyy:</strong> Các bài học chi tiết của {{ draftSelectedLevel }} đang được đội ngũ biên soạn. Trong lúc đó, bạn có thể vào học trọn bộ <strong>HSK 2 (27 bài học · trọn bộ 277 mục 3.0)</strong> đã mở đầy đủ để luyện bổ ngữ xu hướng, câu phức, viết tay và 9 cột mốc đọc dịch!
        </div>
      </section>

      <div class="flex flex-wrap items-center justify-between gap-3 pt-1">
        <button
          type="button"
          @click="beginQuiz"
          class="holyy-btn holyy-btn-secondary px-4 py-2.5 text-xs"
        >
          <RotateCcw class="h-3.5 w-3.5" />
          Làm lại bài kiểm tra
        </button>

        <button
          type="button"
          @click="confirmAndEnterRoadmap"
          class="holyy-btn holyy-btn-primary px-6 py-3 text-sm"
        >
          Vào lộ trình học ngay
          <ArrowRight class="h-4 w-4" />
        </button>
      </div>
    </template>
  </div>
</template>
