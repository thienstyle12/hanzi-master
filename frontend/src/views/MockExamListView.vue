<script setup lang="ts">
import {
  ArrowRight,
  Award,
  BookOpen,
  CheckCircle2,
  ClipboardCheck,
  Clock,
  Headphones,
  History,
  Sparkles,
  Trophy,
} from 'lucide-vue-next'
import { onMounted, ref } from 'vue'
import { RouterLink } from 'vue-router'
import { examsApi, type ExamAttemptSummary, type MockExamSummary } from '../api/exams'
import FoxLogo from '../components/FoxLogo.vue'
import { useAuthStore } from '../stores/auth'

const auth = useAuthStore()

const exams = ref<MockExamSummary[]>([])
const attempts = ref<ExamAttemptSummary[]>([])
const loading = ref(true)
const error = ref<string | null>(null)

const BLUEPRINT_PARTS = [
  { group: 'Nghe hiểu (20 câu · 15 phút)', code: 'Phần 1', desc: 'Câu 1–5: Nghe câu ngắn, chọn Đúng / Sai theo tình huống.' },
  { group: 'Nghe hiểu (20 câu · 15 phút)', code: 'Phần 2', desc: 'Câu 6–10: Nghe câu đơn, chọn hình/ngữ cảnh A / B / C.' },
  { group: 'Nghe hiểu (20 câu · 15 phút)', code: 'Phần 3', desc: 'Câu 11–15: Nghe hội thoại 2 người, chọn đáp án đúng.' },
  { group: 'Nghe hiểu (20 câu · 15 phút)', code: 'Phần 4 (Mới 3.0)', desc: 'Câu 16–20: Nghe hội thoại & câu hỏi, chọn câu trả lời đúng.' },
  { group: 'Đọc hiểu (20 câu · 25 phút)', code: 'Phần 1', desc: 'Câu 21–25: Nhìn hình & từ vựng chữ Hán, chọn Đúng / Sai.' },
  { group: 'Đọc hiểu (20 câu · 25 phút)', code: 'Phần 2', desc: 'Câu 26–30: Đọc câu ngắn, ghép tình huống phù hợp.' },
  { group: 'Đọc hiểu (20 câu · 25 phút)', code: 'Phần 3', desc: 'Câu 31–35: Đọc câu hỏi/nói, chọn câu đối đáp hợp lý.' },
  { group: 'Đọc hiểu (20 câu · 25 phút)', code: 'Phần 4 (★ Mới 3.0)', desc: 'Câu 36–40: Đọc trả lời câu hỏi có dấu ★ & điền từ HSK 3.0.' },
]

function formatDuration(sec: number) {
  const m = Math.floor(sec / 60)
  const s = sec % 60
  return `${m}p ${String(s).padStart(2, '0')}s`
}

function formatDate(iso: string) {
  return new Date(iso).toLocaleDateString('vi-VN', {
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
  })
}

async function loadAll() {
  loading.value = true
  error.value = null
  try {
    exams.value = await examsApi.listExams()
    if (auth.isAuthenticated) {
      attempts.value = await examsApi.getMyAttempts()
    }
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Không thể tải danh sách đề thi thử.'
  } finally {
    loading.value = false
  }
}

onMounted(loadAll)
</script>

