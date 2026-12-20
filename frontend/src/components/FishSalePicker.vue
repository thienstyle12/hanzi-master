<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { minigameApi, type FishingCatchItem, type SellFishResult } from '../api/economy'

const props = defineProps<{ open: boolean; code: string; name: string; shiny: boolean; price: number }>()
const emit = defineEmits<{ close: []; sold: [result: SellFishResult] }>()
const catches = ref<FishingCatchItem[]>([])
const selected = ref<number | null>(null)
const loading = ref(false)
const selling = ref(false)
const error = ref('')
const options = computed(() => catches.value.filter(c => c.shiny === props.shiny)
  .sort((a, b) => (b.lengthCm ?? -1) - (a.lengthCm ?? -1) || a.id - b.id))

watch(() => [props.open, props.code, props.shiny] as const, async ([open, code]) => {
  if (!open || !code) return
  selected.value = null
  catches.value = []
  error.value = ''
  loading.value = true
  try {
    catches.value = await minigameApi.getFishingCatches(code)
  } catch (err: unknown) {
    error.value = err instanceof Error ? err.message : 'Không tải được danh sách.'
  } finally {
    loading.value = false
  }
}, { immediate: true })

async function sellSelected() {
  if (selected.value === null || selling.value) return
  selling.value = true
  error.value = ''
  try {
    const result = await minigameApi.sellFish({ fishCode: props.code, shiny: props.shiny, catchId: selected.value, quantity: 1 })
    emit('sold', result)
    emit('close')
  } catch (err: unknown) {
    error.value = err instanceof Error ? err.message : 'Không thể bán con đã chọn.'
  } finally {
    selling.value = false
  }
}
</script>

<template>
  <Teleport to="body">
    <div v-if="open" class="fixed inset-0 z-[100] flex items-center justify-center bg-black/65 p-4" @click.self="!selling && emit('close')">
      <section role="dialog" aria-modal="true" aria-label="Chọn con để bán" class="w-full max-w-md rounded-2xl border border-amber-700/40 bg-[#29231e] p-5 text-stone-100 shadow-xl">
        <div class="flex items-start justify-between gap-3">
          <div>
            <h2 class="text-lg font-bold">Chọn con muốn bán</h2>
            <p class="text-sm text-stone-300">{{ shiny ? '✨ Shiny ' : '' }}{{ name }} · {{ price }} Xu/con</p>
          </div>
          <button type="button" class="rounded-lg px-3 py-1 text-xl" :disabled="selling" aria-label="Đóng" @click="emit('close')">×</button>
        </div>
        <p v-if="loading" class="py-5 text-sm">Đang tải...</p>
        <p v-else-if="!options.length" class="py-5 text-sm">Không còn con nào trong giỏ.</p>
        <div v-else class="my-4 max-h-72 space-y-2 overflow-y-auto">
          <button v-for="(fish, index) in options" :key="fish.id" type="button"
            class="flex w-full items-center justify-between rounded-xl border px-3 py-2 text-left text-sm"
            :class="selected === fish.id ? 'border-amber-400 bg-amber-900/40' : 'border-stone-600 bg-stone-800'"
            @click="selected = fish.id">
            <span>Con {{ index + 1 }} · {{ fish.lengthCm === null ? 'Chưa lưu kích thước' : `${fish.lengthCm} cm` }}</span>
            <span v-if="selected === fish.id" class="text-amber-300">Đã chọn</span>
          </button>
        </div>
        <p v-if="error" class="mb-3 text-sm text-red-300">{{ error }}</p>
        <button type="button" class="w-full rounded-xl bg-amber-600 px-4 py-2.5 font-bold text-white disabled:opacity-45"
          :disabled="selected === null || selling" @click="sellSelected">
          {{ selling ? 'Đang bán...' : `Bán con đã chọn (+${price} Xu)` }}
        </button>
      </section>
    </div>
  </Teleport>
</template>
