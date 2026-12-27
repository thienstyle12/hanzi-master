<script setup lang="ts">
import type HanziWriter from 'hanzi-writer'
import { useWritingTheme } from '../utils/writingTheme'
import { CheckCircle2, EyeOff, Pencil, Play, RotateCcw, X } from 'lucide-vue-next'
import { computed, nextTick, onBeforeUnmount, ref, watch } from 'vue'
import type { HanziCharacter } from '../api/curriculum'
import { srsApi } from '../api/srs'
import { useAuthStore } from '../stores/auth'
import { useSrsStore } from '../stores/srs'
import { formatDecomposition } from '../utils/hanziFormat'

const { createWriter, chalkboard } = useWritingTheme()

const props = defineProps<{
  character: HanziCharacter | null
}>()

const emit = defineEmits<{
  close: []
}>()

const auth = useAuthStore()
const srsStore = useSrsStore()

const glyphs = computed(() => props.character?.charValue.match(/\p{Script=Han}/gu) ?? [])
const glyphIndex = ref(0)
const currentGlyph = computed(() => glyphs.value[glyphIndex.value])

const targetRef = ref<HTMLElement | null>(null)
const mode = ref<'animate' | 'quiz' | 'blind'>('animate')
const quizStatus = ref<string>('')
const syncBadge = ref<string | null>(null)
let writer: HanziWriter | null = null

function destroyWriter() {
  if (targetRef.value) {
    targetRef.value.innerHTML = ''
  }
  writer = null
}

function initWriter(charValue: string, showOutline: boolean) {
  destroyWriter()
  if (!targetRef.value) return

  writer = createWriter(targetRef.value, charValue, {
    width: 220,
    height: 220,
    padding: 12,
    showOutline,
    strokeAnimationSpeed: 1,
    delayBetweenStrokes: 250,
  })
}

async function runAnimate() {
  if (!currentGlyph.value) return
  mode.value = 'animate'
  syncBadge.value = null
  quizStatus.value = 'Đang chạy thứ tự nét...'
  await nextTick()
  initWriter(currentGlyph.value, true)
  const animated = writer
  writer?.animateCharacter({
    onComplete: () => {
      if (writer !== animated) return
      quizStatus.value = 'Hoàn thành thứ tự nét. Bạn có thể chuyển sang Tập viết.'
    },
  })
}

async function runQuiz(blind: boolean) {
  if (!currentGlyph.value) return
  mode.value = blind ? 'blind' : 'quiz'
  syncBadge.value = null
  quizStatus.value = blind
    ? 'Chế độ viết mù (không nét mờ): hãy tự viết bằng chuột hoặc ngón tay.'
    : 'Tô theo nét mờ từ nét đầu tiên đến nét cuối.'
  await nextTick()
  const charVal = currentGlyph.value
  initWriter(charVal, !blind)
  const practicing = writer
  writer?.quiz({
    onMistake: () => {
      quizStatus.value = 'Sai thứ tự hoặc hướng nét — thử lại nét vừa rồi nhé!'
    },
    onCorrectStroke: (data) => {
      quizStatus.value = `Đúng nét! Còn ${data.strokesRemaining} nét nữa.`
    },
    onComplete: async (summary) => {
      if (writer !== practicing) return
      quizStatus.value = `Xuất sắc! Hoàn thành chữ ${charVal} (số lần nhầm: ${summary.totalMistakes}).`
      if (auth.isAuthenticated && props.character?.charValue === charVal) {
        try {
          const res = await srsApi.recordStrokeResult({
            charValue: charVal,
            totalMistakes: summary.totalMistakes,
            blindMode: blind,
          })
          syncBadge.value = `Đã lưu FSRS · Ôn lại sau ${res.intervalLabel}`
          await srsStore.loadSummary()
        } catch {
          // Ignore sync errors so UI remains responsive
        }
      }
    },
  })
}

watch(
  () => props.character,
  async (newChar) => {
    glyphIndex.value = 0
    if (newChar && currentGlyph.value) {
      await runAnimate()
    } else {
      destroyWriter()
    }
  },
  { immediate: true },
)

onBeforeUnmount(() => {
  destroyWriter()
})
</script>

