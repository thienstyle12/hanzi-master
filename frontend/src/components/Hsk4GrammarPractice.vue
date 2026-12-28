<script setup lang="ts">
import { computed, ref, shallowRef } from 'vue'
import { ArrowLeft, ArrowRight, Check, CircleCheck, CircleX, RotateCcw } from 'lucide-vue-next'
import { checkpoints } from '../data/hsk4Grammar'
import { createBank, drawQuiz, normalize, perKind, steps } from '../data/hsk4Quiz'

const props = defineProps<{ lessonNumber: number; lessonId: number }>()
// LessonDetailView keys this component by lesson id.
const chapter = checkpoints[props.lessonNumber / 2 - 1]!
const bank = createBank(chapter.topics)
const quiz = shallowRef(drawQuiz(bank))
const index = ref(0)
const question = computed(() => quiz.value[index.value]!)
const kind = computed(() => question.value.kind)
const group = computed(() => Math.floor(index.value / perKind))
const step = computed(() => steps[group.value]!)
const typed = ref('')
const ordered = ref<number[]>([])
const checked = ref(false)
const score = ref(0)
const finished = ref(false)
const choices = computed(() => question.value.choices)
const response = computed(() => kind.value === 'order'
  ? ordered.value.map(i => choices.value[i]).join('')
  : typed.value)
const canCheck = computed(() => !!normalize(response.value)
  && (kind.value !== 'order' || ordered.value.length === choices.value.length))
const correct = computed(() => normalize(response.value) === normalize(question.value.answer))

function resetAnswer() {
  ordered.value = []
  typed.value = kind.value === 'repair' ? question.value.prompt : ''
  checked.value = false
}

function submit() {
  if (finished.value) return
  if (!checked.value) {
    if (!canCheck.value) return
    checked.value = true
    if (correct.value) score.value++
  } else if (index.value === quiz.value.length - 1) {
    finished.value = true
  } else {
    index.value++
    resetAnswer()
  }
}

function retry() {
  quiz.value = drawQuiz(bank)
  index.value = score.value = 0
  finished.value = false
  resetAnswer()
}
</script>

