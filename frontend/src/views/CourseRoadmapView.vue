<script setup lang="ts">
import CitrusSpin from '../components/CitrusSpin.vue'
import {
  ArrowRight,
  BarChart3,
  BookMarked,
  Camera,
  ClipboardCheck,
  Coins,
  Compass,
  Flame,
  Gamepad2,
  Languages,
  Layers,
  Lock,
  Mic,
  Mountain,
  Trees,
  Waves,
  TentTree,
  Castle,
  Sparkles,
  Trophy,
  Type,
  Unlock,
  X,
} from 'lucide-vue-next'
import { computed, onMounted, ref, watch } from 'vue'
import { RouterLink, useRouter } from 'vue-router'
import type { LessonSummary } from '../api/curriculum'
import HolyyJourney from '../components/HolyyJourney.vue'
import FoxLogo from '../components/FoxLogo.vue'
import { useAuthStore } from '../stores/auth'
import { useCurriculumStore } from '../stores/curriculum'
import { useEconomyStore } from '../stores/economy'
import { HSK_LEVEL_CATALOG, usePlacementStore, type HskLevelCode } from '../stores/placement'
import { useSrsStore } from '../stores/srs'

const store = useCurriculumStore()
const auth = useAuthStore()
const srsStore = useSrsStore()
const economy = useEconomyStore()
const placement = usePlacementStore()
const router = useRouter()

const unlockTarget = ref<LessonSummary | null>(null)
const unlockTargetCourseCode = ref<string>('')
const unlocking = ref(false)
const unlockError = ref<string | null>(null)

const unlockTargetCost = computed(() =>
  unlockTarget.value
    ? economy.getLessonUnlockCost(unlockTarget.value.lessonNumber, unlockTargetCourseCode.value)
    : 0,
)

function isUnlocked(lesson: LessonSummary) {
  return economy.isLessonUnlocked(lesson.lessonNumber, lesson.id, auth.isAdmin)
}

const destinations = [
  ['Rừng thông', Trees], ['Bờ hồ', Waves], ['Đèo mây', Mountain],
  ['Trại đom đóm', TentTree], ['Thành cổ', Castle], ['Thung lũng xanh', Trees],
  ['Vịnh san hô', Waves], ['Đỉnh tuyết', Mountain], ['Đồi sao', TentTree],
  ['Thành phố bình minh', Castle],
] as const

function chapterStop(index: number) {
  return destinations[Math.floor(index / 3) % destinations.length]!
}

const LESSON_CARD_THEMES = [
  'holyy-lesson-card--gold',
  'holyy-lesson-card--peach',
  'holyy-lesson-card--apricot',
  'holyy-lesson-card--mint',
  'holyy-lesson-card--rose',
] as const

function lessonThemeClass(lessonNumber: number): string {
  const index = Math.abs(lessonNumber - 1) % LESSON_CARD_THEMES.length
  return LESSON_CARD_THEMES[index]
}

function handleLessonCardClick(lesson: LessonSummary, courseCode = '') {
  if (isUnlocked(lesson)) {
    router.push(`/lessons/${lesson.id}`)
    return
  }
  unlockError.value = null
  unlockTargetCourseCode.value = courseCode
  unlockTarget.value = lesson
}

async function confirmUnlockLesson() {
  if (!unlockTarget.value || unlocking.value) return
  unlocking.value = true
  unlockError.value = null
  try {
    const id = unlockTarget.value.id
    await economy.unlockLesson(id)
    unlockTarget.value = null
    await router.push(`/lessons/${id}`)
  } catch (err) {
    unlockError.value = err instanceof Error ? err.message : 'Không thể mở khóa bài học'
  } finally {
    unlocking.value = false
  }
}

async function loadAll() {
  await store.loadCoursesAndFirstLessons()
  if (auth.isAuthenticated) {
    await Promise.all([srsStore.loadSummary(), economy.loadSummary()])
    for (const c of store.courses) {
      await srsStore.loadCourseProgress(c.id)
    }
  }
}

function getLessonProgress(courseId: number, lessonId: number) {
  return srsStore.progressByCourse[courseId]?.[lessonId] ?? null
}

const selectedCourseCode = computed(() => {
  switch (placement.selectedLevel) {
    case 'HSK1':
      return 'HANYU_1A'
    case 'HSK2':
      return 'HSK2_V3'
    case 'HSK3':
    case 'HSK4':
      return 'HSK3_V3'
  }
})

