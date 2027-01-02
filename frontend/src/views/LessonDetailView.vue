<script setup lang="ts">
import RewardText from '../components/RewardText.vue'
import RewardIcon from '../components/RewardIcon.vue'
import CitrusSpin from '../components/CitrusSpin.vue'
import LessonActivityArt from '../components/LessonActivityArt.vue'
import { BookOpen, Gamepad2, Layers, Lock, PenTool, Square, Unlock, Volume2 } from 'lucide-vue-next'
import { computed, defineAsyncComponent, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { RouterLink, useRouter } from 'vue-router'
import type { HanziCharacter } from '../api/curriculum'
import { srsApi } from '../api/srs'
import FoxLogo from '../components/FoxLogo.vue'
import HanziStrokeModal from '../components/HanziStrokeModal.vue'
import { useAuthStore } from '../stores/auth'
import { useCurriculumStore } from '../stores/curriculum'
import { useEconomyStore } from '../stores/economy'
import { useSrsStore } from '../stores/srs'
import { formatDecomposition } from '../utils/hanziFormat'
import { useHolyySpeech } from '../utils/speech'

const Hsk4GrammarPractice = defineAsyncComponent(() => import('../components/Hsk4GrammarPractice.vue'))

const props = defineProps<{
  lessonId: number
}>()

const store = useCurriculumStore()
const auth = useAuthStore()
const srsStore = useSrsStore()
const economy = useEconomyStore()
const router = useRouter()
const enrolling = ref(false)
const unlocking = ref(false)
const unlockError = ref<string | null>(null)
const activeTab = ref<'hanzi' | 'vocab' | 'grammar'>('hanzi')
const selectedHanzi = ref<HanziCharacter | null>(null)
const revealedWritingKeys = ref(new Set<string>())
function toggleWritingPinyin(key: string) {
  if (!revealedWritingKeys.value.delete(key)) revealedWritingKeys.value.add(key)
}
const revealedVocabIds = ref<Set<number>>(new Set())

async function startLessonFlashcards() {
  if (!auth.isAuthenticated) {
    await router.push({ name: 'login', query: { redirect: `/lessons/${props.lessonId}/flashcards` } })
    return
  }
  enrolling.value = true
  try {
    await srsApi.enrollLesson(props.lessonId)
    await srsStore.loadSummary()
    await router.push(`/lessons/${props.lessonId}/flashcards`)
  } finally {
    enrolling.value = false
  }
}

const lesson = computed(() => store.currentLesson)
// Keep each word intact on the writing tab, even if its characters only occur in compounds.
const writingCards = computed(() => {
  if (!lesson.value) return []
  const { newHanziCharacters, vocabularies } = lesson.value
  const known = new Set(newHanziCharacters.map(ch => ch.charValue))
  const cards = newHanziCharacters.map(ch => ({
    ...ch, key: ch.charValue, example: '', translation: '', partOfSpeech: '',
  }))
  for (const word of vocabularies) {
    if (known.has(word.simplified) || !/\p{Script=Han}/u.test(word.simplified)) continue
    cards.push({
      key: 'vocab-' + word.id, charValue: word.simplified, pinyinDefault: word.pinyin,
      meaningVi: word.meaningVi, example: word.exampleSentenceZh ?? '',
      translation: word.exampleSentenceVi ?? '', partOfSpeech: word.partOfSpeech ?? '',
      radical: null, strokeCount: null, decomposition: null, mnemonicVi: null, confusableChars: [],
    })
  }
  return cards
})

const lessonCourseIdentifier = computed(
  () => store.courses.find((c) => c.id === lesson.value?.courseId)?.code ?? lesson.value?.courseTitle ?? '',
)
const isHsk4 = computed(() => lessonCourseIdentifier.value === 'HSK4_V3' || lessonCourseIdentifier.value.startsWith('HSK 4'))
const hasPractice = computed(() => isHsk4.value && lesson.value?.lessonNumber != null && lesson.value.lessonNumber % 2 === 0)
const currentLessonCost = computed(() =>
  lesson.value
    ? economy.getLessonUnlockCost(lesson.value.lessonNumber, lessonCourseIdentifier.value)
    : economy.lessonUnlockCost,
)
const lessonUnlocked = computed(() =>
  lesson.value ? economy.isLessonUnlocked(lesson.value.lessonNumber, lesson.value.id, auth.isAdmin) : true,
)

async function handleUnlockCurrentLesson() {
  if (!lesson.value || unlocking.value) return
  unlocking.value = true
  unlockError.value = null
  try {
    await economy.unlockLesson(lesson.value.id)
  } catch (err) {
    unlockError.value = err instanceof Error ? err.message : 'Không thể mở khóa bài học'
  } finally {
    unlocking.value = false
  }
}

const { toggleSpeak, stopSpeech, isPlaying, getLabel, getTitle } = useHolyySpeech()

function isVocabPinyinVisible(vocabId: number) {
  return store.showPinyin || revealedVocabIds.value.has(vocabId)
}

function toggleSingleVocabPinyin(vocabId: number) {
  const next = new Set(revealedVocabIds.value)
  if (next.has(vocabId)) {
    next.delete(vocabId)
  } else {
    next.add(vocabId)
  }
  revealedVocabIds.value = next
}

async function fetchLesson() {
  activeTab.value = 'hanzi'
  selectedHanzi.value = null
  revealedWritingKeys.value.clear()
  revealedVocabIds.value = new Set()
  unlockError.value = null
  await store.loadLessonDetail(props.lessonId)
  if (auth.isAuthenticated && !economy.summary) {
    await economy.loadSummary()
  }
}

onMounted(fetchLesson)
onBeforeUnmount(stopSpeech)
watch(() => props.lessonId, () => {
  stopSpeech()
  fetchLesson()
})
watch(activeTab, stopSpeech)
watch(() => router.currentRoute.value.query.tab, stopSpeech)
</script>

<template>
  <div class="no-snow-cap space-y-5">
    <CitrusSpin v-if="store.loading" page />

    <div v-else-if="store.error" class="rounded-2xl border border-rose-200 bg-rose-50 p-5 text-sm text-rose-800">
      {{ store.error }}
    </div>

    <div v-else-if="lesson && !lessonUnlocked" class="holyy-card mx-auto max-w-xl rounded-3xl p-7 text-center space-y-4">
      <div class="mx-auto flex h-16 w-16 items-center justify-center rounded-2xl bg-amber-100 text-amber-800">
        <Lock class="h-8 w-8" />
      </div>
      <div class="space-y-1">
        <div class="text-xs font-bold uppercase tracking-wider text-amber-700">
          Bài {{ lesson.lessonNumber }} cần mở khóa bằng <RewardIcon />
        </div>
        <h2 class="text-xl font-extrabold text-stone-900 hanzi-font">{{ lesson.title }}</h2>
        <p class="text-xs leading-relaxed text-stone-600">
          Mỗi cấp độ HSK có {{ economy.freeLessonLimit }} bài học miễn phí đầu tiên. Để học Bài {{ lesson.lessonNumber }}, bạn cần dùng <strong>{{ currentLessonCost }} <RewardIcon /></strong> (tăng dần theo cấp &amp; thứ tự bài).
        </p>
      </div>
      <div class="inline-flex items-center gap-2 rounded-full bg-amber-50 px-4 py-1.5 text-xs font-bold text-amber-900 ring-1 ring-amber-200">
        <FoxLogo :size="20" />
        Số dư của bạn: <template v-if="auth.isAuthenticated">{{ economy.coins }} <RewardIcon /></template><template v-else>Chưa đăng nhập</template>
      </div>
      <div
        v-if="unlockError"
        class="rounded-xl border border-rose-200 bg-rose-50 px-3 py-2 text-xs text-rose-800"
      >
        <RewardText :text="unlockError" />
      </div>
      <div class="flex flex-wrap justify-center gap-2.5 pt-2">
        <RouterLink
          v-if="!auth.isAuthenticated"
          :to="{ name: 'login', query: { redirect: `/lessons/${lesson.id}` } }"
          class="holyy-btn holyy-btn-primary px-5 py-2.5 text-sm"
        >
          Đăng nhập để mở khóa
        </RouterLink>
        <button
          v-else-if="economy.coins >= currentLessonCost"
          type="button"
          :disabled="unlocking"
          @click="handleUnlockCurrentLesson"
          class="holyy-btn holyy-btn-primary px-5 py-2.5 text-sm"
        >
          <Unlock class="h-4 w-4" />
          <template v-if="unlocking">Đang mở...</template>
          <template v-else>Mở khóa bài này (-{{ currentLessonCost }} <RewardIcon />)</template>
        </button>
        <RouterLink
          v-else
          to="/arcade"
          class="holyy-btn holyy-btn-gold px-5 py-2.5 text-sm"
        >
          <Gamepad2 class="h-4 w-4" />
          Làm nhiệm vụ &amp; Chơi game kiếm <RewardIcon />
        </RouterLink>
      </div>
    </div>

    <Hsk4GrammarPractice
      v-else-if="lesson && hasPractice && $route.query.tab === 'practice'"
      :key="lesson.id" :lesson-number="lesson.lessonNumber" :lesson-id="lesson.id"
    />
    <template v-else-if="lesson">
      <section class="holyy-hero rounded-3xl p-5 sm:p-6 shadow-sm">
        <div
          class="pointer-events-none absolute -right-4 -bottom-8 font-brush text-[130px] leading-none text-white/5 select-none"
          aria-hidden="true"
        >
          狐
        </div>
        <div class="relative z-10">
          <div class="flex flex-wrap items-center gap-2 text-xs text-amber-100/90">
            <span>{{ lesson.courseTitle }}</span>
            <span>·</span>
            <span class="rounded-lg bg-white/15 px-2 py-0.5 font-bold text-white">
              Bài {{ lesson.lessonNumber }}
            </span>
          </div>

          <h1 class="mt-2.5 hanzi-font text-2xl font-extrabold tracking-tight text-white sm:text-3xl">
            {{ lesson.title }}
          </h1>
          <p v-if="lesson.summary" class="mt-1.5 text-sm leading-relaxed text-amber-50/90">
            {{ lesson.summary }}
          </p>

          <div class="mt-5 flex flex-wrap items-center justify-between gap-3 border-t border-white/15 pt-4">
            <div class="rounded-xl bg-white/10 px-3.5 py-2 text-xs font-medium text-amber-100 ring-1 ring-white/15">
              Phạm vi tích lũy Bài 1–{{ lesson.lessonNumber }}:
              <strong class="text-white">{{ lesson.cumulativeStats.totalHanziUpToLesson }}</strong> chữ Hán ·
              <strong class="text-white">{{ lesson.cumulativeStats.totalVocabUpToLesson }}</strong> từ vựng
            </div>

            <div class="activities">
              <button
                type="button"
                :disabled="enrolling"
                :aria-busy="enrolling"
                :aria-label="enrolling ? 'Đang tạo thẻ' : undefined"
                @click="startLessonFlashcards"
                class="activity cards"
              >
                <LessonActivityArt kind="cards" />
                <span>Học Flashcard<br />(FSRS)</span>
                <CitrusSpin v-if="enrolling" compact aria-hidden="true" />
              </button>
              <RouterLink
                :to="`/lessons/${lesson.id}/drill`"
                class="activity drill"
              >
                <LessonActivityArt kind="drill" />
                <span>Luyện phản xạ<br />mặt chữ</span>
              </RouterLink>
              <RouterLink
                :to="`/lessons/${lesson.id}/sentence-write`"
                class="activity write"
              >
                <LessonActivityArt kind="write" />
                <span>Viết lại câu<br />bằng tay</span>
              </RouterLink>
              <RouterLink
                :to="`/lessons/${lesson.id}/sentences`"
                class="activity talk"
              >
                <LessonActivityArt kind="talk" />
                <span>Luyện câu &amp;<br />Hội thoại</span>
              </RouterLink>
              <RouterLink v-if="hasPractice" :to="{ query: { tab: 'practice' } }"
                class="activity book">
                <LessonActivityArt kind="grammar" />
                <span>Luyện ngữ pháp<br />Bài {{ lesson.lessonNumber - 1 }}–{{ lesson.lessonNumber }}</span>
              </RouterLink>
              <RouterLink
                v-if="!isHsk4 && lesson.lessonNumber % 3 === 0"
                :to="`/lessons/${lesson.id}/sentences?tab=passage`"
                class="activity book"
              >
                <LessonActivityArt kind="read" />
                <span>Đọc dịch đoạn<br />tổng hợp</span>
              </RouterLink>
              <RouterLink
                :to="`/lessons/${lesson.id}/handwriting`"
                class="activity photo"
              >
                <LessonActivityArt kind="photo" />
                <span>Chụp ảnh<br />viết tay</span>
              </RouterLink>
              <svg v-for="side in ['left', 'right']" :key="side" class="activity-arrow" :class="side"
                viewBox="0 0 120 96" fill="none" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                <path d="M16 24Q34 66 105 53M79 34Q95 43 108 53Q90 63 82 75"
                  stroke="#3b1b14" stroke-width="9" transform="translate(0 2)" />
                <path d="M16 24Q34 66 105 53M79 34Q95 43 108 53Q90 63 82 75"
                  stroke="#fff7db" stroke-width="6" />
                <path d="M21 58l-7 3M32 68l-5 7M46 73l-1 6" stroke="#ffdf75" stroke-width="3.5" />
              </svg>
            </div>
          </div>
        </div>
      </section>

      <!-- Tabs -->
      <div class="holyy-tab-bar">
        <button
          v-if="writingCards.length"
          type="button"
          @click="activeTab = 'hanzi'"
          class="holyy-tab text-sm whitespace-nowrap"
          :class="{ 'holyy-tab--active': activeTab === 'hanzi' }"
        >
          <Layers class="h-4 w-4" />
          Luyện viết ({{ writingCards.length }})
        </button>

        <button
          type="button"
          @click="activeTab = 'vocab'"
          class="holyy-tab text-sm whitespace-nowrap"
          :class="{ 'holyy-tab--active': activeTab === 'vocab' }"
        >
          <BookOpen class="h-4 w-4" />
          Từ vựng ({{ lesson.vocabularies.length }})
        </button>

        <button
          type="button"
          @click="activeTab = 'grammar'"
          class="holyy-tab text-sm whitespace-nowrap"
          :class="{ 'holyy-tab--active': activeTab === 'grammar' }"
        >
          <PenTool class="h-4 w-4" />
          Ngữ pháp ({{ lesson.grammarPoints.length }})
        </button>
      </div>

      <!-- Tab 1: Character Lab -->
      <section v-if="activeTab === 'hanzi'">
        <p v-if="writingCards.length" class="mb-3 text-sm text-stone-600">
          Luyện viết ở đây không tính vào FSRS.
        </p>
        <div
          v-if="writingCards.length === 0"
          class="rounded-2xl border border-stone-200 bg-white p-6 text-center text-sm text-stone-500"
        >
          Bài học này chưa có thẻ luyện viết.
        </div>

        <div v-else class="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          <article
            v-for="ch in writingCards"
            :key="ch.key"
            class="study-card flex flex-col justify-between p-4"
          >
            <div>
              <div class="flex items-start justify-between gap-3">
                <div class="flex min-w-0 items-center gap-3">
                  <button
                    type="button"
                    @click="selectedHanzi = ch"
                    class="holyy-choice lesson-hanzi-tile flex min-h-16 shrink-0 items-center justify-center break-all hanzi-font font-bold"
                    :class="ch.charValue.length === 1 ? 'w-16 text-4xl' : 'w-20 px-1 text-2xl'"
                    title="Bấm để xem thứ tự nét & tập viết"
                  >
                    {{ ch.charValue }}
                  </button>
                  <div class="min-w-0">
                    <div class="flex flex-wrap items-center gap-2">
                      <button type="button" class="study-accent text-sm font-bold break-all enabled:cursor-pointer"
                        :disabled="store.showPinyin"
                        :aria-label="!store.showPinyin && !revealedWritingKeys.has(ch.key) ? 'Hiện Pinyin của ' + ch.charValue : undefined"
                        @click="toggleWritingPinyin(ch.key)">
                        <span :class="{ 'blur-xs select-none': !store.showPinyin && !revealedWritingKeys.has(ch.key) }">
                          {{ ch.pinyinDefault }}
                        </span>
                      </button>
                      <button
                        type="button"
                        @click="toggleSpeak(`ld-hanzi-${ch.charValue}`, ch.charValue)"
                        class="p-1.5"
                        :class="isPlaying(`ld-hanzi-${ch.charValue}`) ? 'holyy-btn-icon-soft' : 'holyy-btn-icon'"
                        :title="getTitle(`ld-hanzi-${ch.charValue}`, 'Nghe phát âm')"
                      >
                        <Square v-if="isPlaying(`ld-hanzi-${ch.charValue}`)" class="h-3.5 w-3.5 fill-current" />
                        <Volume2 v-else class="h-3.5 w-3.5" />
                      </button>
                    </div>
                    <p class="mt-0.5 text-sm font-semibold text-stone-900">{{ ch.meaningVi }}</p>
                    <p v-if="ch.radical || ch.strokeCount" class="mt-0.5 text-xs text-stone-500">
                      Bộ: <strong>{{ ch.radical || '—' }}</strong> · {{ ch.strokeCount ?? '?' }} nét
                    </p>
                    <p v-else class="text-xs text-stone-500">{{ ch.partOfSpeech }}</p>
                    <span
                      v-if="(ch.strokeCount ?? 0) >= 9"
                      class="study-tag mt-1 inline-block rounded-full px-2 py-0.5 text-[10px] font-semibold"
                    >
                      Nhiều nét · Ôn dày
                    </span>
                  </div>
                </div>
              </div>

              <div v-if="formatDecomposition(ch.decomposition)" class="mt-3 text-xs text-stone-500">
                Chiết tự:
                <span class="study-decomposition rounded px-1.5 py-0.5 font-medium text-stone-700">
                  {{ formatDecomposition(ch.decomposition) }}
                </span>
              </div>

              <div v-if="ch.example" class="study-note mt-3 p-2.5 text-sm">
                <p class="hanzi-font text-lg">{{ ch.example }}</p>
                <p class="text-xs">{{ ch.translation }}</p>
              </div>
              <p v-if="ch.mnemonicVi" class="study-note mt-2.5 p-2.5 text-xs leading-relaxed">
                <strong>Mẹo nhớ:</strong> {{ ch.mnemonicVi }}
              </p>

              <div v-if="ch.confusableChars?.length" class="mt-3 flex flex-wrap items-center gap-1.5 text-xs">
                <span class="text-stone-500 font-bold">Dễ nhầm:</span>
                <span
                  v-for="conf in ch.confusableChars"
                  :key="conf"
                  class="hanzi-font border-2 border-[#14110F] dark:border-[#FDBA74] bg-white dark:bg-[#14100D] px-2 py-0.5 font-bold text-[#14110F] dark:text-white"
                >
                  {{ conf }}
                </span>
              </div>
            </div>

            <button
              type="button"
              @click="selectedHanzi = ch"
              class="holyy-btn holyy-btn-soft study-action mt-4 w-full py-2 text-xs"
            >
              Xem nét &amp; Tập viết
            </button>
          </article>
        </div>
      </section>

      <!-- Tab 2: Vocabularies -->
      <section v-else-if="activeTab === 'vocab'" class="space-y-3">
        <div
          v-if="lesson.vocabularies.length === 0"
          class="rounded-2xl border border-stone-200 bg-white p-6 text-center text-sm text-stone-500"
        >
          Chưa có từ vựng nào được gán cho bài học này.
        </div>

        <article
          v-for="vocab in lesson.vocabularies"
          :key="vocab.id"
          class="study-card p-4"
        >
          <div class="flex flex-wrap items-center justify-between gap-2">
            <div class="flex min-w-0 flex-wrap items-baseline gap-3">
              <span class="hanzi-font text-2xl font-bold text-stone-900">{{ vocab.simplified }}</span>
              <button
                type="button"
                @click="toggleSingleVocabPinyin(vocab.id)"
                class="holyy-chip px-2.5 py-0.5 text-xs"
                :class="{ 'holyy-chip--active': isVocabPinyinVisible(vocab.id) }"
                title="Bấm để xem/ẩn Pinyin từ này"
              >
                {{ isVocabPinyinVisible(vocab.id) ? vocab.pinyin : 'Hiện Pinyin' }}
              </button>
              <span v-if="vocab.partOfSpeech" class="study-tag rounded px-2 py-0.5 text-xs font-medium">
                {{ vocab.partOfSpeech }}
              </span>
            </div>

            <button
              type="button"
              @click="toggleSpeak(`ld-vocab-${vocab.id}`, vocab.simplified)"
              class="holyy-btn study-action px-3 py-1.5 text-xs"
              :class="isPlaying(`ld-vocab-${vocab.id}`) ? 'holyy-btn-ink' : 'holyy-btn-secondary'"
              :title="getTitle(`ld-vocab-${vocab.id}`, 'Nghe phát âm từ vựng')"
            >
              <Square v-if="isPlaying(`ld-vocab-${vocab.id}`)" class="h-3.5 w-3.5 fill-current" />
              <Volume2 v-else class="h-3.5 w-3.5" />
              {{ getLabel(`ld-vocab-${vocab.id}`, 'Nghe') }}
            </button>
          </div>

          <p class="mt-1.5 text-sm font-medium text-stone-800">{{ vocab.meaningVi }}</p>

          <div
            v-if="vocab.exampleSentenceZh"
            class="study-note mt-3 rounded-r-xl p-3 text-sm"
          >
            <div class="flex items-center justify-between gap-2">
              <span class="hanzi-font font-semibold text-stone-900">{{ vocab.exampleSentenceZh }}</span>
              <button
                type="button"
                @click="toggleSpeak(`ld-vocab-ex-${vocab.id}`, vocab.exampleSentenceZh!)"
                class="p-1.5"
                :class="isPlaying(`ld-vocab-ex-${vocab.id}`) ? 'holyy-btn-icon-soft' : 'holyy-btn-icon'"
                :title="getTitle(`ld-vocab-ex-${vocab.id}`, 'Nghe câu ví dụ')"
              >
                <Square v-if="isPlaying(`ld-vocab-ex-${vocab.id}`)" class="h-3.5 w-3.5 fill-current" />
                <Volume2 v-else class="h-3.5 w-3.5" />
              </button>
            </div>
            <p
              v-if="vocab.exampleSentencePinyin && isVocabPinyinVisible(vocab.id)"
              class="study-accent mt-0.5 text-xs"
            >
              {{ vocab.exampleSentencePinyin }}
            </p>
            <p v-if="vocab.exampleSentenceVi" class="mt-0.5 text-xs text-stone-600">
              {{ vocab.exampleSentenceVi }}
            </p>
          </div>
        </article>
      </section>

      <!-- Tab 3: Grammar -->
      <section v-else class="space-y-4">
        <div
          v-if="lesson.grammarPoints.length === 0"
          class="rounded-2xl border border-stone-200 bg-white p-6 text-center text-sm text-stone-500"
        >
          Bài học này thuộc nhóm ngữ âm hoặc chưa có điểm ngữ pháp riêng.
        </div>

        <article
          v-for="gp in lesson.grammarPoints"
          :key="gp.id"
          class="study-card p-5"
        >
          <h3 class="text-base font-bold text-stone-900">{{ gp.title }}</h3>
          <div class="study-pattern mt-2 inline-block rounded-lg px-3 py-1.5 hanzi-font text-sm font-semibold">
            {{ gp.pattern }}
          </div>
          <p class="mt-3 text-sm leading-relaxed text-stone-700">{{ gp.explanationVi }}</p>

          <div v-if="gp.examples?.length" class="mt-4 space-y-2">
            <div
              v-for="(ex, idx) in gp.examples"
              :key="idx"
              class="study-note rounded-r-xl p-3 text-sm"
            >
              <div class="flex items-center justify-between gap-2">
                <span class="hanzi-font font-semibold text-stone-900">{{ ex.zh }}</span>
                <button
                  type="button"
                  @click="toggleSpeak(`ld-gram-${gp.id}-${idx}`, ex.zh)"
                  class="p-1.5"
                  :class="isPlaying(`ld-gram-${gp.id}-${idx}`) ? 'holyy-btn-icon-soft' : 'holyy-btn-icon'"
                  :title="getTitle(`ld-gram-${gp.id}-${idx}`, 'Nghe câu ví dụ')"
                >
                  <Square v-if="isPlaying(`ld-gram-${gp.id}-${idx}`)" class="h-3.5 w-3.5 fill-current" />
                  <Volume2 v-else class="h-3.5 w-3.5" />
                </button>
              </div>
              <p v-if="store.showPinyin" class="study-accent mt-0.5 text-xs">{{ ex.pinyin }}</p>
              <p class="mt-0.5 text-xs text-stone-600">{{ ex.vi }}</p>
            </div>
          </div>
        </article>
      </section>
    </template>

    <HanziStrokeModal :character="selectedHanzi" @close="selectedHanzi = null" />
  </div>
</template>

<style scoped>
/* Use the same sequence in all three tabs, independent of the number of columns. */
.study-card:nth-of-type(8n + 1) { --edge: #ed9650; --ink: #7e370b }
.study-card:nth-of-type(8n + 2) { --edge: #4ab89e; --ink: #105d50 }
.study-card:nth-of-type(8n + 3) { --edge: #739ee9; --ink: #224b88 }
.study-card:nth-of-type(8n + 4) { --edge: #de839f; --ink: #862f50 }
.study-card:nth-of-type(8n + 5) { --edge: #a28ae0; --ink: #543891 }
.study-card:nth-of-type(8n + 6) { --edge: #e3b037; --ink: #724705 }
.study-card:nth-of-type(8n + 7) { --edge: #65b6c9; --ink: #115963 }
.study-card:nth-of-type(8n)     { --edge: #99bb57; --ink: #3e5813 }
.study-card {
  --paper: var(--night-panel, #fff);
  --line: var(--night-ink, #302520);
  --accent: var(--ink);
  --wash: color-mix(in srgb, var(--edge) 10%, var(--paper));
  --tint: color-mix(in srgb, var(--edge) 26%, white);
  --stripe: color-mix(in srgb, var(--edge) 83%, #634939);
  background: var(--paper);
  border: 2px solid var(--line);
  box-shadow: 5px 5px var(--edge);
  overflow-wrap: anywhere;
}
html.dark .study-card {
  --accent: color-mix(in srgb, var(--edge) 44%, white);
  --stripe: var(--edge);
  color: #fff8ef;
}
.study-decomposition { background: var(--night-raised, #f6f4f1) }
.study-note {
  background: var(--wash);
  border-left: 4px solid var(--stripe);
  color: var(--night-paper, #423733);
}
.study-tag, .study-accent, .study-note strong { color: var(--accent) }
.study-tag { background: var(--wash) }
.study-pattern { background: var(--tint); color: var(--ink) }
.study-card .lesson-hanzi-tile {
  background: linear-gradient(145deg, color-mix(in srgb, var(--edge) 10%, white), color-mix(in srgb, var(--edge) 30%, white)) !important;
  color: #241e1c !important;
}
.study-card :is(.holyy-chip, .holyy-btn-icon) {
  color: var(--accent) !important;
  background: var(--paper) !important;
}
.study-card :is(.study-action, .holyy-chip--active) {
  background: var(--tint) !important;
  color: var(--ink) !important;
}
.study-card :is(.holyy-btn-ink, .holyy-btn-icon-soft) {
  background: var(--ink) !important;
  color: white !important;
}
.study-card button:is(.holyy-btn, .holyy-choice, .holyy-chip, .holyy-btn-icon, .holyy-btn-icon-soft) {
  box-shadow: 2px 2px var(--line) !important;
}
.study-card button:not(.study-accent):hover:not(:disabled) {
  box-shadow: 3px 3px var(--stripe) !important;
}
.study-card button:not(.study-accent):active:not(:disabled) {
  box-shadow: none !important;
}

.activities {
  position: relative;
  display: flex;
  justify-content: center;
  flex-wrap: wrap;
  gap: 14px;
  width: 100%;
  container-type: inline-size;
  padding: 4px 0;
}
.activity-arrow { display: none; pointer-events: none }
@container (min-width: 940px) {
  /* Five 150px tiles and four 14px gaps leave 50% - 403px on each side. */
  .activities:not(:has(> .book)) .activity-arrow {
    display: block;
    position: absolute;
    top: 50%;
    width: min(113px, calc(50% - 412px));
    transform: translateY(-50%);
  }
  .activity-arrow.left { left: -3px }
  .activity-arrow.right { right: -4px; scale: -1 1 }
}
.activity {
  --ink: #281720;
  position: relative;
  display: grid;
  grid-template-rows: minmax(0, 1fr) 34%;
  justify-items: center;
  width: min(150px, calc((100% - 56px) / 5));
  aspect-ratio: 1;
  border: 2px solid var(--ink);
  background: radial-gradient(ellipse at 50% 78%, #fff9, transparent 78%), var(--tile);
  color: var(--ink);
  box-shadow: 4px 4px var(--ink);
  cursor: pointer;
  text-align: center;
  font-size: clamp(11px, 1.85cqw, 14px);
  line-height: 1.14;
  font-weight: 850;
  transition: transform .16s, box-shadow .16s;
}
.activities:has(> .book) .activity { width: min(150px, calc((100% - 70px) / 6)); font-size: clamp(11px, 1.56cqw, 14px) }
.cards { --tile: #ffcf57 }
.drill { --tile: #83e3c1 }
.write { --tile: #ffae78 }
.talk { --tile: #86d8fa }
.book { --tile: #c0afff }
.photo { --tile: #ff9eae }
.activity svg { height: 100%; max-width: 100%; padding-top: 3% }
.activity > span { display: grid; place-content: center; background: #fff8e9; width: 100%; border-top: 2px solid var(--ink) }
.activity:focus-visible { outline: 3px solid white; outline-offset: 4px }
.activity:disabled { cursor: wait }
.activity:disabled svg { visibility: hidden }
.activity :deep(.fg-citrusspin.compact) { height: 66% }
@media (hover: hover) and (prefers-reduced-motion: no-preference) {
  .activity:hover:not(:disabled) { transform: translateY(-3px); box-shadow: 4px 7px var(--ink) }
}
.activity:active:not(:disabled) { transform: translate(3px,3px); box-shadow: 1px 1px var(--ink) }
@container (max-width: 680px) {
  .activities .activity, .activities:has(> .book) .activity {
    width: min(145px, calc((100% - 28px) / 3));
    font-size: clamp(10px, 3cqw, 14px);
  }
}
@container (max-width: 300px) {
  .activities .activity, .activities:has(> .book) .activity {
    width: calc((100% - 14px) / 2);
    font-size: 4.4cqw;
  }
}
</style>
