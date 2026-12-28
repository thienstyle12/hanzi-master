<script setup lang="ts">
import RewardText from './RewardText.vue'
import RewardIcon from './RewardIcon.vue'
import { computed, ref, watch } from 'vue'
import { minigameApi, type FishingCatchItem, type SellFishResult } from '../api/economy'
import FishArtwork from './FishArtwork.vue'
import { getFishArtSpec } from '../data/fishArtworkCatalog'

const props = defineProps<{ open: boolean; code: string; name: string; shiny: boolean; price: number }>()
const emit = defineEmits<{ close: []; sold: [result: SellFishResult] }>()
const catches = ref<FishingCatchItem[]>([])
const selected = ref<Set<number>>(new Set())
const loading = ref(false)
const selling = ref(false)
const error = ref('')
const options = computed(() => catches.value.filter(c => c.shiny === props.shiny)
  .sort((a, b) => (b.lengthCm ?? -1) - (a.lengthCm ?? -1) || a.id - b.id))
const isItem = computed(() => getFishArtSpec(props.code).category === 'item')

watch(() => [props.open, props.code, props.shiny] as const, async ([open, code]) => {
  if (!open || !code) return
  selected.value = new Set()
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
  if (selected.value.size === 0 || selling.value) return
  selling.value = true
  error.value = ''
  try {
    let result: SellFishResult | null = null
    let soldCount = 0
    let coinsEarned = 0
    for (const catchId of selected.value) {
      result = await minigameApi.sellFish({ fishCode: props.code, shiny: props.shiny, catchId, quantity: 1 })
      soldCount += result.soldCount
      coinsEarned += result.coinsEarned
    }
    if (result) emit('sold', { ...result, soldCount, coinsEarned })
    emit('close')
  } catch (err: unknown) {
    error.value = err instanceof Error ? err.message : 'Không thể bán con đã chọn.'
  } finally {
    selling.value = false
  }
}
function toggleCatch(id: number) {
  const next = new Set(selected.value)
  if (next.has(id)) next.delete(id)
  else next.add(id)
  selected.value = next
}
</script>

<template>
  <Teleport to="body">
    <div v-if="open" class="fixed inset-0 z-[100] flex items-center justify-center bg-black/65 p-4" @click.self="!selling && emit('close')">
      <section role="dialog" aria-modal="true" aria-label="Chọn để bán" class="no-snow-cap w-full max-w-md rounded-2xl border border-amber-700/40 bg-[#29231e] p-5 text-stone-100 shadow-xl">
        <div class="flex items-start justify-between gap-3">
          <div>
            <h2 class="text-lg font-bold">Chọn {{ isItem ? 'vật phẩm' : 'con' }} muốn bán</h2>
            <p class="text-sm text-stone-300">{{ shiny ? '✨ Shiny ' : '' }}{{ name }} · {{ price }} <RewardIcon />/{{ isItem ? 'cái' : 'con' }}</p>
          </div>
          <button type="button" class="rounded-lg px-3 py-1 text-xl" :disabled="selling" aria-label="Đóng" @click="emit('close')">×</button>
        </div>
        <p v-if="loading" class="py-5 text-sm">Đang tải...</p>
        <p v-else-if="!options.length" class="py-5 text-sm">Giỏ đã trống.</p>
        <div v-else class="my-4 grid max-h-80 grid-cols-2 gap-2 overflow-y-auto sm:grid-cols-3">
          <button v-for="fish in options" :key="fish.id" type="button"
            class="no-snow-cap flex aspect-square min-w-0 flex-col items-center justify-center gap-1 rounded-xl border p-2 text-center text-xs"
            :class="selected.has(fish.id) ? 'border-amber-400 bg-amber-900/40' : 'border-stone-600 bg-stone-800'"
            @click="toggleCatch(fish.id)">
            <FishArtwork :code="code" :shiny="fish.shiny" :size="52" class="shrink-0" />
            <span class="min-w-0">
              <span class="block font-bold">{{ fish.shiny ? '✨ ' : '' }}{{ name }}</span>
              <span class="block text-[10px] text-stone-300">
                <template v-if="isItem">Vật phẩm</template>
                <template v-else>{{ fish.lengthCm === null ? 'Chưa lưu kích thước' : `${fish.lengthCm} cm` }} · {{ fish.shiny ? 'Shiny' : 'Sinh vật' }}</template>
              </span>
            </span>
            <span v-if="selected.has(fish.id)" class="text-[10px] font-bold text-amber-300">Đã chọn</span>
          </button>
        </div>
        <p v-if="error" class="mb-3 text-sm text-red-300"><RewardText :text="error" /></p>
        <button type="button" class="no-snow-cap w-full rounded-xl bg-amber-600 px-4 py-2.5 font-bold text-white disabled:opacity-45"
          :disabled="selected.size === 0 || selling" @click="sellSelected">
          <template v-if="selling">Đang bán...</template>
          <template v-else>Bán {{ selected.size }} {{ isItem ? 'vật phẩm' : 'con' }} (+{{ selected.size * price }} <RewardIcon />)</template>
        </button>
      </section>
    </div>
  </Teleport>
</template>