const visibleCourses = computed(() => {
  const matched = store.courses.filter((c) => c.code === selectedCourseCode.value)
  if (matched.length > 0) return matched
  if (placement.selectedLevel !== 'HSK1') {
    const hsk2Fallback = store.courses.filter((c) => c.code === 'HSK2_V3')
    if (hsk2Fallback.length > 0) return hsk2Fallback
    const hsk1Fallback = store.courses.filter((c) => c.code === 'HANYU_1A')
    if (hsk1Fallback.length > 0) return hsk1Fallback
  }
  return store.courses
})

const hsk2PendingMigration = computed(
  () =>
    (placement.selectedLevel === 'HSK2' || placement.selectedLevel === 'HSK3') &&
    !store.loading &&
    !store.error &&
    store.courses.length > 0 &&
    !store.courses.some((c) => c.code === selectedCourseCode.value),
)

const track = computed(() => visibleCourses.value[0]?.code ?? selectedCourseCode.value)
const expectedLessons = computed(() => track.value === 'HSK3_V3' ? 30 : 27)
const expectedWords = computed(() => track.value === 'HSK3_V3' ? 507 : track.value === 'HSK2_V3' ? 277 : 300)

const totalLessonsCount = computed(() =>
  visibleCourses.value.reduce(
    (sum, c) => sum + (store.lessonsByCourse[c.id]?.length ?? c.lessonCount),
    0,
  ),
)

const totalVocabCount = computed(() =>
  visibleCourses.value.reduce(
    (sum, c) =>
      sum +
      (store.lessonsByCourse[c.id] ?? []).reduce((s, l) => s + (l.newVocabCount || 0), 0),
    0,
  ),
)

const isRecommendedCourseActive = computed(
  () =>
    !placement.assessedLevel ||
    placement.assessedLevel === placement.selectedLevel ||
    (placement.assessedLevel === 'HSK4' && placement.selectedLevel === 'HSK3'),
)

const recommendedLessonTarget = computed(() => {
  const num = placement.recommendedStartLesson
  if (!num || num <= 1 || !isRecommendedCourseActive.value) return null
  for (const c of visibleCourses.value) {
    const found = (store.lessonsByCourse[c.id] || []).find((l) => l.lessonNumber === num)
    if (found) return found
  }
  return null
})

function switchTrackLevel(code: HskLevelCode) {
  placement.selectLevel(code, code === 'HSK1' || code === 'HSK2' || code === 'HSK3' ? 1 : undefined)
}

onMounted(loadAll)
watch(
  () => auth.isAuthenticated,
  (loggedIn) => {
    if (loggedIn) {
      loadAll()
    }
  },
)
</script>

