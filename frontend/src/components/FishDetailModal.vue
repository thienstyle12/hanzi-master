<script setup lang="ts">
import RewardText from './RewardText.vue'
import RewardIcon from './RewardIcon.vue'
import FishingDialog from './FishingDialog.vue'
import CitrusSpin from './CitrusSpin.vue'
import { computed, onMounted, ref } from 'vue'
import { minigameApi, type FishItem, type FishingCatchItem, type SellFishResult } from '../api/economy'
import { getFishArtSpec, getShinyArtSpec } from '../data/fishArtworkCatalog'
import FishArtwork from './FishArtwork.vue'

const props = defineProps<{
  item: FishItem
  shiny: boolean
  qty: number
  price: number
  tileClass: string
  pillClass: string
  busy: boolean
}>()
const emit = defineEmits<{ close: []; sellAll: []; sold: [result: SellFishResult] }>()

const catches = ref<FishingCatchItem[]>([])
const loading = ref(true)
const sellingId = ref<number | null>(null)
const error = ref('')

const unit = computed(() => (props.item.isItem || getFishArtSpec(props.item.code).category === 'item' ? 'cái' : 'con'))
const rows = computed(() =>
  catches.value
    .filter((c) => c.shiny === props.shiny)
    .sort((a, b) => (b.lengthCm ?? -1) - (a.lengthCm ?? -1) || a.id - b.id),
)
const locked = computed(() => props.busy || sellingId.value !== null)

function sizeText(c: FishingCatchItem) {
  return c.lengthCm === null ? 'Chưa đo kích thước' : `${c.lengthCm} cm`
}
function dateText(value: string | null) {
  return value ? new Date(value).toLocaleDateString('vi-VN') : ''
}

async function sellOne(id: number) {
  if (locked.value) return
  sellingId.value = id
  error.value = ''
  try {
    const result = await minigameApi.sellFish({ fishCode: props.item.code, shiny: props.shiny, catchId: id, quantity: 1 })
    catches.value = catches.value.filter((c) => c.id !== id)
    emit('sold', result)
  } catch (err: unknown) {
    error.value = err instanceof Error ? err.message : 'Không bán được, hãy thử lại.'
  } finally {
    sellingId.value = null
  }
}

onMounted(async () => {
  try {
    catches.value = await minigameApi.getFishingCatches(props.item.code)
  } catch (err: unknown) {
    error.value = err instanceof Error ? err.message : 'Không tải được danh sách.'
  } finally {
    loading.value = false
  }
})
</script>

<template>
  <FishingDialog :label="`Chi tiết ${item.nameVi}`" @close="emit('close')">
    <section
      class="flex max-h-[90vh] w-full max-w-lg flex-col overflow-hidden border-3 border-[#14110F] dark:border-[#FED7AA] bg-white dark:bg-[#1A1511] text-[#14110F] dark:text-stone-100 shadow-[8px_8px_0_#EA580C]"
    >
      <div class="sale-list overflow-y-auto p-4 space-y-3">
        <div class="space-y-2">
          <button type="button" aria-label="Đóng" class="float-right ml-2 h-9 w-9 border-2 border-[#14110F] bg-[#EA580C] hover:bg-[#C2410C] text-xl font-black text-white shadow-[2px_2px_0_#14110F] cursor-pointer" @click="emit('close')">×</button>
          <h2 class="text-xl font-black leading-snug">{{ shiny ? '✨ ' : '' }}{{ item.nameVi }}</h2>
          <div class="flex flex-wrap gap-1.5 text-[11px] font-black uppercase">
            <span class="border border-[#14110F] px-2.5 py-0.5" :class="pillClass">{{ item.rarityLabel }}</span>
            <span v-if="shiny" class="border border-[#14110F] bg-[#F97316] px-2.5 py-0.5 text-white">Shiny: {{ getShinyArtSpec(item.code).shinyLabelVi }}</span>
          </div>
          <p v-if="item.loreVi" class="text-sm leading-relaxed text-[#5E6863] dark:text-stone-300">{{ item.loreVi }}</p>
        </div>

        <CitrusSpin v-if="loading" page />
        <ul v-else-if="rows.length" class="space-y-2">
          <li v-for="c in rows" :key="c.id" class="flex items-center gap-2 sm:gap-3 border-2 border-[#14110F] dark:border-[#FED7AA]/40 p-1.5 sm:p-2.5">
            <span class="flex h-10 w-10 sm:h-12 sm:w-12 shrink-0 items-center justify-center border border-[#14110F]" :class="tileClass">
              <FishArtwork :code="item.code" :shiny="shiny" :size="36" />
            </span>
            <span class="min-w-0 flex-1">
              <span v-if="unit === 'con'" class="block text-sm font-bold">{{ sizeText(c) }}</span>
              <span class="block text-xs opacity-65"><span v-if="c.caughtAt" class="hidden sm:inline">Câu ngày </span>{{ dateText(c.caughtAt) }}</span>
            </span>
            <button
              v-if="qty > 1"
              type="button"
              class="shrink-0 border-2 border-[#14110F] bg-[#F97316] hover:bg-[#EA580C] px-1.5 sm:px-3 py-2 text-xs font-black uppercase text-white shadow-[2px_2px_0_#14110F] cursor-pointer disabled:opacity-45"
              :disabled="locked"
              @click="sellOne(c.id)"
            >
              <template v-if="sellingId === c.id">Đang bán...</template>
              <template v-else>Bán +{{ price }} <RewardIcon /></template>
            </button>
          </li>
        </ul>
      </div>

      <div class="border-t-2 border-[#14110F] dark:border-[#FED7AA]/40 p-4 bg-[#FFFBF7] dark:bg-[#14100D]">
        <p v-if="error" role="alert" class="mb-2 text-sm text-red-600 dark:text-red-300"><RewardText :text="error" /></p>
        <button
          type="button"
          class="w-full border-2 border-[#14110F] bg-[#EA580C] hover:bg-[#C2410C] px-4 py-3 text-sm font-black uppercase text-white shadow-[3px_3px_0_#14110F] cursor-pointer disabled:opacity-45"
          :disabled="locked"
          @click="emit('sellAll')"
        >
          {{ qty > 1 ? `Bán hết ${qty} ${unit}` : 'Bán' }} (+{{ qty * price }} <RewardIcon />)
        </button>
      </div>
    </section>
  </FishingDialog>
</template>

<style scoped>
.sale-list { scrollbar-width: none; overscroll-behavior: contain; }
.sale-list::-webkit-scrollbar { display: none; }
</style>