<template>
  <section class="mx-auto max-w-3xl space-y-4">
    <RouterLink :to="'/lessons/' + lessonId" class="inline-flex items-center gap-2 text-sm font-bold">
      <ArrowLeft class="size-4" /> Về bài {{ lessonNumber }}
    </RouterLink>
    <div class="holyy-hero p-5 text-white sm:p-7">
      <div class="text-xs font-bold uppercase tracking-wide">Ngữ pháp HSK 4 · Bài {{ lessonNumber - 1 }}–{{ lessonNumber }}</div>
      <h1 class="mt-2 text-2xl font-black">{{ chapter.title }}</h1>
      <div class="mt-4 flex gap-1.5" aria-hidden="true">
        <span v-for="n in steps.length" :key="n" class="h-2 flex-1 rounded-full"
          :class="finished || n <= group + 1 ? 'bg-amber-200' : 'bg-white/30'" />
      </div>
    </div>
    <div v-if="finished" class="holyy-card space-y-5 p-6 text-center" role="status">
      <h2 class="text-xl font-black">Bạn đã trả lời đúng {{ score }}/{{ quiz.length }} câu</h2>
      <button type="button" class="holyy-btn holyy-btn-amber" @click="retry"><RotateCcw class="size-4" /> Luyện lại với đề mới</button>
    </div>
    <form v-else :key="index" class="holyy-card space-y-5 p-5 sm:p-7" @submit.prevent="submit">
      <div aria-live="polite">
        <div class="mb-1 text-xs font-bold uppercase text-orange-700">Câu {{ index + 1 }}/{{ quiz.length }} · Dạng {{ group + 1 }}/{{ steps.length }}</div>
        <h2 class="text-xl font-black">{{ step.title }}</h2>
        <p class="mt-1 text-sm">{{ step.instruction }}</p>
      </div>
      <div :class="checked ? 'border-stone-400/40 bg-stone-400/10' : 'border-orange-500 bg-orange-400/10'" class="border-l-4 p-4">
        <p v-if="question.prompt" class="hanzi-font break-words text-xl font-bold">{{ question.prompt }}</p>
        <p :class="question.prompt ? 'mt-2 text-sm' : 'font-semibold'">{{ question.translation }}</p>
      </div>
      <div v-if="kind === 'order'" class="space-y-4">
        <div class="flex min-h-16 flex-wrap gap-2 rounded-xl border-2 border-dashed border-orange-400 p-2">
          <button v-for="(id, i) in ordered" :key="id" type="button" class="holyy-btn holyy-btn-amber hanzi-font"
            :disabled="checked" @click="ordered.splice(i, 1)">{{ choices[id] }}</button>
        </div>
        <div class="flex flex-wrap gap-2">
          <button v-for="(part, i) in choices" :key="i" type="button" class="holyy-btn holyy-btn-soft hanzi-font"
            :class="{ 'opacity-30': ordered.includes(i) }" :disabled="checked || ordered.includes(i)"
            @click="ordered.push(i)">{{ part }}</button>
        </div>
      </div>
      <div v-else-if="kind === 'fill'" class="space-y-4">
        <div class="flex flex-wrap gap-3">
          <button v-for="word in choices" :key="word" type="button" class="holyy-btn holyy-btn-soft hanzi-font"
            :disabled="checked" @click="typed = word">{{ word }}</button>
        </div>
        <input v-model="typed" class="hanzi-font w-full rounded-lg border-2 border-orange-400 bg-transparent p-3 text-lg"
          :aria-label="step.title" placeholder="Nhập từ còn thiếu…" :readonly="checked" autocomplete="off" />
      </div>
      <div v-else-if="choices.length" class="grid gap-3 sm:grid-cols-2">
        <button v-for="(choice, i) in choices" :key="choice" type="button"
          class="holyy-btn hanzi-font min-h-14 whitespace-normal break-words text-left"
          :class="typed === choice ? 'holyy-btn-amber ring-2 ring-orange-500' : 'holyy-btn-soft'"
          :aria-pressed="typed === choice" :disabled="checked" @click="typed = choice">
          {{ 'ABCD'[i] }}. {{ choice }}
        </button>
      </div>
      <input v-else v-model="typed" class="hanzi-font w-full rounded-lg border-2 border-orange-400 bg-transparent p-3 text-lg"
        :aria-label="step.title" placeholder="Nhập chữ Hán…" :readonly="checked" autocomplete="off" />
      <div v-if="checked" role="status" class="feedback" :class="correct ? 'right' : 'wrong'">
        <div class="flex items-center gap-2 text-lg font-black">
          <CircleCheck v-if="correct" class="size-5" />
          <CircleX v-else class="size-5" />
          {{ correct ? 'Chính xác!' : 'Sai mất rồi!' }}
        </div>
        <p v-if="kind === 'repair'" class="mt-2 hanzi-font text-lg">
          <s>{{ question.mistake }}</s> → <strong>{{ question.target }}</strong>
        </p>
        <p v-else-if="kind === 'choose' || kind === 'fill'" class="mt-2">
          Đáp án <strong class="hanzi-font text-lg">{{ question.target }}</strong>
        </p>
        <p class="mt-1 hanzi-font text-xl font-bold" lang="zh-Hans">{{ question.sentence }}</p>
        <p class="mt-2 text-sm leading-relaxed"><strong>{{ question.pattern }}</strong> · {{ question.explanation }}</p>
        <div class="mt-3 border-t border-current/20 pt-3">
          <p class="text-xs font-bold uppercase tracking-wide">Ví dụ khác</p>
          <p class="mt-1 hanzi-font text-lg" lang="zh-Hans">{{ question.example.sentence }}</p>
          <p class="text-sm">{{ question.example.translation }}</p>
        </div>
      </div>
      <div class="flex justify-end">
        <button class="holyy-btn holyy-btn-amber" type="submit"
          :disabled="!checked && !canCheck">
          {{ !checked ? 'Kiểm tra' : index === quiz.length - 1 ? 'Kết quả' : 'Tiếp theo' }}
          <ArrowRight v-if="checked" class="size-4" /><Check v-else class="size-4" />
        </button>
      </div>
    </form>
  </section>
</template>

<style scoped>
.feedback {
  border-left: 4px solid var(--edge);
  background-color: var(--wash);
  color: var(--ink);
  padding: 1rem;
  overflow-wrap: anywhere;
}
.wrong { --edge: #dc2626; --wash: #fef2f2; --ink: #991b1b; }
.right { --edge: #059669; --wash: #ecfdf5; --ink: #065f46; }
html.dark .wrong { --edge: #f87171; --wash: #481d27; --ink: #fecaca; }
html.dark .right { --edge: #34d399; --wash: #11382e; --ink: #a7f3d0; }
</style>