<template>
  <div class="space-y-6">
    <!-- Holyy Hero Banner (7) + Featured Translation Card (3) -->
    <div class="grid grid-cols-1 gap-4 lg:grid-cols-10 items-stretch">
      <section class="holyy-hero lg:col-span-7 rounded-3xl p-6 sm:p-7 shadow-sm flex flex-col justify-between">
        <div
          class="pointer-events-none absolute -right-4 -bottom-10 font-brush text-[180px] leading-none text-white/5 select-none"
          aria-hidden="true"
        >
          狐
        </div>

        <div class="relative z-10 flex flex-col gap-5 justify-between h-full">
          <div class="flex items-start gap-4">
            <div class="hidden sm:flex shrink-0 flex-col items-center rounded-2xl bg-white/10 p-3 ring-1 ring-white/20 backdrop-blur-xs">
              <FoxLogo :size="68" class="holyy-float" />
            </div>

            <div class="space-y-2.5 max-w-2xl">
              <div class="flex flex-wrap items-center gap-2">
                <span class="inline-flex items-center gap-1.5 rounded-full bg-white/15 px-3 py-1 text-xs font-bold text-amber-200 ring-1 ring-white/15">
                  <Sparkles class="h-3.5 w-3.5 text-amber-300" />
                  Mục tiêu hiện tại: {{ HSK_LEVEL_CATALOG[placement.selectedLevel].label }}
                </span>
              </div>

              <h1 class="text-2xl font-extrabold tracking-tight text-white sm:text-3xl">
                Lộ trình chinh phục Hán tự &amp; HSK 3.0 cùng Holyy
              </h1>

              <p class="text-xs leading-relaxed text-amber-50/90 sm:text-sm">
                <template v-if="track === 'HANYU_1A'">
                  Học trọn bộ từ vựng chuẩn <strong>HSK 1 ver 3.0</strong>, tách rõ bộ thủ &amp; chiết tự từng chữ đơn, viết lại cả câu bằng tay và ôn tập ngắt quãng FSRS-4.5.
                </template>
                <template v-else-if="track === 'HSK3_V3'">
                  Khám phá <strong>HSK 3 Chuẩn 3.0</strong> qua 30 bài, 507 mục từ và 10 chặng đọc hiểu tổng hợp.
                </template>
                <template v-else>
                  Chinh phục trọn bộ <strong>HSK 2 Chuẩn 3.0</strong> với 27 bài học phủ 100% 277 mục từ vựng, 54 điểm ngữ pháp trọng tâm (bổ ngữ xu hướng, bổ ngữ kết quả, câu phức), luyện viết cả câu và 9 cột mốc đọc dịch tổng hợp.
                </template>
              </p>

              <div class="flex flex-wrap items-center gap-2 pt-1 text-xs">
                <span class="rounded-lg bg-white/10 px-2.5 py-1 font-semibold text-amber-100 ring-1 ring-white/15">
                  {{ totalLessonsCount || expectedLessons }} bài học có hệ thống
                </span>
                <span class="rounded-lg bg-white/10 px-2.5 py-1 font-semibold text-amber-100 ring-1 ring-white/15">
                  {{ totalVocabCount || expectedWords }} mục từ vựng
                </span>
                <span class="rounded-lg bg-white/10 px-2.5 py-1 font-semibold text-amber-100 ring-1 ring-white/15">
                  Đọc dịch đoạn tổng hợp mỗi 3 bài
                </span>
              </div>
            </div>
          </div>

          <div class="flex flex-wrap items-center gap-2.5 pt-1">
            <RouterLink
              to="/placement"
              class="holyy-btn holyy-btn-glass px-4 py-2.5 text-xs"
            >
              <Compass class="h-4 w-4 text-amber-300" />
              Đánh giá trình độ / Đổi HSK
            </RouterLink>

            <RouterLink
              v-if="recommendedLessonTarget"
              :to="`/lessons/${recommendedLessonTarget.id}`"
              class="holyy-btn holyy-btn-gold px-4 py-2.5 text-xs"
            >
              Vào nhanh Bài {{ recommendedLessonTarget.lessonNumber }}
              <ArrowRight class="h-4 w-4" />
            </RouterLink>
          </div>
        </div>
      </section>

      <!-- Square-ish Featured Translation Card (Bauhaus White & Orange) -->
      <RouterLink
        to="/translate"
        class="holyy-card group relative lg:col-span-3 flex flex-col justify-between overflow-hidden p-5 sm:p-6 transition-transform duration-150 hover:-translate-x-0.5 hover:-translate-y-0.5 min-h-[235px]"
      >
        <div
          class="pointer-events-none absolute -right-3 -bottom-6 font-brush text-[120px] leading-none text-[#EA580C]/[0.08] select-none"
          aria-hidden="true"
        >
          译
        </div>

        <div class="relative z-10 flex items-center justify-between gap-2">
          <div class="flex h-12 w-12 items-center justify-center border-2 border-[#14110F] bg-[#EA580C] text-white shadow-[3px_3px_0_#14110F]">
            <Languages class="h-6 w-6" />
          </div>
          <span class="border-2 border-[#14110F] bg-[#FFEDD5] px-2.5 py-1 text-[11px] font-black uppercase text-[#9A3412]">
            Nổi bật
          </span>
        </div>

        <div class="relative z-10 my-3 space-y-2">
          <h2 class="text-xl font-black uppercase tracking-tight text-[#14110F] dark:text-white group-hover:text-[#EA580C] transition-colors">
            Dịch Trung ↔ Việt
          </h2>
          <p class="text-xs leading-relaxed text-stone-600 dark:text-stone-300">
            Dịch nhanh kèm Pinyin &amp; giải thích ngữ pháp chi tiết.
          </p>
          <div class="holyy-translation-options flex flex-wrap gap-1.5 pt-1 text-[11px] font-extrabold text-[#9A3412]">
            <span class="inline-flex items-center gap-1 border-2 border-[#14110F] bg-white px-2 py-1">
              <Type class="h-3 w-3 text-[#EA580C]" />
              Văn bản
            </span>
            <span class="inline-flex items-center gap-1 border-2 border-[#14110F] bg-white px-2 py-1">
              <Camera class="h-3 w-3 text-[#EA580C]" />
              Hình ảnh
            </span>
            <span class="inline-flex items-center gap-1 border-2 border-[#14110F] bg-white px-2 py-1">
              <Mic class="h-3 w-3 text-[#EA580C]" />
              Giọng nói
            </span>
          </div>
        </div>

        <span class="holyy-btn holyy-btn-primary relative z-10 w-full justify-center py-2.5 text-xs uppercase">
          Mở trình dịch
          <ArrowRight class="h-4 w-4 transition-transform group-hover:translate-x-0.5" />
        </span>
      </RouterLink>
    </div>

    <!-- User SRS summary bar when logged in -->
    <section
      v-if="auth.isAuthenticated && srsStore.summary"
      class="holyy-card holyy-review-stats rounded-2xl border-rose-200 bg-gradient-to-r from-rose-50/90 via-white to-amber-50/80 p-5"
    >
      <div class="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
        <div class="flex flex-wrap items-center gap-4">
          <div class="flex items-center gap-2.5 rounded-xl bg-amber-100/90 px-3.5 py-2 text-amber-950">
            <Flame class="h-5 w-5 text-amber-600" />
            <div>
              <div class="text-base font-extrabold leading-none">
                {{ srsStore.summary.streakDays }} ngày
              </div>
              <div class="mt-0.5 text-[11px] font-medium text-amber-800">Chuỗi học liên tiếp</div>
            </div>
          </div>

          <div class="flex gap-5 text-xs">
            <div>
              <div class="text-lg font-extrabold text-rose-700">{{ srsStore.summary.dueCount }}</div>
              <div class="text-stone-500">Thẻ đến hạn</div>
            </div>
            <div>
              <div class="text-lg font-extrabold text-emerald-700">
                {{ srsStore.summary.masteredCount }}
              </div>
              <div class="text-stone-500">Đã thuộc</div>
            </div>
            <div>
              <div class="text-lg font-extrabold text-stone-800">{{ srsStore.summary.totalCards }}</div>
              <div class="text-stone-500">Tổng thẻ</div>
            </div>
          </div>
        </div>

        <div class="flex flex-wrap items-center gap-2.5">
          <RouterLink
            to="/dashboard"
            class="holyy-btn holyy-btn-indigo-soft px-4 py-2.5 text-xs"
          >
            <BarChart3 class="h-4 w-4" />
            Thống kê &amp; Chữ hay quên
          </RouterLink>
          <RouterLink
            to="/review"
            class="holyy-btn holyy-btn-primary px-5 py-2.5 text-xs"
          >
            <Sparkles class="h-4 w-4" />
            {{
              srsStore.summary.dueCount > 0
                ? `Ôn tập ngay (${srsStore.summary.dueCount} thẻ)`
                : 'Vào hàng đợi ôn tập'
            }}
          </RouterLink>
        </div>
      </div>
    </section>

    <!-- HSK Migration / Coming Soon Notice (only shown when needed) -->
    <section
      v-if="hsk2PendingMigration || placement.selectedLevel === 'HSK4'"
      class="space-y-3"
    >
      <div
        v-if="hsk2PendingMigration"
        class="flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-amber-200 bg-amber-50/90 px-4 py-3 text-xs text-amber-950"
      >
        <span>
          <strong>Backend chưa nạp dữ liệu {{ placement.selectedLevel === 'HSK3' ? 'HSK 3' : 'HSK 2' }}:</strong> Hãy khởi động lại Spring Boot (<code>mvn spring-boot:run</code>) để Flyway tự động chạy migration nạp dữ liệu mới vào cơ sở dữ liệu. Trong lúc đó bạn vẫn có thể xem cấp thấp hơn bên dưới.
        </span>
        <button
          type="button"
          @click="switchTrackLevel('HSK1')"
          class="holyy-btn holyy-btn-amber shrink-0 px-3.5 py-1.5 text-xs"
        >
          Chuyển về HSK 1
        </button>
      </div>

      <div
        v-else
        class="flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-amber-200 bg-amber-50/90 px-4 py-3 text-xs text-amber-950"
      >
        <span>
          Lộ trình chi tiết cho <strong>{{ HSK_LEVEL_CATALOG[placement.selectedLevel].label }}</strong> đang được phát triển. Trong lúc chờ đợi, bạn có thể học trọn bộ <strong>HSK 3 (30 bài · 507 từ vựng 3.0)</strong> ngay bên dưới hoặc ôn lại <strong>HSK 2 / HSK 1</strong>!
        </span>
        <div class="flex flex-wrap items-center gap-2 shrink-0">
          <button
            type="button"
            @click="switchTrackLevel('HSK3')"
            class="holyy-btn holyy-btn-amber px-3.5 py-1.5 text-xs"
          >
            Học HSK 3 ngay
          </button>
          <button
            type="button"
            @click="switchTrackLevel('HSK2')"
            class="holyy-btn holyy-btn-secondary px-3.5 py-1.5 text-xs"
          >
            Về HSK 2
          </button>
        </div>
      </div>
    </section>

    <CitrusSpin v-if="store.loading" page />

    <div
      v-else-if="store.error"
      class="flex flex-col gap-3 rounded-2xl border border-rose-200 bg-rose-50 p-5 text-sm text-rose-800 sm:flex-row sm:items-center sm:justify-between"
    >
      <div>
        <p class="font-semibold">Không kết nối được Backend</p>
        <p class="mt-1 text-xs text-rose-700">{{ store.error }}</p>
        <p class="mt-2 text-xs text-rose-700">
          Nếu đang mở bản chạy máy cá nhân, hãy kiểm tra PostgreSQL (<code>docker compose up -d</code>) và Spring Boot (<code>mvn spring-boot:run</code>). Nếu đang dùng bản web online, máy chủ miễn phí có thể đang khởi động lại (đợi 20–40 giây rồi bấm thử lại) hoặc cần cấu hình đúng <code>VITE_API_BASE_URL</code>.
        </p>
      </div>
      <button
        type="button"
        @click="loadAll"
        class="holyy-btn holyy-btn-primary shrink-0 px-4 py-2 text-xs"
      >
        Thử kết nối lại
      </button>
    </div>

    <div v-else class="space-y-6">
      <section
        v-for="course in visibleCourses"
        :key="course.id"
        class="holyy-course-panel p-5 sm:p-6"
      >
        <div class="border-b border-stone-200/80 pb-4">
          <div class="flex flex-wrap items-center justify-between gap-2">
            <div class="flex items-center gap-2.5">
              <span class="holyy-seal h-7 w-7 text-sm">{{ course.code === 'HSK3_V3' ? '三' : course.code === 'HSK2_V3' ? '二' : '学' }}</span>
              <h2 class="text-lg font-extrabold text-stone-900 sm:text-xl">{{ course.title }}</h2>
            </div>
            <span class="rounded-xl bg-rose-50 px-3 py-1 text-xs font-bold text-rose-700 ring-1 ring-rose-200">
              {{ course.lessonCount }} bài học
            </span>
          </div>
          <p v-if="course.description" class="mt-1.5 text-sm text-stone-600">
            {{ course.description }}
          </p>
        </div>

        <HolyyJourney :lessons="store.lessonsByCourse[course.id] ?? []">
          <template #chapter="{ index }">
            <component :is="chapterStop(index)[1]" :size="18" />
            Chặng {{ Math.floor(index / 3) + 1 }} · {{ chapterStop(index)[0] }}
          </template>
          <template #lesson="{ lesson }">
            <button
              type="button"
              @click="handleLessonCardClick(lesson, course.code)"
              class="group holyy-lesson-card"
              :class="[
                lessonThemeClass(lesson.lessonNumber),
                isUnlocked(lesson) &&
                isRecommendedCourseActive &&
                placement.recommendedStartLesson === lesson.lessonNumber &&
                placement.recommendedStartLesson > 1
                  ? 'ring-2 ring-amber-500 ring-offset-2'
                  : '',
              ]"
            >
              <!-- Decorative corner ribbon -->
              <span class="holyy-lesson-ribbon" aria-hidden="true" />

              <div class="relative z-10">
                <div class="flex items-start justify-between gap-2">
                  <div class="flex flex-wrap items-center gap-1.5">
                    <span class="holyy-lesson-pill">
                      <span class="holyy-lesson-num">
                        {{ String(lesson.lessonNumber).padStart(2, '0') }}
                      </span>
                      <span>BÀI {{ lesson.lessonNumber }}</span>
                    </span>

                    <span
                      v-if="
                        isUnlocked(lesson) &&
                        isRecommendedCourseActive &&
                        placement.recommendedStartLesson === lesson.lessonNumber &&
                        placement.recommendedStartLesson > 1
                      "
                      class="rounded-full bg-amber-300/90 px-2 py-0.5 text-[10px] font-black text-amber-950"
                    >
                      Gợi ý
                    </span>
                    <span
                      v-else-if="isUnlocked(lesson) && getLessonProgress(course.id, lesson.id)?.status === 'COMPLETED'"
                      class="rounded-full bg-emerald-600 px-2 py-0.5 text-[10px] font-extrabold text-white"
                    >
                      ✓ Hoàn thành
                    </span>
                    <span
                      v-else-if="!isUnlocked(lesson)"
                      class="inline-flex items-center gap-1 rounded-full bg-[#2B1A10] px-2 py-0.5 text-[10px] font-extrabold text-[#FFE082] ring-1 ring-[#F59E0B]/60"
                    >
                      <Lock class="h-2.5 w-2.5" />
                      Chưa mở
                    </span>
                  </div>

                  <div
                    class="flex h-9 w-9 shrink-0 items-center justify-center border-2 border-[#14110F] bg-white transition duration-200 group-hover:scale-105"
                    :class="isUnlocked(lesson) ? '' : 'opacity-60 grayscale'"
                  >
                    <FoxLogo :size="26" />
                  </div>
                </div>

                <h3 class="mt-3 hanzi-font text-base font-extrabold leading-snug holyy-lesson-title">
                  {{ lesson.title }}
                </h3>
                <p v-if="lesson.summary" class="mt-1 line-clamp-2 text-xs leading-relaxed holyy-lesson-desc">
                  {{ lesson.summary }}
                </p>

                <!-- Mastery / Status Bar -->
                <template v-if="isUnlocked(lesson)">
                  <div class="mt-3.5">
                    <div class="flex items-center justify-between text-[11px] holyy-lesson-meta font-semibold">
                      <span>Độ thuộc:</span>
                      <span
                        v-if="(getLessonProgress(course.id, lesson.id)?.masteryPercent ?? 0) === 0"
                        class="rounded-full bg-white/75 px-2 py-0.5 text-[10px] font-bold text-[#7A5520] ring-1 ring-black/10"
                      >
                        ★ Chưa học
                      </span>
                      <span v-else class="font-extrabold text-[#3D2512] dark:text-[var(--night-accent)]">
                        {{ getLessonProgress(course.id, lesson.id)?.masteryPercent ?? 0 }}%
                      </span>
                    </div>

                    <div class="mt-1.5 relative h-2.5 w-full overflow-hidden border border-[#14110F] bg-white">
                      <div
                        class="h-full bg-gradient-to-r from-[#C2410C] via-[#F97316] to-[#FDBA74] transition-all duration-300"
                        :style="{
                          width: `${getLessonProgress(course.id, lesson.id)?.masteryPercent ?? 0}%`,
                        }"
                      />
                    </div>
                  </div>
                </template>
                <div v-else class="mt-3.5 holyy-lesson-lock-bar">
                  <span class="inline-flex items-center gap-1.5 text-[11px] font-bold text-[#FFE082]">
                    <Lock class="h-3.5 w-3.5 text-[#FBBF24]" />
                    Mở khóa bài học
                  </span>
                  <span class="inline-flex items-center gap-1 rounded-full bg-amber-400/20 px-2 py-0.5 text-[11px] font-black text-[#FFE89E] ring-1 ring-amber-400/40">
                    <Coins class="h-3 w-3 text-[#FBBF24]" />
                    {{ economy.getLessonUnlockCost(lesson.lessonNumber, course.code) }} Xu
                  </span>
                </div>
              </div>

              <div class="relative z-10 mt-4 flex items-center justify-between border-t border-black/10 pt-3 text-xs holyy-lesson-meta">
                <div class="flex items-center gap-3 font-semibold">
                  <span class="inline-flex items-center gap-1">
                    <Layers class="h-3.5 w-3.5 text-[#9A4B16] dark:text-[var(--night-accent)]" />
                    {{ lesson.newHanziCount }} chữ mới
                  </span>
                  <span class="inline-flex items-center gap-1">
                    <BookMarked class="h-3.5 w-3.5 text-[#9A4B16] dark:text-[var(--night-accent)]" />
                    {{ lesson.newVocabCount }} từ
                  </span>
                </div>

                <span v-if="isUnlocked(lesson)" class="holyy-lesson-cta">
                  Vào học
                  <ArrowRight class="h-3.5 w-3.5" />
                </span>
                <span v-else class="holyy-lesson-unlock-cta">
                  <Unlock class="h-3.5 w-3.5" />
                  Mở {{ economy.getLessonUnlockCost(lesson.lessonNumber, course.code) }} Xu
                </span>
              </div>
            </button>
          </template>
          <template #milestone="{ lesson }">
            <button
              type="button"
              @click="
                isUnlocked(lesson)
                  ? router.push(`/lessons/${lesson.id}/sentences?tab=passage`)
                  : handleLessonCardClick(lesson, course.code)
              "
              class="holyy-milestone-banner flex flex-col gap-3 p-4 text-left transition cursor-pointer"
            >
              <div class="flex items-start gap-3.5">
                <div class="hidden h-10 w-10 shrink-0 items-center justify-center border-2 border-[#14110F] bg-white text-[#EA580C] sm:flex shadow-[3px_3px_0_#14110F]">
                  <Trophy class="h-5 w-5" />
                </div>
                <div>
                  <div class="flex flex-wrap items-center gap-2">
                    <span class="border border-white bg-[#14110F] px-2.5 py-0.5 text-[11px] font-black uppercase text-[#FDBA74]">
                      Chặng {{ lesson.lessonNumber / 3 }} · Bài {{ lesson.lessonNumber - 2 }}–{{ lesson.lessonNumber }}
                    </span>
                    <span class="text-sm font-black uppercase tracking-tight text-white">
                      Đọc hiểu &amp; dịch Trung → Việt
                    </span>
                  </div>
                  <p class="mt-0.5 text-xs text-[#FFEDD5]">
                    Đọc và dịch 2 đoạn văn với từ vựng từ bài 1 đến bài {{ lesson.lessonNumber }}.
                  </p>
                </div>
              </div>
              <span
                class="holyy-btn shrink-0 px-4 py-2 text-xs uppercase"
                :class="isUnlocked(lesson) ? 'bg-white text-[#14110F] hover:bg-[#FFEDD5]' : 'holyy-btn-gold'"
              >
                <Lock v-if="!isUnlocked(lesson)" class="h-3.5 w-3.5" />
                {{ isUnlocked(lesson) ? 'Làm ngay' : `Mở Bài ${lesson.lessonNumber} (${economy.getLessonUnlockCost(lesson.lessonNumber, course.code)} Xu)` }}
                <ArrowRight v-if="isUnlocked(lesson)" class="h-3.5 w-3.5" />
              </span>
            </button>
          </template>
        </HolyyJourney>
      </section>

      <!-- Capstone Mock Exam HSK 1 ver 3.0 CTA -->
      <section v-if="track === 'HANYU_1A'" class="holyy-card p-6 sm:p-7">
        <div class="flex flex-col gap-5 sm:flex-row sm:items-center sm:justify-between">
          <div class="flex items-start gap-4">
            <div class="flex h-12 w-12 shrink-0 items-center justify-center border-2 border-[#14110F] bg-[#EA580C] text-white shadow-[3px_3px_0_#14110F]">
              <Trophy class="h-6 w-6" />
            </div>
            <div>
              <div class="flex flex-wrap items-center gap-2">
                <span class="border border-[#14110F] bg-[#FFEDD5] px-2.5 py-0.5 text-[11px] font-black uppercase text-[#9A3412]">
                  Tổng kết HSK 1 chuẩn 3.0
                </span>
                <span class="border border-[#14110F] bg-[#FDBA74] px-2.5 py-0.5 text-[11px] font-black uppercase text-[#14110F]">
                  40 câu · 8 dạng bài · 40 phút
                </span>
              </div>
              <h2 class="mt-2 text-lg font-extrabold tracking-tight text-stone-900 sm:text-xl">
                Phòng thi thử tổng kết kiến thức HSK 1 — Holyy Mock Exam
              </h2>
              <p class="mt-1 max-w-2xl text-xs leading-relaxed text-stone-600 sm:text-sm">
                Hoàn thành lộ trình từ vựng? Kiểm tra toàn diện Nghe hiểu (20 câu · 15 phút, đọc 2 lần mỗi câu) và Đọc hiểu (20 câu · 25 phút, có dạng câu hỏi ★ &amp; điền khuyết), chấm điểm thang 200 và giải thích chi tiết từng câu bằng tiếng Việt.
              </p>
            </div>
          </div>

          <RouterLink
            to="/mock-exams"
            class="holyy-btn holyy-btn-primary shrink-0 px-5 py-3 text-sm"
          >
            <ClipboardCheck class="h-4 w-4" />
            Vào Phòng thi thử 40 câu
            <ArrowRight class="h-4 w-4" />
          </RouterLink>
        </div>
      </section>
    </div>

    <!-- Modal mở khóa bài học bằng Xu -->
    <div
      v-if="unlockTarget"
      class="fixed inset-0 z-50 flex items-center justify-center bg-stone-950/60 p-4 backdrop-blur-xs"
      @click.self="unlockTarget = null"
    >
      <div class="holyy-card relative w-full max-w-md rounded-3xl p-6 shadow-xl">
        <button
          type="button"
          @click="unlockTarget = null"
          class="holyy-btn-icon absolute top-4 right-4 h-8 w-8 text-stone-500"
          aria-label="Đóng"
        >
          <X class="h-4 w-4" />
        </button>

        <div class="flex items-center gap-3">
          <FoxLogo :size="44" />
          <div>
            <div class="text-xs font-bold uppercase tracking-wider text-amber-700">
              Mở khóa bài học · {{ economy.freeLessonLimit }} bài đầu miễn phí
            </div>
            <h3 class="text-base font-extrabold text-stone-900 hanzi-font">
              Bài {{ unlockTarget.lessonNumber }}: {{ unlockTarget.title }}
            </h3>
          </div>
        </div>

        <div class="mt-4 rounded-2xl border border-amber-200 bg-amber-50/70 p-4 text-xs space-y-2">
          <div class="flex items-center justify-between">
            <span class="text-stone-600">Chi phí mở khóa:</span>
            <span class="inline-flex items-center gap-1 font-extrabold text-amber-900">
              <Coins class="h-4 w-4 text-amber-600" />
              {{ unlockTargetCost }} Xu
            </span>
          </div>
          <div v-if="auth.isAuthenticated" class="flex items-center justify-between">
            <span class="text-stone-600">Số dư hiện tại:</span>
            <span
              class="font-extrabold"
              :class="economy.coins >= unlockTargetCost ? 'text-emerald-700' : 'text-rose-700'"
            >
              {{ economy.coins }} Xu
            </span>
          </div>
        </div>

        <div
          v-if="unlockError"
          class="mt-3 rounded-xl border border-rose-200 bg-rose-50 px-3 py-2 text-xs text-rose-800"
        >
          {{ unlockError }}
        </div>

        <div class="mt-5 space-y-2.5">
          <template v-if="!auth.isAuthenticated">
            <RouterLink
              to="/login"
              class="holyy-btn holyy-btn-primary w-full py-2.5 text-sm"
            >
              Đăng nhập để dùng Xu mở khóa
            </RouterLink>
          </template>

          <template v-else-if="economy.coins >= unlockTargetCost">
            <button
              type="button"
              :disabled="unlocking"
              @click="confirmUnlockLesson"
              class="holyy-btn holyy-btn-primary w-full py-2.5 text-sm"
            >
              <Unlock class="h-4 w-4" />
              {{ unlocking ? 'Đang mở khóa...' : `Mở khóa ngay (-${unlockTargetCost} Xu)` }}
            </button>
          </template>

          <template v-else>
            <p class="text-xs leading-relaxed text-stone-600">
              Bạn còn thiếu <strong>{{ unlockTargetCost - economy.coins }} Xu</strong>. Làm nhiệm vụ ngày hoặc chơi mini game cùng Holyy để kiếm thêm Xu nhé!
            </p>
            <div class="grid gap-2 sm:grid-cols-2">
              <RouterLink
                to="/arcade"
                @click="unlockTarget = null"
                class="holyy-btn holyy-btn-gold py-2 text-xs"
              >
                <Gamepad2 class="h-3.5 w-3.5" />
                Nhiệm vụ &amp; Xu
              </RouterLink>
              <RouterLink
                to="/games/fishing"
                @click="unlockTarget = null"
                class="holyy-btn holyy-btn-amber py-2 text-xs"
              >
                Câu cá kiếm Xu
              </RouterLink>
            </div>
          </template>
        </div>
      </div>
    </div>
  </div>
</template>
