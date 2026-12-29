<script setup lang="ts">
import RewardText from '../components/RewardText.vue'
import RewardIcon from '../components/RewardIcon.vue'
import CitrusSpin from '../components/CitrusSpin.vue'
import {
  ArrowRight,
  BarChart3,
  BookMarked,
  ClipboardCheck,
  Compass,
  Flame,
  Gamepad2,
  Lock,
  Mountain,
  Trees,
  Waves,
  TentTree,
  Castle,
  Sparkles,
  Trophy,
  Unlock,
  X,
} from 'lucide-vue-next'
import { computed, onMounted, ref, watch } from 'vue'
import { RouterLink, useRouter } from 'vue-router'
import type { LessonSummary } from '../api/curriculum'
import TranslationShortcut from '../components/TranslationShortcut.vue'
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
  return destinations[Math.floor(index / interval.value) % destinations.length]!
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
    case 'HSK4':
      return 'HSK4_V3'
    case 'HSK3':
      return 'HSK3_V3'
  }
})

const visibleCourses = computed(() => {
  const matched = store.courses.filter((c) => c.code === selectedCourseCode.value)
  if (matched.length > 0 || placement.selectedLevel === 'HSK4') return matched
  if (placement.selectedLevel !== 'HSK1') {
    const hsk2Fallback = store.courses.filter((c) => c.code === 'HSK2_V3')
    if (hsk2Fallback.length > 0) return hsk2Fallback
    const hsk1Fallback = store.courses.filter((c) => c.code === 'HANYU_1A')
    if (hsk1Fallback.length > 0) return hsk1Fallback
  }
  return store.courses
})

const pendingMigration = computed(
  () =>
    placement.selectedLevel !== 'HSK1' &&
    !store.loading &&
    !store.error &&
    store.courses.length > 0 &&
    !store.courses.some((c) => c.code === selectedCourseCode.value),
)

