<script setup lang="ts">
import { X } from 'lucide-vue-next'
import type { FishItem, FishRarity } from '../api/economy'
import FishArtwork from './FishArtwork.vue'
import { getShinyArtSpec } from '../data/fishArtworkCatalog'

const props = defineProps<{
  fish: FishItem
  shinyPreview: boolean
}>()

const emit = defineEmits<{
  close: []
  'update:shinyPreview': [value: boolean]
}>()

function rarityTileStyle(rarity: FishRarity, discovered = true) {
  switch (rarity) {
    case 'MYTHIC': return { showcase: 'bg-gradient-to-br from-[#7E22CE]/80 via-[#BE185D]/70 to-[#D97706]/70 border-[#FDE047]', pill: 'bg-[#FDE047]/95 text-[#6B21A8]', qText: 'text-[#FDE047]' }
    case 'SUPER_RARE': return { showcase: 'bg-gradient-to-br from-[#D97706]/80 to-[#F59E0B]/65 border-[#FDE047]', pill: 'bg-[#FEF08A]/95 text-[#78350F]', qText: 'text-[#FEF08A]' }
    case 'RARE': return { showcase: 'bg-gradient-to-br from-[#2563EB]/75 to-[#4338CA]/65 border-[#93C5FD]', pill: 'bg-[#DBEAFE]/95 text-[#1E3A8A]', qText: 'text-[#BFDBFE]' }
    case 'COMMON': return { showcase: 'bg-gradient-to-br from-[#0F766E]/75 to-[#059669]/65 border-[#5EEAD4]', pill: 'bg-[#CCFBF1]/95 text-[#0F766E]', qText: 'text-[#99F6E4]' }
    default: return { showcase: 'bg-[#64748B]/65 border-[#CBD5E1]/70', pill: 'bg-white/85 text-[#334155]', qText: 'text-white/75' }
  }
}
</script>

<template>
  <Teleport to="body">
    <div v-if="fish" class="no-snow-cap fixed inset-0 z-[120] flex items-center justify-center overflow-y-auto bg-black/65 p-4 backdrop-blur-xs" @click.self="emit('close')">
      <div class="relative my-auto max-h-[calc(100dvh-2rem)] w-full max-w-sm space-y-4 overflow-y-auto rounded-3xl border-2 border-[#8CB1BD]/60 bg-gradient-to-b from-[#5A7F8A] to-[#43646E] p-6 text-center text-white shadow-2xl dark:from-[#263C44] dark:to-[#1B2C33]">
      <button type="button" class="absolute top-3.5 right-3.5 w-8 h-8 rounded-full bg-white/15 hover:bg-white/25 flex items-center justify-center transition cursor-pointer" @click="emit('close')">
        <X class="w-4 h-4 text-white" />
      </button>
      <div class="flex flex-wrap items-center justify-center gap-2 pt-1">
        <span class="px-3 py-1 rounded-full text-xs font-black shadow-xs" :class="rarityTileStyle(fish.rarity, fish.discovered).pill">{{ fish.rarityLabel }}</span>
        <span v-if="fish.zoneNameVi" class="px-2.5 py-1 rounded-full text-xs font-bold bg-black/25 border border-white/15">{{ fish.zoneNameVi }}</span>
      </div>
      <div class="mx-auto w-40 h-40 rounded-3xl border-2 flex items-center justify-center" :class="shinyPreview && fish.shinyDiscovered ? 'bg-gradient-to-br from-slate-900 via-indigo-950 to-purple-950 border-amber-300 shadow-[0_0_24px_rgba(56,189,248,0.45)]' : rarityTileStyle(fish.rarity, fish.discovered).showcase">
        <FishArtwork v-if="fish.discovered" :code="fish.code" :shiny="shinyPreview && Boolean(fish.shinyDiscovered)" :size="136" />
        <span v-else class="text-6xl font-black drop-shadow select-none" :class="rarityTileStyle(fish.rarity, false).qText">?</span>
      </div>
      <div v-if="fish.discovered" class="inline-flex items-center gap-1 rounded-xl bg-black/25 p-1 border border-white/15">
        <button type="button" @click="emit('update:shinyPreview', false)" class="px-3 py-1 rounded-lg text-xs font-extrabold transition cursor-pointer" :class="!shinyPreview ? 'bg-white/25 text-white shadow-xs' : 'text-white/70 hover:text-white'">Bản thường</button>
        <button type="button" :disabled="!fish.shinyDiscovered" @click="emit('update:shinyPreview', true)" class="px-3 py-1 rounded-lg text-xs font-extrabold transition" :class="!fish.shinyDiscovered ? 'text-white/40 cursor-not-allowed' : shinyPreview ? 'bg-gradient-to-r from-fuchsia-500 to-amber-500 text-white shadow-xs cursor-pointer' : 'text-amber-200 hover:bg-white/10 cursor-pointer'">{{ fish.shinyDiscovered ? '✨ Bản Shiny' : '🔒 Shiny (1%)' }}</button>
      </div>
      <h3 class="text-xl font-black">{{ fish.discovered ? `${shinyPreview && fish.shinyDiscovered ? '✨ Shiny ' : ''}${fish.nameVi}` : 'Chưa khám phá' }}</h3>
      <p class="text-sm text-white/85 leading-relaxed">{{ fish.discovered ? shinyPreview && fish.shinyDiscovered ? `${fish.loreVi} (Chủ đề: ${getShinyArtSpec(fish.code).shinyLabelVi})` : fish.loreVi : `Hãy thả cần tại ${fish.zoneNameVi || 'hồ Holyy'} để mở khóa loài này vào bộ sưu tập!` }}</p>
      <div class="rounded-2xl bg-black/20 border border-white/15 py-2.5 px-4 flex flex-wrap items-center justify-around gap-2 text-xs font-bold">
        <span>🪙 Giá: <strong class="text-[#FDE047]">{{ shinyPreview && fish.shinyDiscovered ? (fish.shinySellPrice || fish.sellPrice * 3) : fish.sellPrice }} Xu</strong></span>
        <span>🎣 Đã câu: <strong>{{ fish.totalCaught }} lần<template v-if="fish.shinyTotalCaught"> ({{ fish.shinyTotalCaught }} ✨)</template></strong></span>
        <span v-if="fish.discovered && (fish.maxLengthCm ?? 0) > 0">📏 Dài: <strong>{{ ((fish.maxLengthCm || 0) / 100).toFixed(2) }}m</strong></span>
      </div>
      </div>
    </div>
  </Teleport>
</template>