<template>
  <div
    v-if="character"
    class="no-snow-cap fixed inset-0 z-50 flex items-center justify-center bg-stone-900/50 p-4 backdrop-blur-xs"
    @click.self="emit('close')"
  >
    <div class="holyy-card w-full max-w-md rounded-3xl p-5 shadow-xl" style="max-height: 92dvh; overflow-y: auto">
      <div v-if="glyphs.length > 1" class="mb-3 flex flex-wrap gap-2">
        <button v-for="(glyph, index) in glyphs" :key="index" type="button"
          class="holyy-btn px-3 py-1 hanzi-font text-xl"
          :class="index === glyphIndex ? 'holyy-btn-primary' : 'holyy-btn-soft'"
          :aria-pressed="index === glyphIndex" :aria-label="`Chữ ${index + 1} · ${glyph}`"
          @click="glyphIndex = index; runAnimate()">{{ glyph }}</button>
      </div>
      <div class="flex items-start justify-between border-b border-stone-100 pb-3">
        <div>
          <div class="flex items-baseline gap-2.5">
            <span class="hanzi-font text-3xl font-bold text-stone-900 break-all">{{ character.charValue }}</span>
            <span class="text-base font-semibold text-rose-600">{{ character.pinyinDefault }}</span>
            <span class="text-sm text-stone-500">— {{ character.meaningVi }}</span>
          </div>
          <div class="mt-1 flex flex-wrap gap-2 text-xs text-stone-500">
            <span v-if="character.radical">Bộ thủ: <strong>{{ character.radical }}</strong></span>
            <span v-if="character.strokeCount">· {{ character.strokeCount }} nét</span>
            <span v-if="formatDecomposition(character.decomposition)">· {{ formatDecomposition(character.decomposition) }}</span>
          </div>
        </div>
        <button
          type="button"
          @click="emit('close')"
          class="holyy-btn-icon p-1.5"
        >
          <X class="h-5 w-5" />
        </button>
      </div>

      <div class="my-4 flex flex-col items-center">
        <div
          class="relative flex h-[228px] w-[228px] items-center justify-center rounded-xl border-2 border-dashed border-stone-300"
          :class="{ 'chalkboard-surface': chalkboard }" style="background-color: #fff8eb"
        >
          <!-- 米字格 crosshair guide -->
          <div class="pointer-events-none absolute inset-0 border border-stone-200/60">
            <div class="absolute left-1/2 top-0 h-full w-px bg-stone-200/80" />
            <div class="absolute left-0 top-1/2 h-px w-full bg-stone-200/80" />
          </div>
          <div ref="targetRef" class="relative z-10" />
        </div>

        <p class="mt-3 min-h-[2.25rem] text-center text-xs font-medium text-stone-600">
          {{ quizStatus }}
        </p>

        <div
          v-if="syncBadge"
          class="mt-1 inline-flex items-center gap-1 rounded-full bg-emerald-50 px-3 py-1 text-[11px] font-semibold text-emerald-700"
        >
          <CheckCircle2 class="h-3.5 w-3.5" />
          {{ syncBadge }}
        </div>
      </div>

      <div class="grid grid-cols-3 gap-2">
        <button
          type="button"
          @click="runAnimate"
          class="holyy-btn px-3 py-2 text-xs"
          :class="mode === 'animate' ? 'holyy-btn-primary' : 'holyy-btn-secondary'"
        >
          <Play class="h-3.5 w-3.5" />
          Xem nét
        </button>
        <button
          type="button"
          @click="runQuiz(false)"
          class="holyy-btn px-3 py-2 text-xs"
          :class="mode === 'quiz' ? 'holyy-btn-primary' : 'holyy-btn-secondary'"
        >
          <Pencil class="h-3.5 w-3.5" />
          Tập viết
        </button>
        <button
          type="button"
          @click="runQuiz(true)"
          class="holyy-btn px-3 py-2 text-xs"
          :class="mode === 'blind' ? 'holyy-btn-primary' : 'holyy-btn-secondary'"
        >
          <EyeOff class="h-3.5 w-3.5" />
          Viết mù
        </button>
      </div>

      <div v-if="character.mnemonicVi" class="mt-4 rounded-xl bg-amber-50 p-3 text-xs text-amber-900 dark:text-amber-100">
        <strong>Mẹo nhớ:</strong> {{ character.mnemonicVi }}
      </div>

      <div class="mt-3 flex justify-end">
        <button
          type="button"
          @click="mode === 'animate' ? runAnimate() : runQuiz(mode === 'blind')"
          class="holyy-btn holyy-btn-ghost px-3 py-1.5 text-xs"
        >
          <RotateCcw class="h-3.5 w-3.5" />
          Làm lại
        </button>
      </div>
    </div>
  </div>
</template>