<template>
  <div class="space-y-6">
    <!-- Holyy Hero -->
    <section class="holyy-hero rounded-3xl p-6 sm:p-8 shadow-sm">
      <div
        class="pointer-events-none absolute -right-4 -bottom-10 font-brush text-[160px] leading-none text-white/5 select-none"
        aria-hidden="true"
      >
        考
      </div>

      <div class="relative z-10 flex flex-col gap-5 sm:flex-row sm:items-center sm:justify-between">
        <div class="flex items-start gap-4 max-w-2xl">
          <div class="hidden sm:flex shrink-0 rounded-2xl bg-white/10 p-2.5 ring-1 ring-white/20">
            <FoxLogo :size="60" class="holyy-float" />
          </div>
          <div class="space-y-2">
            <div class="inline-flex items-center gap-1.5 rounded-full bg-white/15 px-3 py-1 text-xs font-bold text-amber-200 ring-1 ring-white/15">
              <Trophy class="h-3.5 w-3.5 text-amber-300" />
              Phòng Thi Thử HSK 1 Chuẩn 3.0 · Tổng kết 300 từ
            </div>
            <h1 class="text-2xl font-extrabold tracking-tight text-white sm:text-3xl">
              Thi thử tổng hợp HSK 1 phiên bản 3.0
            </h1>
            <p class="text-xs leading-relaxed text-amber-50/90 sm:text-sm">
              Cấu trúc chuẩn <strong>40 câu · 8 dạng bài mới</strong> (gồm nghe câu hỏi chọn đáp án &amp; đọc hiểu câu hỏi có dấu ★), phần Nghe <strong>tự động đọc 2 lần</strong> trong 15 phút, phần Đọc 25 phút (tổng 40 phút chuẩn HSK 1 3.0). Tổng điểm <strong>200 điểm</strong> (đạt từ <strong>120/200</strong>) kèm giải thích chi tiết tiếng Việt.
            </p>
          </div>
        </div>

        <div class="flex shrink-0 flex-col gap-2 rounded-2xl bg-white/10 p-4 text-xs text-amber-100 ring-1 ring-white/20">
          <div class="flex items-center gap-2 font-bold text-white">
            <Headphones class="h-4 w-4 text-amber-300" />
            <span>Nghe: 20 câu · 15 phút (2 lần/câu)</span>
          </div>
          <div class="flex items-center gap-2 font-bold text-white">
            <BookOpen class="h-4 w-4 text-amber-300" />
            <span>Đọc: 20 câu · 25 phút (có câu ★)</span>
          </div>
          <div class="flex items-center gap-2 font-bold text-emerald-200">
            <Award class="h-4 w-4" />
            <span>Điểm chuẩn đạt: ≥ 120 / 200đ</span>
          </div>
        </div>
      </div>
    </section>

    <!-- 8-Part Format Breakdown -->
    <section class="holyy-card rounded-3xl p-5 sm:p-6 space-y-4">
      <div class="flex flex-wrap items-center justify-between gap-2">
        <h2 class="inline-flex items-center gap-2 text-sm font-extrabold text-stone-900">
          <ClipboardCheck class="h-4 w-4 text-rose-600" />
          Cấu trúc 8 dạng bài chuẩn HSK 1 ver 3.0
        </h2>
        <span class="text-xs text-stone-500">Mỗi câu 5 điểm · Không trừ điểm câu sai</span>
      </div>

      <div class="grid gap-2.5 sm:grid-cols-2 lg:grid-cols-4">
        <div
          v-for="(part, idx) in BLUEPRINT_PARTS"
          :key="idx"
          class="rounded-2xl border border-stone-200 bg-stone-50/70 p-3.5 text-xs"
        >
          <div class="flex items-center justify-between gap-1">
            <span class="font-extrabold text-rose-700">{{ part.code }}</span>
            <span class="rounded-md bg-white px-1.5 py-0.5 text-[10px] font-semibold text-stone-500 ring-1 ring-stone-200">
              {{ idx < 4 ? 'Nghe' : 'Đọc' }}
            </span>
          </div>
          <p class="mt-1.5 leading-relaxed text-stone-700">{{ part.desc }}</p>
        </div>
      </div>
    </section>

    <div v-if="loading" class="holyy-card rounded-2xl p-8 text-center text-sm text-stone-500">
      Đang tải danh sách bộ đề thi thử...
    </div>

    <div
      v-else-if="error"
      class="rounded-2xl border border-rose-200 bg-rose-50 p-5 text-sm text-rose-800"
    >
      {{ error }}
    </div>

    <!-- Exam Cards -->
    <section v-else class="grid gap-4 md:grid-cols-2">
      <article
        v-for="exam in exams"
        :key="exam.id"
        class="holyy-card flex flex-col justify-between rounded-3xl p-6 space-y-5 transition hover:border-rose-300"
      >
        <div class="space-y-3">
          <div class="flex flex-wrap items-center justify-between gap-2">
            <span class="rounded-full bg-rose-50 px-3 py-1 text-xs font-extrabold text-rose-700 ring-1 ring-rose-200">
              {{ exam.totalQuestions }} câu · 200 điểm
            </span>
            <div class="flex items-center gap-1.5">
              <span
                v-if="exam.everPassed"
                class="inline-flex items-center gap-1 rounded-full bg-emerald-100 px-2.5 py-0.5 text-[11px] font-bold text-emerald-800"
              >
                <CheckCircle2 class="h-3.5 w-3.5" />
                Đã đạt ({{ exam.bestScore }}/200)
              </span>
              <span
                v-else-if="exam.bestScore != null"
                class="rounded-full bg-amber-100 px-2.5 py-0.5 text-[11px] font-bold text-amber-900"
              >
                Cao nhất: {{ exam.bestScore }}/200
              </span>
            </div>
          </div>

          <h2 class="text-lg font-extrabold text-stone-900">{{ exam.title }}</h2>
          <p v-if="exam.description" class="text-xs leading-relaxed text-stone-600">
            {{ exam.description }}
          </p>

          <div class="flex flex-wrap gap-3 text-xs text-stone-500 pt-1">
            <span class="inline-flex items-center gap-1">
              <Clock class="h-3.5 w-3.5 text-rose-600" />
              Nghe {{ Math.round(exam.listeningDurationSec / 60) }}p + Đọc {{ Math.round(exam.readingDurationSec / 60) }}p (Tổng {{ Math.round((exam.listeningDurationSec + exam.readingDurationSec) / 60) }}p)
            </span>
            <span v-if="exam.attemptCount > 0">
              Đã làm <strong>{{ exam.attemptCount }}</strong> lần
            </span>
          </div>
        </div>

        <div class="flex flex-wrap gap-2.5 border-t border-stone-100 pt-4">
          <RouterLink
            :to="`/mock-exams/${exam.id}?mode=timed`"
            class="holyy-btn holyy-btn-primary flex-1 px-4 py-2.5 text-xs"
          >
            <Clock class="h-4 w-4" />
            Thi thử bấm giờ ({{ Math.round((exam.listeningDurationSec + exam.readingDurationSec) / 60) }}p)
            <ArrowRight class="h-3.5 w-3.5" />
          </RouterLink>
          <RouterLink
            :to="`/mock-exams/${exam.id}?mode=practice`"
            class="holyy-btn holyy-btn-secondary flex-1 px-4 py-2.5 text-xs"
          >
            <Sparkles class="h-4 w-4 text-amber-600" />
            Luyện tập tự do
          </RouterLink>
        </div>
      </article>
    </section>

    <!-- Past Attempts -->
    <section v-if="auth.isAuthenticated && attempts.length > 0" class="holyy-card rounded-3xl p-5 sm:p-6 space-y-4">
      <h2 class="inline-flex items-center gap-2 text-sm font-extrabold text-stone-900">
        <History class="h-4 w-4 text-rose-600" />
        Lịch sử thi thử gần đây
      </h2>

      <div class="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
        <div
          v-for="a in attempts"
          :key="a.id"
          class="rounded-2xl border border-stone-200 bg-stone-50/70 p-4 text-xs space-y-2"
        >
          <div class="flex items-center justify-between gap-2">
            <span
              class="rounded-full px-2.5 py-0.5 text-[11px] font-bold"
              :class="a.passed ? 'bg-emerald-100 text-emerald-800' : 'bg-rose-100 text-rose-800'"
            >
              {{ a.passed ? 'ĐẠT CHUẨN' : 'CHƯA ĐẠT' }} · {{ a.totalScore }}/200đ
            </span>
            <span class="text-[11px] text-stone-400">{{ formatDuration(a.durationSeconds) }}</span>
          </div>
          <div class="font-bold text-stone-900 line-clamp-1">{{ a.examTitle }}</div>
          <div class="flex justify-between text-stone-600">
            <span>Nghe: <strong>{{ a.listeningScore }}</strong> · Đọc: <strong>{{ a.readingScore }}</strong></span>
            <span>Đúng {{ a.correctCount }}/{{ a.totalQuestions }}</span>
          </div>
          <div class="text-[10px] text-stone-400">{{ formatDate(a.submittedAt) }}</div>
        </div>
      </div>
    </section>
  </div>
</template>