const track = computed(() => visibleCourses.value[0]?.code ?? selectedCourseCode.value)
const resumeLesson = computed(() => {
  const course = visibleCourses.value[0]
  if (!course || !auth.isAuthenticated) return null
  let latest: LessonSummary | null = null
  for (const lesson of store.lessonsByCourse[course.id] ?? []) {
    const progress = getLessonProgress(course.id, lesson.id)
    if (progress?.status !== 'IN_PROGRESS' || !progress.masteryPercent || !isUnlocked(lesson)) continue
    if (!latest || lesson.lessonNumber > latest.lessonNumber) latest = lesson
  }
  return latest
})
const isHsk4 = computed(() => track.value === 'HSK4_V3')
const interval = computed(() => isHsk4.value ? 2 : 3)
const expectedLessons = computed(() => isHsk4.value ? 50 : track.value === 'HSK3_V3' ? 30 : 27)
const expectedWords = computed(() => isHsk4.value ? 1000 : track.value === 'HSK3_V3' ? 507 : track.value === 'HSK2_V3' ? 277 : 300)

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
    placement.assessedLevel === placement.selectedLevel,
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
  placement.selectLevel(code, 1)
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
    <div class="grid grid-cols-1 gap-4 lg:grid-cols-10 items-stretch">
      <section class="holyy-hero lg:col-span-7 lg:only:col-span-full rounded-3xl p-6 sm:p-7 shadow-sm flex flex-col justify-between">
        <div
          class="pointer-events-none absolute -right-4 -bottom-10 font-brush text-[180px] leading-none text-white/5 select-none"
          aria-hidden="true"
        >
          狐
        </div>

        <div class="relative z-10 flex flex-col gap-5 justify-between h-full">
          <div class="flex items-start gap-4">
            <FoxLogo head-only :size="86" class="holyy-float" />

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
                <template v-else-if="isHsk4">
                  Học <strong>HSK 4 3.0</strong> với 1.000 mục từ và 106 điểm ngữ pháp. Cứ hai bài, luyện 25 câu ngữ pháp với 5 câu mỗi dạng.
                </template>
                <template v-else-if="track === 'HSK3_V3'">
                  Khám phá <strong>HSK 3 3.0</strong> qua 30 bài, 507 mục từ và 10 chặng đọc hiểu tổng hợp.
                </template>
                <template v-else>
                  Chinh phục trọn bộ <strong>HSK 2 3.0</strong> với 27 bài học phủ 100% 277 mục từ vựng, 54 điểm ngữ pháp trọng tâm (bổ ngữ xu hướng, bổ ngữ kết quả, câu phức), luyện viết cả câu và 9 cột mốc đọc dịch tổng hợp.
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
                  {{ isHsk4 ? 'Luyện ngữ pháp mỗi 2 bài' : 'Đọc dịch đoạn tổng hợp mỗi 3 bài' }}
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

      <TranslationShortcut v-if="!store.translationHidden" />
    </div>

    <section v-if="pendingMigration" class="holyy-card flex flex-wrap items-center justify-between gap-3 p-4">
      <span>Chưa có dữ liệu {{ placement.selectedLevelLabel }}. Vui lòng thử lại sau.</span>
      <button type="button" class="holyy-btn holyy-btn-amber" @click="switchTrackLevel('HSK1')">Chuyển về HSK 1</button>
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
              <span class="holyy-seal h-7 w-7 text-sm">{{ course.code === 'HSK4_V3' ? '四' : course.code === 'HSK3_V3' ? '三' : course.code === 'HSK2_V3' ? '二' : '学' }}</span>
              <h2 class="text-lg font-extrabold text-stone-900 sm:text-xl">{{ course.title.replace(' Chuẩn 3.0', ' 3.0').replace(/^HSK 4(?= [–—])/, 'HSK 4 3.0') }}</h2>
            </div>
            <span class="rounded-xl bg-rose-50 px-3 py-1 text-xs font-bold text-rose-700 ring-1 ring-rose-200">
              {{ course.lessonCount }} bài học
            </span>
          </div>
          <p v-if="course.description" class="mt-1.5 text-sm text-stone-600">
            {{ course.description }}
          </p>
        </div>

        <HolyyJourney
          :interval="interval"
          :lessons="store.lessonsByCourse[course.id] ?? []"
          :resume-lesson="course.id === visibleCourses[0]?.id ? resumeLesson : undefined"
        >
          <template v-if="course.id === visibleCourses[0]?.id && auth.isAuthenticated && srsStore.summary" #start>
            <section class="holyy-lesson-card holyy-lesson-card--mint gap-4 cursor-default" aria-label="Thống kê học tập">
              <span class="holyy-lesson-ribbon" aria-hidden="true" />
              <h2 class="holyy-lesson-pill self-start uppercase">
                <span class="holyy-lesson-num"><BarChart3 :size="15" /></span>
                Thống kê
              </h2>
              <div class="holyy-lesson-title flex items-center gap-2 font-extrabold text-sm sm:text-base">
                <Flame class="shrink-0 text-orange-600" fill="#ffba55" :size="21" />
                {{ srsStore.summary.streakDays }} ngày học liên tiếp
              </div>
              <dl class="holyy-lesson-meta grid grid-cols-3 gap-1 text-xs">
                <div class="flex flex-col-reverse">
                  <dt>Đến hạn</dt>
                  <dd class="text-xl font-black text-rose-700 dark:text-rose-200">{{ srsStore.summary.dueCount }}</dd>
                </div>
                <div class="flex flex-col-reverse">
                  <dt>Đã thuộc</dt>
                  <dd class="text-xl font-black text-emerald-700 dark:text-emerald-200">{{ srsStore.summary.masteredCount }}</dd>
                </div>
                <div class="flex flex-col-reverse">
                  <dt>Tổng thẻ</dt>
                  <dd class="text-xl font-black">{{ srsStore.summary.totalCards }}</dd>
                </div>
              </dl>
              <div class="holyy-lesson-meta flex flex-wrap items-center justify-between gap-2 border-t border-black/15 pt-3 text-xs">
                <RouterLink to="/dashboard" class="font-bold underline underline-offset-4" title="Thống kê và chữ hay quên">
                  Xem thống kê
                </RouterLink>
                <RouterLink to="/review" class="holyy-lesson-cta">
                  Ôn tập <ArrowRight :size="14" />
                </RouterLink>
              </div>
            </section>
          </template>
          <template #chapter="{ index }">
            <component :is="chapterStop(index)[1]" :size="18" />
            Chặng {{ Math.floor(index / interval) + 1 }} · {{ chapterStop(index)[0] }}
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
                    <RewardIcon />
                    {{ economy.getLessonUnlockCost(lesson.lessonNumber, course.code) }}
                  </span>
                </div>
              </div>

              <div class="relative z-10 mt-4 flex items-center justify-between border-t border-black/10 pt-3 text-xs holyy-lesson-meta">
                <div class="flex items-center gap-3 font-semibold">
                  <span class="inline-flex items-center gap-1">
                    <BookMarked class="h-3.5 w-3.5 text-[#9A4B16] dark:text-[var(--night-accent)]" />
                    {{ lesson.newVocabCount }} từ vựng
                  </span>
                </div>

                <span v-if="isUnlocked(lesson)" class="holyy-lesson-cta">
                  Vào học
                  <ArrowRight class="h-3.5 w-3.5" />
                </span>
                <span v-else class="holyy-lesson-unlock-cta">
                  <Unlock class="h-3.5 w-3.5" />
                  Mở {{ economy.getLessonUnlockCost(lesson.lessonNumber, course.code) }} <RewardIcon />
                </span>
              </div>
            </button>
          </template>
          <template #milestone="{ lesson }">
            <button
              type="button"
              @click="
                isUnlocked(lesson)
                  ? router.push(isHsk4 ? `/lessons/${lesson.id}?tab=practice` : `/lessons/${lesson.id}/sentences?tab=passage`)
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
                      Chặng {{ lesson.lessonNumber / interval }} · Bài {{ lesson.lessonNumber - interval + 1 }}–{{ lesson.lessonNumber }}
                    </span>
                    <span class="text-sm font-black uppercase tracking-tight text-white">
                      {{ isHsk4 ? 'Luyện ngữ pháp HSK 4' : 'Đọc hiểu & dịch Trung → Việt' }}
                    </span>
                  </div>
                  <p class="mt-0.5 text-xs text-[#FFEDD5]">
                    <template v-if="isHsk4">25 câu · Chọn đáp án, điền từ, xếp câu, sửa lỗi và chọn câu đúng.</template>
                    <template v-else>Đọc và dịch 2 đoạn văn với từ vựng từ bài 1 đến bài {{ lesson.lessonNumber }}.</template>
                  </p>
                </div>
              </div>
              <span
                class="holyy-btn shrink-0 px-4 py-2 text-xs uppercase"
                :class="isUnlocked(lesson) ? 'bg-white text-[#14110F] hover:bg-[#FFEDD5]' : 'holyy-btn-gold'"
              >
                <Lock v-if="!isUnlocked(lesson)" class="h-3.5 w-3.5" />
                <template v-if="isUnlocked(lesson)">Làm ngay</template>
                <template v-else>Mở Bài {{ lesson.lessonNumber }} ({{ economy.getLessonUnlockCost(lesson.lessonNumber, course.code) }} <RewardIcon />)</template>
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
                  Tổng kết HSK 1 3.0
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
              <RewardIcon />
              {{ unlockTargetCost }}
            </span>
          </div>
          <div v-if="auth.isAuthenticated" class="flex items-center justify-between">
            <span class="text-stone-600">Số dư hiện tại:</span>
            <span
              class="font-extrabold"
              :class="economy.coins >= unlockTargetCost ? 'text-emerald-700' : 'text-rose-700'"
            >
              {{ economy.coins }} <RewardIcon />
            </span>
          </div>
        </div>

        <div
          v-if="unlockError"
          class="mt-3 rounded-xl border border-rose-200 bg-rose-50 px-3 py-2 text-xs text-rose-800"
        >
          <RewardText :text="unlockError" />
        </div>

        <div class="mt-5 space-y-2.5">
          <template v-if="!auth.isAuthenticated">
            <RouterLink
              to="/login"
              class="holyy-btn holyy-btn-primary w-full py-2.5 text-sm"
            >
              Đăng nhập để mở khóa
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
              <template v-if="unlocking">Đang mở khóa...</template>
              <template v-else>Mở khóa ngay (-{{ unlockTargetCost }} <RewardIcon />)</template>
            </button>
          </template>

          <template v-else>
            <p class="text-xs leading-relaxed text-stone-600">
              Bạn còn thiếu <strong>{{ unlockTargetCost - economy.coins }} <RewardIcon /></strong>. Làm nhiệm vụ ngày hoặc chơi mini game cùng Holyy để kiếm thêm <RewardIcon /> nhé!
            </p>
            <div class="grid gap-2 sm:grid-cols-2">
              <RouterLink
                to="/arcade"
                @click="unlockTarget = null"
                class="holyy-btn holyy-btn-gold py-2 text-xs"
              >
                <Gamepad2 class="h-3.5 w-3.5" />
                Nhiệm vụ &amp; <RewardIcon />
              </RouterLink>
              <RouterLink
                to="/games/fishing"
                @click="unlockTarget = null"
                class="holyy-btn holyy-btn-amber py-2 text-xs"
              >
                Câu cá kiếm <RewardIcon />
              </RouterLink>
            </div>
          </template>
        </div>
      </div>
    </div>
  </div>
</template>
