<script setup lang="ts">
import {
  AlertTriangle,
  ArrowRight,
  Award,
  BarChart3,
  Brain,
  Calendar,
  Flame,
  PenTool,
  RefreshCw,
  Sparkles,
  Square,
  Volume2,
  Zap,
} from 'lucide-vue-next'
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { RouterLink, useRouter } from 'vue-router'
import type { HanziCharacter } from '../api/curriculum'
import { srsApi, type DashboardAnalytics, type WeakCharItem } from '../api/srs'
import HanziStrokeModal from '../components/HanziStrokeModal.vue'
import FoxLogo from '../components/FoxLogo.vue'
import { useSrsStore } from '../stores/srs'
import { formatDecomposition } from '../utils/hanziFormat'
import { useHolyySpeech } from '../utils/speech'

const router = useRouter()
const srsStore = useSrsStore()

const loading = ref(true)
const error = ref<string | null>(null)
const data = ref<DashboardAnalytics | null>(null)
const weakFilter = ref<'all' | 'lapsed' | 'hard_strokes'>('all')
const boosting = ref(false)
const modalChar = ref<HanziCharacter | null>(null)

const filteredWeakChars = computed<WeakCharItem[]>(() => {
  if (!data.value) return []
  if (weakFilter.value === 'lapsed') {
    return data.value.weakCharacters.filter((w) => w.lapses > 0 || w.state === 'RELEARNING')
  }
  if (weakFilter.value === 'hard_strokes') {
    return data.value.weakCharacters.filter((w) => w.autoHard)
  }
  return data.value.weakCharacters
})

const maxForecastDue = computed(() => {
  if (!data.value || data.value.upcomingForecast.length === 0) return 1
  return Math.max(1, ...data.value.upcomingForecast.map((d) => d.dueCount))
})

function stateRatio(count: number): number {
  const total = data.value?.totalCards || 0
  if (total === 0) return 0
  return Math.round((count / total) * 100)
}

const { toggleSpeak, stopSpeech, isPlaying, getTitle } = useHolyySpeech()

onBeforeUnmount(stopSpeech)

function openStrokeModal(item: WeakCharItem) {
  modalChar.value = {
    charValue: item.charValue,
    pinyinDefault: item.pinyin,
    radical: item.radical,
    strokeCount: item.strokeCount,
    decomposition: item.decomposition,
    meaningVi: item.meaningVi,
    mnemonicVi: item.mnemonicVi,
    confusableChars: item.confusableChars || [],
  }
}

async function boostAndReviewWeakChars(chars?: string[]) {
  if (!data.value) return
  const targets = chars ?? filteredWeakChars.value.map((w) => w.charValue)
  if (targets.length === 0) return
  boosting.value = true
  try {
    await srsApi.boostWeakChars(targets)
    await srsStore.loadSummary()
    await router.push('/review')
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Không thể đưa nhóm chữ yếu vào hàng đợi ôn tập'
  } finally {
    boosting.value = false
  }
}

function formatModeLabel(mode: string): string {
  switch (mode) {
    case 'TYPED_ESSAY':
      return 'Viết đoạn văn'
    case 'HANDWRITING_WORD_LIST':
      return 'Chép từ vựng'
    case 'HANDWRITING_ESSAY':
      return 'Viết tay đoạn văn'
    default:
      return mode
  }
}

