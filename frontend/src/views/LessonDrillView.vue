<script setup lang="ts">
import { ArrowLeft, CheckCircle2, RotateCw, Square, Volume2, XCircle } from 'lucide-vue-next'
import { computed, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { RouterLink } from 'vue-router'
import { drillsApi, type DrillAnswerItem, type DrillMode, type DrillQuestion, type DrillSubmitResponse } from '../api/drills'
import { useAuthStore } from '../stores/auth'
import { useSrsStore } from '../stores/srs'
import { useHolyySpeech } from '../utils/speech'

const props = defineProps<{
  lessonId: number
}>()

const auth = useAuthStore()
const srsStore = useSrsStore()

const modes: { id: DrillMode; label: string }[] = [
  { id: 'MIXED', label: 'Tổng hợp' },
  { id: 'CONFUSABLE', label: 'Chữ dễ nhầm (形近字)' },
  { id: 'MEANING', label: 'Chọn nghĩa' },
  { id: 'HANZI', label: 'Chọn chữ' },
  { id: 'LISTENING', label: 'Nghe chọn chữ' },
]

const selectedMode = ref<DrillMode>('MIXED')
const questions = ref<DrillQuestion[]>([])
const currentIndex = ref(0)
const selectedOption = ref<string | null>(null)
const answers = ref<DrillAnswerItem[]>([])
const submitSummary = ref<DrillSubmitResponse | null>(null)
const loading = ref(true)
const error = ref<string | null>(null)

const currentQuestion = computed(() => questions.value[currentIndex.value] ?? null)
const isFinished = computed(() => !loading.value && questions.value.length > 0 && currentIndex.value >= questions.value.length)

const { toggleSpeak, playFresh, stopSpeech, isPlaying, getLabel, getTitle } = useHolyySpeech()

async function loadDrills() {
  stopSpeech()
  loading.value = true
  error.value = null
  currentIndex.value = 0
  selectedOption.value = null
  answers.value = []
  submitSummary.value = null
  try {
    questions.value = await drillsApi.getLessonDrills(props.lessonId, selectedMode.value, 10)
    if (questions.value[0]?.drillType === 'LISTENING') {
      playFresh('drill-q-0', questions.value[0].audioText)
    }
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Không thể tạo bài luyện tập'
  } finally {
    loading.value = false
  }
}

function chooseOption(option: string) {
  if (!currentQuestion.value || selectedOption.value !== null) return
  selectedOption.value = option
  const isCorrect = option === currentQuestion.value.correctOption
  answers.value.push({
    targetType: currentQuestion.value.targetType,
    targetId: currentQuestion.value.targetId,
    drillType: currentQuestion.value.drillType,
    correct: isCorrect,
  })
}

async function nextQuestion() {
  stopSpeech()
  selectedOption.value = null
  currentIndex.value++

  if (currentIndex.value < questions.value.length) {
    const nextQ = questions.value[currentIndex.value]
    if (nextQ.drillType === 'LISTENING') {
      playFresh(`drill-q-${currentIndex.value}`, nextQ.audioText)
    }
    return
  }

  if (auth.isAuthenticated && answers.value.length > 0) {
    try {
      submitSummary.value = await drillsApi.submitDrills(props.lessonId, answers.value)
      await srsStore.loadSummary()
    } catch {
      // Keep local summary if submit fails
    }
  }
}

watch(selectedMode, loadDrills)
watch(() => props.lessonId, loadDrills)
onMounted(loadDrills)
onBeforeUnmount(stopSpeech)
</script>

<template>
  <div class="mx-auto max-w-2xl space-y-5">
    <div class="flex items-center justify-between">
      <RouterLink
        :to="`/lessons/${lessonId}`"
        class="holyy-btn holyy-btn-ghost px-3 py-1.5 text-xs"
      >
        <ArrowLeft class="h-4 w-4" />
        Quay lại bài học
      </RouterLink>
      <span v-if="questions.length > 0 && !isFinished" class="text-xs font-semibold text-stone-500">
        Câu {{ currentIndex + 1 }} / {{ questions.length }}
      </span>
    </div>

    <!-- Mode selector -->
    <div class="flex gap-2 overflow-x-auto pb-1.5">
      <button
        v-for="m in modes"
        :key="m.id"
        type="button"
        @click="selectedMode = m.id"
        class="holyy-btn px-3.5 py-1.5 text-xs whitespace-nowrap"
        :class="selectedMode === m.id ? 'holyy-btn-primary' : 'holyy-btn-secondary'"
      >
        {{ m.label }}
      </button>
    </div>

    <div v-if="loading" class="rounded-2xl border border-stone-200 bg-white p-10 text-center text-sm text-stone-500">
      Đang sinh câu hỏi luyện mặt chữ trong phạm vi Bài 1..N...
    </div>

    <div v-else-if="error" class="rounded-2xl border border-rose-200 bg-rose-50 p-5 text-sm text-rose-800">
      {{ error }}
    </div>

    <div
      v-else-if="questions.length === 0"
      class="rounded-2xl border border-stone-200 bg-white p-8 text-center text-sm text-stone-500"
    >
      Chưa đủ dữ liệu chữ Hán/từ vựng ở bài này để tạo câu hỏi chế độ này.
    </div>

    <!-- Summary -->
    <div v-else-if="isFinished" class="rounded-3xl border border-stone-200 bg-white p-8 text-center shadow-xs space-y-4">
      <CheckCircle2 class="mx-auto h-12 w-12 text-emerald-600" />
      <h1 class="text-xl font-bold text-stone-900">Hoàn thành bài luyện phản xạ!</h1>

      <div class="grid grid-cols-2 gap-3 sm:grid-cols-3 pt-2">
        <div class="rounded-xl bg-stone-50 p-3">
          <div class="text-2xl font-bold text-rose-600">
            {{ answers.filter((a) => a.correct).length }} / {{ answers.length }}
          </div>
          <div class="text-xs text-stone-500">Câu đúng</div>
        </div>
        <div class="rounded-xl bg-stone-50 p-3">
          <div class="text-2xl font-bold text-emerald-700">
            {{ submitSummary?.scorePercent ?? Math.round((answers.filter((a) => a.correct).length * 100) / answers.length) }}%
          </div>
          <div class="text-xs text-stone-500">Độ chính xác</div>
        </div>
        <div v-if="submitSummary" class="col-span-2 sm:col-span-1 rounded-xl bg-stone-50 p-3">
          <div class="text-2xl font-bold text-amber-600">{{ submitSummary.lessonMasteryPercent }}%</div>
          <div class="text-xs text-stone-500">Độ thuộc bài</div>
        </div>
      </div>

      <div
        v-if="submitSummary && submitSummary.weakTargets.length > 0"
        class="rounded-xl border border-amber-200 bg-amber-50 p-3 text-xs text-amber-900"
      >
        Các mục vừa nhầm (<strong>{{ submitSummary.weakTargets.join(', ') }}</strong>) đã được đưa lên đầu hàng đợi ôn tập FSRS!
      </div>
      <div v-else-if="!auth.isAuthenticated" class="rounded-xl bg-stone-50 p-3 text-xs text-stone-600">
        <RouterLink to="/login" class="font-semibold text-rose-600 hover:underline">Đăng nhập</RouterLink>
        để tự động đẩy chữ hay nhầm vào lịch ôn tập FSRS và tích lũy Streak!
      </div>

      <div class="flex justify-center gap-3 pt-2">
        <button
          type="button"
          @click="loadDrills"
          class="holyy-btn holyy-btn-primary px-5 py-2.5 text-xs"
        >
          <RotateCw class="h-3.5 w-3.5" />
          Làm lượt mới
        </button>
        <RouterLink
          :to="`/lessons/${lessonId}`"
          class="holyy-btn holyy-btn-secondary px-4 py-2.5 text-xs"
        >
          Về bài học
        </RouterLink>
      </div>
    </div>

    <!-- Active Question -->
    <div v-else-if="currentQuestion" class="rounded-3xl border border-stone-200 bg-white p-6 shadow-xs space-y-6">
      <div>
        <span class="rounded-full bg-rose-50 px-2.5 py-1 text-[11px] font-semibold text-rose-700">
          {{ currentQuestion.drillType }}
        </span>
        <p class="mt-3 text-xs font-medium text-stone-500">{{ currentQuestion.promptSubtext }}</p>

        <div class="mt-4 flex flex-col items-center justify-center rounded-2xl bg-stone-50 p-6 text-center">
          <div
            v-if="currentQuestion.drillType !== 'LISTENING'"
            class="font-bold text-stone-900"
            :class="currentQuestion.drillType === 'MEANING' ? 'hanzi-font text-5xl' : 'text-2xl'"
          >
            {{ currentQuestion.promptText }}
          </div>

          <button
            type="button"
            @click="toggleSpeak(`drill-q-${currentIndex}`, currentQuestion.audioText)"
            class="holyy-btn mt-3 px-4 py-2 text-xs"
            :class="isPlaying(`drill-q-${currentIndex}`) ? 'holyy-btn-ink' : 'holyy-btn-soft'"
            :title="getTitle(`drill-q-${currentIndex}`, 'Nghe phát âm')"
          >
            <Square v-if="isPlaying(`drill-q-${currentIndex}`)" class="h-3.5 w-3.5 fill-current" />
            <Volume2 v-else class="h-4 w-4" />
            {{ getLabel(`drill-q-${currentIndex}`, currentQuestion.drillType === 'LISTENING' ? 'Nghe phát âm' : 'Nghe') }}
          </button>
        </div>
      </div>

      <div class="grid gap-2.5 sm:grid-cols-2">
        <button
          v-for="opt in currentQuestion.options"
          :key="opt"
          type="button"
          :disabled="selectedOption !== null"
          @click="chooseOption(opt)"
          class="holyy-choice flex items-center justify-between p-4 text-left"
          :class="[
            selectedOption === null
              ? ''
              : opt === currentQuestion.correctOption
                ? 'holyy-choice--correct'
                : opt === selectedOption
                  ? 'holyy-choice--wrong'
                  : 'holyy-choice--muted',
          ]"
        >
          <span
            class="font-bold"
            :class="currentQuestion.drillType === 'MEANING' ? 'text-sm' : 'hanzi-font text-2xl'"
          >
            {{ opt }}
          </span>
          <CheckCircle2 v-if="selectedOption !== null && opt === currentQuestion.correctOption" class="h-5 w-5 text-emerald-600" />
          <XCircle
            v-else-if="selectedOption === opt && opt !== currentQuestion.correctOption"
            class="h-5 w-5 text-rose-600"
          />
        </button>
      </div>

      <div v-if="selectedOption !== null" class="space-y-3 border-t border-stone-100 pt-4">
        <div class="rounded-xl bg-stone-50 p-3 text-xs space-y-1">
          <div>
            <strong class="text-rose-700">{{ currentQuestion.explanationPinyin }}</strong>
            — {{ currentQuestion.explanationMeaning }}
          </div>
          <div v-if="currentQuestion.explanationMnemonic" class="text-amber-900">
            <strong>Mẹo nhớ:</strong> {{ currentQuestion.explanationMnemonic }}
          </div>
        </div>
        <div class="flex justify-end">
          <button
            type="button"
            @click="nextQuestion"
            class="holyy-btn holyy-btn-ink px-5 py-2.5 text-xs"
          >
            {{ currentIndex + 1 >= questions.length ? 'Xem kết quả' : 'Câu tiếp theo' }}
          </button>
        </div>
      </div>
    </div>
  </div>
</template>