function formatDateTime(iso: string): string {
  const d = new Date(iso)
  return d.toLocaleDateString('vi-VN', { day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' })
}

async function loadDashboard() {
  loading.value = true
  error.value = null
  try {
    data.value = await srsApi.getDashboard()
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Không thể tải dữ liệu thống kê học tập'
  } finally {
    loading.value = false
  }
}

onMounted(loadDashboard)
</script>

<template>
  <div class="no-snow-cap space-y-6">
    <!-- Top Header -->
    <section class="holyy-hero rounded-3xl p-5 sm:p-6 shadow-sm">
      <div
        class="pointer-events-none absolute -right-4 -bottom-8 font-brush text-[120px] leading-none text-white/5 select-none"
        aria-hidden="true"
      >
        狐
      </div>
      <div class="relative z-10 flex flex-wrap items-center justify-between gap-4">
        <div class="flex items-center gap-3.5">
          <div class="hidden sm:flex rounded-2xl bg-white/10 p-2 ring-1 ring-white/20">
            <FoxLogo :size="48" />
          </div>
          <div>
            <div class="inline-flex items-center gap-1.5 rounded-full bg-white/15 px-3 py-1 text-xs font-semibold text-amber-200 ring-1 ring-white/15">
              <BarChart3 class="h-3.5 w-3.5 text-amber-300" />
              Thống kê &amp; Phân tích trí nhớ FSRS
            </div>
            <h1 class="mt-2 text-2xl font-extrabold tracking-tight text-white">
              Bảng điều khiển học tập Holyy
            </h1>
          </div>
        </div>

        <div class="flex flex-wrap items-center gap-2">
          <button
            type="button"
            @click="loadDashboard"
            :disabled="loading"
            class="holyy-btn holyy-btn-glass px-3.5 py-2 text-xs"
          >
            <RefreshCw class="h-3.5 w-3.5" :class="{ 'animate-spin': loading }" />
            Làm mới
          </button>
          <RouterLink
            to="/review"
            class="holyy-btn holyy-btn-gold px-4 py-2 text-xs"
          >
            <Sparkles class="h-3.5 w-3.5" />
            Ôn thẻ đến hạn ({{ data?.dueCount ?? srsStore.summary?.dueCount ?? 0 }})
          </RouterLink>
        </div>
      </div>
    </section>

    <div v-if="loading" class="rounded-2xl border border-stone-200 bg-white p-12 text-center text-sm text-stone-500">
      Đang tổng hợp dữ liệu FSRS và lịch sử bài làm...
    </div>

    <div v-else-if="error" class="rounded-2xl border border-rose-200 bg-rose-50 p-5 text-sm text-rose-800">
      {{ error }}
    </div>

    <template v-else-if="data">
      <!-- 4 KPI Cards -->
      <section class="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
        <div class="rounded-2xl border border-amber-200 bg-gradient-to-br from-amber-50 to-white p-5 shadow-2xs">
          <div class="flex items-center justify-between text-xs font-semibold text-amber-800">
            <span>Chuỗi học liên tiếp</span>
            <Flame class="h-4 w-4 text-amber-600" />
          </div>
          <div class="mt-2 text-3xl font-extrabold text-stone-900">{{ data.streakDays }} ngày</div>
          <p class="mt-1 text-xs text-stone-500">Duy trì mỗi ngày để giữ độ bền trí nhớ</p>
        </div>

        <div class="rounded-2xl border border-emerald-200 bg-gradient-to-br from-emerald-50 to-white p-5 shadow-2xs">
          <div class="flex items-center justify-between text-xs font-semibold text-emerald-800">
            <span>Chữ Hán đã thuộc</span>
            <Brain class="h-4 w-4 text-emerald-600" />
          </div>
          <div class="mt-2 text-3xl font-extrabold text-stone-900">
            {{ data.totalHanziMastered }}
            <span class="text-base font-semibold text-stone-400">/ {{ data.totalHanziInCurriculum }}</span>
          </div>
          <p class="mt-1 text-xs text-stone-500">
            Đã học {{ data.totalHanziLearned }} chữ · Tỉ lệ nhớ ước tính {{ data.averageRetentionPercent }}%
          </p>
        </div>

        <div class="rounded-2xl border border-rose-200 bg-gradient-to-br from-rose-50 to-white p-5 shadow-2xs">
          <div class="flex items-center justify-between text-xs font-semibold text-rose-800">
            <span>Thẻ đến hạn hôm nay</span>
            <Zap class="h-4 w-4 text-rose-600" />
          </div>
          <div class="mt-2 text-3xl font-extrabold text-rose-700">{{ data.dueCount }}</div>
          <p class="mt-1 text-xs text-stone-500">Tổng số thẻ đang theo dõi: {{ data.totalCards }}</p>
        </div>

        <div class="rounded-2xl border border-indigo-200 bg-gradient-to-br from-indigo-50 to-white p-5 shadow-2xs">
          <div class="flex items-center justify-between text-xs font-semibold text-indigo-800">
            <span>Điểm viết &amp; ảnh tay</span>
            <Award class="h-4 w-4 text-indigo-600" />
          </div>
          <div class="mt-2 text-3xl font-extrabold text-stone-900">
            {{ data.averageSubmissionScore != null ? `${data.averageSubmissionScore}đ` : '—' }}
          </div>
          <p class="mt-1 text-xs text-stone-500">{{ data.totalSubmissions }} bài đã nộp &amp; chấm điểm</p>
        </div>
      </section>

      <!-- Card Distribution + 7-Day Forecast -->
      <section class="grid gap-5 lg:grid-cols-2">
        <!-- State Distribution -->
        <div class="rounded-2xl border border-stone-200 bg-white p-5 shadow-2xs space-y-4">
          <div class="flex items-center justify-between">
            <h2 class="text-sm font-bold text-stone-900">Phân bố trạng thái thẻ FSRS</h2>
            <span class="text-xs text-stone-500">{{ data.totalCards }} thẻ</span>
          </div>

          <div class="flex h-3 w-full overflow-hidden rounded-full bg-stone-100">
            <div
              v-if="stateRatio(data.masteredCount) > 0"
              class="bg-emerald-500 transition-all"
              :style="{ width: `${stateRatio(data.masteredCount)}%` }"
              title="Đã thuộc"
            />
            <div
              v-if="stateRatio(data.learningCount) > 0"
              class="bg-sky-500 transition-all"
              :style="{ width: `${stateRatio(data.learningCount)}%` }"
              title="Đang học"
            />
            <div
              v-if="stateRatio(data.relearningCount) > 0"
              class="bg-rose-500 transition-all"
              :style="{ width: `${stateRatio(data.relearningCount)}%` }"
              title="Đang học lại (quên)"
            />
            <div
              v-if="stateRatio(data.newCount) > 0"
              class="bg-stone-300 transition-all"
              :style="{ width: `${stateRatio(data.newCount)}%` }"
              title="Thẻ mới"
            />
          </div>

          <div class="grid grid-cols-2 gap-3 text-xs sm:grid-cols-4">
            <div class="rounded-xl bg-emerald-50 p-2.5">
              <div class="font-semibold text-emerald-800">Đã thuộc</div>
              <div class="mt-0.5 text-lg font-bold text-emerald-900">{{ data.masteredCount }}</div>
            </div>
            <div class="rounded-xl bg-sky-50 p-2.5">
              <div class="font-semibold text-sky-800">Đang học</div>
              <div class="mt-0.5 text-lg font-bold text-sky-900">{{ data.learningCount }}</div>
            </div>
            <div class="rounded-xl bg-rose-50 p-2.5">
              <div class="font-semibold text-rose-800">Học lại</div>
              <div class="mt-0.5 text-lg font-bold text-rose-900">{{ data.relearningCount }}</div>
            </div>
            <div class="rounded-xl bg-stone-100 p-2.5">
              <div class="font-semibold text-stone-700">Chưa ôn</div>
              <div class="mt-0.5 text-lg font-bold text-stone-900">{{ data.newCount }}</div>
            </div>
          </div>
        </div>

        <!-- 7-Day Forecast -->
        <div class="rounded-2xl border border-stone-200 bg-white p-5 shadow-2xs space-y-4">
          <div class="flex items-center justify-between">
            <h2 class="inline-flex items-center gap-1.5 text-sm font-bold text-stone-900">
              <Calendar class="h-4 w-4 text-rose-600" />
              Dự báo khối lượng ôn tập 7 ngày tới
            </h2>
          </div>

          <div class="grid grid-cols-7 items-end gap-2 pt-3 h-36">
            <div
              v-for="day in data.upcomingForecast"
              :key="day.dateIso"
              class="flex h-full flex-col items-center justify-end gap-1.5"
            >
              <span class="text-[11px] font-bold text-stone-700">{{ day.dueCount }}</span>
              <div class="flex w-full flex-1 items-end justify-center">
                <div
                  class="w-full max-w-[34px] rounded-t-lg transition-all"
                  :class="day.dueCount > 0 ? 'bg-rose-500' : 'bg-stone-200'"
                  :style="{
                    height: `${day.dueCount === 0 ? 8 : Math.max(16, Math.round((day.dueCount / maxForecastDue) * 100))}%`,
                  }"
                />
              </div>
              <span class="text-[10px] font-medium text-stone-500 text-center leading-tight">
                {{ day.labelVi }}
              </span>
            </div>
          </div>
        </div>
      </section>

      <!-- Weak / Forgotten Hanzi Characters List -->
      <section class="rounded-2xl border border-rose-200 bg-white p-5 shadow-2xs space-y-4 sm:p-6">
        <div class="flex flex-wrap items-center justify-between gap-3">
          <div>
            <h2 class="inline-flex items-center gap-2 text-base font-bold text-stone-900">
              <AlertTriangle class="h-4 w-4 text-rose-600" />
              Danh sách chữ Hán hay quên &amp; chữ nhiều nét cần ưu tiên
            </h2>
            <p class="mt-0.5 text-xs text-stone-500">
              Hệ thống tự gom các chữ bạn từng bấm Quên, đang ở trạng thái Học lại, hoặc chữ nhiều nét (≥9 nét) có độ bền trí nhớ còn thấp.
            </p>
          </div>

          <button
            v-if="filteredWeakChars.length > 0"
            type="button"
            :disabled="boosting"
            @click="boostAndReviewWeakChars()"
            class="holyy-btn holyy-btn-primary px-4 py-2 text-xs"
          >
            <Zap class="h-3.5 w-3.5" />
            {{ boosting ? 'Đang kích hoạt...' : `Ôn ngay nhóm này (${filteredWeakChars.length} chữ)` }}
          </button>
        </div>

        <div class="flex flex-wrap gap-2">
          <button
            type="button"
            @click="weakFilter = 'all'"
            class="holyy-chip rounded-full px-3.5 py-1.5 text-xs"
            :class="{ 'holyy-chip--active': weakFilter === 'all' }"
          >
            Tất cả ({{ data.weakCharacters.length }})
          </button>
          <button
            type="button"
            @click="weakFilter = 'lapsed'"
            class="holyy-chip rounded-full px-3.5 py-1.5 text-xs"
            :class="{ 'holyy-chip--active': weakFilter === 'lapsed' }"
          >
            Hay quên ({{ data.weakCharacters.filter((w) => w.lapses > 0 || w.state === 'RELEARNING').length }})
          </button>
          <button
            type="button"
            @click="weakFilter = 'hard_strokes'"
            class="holyy-chip rounded-full px-3.5 py-1.5 text-xs"
            :class="weakFilter === 'hard_strokes' ? 'holyy-chip--amber' : ''"
          >
            Chữ nhiều nét ≥9 ({{ data.weakCharacters.filter((w) => w.autoHard).length }})
          </button>
        </div>

        <div
          v-if="filteredWeakChars.length === 0"
          class="rounded-xl border border-dashed border-stone-200 bg-stone-50 p-6 text-center text-xs text-stone-500"
        >
          Chưa có chữ yếu nào trong mục này — rất tốt! Hãy tiếp tục học flashcard và luyện viết câu hằng ngày.
        </div>

        <div v-else class="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
          <article
            v-for="item in filteredWeakChars"
            :key="item.charValue"
            class="flex flex-col justify-between rounded-xl border border-stone-200 bg-stone-50/40 p-4 space-y-3"
          >
            <div class="flex items-start justify-between gap-2">
              <div class="flex items-center gap-3">
                <button
                  type="button"
                  @click="openStrokeModal(item)"
                  class="holyy-choice hanzi-font flex h-14 w-14 shrink-0 items-center justify-center text-3xl font-bold"
                  title="Bấm để luyện nét chữ này"
                >
                  {{ item.charValue }}
                </button>
                <div>
                  <div class="flex items-center gap-1.5">
                    <span class="text-sm font-bold text-rose-700">{{ item.pinyin }}</span>
                    <button
                      type="button"
                      @click="toggleSpeak(`dash-weak-${item.charValue}`, item.charValue)"
                      class="p-1"
                      :class="isPlaying(`dash-weak-${item.charValue}`) ? 'holyy-btn-icon-soft' : 'holyy-btn-icon'"
                      :title="getTitle(`dash-weak-${item.charValue}`, 'Nghe phát âm')"
                    >
                      <Square v-if="isPlaying(`dash-weak-${item.charValue}`)" class="h-3.5 w-3.5 fill-current" />
                      <Volume2 v-else class="h-3.5 w-3.5" />
                    </button>
                  </div>
                  <div class="text-xs font-medium text-stone-800">{{ item.meaningVi }}</div>
                  <div class="mt-0.5 text-[11px] text-stone-500">
                    Bộ {{ item.radical || '?' }} · {{ item.strokeCount ?? '?' }} nét
                    <span v-if="item.decomposition"> · {{ formatDecomposition(item.decomposition) }}</span>
                  </div>
                </div>
              </div>
            </div>

            <div class="flex flex-wrap items-center justify-between gap-2 border-t border-stone-100 pt-2.5 text-[11px]">
              <span
                :class="[
                  'rounded-full px-2 py-0.5 font-semibold',
                  item.lapses > 0 || item.state === 'RELEARNING'
                    ? 'bg-rose-100 text-rose-800'
                    : 'bg-amber-100 text-amber-800',
                ]"
              >
                {{ item.reasonLabel }}
              </span>
              <span class="text-stone-500">Độ bền: {{ item.stability }}d</span>
            </div>

            <div class="flex items-center gap-2">
              <button
                type="button"
                @click="openStrokeModal(item)"
                class="holyy-btn holyy-btn-secondary flex-1 px-2.5 py-1.5 text-xs"
              >
                <PenTool class="h-3.5 w-3.5 text-rose-600" />
                Tập viết nét
              </button>
              <button
                type="button"
                :disabled="boosting"
                @click="boostAndReviewWeakChars([item.charValue])"
                class="holyy-btn holyy-btn-ink px-3 py-1.5 text-xs"
              >
                Ôn ngay
                <ArrowRight class="h-3 w-3" />
              </button>
            </div>
          </article>
        </div>
      </section>

      <!-- Lesson Mastery + Recent Submissions -->
      <section class="grid gap-5 lg:grid-cols-3">
        <div class="lg:col-span-2 rounded-2xl border border-stone-200 bg-white p-5 shadow-2xs space-y-4">
          <h2 class="text-sm font-bold text-stone-900">Tiến độ thành thạo từng bài học</h2>
          <div class="grid gap-3 sm:grid-cols-2">
            <RouterLink
              v-for="l in data.lessonProgress"
              :key="l.lessonId"
              :to="`/lessons/${l.lessonId}`"
              class="rounded-xl border border-stone-200 p-3.5 transition hover:border-rose-300 hover:bg-rose-50/20"
            >
              <div class="flex items-center justify-between text-xs">
                <span class="font-bold text-stone-500">Bài {{ l.lessonNumber }}</span>
                <span class="font-semibold text-stone-700">{{ l.masteryPercent }}%</span>
              </div>
              <div class="mt-1 hanzi-font truncate text-sm font-bold text-stone-900">{{ l.title }}</div>
              <div class="mt-2 h-1.5 w-full overflow-hidden rounded-full bg-stone-100">
                <div
                  class="h-full transition-all"
                  :class="l.masteryPercent >= 80 ? 'bg-emerald-500' : 'bg-rose-500'"
                  :style="{ width: `${l.masteryPercent}%` }"
                />
              </div>
              <div class="mt-2 flex items-center justify-between text-[11px] text-stone-500">
                <span>Đến hạn: <strong class="text-rose-700">{{ l.dueCards }}</strong></span>
                <span>Tổng thẻ: {{ l.totalCards }}</span>
              </div>
            </RouterLink>
          </div>
        </div>

        <div class="rounded-2xl border border-stone-200 bg-white p-5 shadow-2xs space-y-4">
          <h2 class="text-sm font-bold text-stone-900">Bài nộp gần đây</h2>
          <div v-if="data.recentSubmissions.length === 0" class="text-xs text-stone-500">
            Bạn chưa có bài viết đoạn văn hay ảnh viết tay nào.
          </div>
          <div v-else class="space-y-2.5">
            <RouterLink
              v-for="sub in data.recentSubmissions"
              :key="sub.id"
              :to="`/lessons/${sub.lessonId}`"
              class="block rounded-xl border border-stone-100 bg-stone-50/70 p-3 text-xs hover:border-stone-300"
            >
              <div class="flex items-center justify-between gap-2">
                <span class="font-semibold text-stone-800">{{ formatModeLabel(sub.mode) }}</span>
                <span
                  v-if="sub.score != null"
                  class="rounded-full bg-emerald-100 px-2 py-0.5 text-[11px] font-bold text-emerald-800"
                >
                  {{ sub.score }}đ
                </span>
              </div>
              <div class="mt-1 truncate hanzi-font text-stone-600">{{ sub.lessonTitle }}</div>
              <div class="mt-1 text-[10px] text-stone-400">{{ formatDateTime(sub.createdAt) }}</div>
            </RouterLink>
          </div>
        </div>
      </section>
    </template>

    <HanziStrokeModal :character="modalChar" @close="modalChar = null" />
  </div>
</template>
