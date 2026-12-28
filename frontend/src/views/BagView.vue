<script setup lang="ts">
import RewardText from '../components/RewardText.vue'
import RewardIcon from '../components/RewardIcon.vue'
import { showCoinChange } from '../utils/showCoinChange'
import boardIcon from '../assets/minigames/wheel-chalkboard.svg'
import { economyApi, baitDescriptions, luckEffect } from '../api/economy'
import CitrusSpin from '../components/CitrusSpin.vue'
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { RouterLink } from 'vue-router'
import { Compass, Fish, FlaskConical, KeyRound, Package, Sparkles, X } from 'lucide-vue-next'
import AquariumTank from '../components/AquariumTank.vue'
import FishArtwork from '../components/FishArtwork.vue'
import FishSalePicker from '../components/FishSalePicker.vue'
import SkinRouletteModal from '../components/SkinRouletteModal.vue'
import { minigameApi, type FishItem, type FishRarity, type FishingState, type SellFishResult } from '../api/economy'
import { getFishArtSpec } from '../data/fishArtworkCatalog'
import { socialApi, type SkinSpinResponse, type SocialProfileResponse } from '../api/social'
import { useAuthStore } from '../stores/auth'
import { useEconomyStore } from '../stores/economy'

type BagCategoryTab = 'all' | 'items' | 'creatures' | 'decor' | 'aquarium'
type RarityTier = 'MYTHIC' | 'SUPER_RARE' | 'RARE' | 'COMMON' | 'TRASH'

interface UnifiedBagItem {
  key: string
  kind: 'chalkboard' | 'bait' | 'premium_bait' | 'skin_key' | 'luck_potion' | 'fish'
  name: string
  subtitle: string
  description: string
  sourceLabel: string
  qty: number
  rarity: RarityTier
  isShiny?: boolean
  fishItem?: FishItem
  unitPrice?: number
  zoneName?: string
  iconKind?: 'bait' | 'premium_bait' | 'skin_key' | 'luck_potion'
}

const auth = useAuthStore()
const economyStore = useEconomyStore()

const loading = ref(true)
const busy = ref(false)
const activeTab = ref<BagCategoryTab>('all')
const selectedItemKey = ref<string | null>(null)
const showRoulette = ref(false)
const saleTarget = ref<{ code: string; name: string; shiny: boolean; price: number } | null>(null)

const profile = ref<SocialProfileResponse | null>(null)
const fishingState = ref<FishingState | null>(null)
const luckBuffRemainingSec = ref(0)

const toastMessage = ref<string | null>(null)
const toastType = ref<'success' | 'error'>('success')
let toastTimer: number | null = null
let buffTicker: number | null = null

const coins = computed(() => fishingState.value?.coins ?? economyStore.coins)
const bait = computed(() => fishingState.value?.fishingBait ?? economyStore.fishingBait)
const premiumBait = computed(() => fishingState.value?.premiumBait ?? economyStore.premiumBait)
const skinKeys = computed(() => profile.value?.user.skinKeys ?? economyStore.skinKeys)
const luckPotions = computed(() => fishingState.value?.luckPotions ?? economyStore.luckPotions)
const premiumPrice = computed(() => fishingState.value?.premiumBaitPrice)
const baitPrice = computed(() => fishingState.value?.baitPrice ?? 20)

interface BagBasketEntry {
  key: string
  item: FishItem
  isShiny: boolean
  qty: number
  unitPrice: number
}

const basketEntries = computed<BagBasketEntry[]>(() => {
  const list: BagBasketEntry[] = []
  for (const f of fishingState.value?.inventory ?? []) {
    if (getFishArtSpec(f.code).category === 'creature' && (f.shinyQuantity ?? 0) > 0) {
      list.push({
        key: `${f.code}-shiny`,
        item: f,
        isShiny: true,
        qty: f.shinyQuantity ?? 0,
        unitPrice: f.shinySellPrice ?? f.sellPrice * 3,
      })
    }
    if (f.quantity > 0) {
      list.push({
        key: `${f.code}-normal`,
        item: f,
        isShiny: false,
        qty: f.quantity,
        unitPrice: f.sellPrice,
      })
    }
  }
  return list
})

const totalBasketCount = computed(() => basketEntries.value.reduce((acc, e) => acc + e.qty, 0))
const totalBasketValue = computed(() =>
  basketEntries.value.reduce((acc, e) => acc + e.qty * e.unitPrice, 0),
)

const resourceItems = computed<UnifiedBagItem[]>(() => [
  ...(economyStore.summary?.chalkboardOwned ? [{
    key: 'chalkboard', kind: 'chalkboard' as const,
    name: 'Bảng phấn', subtitle: 'Chủ đề viết · Vĩnh viễn',
    description: 'Viết bằng phấn trắng trên bảng xanh ở mọi bài tập và trò chơi. Tắt để trở về giấy và mực đen.',
    sourceLabel: 'Vòng quay may mắn', qty: 1, rarity: 'MYTHIC' as const,
  }] : []),
  {
    key: 'resource-bait',
    kind: 'bait',
    iconKind: 'bait',
    name: 'Mồi câu thường',
    subtitle: 'Vật Phẩm · Tiêu hao',
    description: baitDescriptions.standard,
    sourceLabel: 'Cửa hàng',
    qty: bait.value,
    rarity: 'COMMON',
    unitPrice: baitPrice.value,
  },
  {
    key: 'resource-premium-bait',
    kind: 'premium_bait',
    iconKind: 'premium_bait',
    name: 'Mồi câu xịn',
    subtitle: 'Vật Phẩm · Quý hiếm',
    description: baitDescriptions.premium,
    sourceLabel: 'Cửa hàng · Mê cung',
    unitPrice: premiumPrice.value,
    qty: premiumBait.value,
    rarity: 'SUPER_RARE',
  },
  {
    key: 'resource-skin-key',
    kind: 'skin_key',
    iconKind: 'skin_key',
    name: 'Chìa khóa Skin',
    subtitle: 'Vật Phẩm · Hòm CS:GO',
    description: 'Dùng để mở rương Skin Holyy, sưu tầm ngoại hình hồ ly độc đáo để làm Avatar cá nhân.',
    sourceLabel: 'Vòng quay / Mê cung',
    qty: skinKeys.value,
    rarity: 'RARE',
  },
  {
    key: 'resource-luck-potion',
    kind: 'luck_potion',
    iconKind: 'luck_potion',
    name: 'Thuốc May Mắn',
    subtitle: 'Vật Phẩm · Tăng tỉ lệ',
    description:
      luckBuffRemainingSec.value > 0
        ? `Còn ${formatCountdown(luckBuffRemainingSec.value)} · ${luckEffect}`
        : `Hiệu lực 15 phút. ${luckEffect}`,
    sourceLabel: 'Vòng quay',
    qty: luckPotions.value,
    rarity: 'MYTHIC',
  },
])

function toRarityTier(rarity: FishRarity): RarityTier {
  if (rarity === 'MYTHIC' || rarity === 'SUPER_RARE' || rarity === 'RARE' || rarity === 'COMMON') {
    return rarity
  }
  return 'TRASH'
}

const creatureItems = computed<UnifiedBagItem[]>(() =>
  basketEntries.value
    .filter((entry) => getFishArtSpec(entry.item.code).category === 'creature')
    .map((entry) => ({
      key: entry.key,
      kind: 'fish',
      name: `${entry.isShiny ? 'Shiny ' : ''}${entry.item.nameVi}`,
      subtitle: `Sinh Vật · ${entry.item.rarityLabel}${entry.isShiny ? ' · Shiny ×3' : ''}`,
      description: entry.item.loreVi || 'Sinh vật câu được từ vùng nước Holyy.',
      sourceLabel: entry.item.zoneNameVi || 'Câu cá',
      qty: entry.qty,
      rarity: toRarityTier(entry.item.rarity),
      isShiny: entry.isShiny,
      fishItem: entry.item,
      unitPrice: entry.unitPrice,
      zoneName: entry.item.zoneNameVi,
    })),
)

const decorItems = computed<UnifiedBagItem[]>(() =>
  basketEntries.value
    .filter((entry) => getFishArtSpec(entry.item.code).category === 'item')
    .map((entry) => ({
      key: entry.key,
      kind: 'fish',
      name: `${entry.isShiny ? 'Shiny ' : ''}${entry.item.nameVi}`,
      subtitle: `Trang Trí · ${entry.item.rarityLabel}${entry.isShiny ? ' · Shiny ×3' : ''}`,
      description: entry.item.loreVi || 'Vật phẩm câu được, có thể đặt trang trí trong bể cá hoặc bán tại cửa hàng.',
      sourceLabel: entry.item.zoneNameVi || 'Câu cá',
      qty: entry.qty,
      rarity: toRarityTier(entry.item.rarity),
      isShiny: entry.isShiny,
      fishItem: entry.item,
      unitPrice: entry.unitPrice,
      zoneName: entry.item.zoneNameVi,
    })),
)

const allItems = computed<UnifiedBagItem[]>(() => [
  ...resourceItems.value,
  ...creatureItems.value,
  ...decorItems.value,
])

const visibleItems = computed<UnifiedBagItem[]>(() => {
  switch (activeTab.value) {
    case 'items':
      return resourceItems.value
    case 'creatures':
      return creatureItems.value
    case 'decor':
      return decorItems.value
    default:
      return allItems.value
  }
})

const selectedItem = computed<UnifiedBagItem | null>(() => {
  if (!selectedItemKey.value) return null
  return allItems.value.find((it) => it.key === selectedItemKey.value) ?? null
})

function tileClasses(rarity: RarityTier, isShiny = false) {
  if (isShiny) {
    return 'bg-gradient-to-br from-[#6A355C] via-[#7A4F3A] to-[#3B5570] border-[#F2CB6B] ring-1 ring-[#F9E39D]/70'
  }
  switch (rarity) {
    case 'MYTHIC':
      return 'bg-gradient-to-br from-[#8E3C42] to-[#6B272D] border-[#DEC16D]'
    case 'SUPER_RARE':
      return 'bg-gradient-to-br from-[#9C6C33] to-[#6E491F] border-[#E8CC79]'
    case 'RARE':
      return 'bg-gradient-to-br from-[#5C4E7A] to-[#42385B] border-[#B4A3D4]'
    case 'COMMON':
      return 'bg-gradient-to-br from-[#4D726B] to-[#36524D] border-[#96BDB4]'
    default:
      return 'bg-gradient-to-br from-[#6C6A64] to-[#51504B] border-[#B5B0A4]'
  }
}

function formatCountdown(totalSec: number): string {
  const safe = Math.max(0, Math.floor(totalSec))
  const m = Math.floor(safe / 60)
  const s = safe % 60
  return `${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}`
}

function showToast(msg: string, type: 'success' | 'error' = 'success') {
  toastMessage.value = msg
  toastType.value = type
  if (toastTimer) window.clearTimeout(toastTimer)
  toastTimer = window.setTimeout(() => {
    toastMessage.value = null
  }, 3800)
}

async function loadBagData() {
  loading.value = true
  try {
    const [, profRes, fishRes] = await Promise.all([
      economyStore.loadSummary(),
      socialApi.getOwnProfile(),
      minigameApi.getFishingState(),
    ])
    profile.value = profRes
    fishingState.value = fishRes
    luckBuffRemainingSec.value = Math.max(0, fishRes.luckBuffRemainingSeconds ?? 0)
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không tải được dữ liệu Túi đồ.', 'error')
  } finally {
    loading.value = false
  }
}

onMounted(async () => {
  buffTicker = window.setInterval(() => {
    if (luckBuffRemainingSec.value > 0) {
      luckBuffRemainingSec.value = Math.max(0, luckBuffRemainingSec.value - 1)
    }
  }, 1000)
  await loadBagData()
})

onBeforeUnmount(() => {
  if (buffTicker) window.clearInterval(buffTicker)
  if (toastTimer) window.clearTimeout(toastTimer)
})

async function handleBuyOneBait(premium: boolean) {
  const price = premium ? premiumPrice.value : baitPrice.value
  if (!price || busy.value || coins.value < price) return
  busy.value = true
  try {
    const res = await minigameApi.buyBait(1, premium)
    showCoinChange(-res.totalCost)
    await loadBagData()
    showToast(`Đã mua +1 Mồi câu ${premium ? 'xịn' : 'thường'} (-${res.totalCost} Xu)!`, 'success')
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không đủ Xu để mua mồi.', 'error')
  } finally {
    busy.value = false
  }
}

async function toggleChalkboard() {
  if (busy.value) return
  busy.value = true
  try {
    const next = await economyApi.setChalkboard(!economyStore.summary?.chalkboardActive)
    economyStore.applySummary(next)
  } catch (err) {
    showToast(err instanceof Error ? err.message : 'Không thể đổi chủ đề.', 'error')
  } finally {
    busy.value = false
  }
}

async function handleUseLuckPotion() {
  if (busy.value || luckPotions.value < 1) return
  busy.value = true
  try {
    const res = await minigameApi.useLuckPotion()
    luckBuffRemainingSec.value = Math.max(0, res.luckBuffRemainingSeconds)
    economyStore.applyLuckBuff(res.luckPotions, res.luckBuffExpiresAt, res.luckBuffRemainingSeconds)
    await loadBagData()
    showToast('Đã dùng Thuốc May Mắn (15 phút). ' + luckEffect, 'success')
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không thể sử dụng Thuốc may mắn.', 'error')
  } finally {
    busy.value = false
  }
}

async function handleUpgradeAquarium() {
  if (busy.value) return
  busy.value = true
  try {
    profile.value = await socialApi.upgradeAquarium()
    await Promise.all([economyStore.loadSummary(), auth.refreshProfile()])
    showToast(`Nâng cấp bể cá thành công (${profile.value.aquarium.tierLabel})!`, 'success')
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không thể nâng cấp bể cá.', 'error')
  } finally {
    busy.value = false
  }
}

async function handlePlaceInAquarium(payload: {
  slotType: 'CREATURE' | 'ITEM'
  slotIndex: number
  fishCode: string | null
  shiny?: boolean
  posX?: number
  posY?: number
}) {
  if (busy.value) return
  busy.value = true
  try {
    profile.value = await socialApi.placeInAquarium(
      payload.slotType,
      payload.slotIndex,
      payload.fishCode,
      Boolean(payload.shiny),
      payload.posX,
      payload.posY,
    )
    showToast(
      payload.fishCode ? 'Đã cập nhật bể cá động của bạn!' : 'Đã tháo khỏi bể cá.',
      'success',
    )
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không thể chỉnh sửa bể cá.', 'error')
  } finally {
    busy.value = false
  }
}

async function handleMoveAquariumItem(payload: {
  slotIndex: number
  posX: number
  posY: number
}) {
  if (busy.value) return
  try {
    profile.value = await socialApi.moveAquariumItem(payload.slotIndex, payload.posX, payload.posY)
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không thể lưu vị trí vật phẩm.', 'error')
  }
}

async function handleSellFish(item: FishItem, qty: number, isShiny = false) {
  if (busy.value) return
  busy.value = true
  try {
    const res = await minigameApi.sellFish({ fishCode: item.code, quantity: qty, shiny: isShiny })
    showCoinChange(res.coinsEarned)
    await loadBagData()
    if (!allItems.value.some((it) => it.key === selectedItemKey.value)) {
      selectedItemKey.value = null
    }
    showToast(
      `Đã bán ${res.soldCount}x ${isShiny ? 'Shiny ' : ''}${item.nameVi} (+${res.coinsEarned} Xu)!`,
      'success',
    )
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không thể bán cá.', 'error')
  } finally {
    busy.value = false
  }
}

async function handleSelectedSale(result: SellFishResult) {
  showCoinChange(result.coinsEarned)
  await loadBagData()
  if (!allItems.value.some(it => it.key === selectedItemKey.value)) selectedItemKey.value = null
  showToast(`Đã bán con đã chọn (+${result.coinsEarned} Xu)!`, 'success')
}

async function handleSellAllFish() {
  if (busy.value || totalBasketCount.value === 0) return
  busy.value = true
  try {
    const res = await minigameApi.sellFish({ sellAll: true })
    showCoinChange(res.coinsEarned)
    selectedItemKey.value = null
    await loadBagData()
    showToast(`Đã bán toàn bộ ${res.soldCount} chiến lợi phẩm (+${res.coinsEarned} Xu)!`, 'success')
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không thể bán giỏ cá.', 'error')
  } finally {
    busy.value = false
  }
}

async function handleSpun(res: SkinSpinResponse) {
  await Promise.all([loadBagData(), auth.refreshProfile()])
  showToast(
    res.isNew
      ? `Chúc mừng! Bạn mở khóa Skin ${res.wonSkin.nameVi}!`
      : `Nhận ${res.wonSkin.nameVi} (trùng +${res.duplicateBonusCoins} Xu)!`,
    'success',
  )
}

async function handleEquippedFromModal() {
  await Promise.all([loadBagData(), auth.refreshProfile()])
  showRoulette.value = false
  showToast('Đã trang bị Skin mới làm Avatar!', 'success')
}

const sidebarTabs = computed(() => [
  { key: 'all' as BagCategoryTab, label: 'Toàn Bộ', icon: Package, badge: allItems.value.length },
  { key: 'items' as BagCategoryTab, label: 'Vật Phẩm', icon: KeyRound, badge: resourceItems.value.length },
  { key: 'creatures' as BagCategoryTab, label: 'Sinh Vật', icon: Fish, badge: creatureItems.value.length },
  { key: 'decor' as BagCategoryTab, label: 'Trang Trí', icon: Sparkles, badge: decorItems.value.length },
  { key: 'aquarium' as BagCategoryTab, label: 'Bể Cá', icon: Compass, badge: null },
])
</script>

<template>
  <div class="no-snow-cap mx-auto max-w-4xl pb-12">
    <!-- Toast -->
    <Transition name="holyy-fade">
      <div
        v-if="toastMessage"
        class="no-snow-cap holyy-toast rounded-2xl px-4 py-3 text-xs font-extrabold text-white shadow-xl"
        :class="toastType === 'success' ? 'bg-emerald-700' : 'bg-rose-700'"
      >
        <RewardText :text="toastMessage" />
      </div>
    </Transition>

    <!-- Framed Parchment Inventory Window (Inspired by Reference Screenshots) -->
    <div class="overflow-hidden rounded-[22px] border-2 border-[#C2AA80] bg-[#F5ECDB] shadow-[0_12px_36px_rgba(74,52,28,0.16)] dark:border-[#6B5A40] dark:bg-[#221D18]">
      <!-- Top Title Scroll Ribbon -->
      <header class="relative flex items-center justify-between border-b-2 border-[#C7AF86] bg-gradient-to-b from-[#9B7A4B] via-[#896A3F] to-[#745732] px-4 py-3 sm:px-6 text-[#FFF6E5]">
        <div class="flex items-center gap-2 text-xs font-bold">
          <span class="inline-flex items-center gap-1.5 rounded-full bg-black/20 px-3 py-1 border border-[#E5CE9E]/35">
            <RewardIcon />
            <span>{{ coins.toLocaleString('vi-VN') }}</span>
          </span>
          <span
            v-if="luckBuffRemainingSec > 0"
            class="hidden sm:inline-flex items-center gap-1 rounded-full bg-emerald-700/80 px-2.5 py-1 text-[11px] font-bold text-white"
          >
            <FlaskConical class="h-3 w-3" /> MM · {{ formatCountdown(luckBuffRemainingSec) }}
          </span>
        </div>

        <div class="absolute left-1/2 -translate-x-1/2 hidden sm:flex items-center gap-2">
          <span class="h-[1px] w-7 bg-[#E6D1A5]/60" />
          <span class="rounded-full border border-[#E6D1A5]/65 bg-[#F5ECDB] px-7 py-0.5 text-sm font-black tracking-wide text-[#5B4223] shadow-inner">
            Túi Đồ
          </span>
          <span class="h-[1px] w-7 bg-[#E6D1A5]/60" />
        </div>
        <span class="sm:hidden text-sm font-black tracking-wide">Túi Đồ</span>

        <div class="w-12" />
      </header>

      <CitrusSpin v-if="loading" page />

      <!-- Main Body: Left Vertical Category Tabs + Right Square Grid / Aquarium -->
      <div v-else class="flex flex-col sm:flex-row min-h-[520px]">
        <!-- Left Vertical Sidebar Tabs -->
        <nav
          class="flex sm:flex-col gap-1.5 p-2.5 sm:p-3 sm:w-[116px] shrink-0 overflow-x-auto sm:overflow-visible border-b sm:border-b-0 sm:border-r border-[#D6C3A1] dark:border-[#493E30] bg-[#ECE0C9] dark:bg-[#1B1713]"
        >
          <button
            v-for="tab in sidebarTabs"
            :key="tab.key"
            type="button"
            @click="activeTab = tab.key"
            class="relative flex sm:flex-col items-center justify-center gap-1 rounded-xl border-2 px-3 py-2 sm:py-3 text-center transition-all cursor-pointer shrink-0"
            :class="
              activeTab === tab.key
                ? 'border-[#C49E52] bg-gradient-to-b from-[#FAF0CE] to-[#EAD7A2] text-[#4C3418] shadow-xs'
                : 'border-[#7E6342]/45 bg-gradient-to-b from-[#8A6D4A] to-[#6E5436] text-[#F2E5CE] hover:brightness-105'
            "
          >
            <component :is="tab.icon" class="h-4 w-4 shrink-0" />
            <span class="text-[11px] font-extrabold leading-tight whitespace-nowrap sm:whitespace-normal">
              {{ tab.label }}
            </span>
            <span
              v-if="tab.key === 'items' && luckBuffRemainingSec > 0"
              class="absolute -top-1 -right-1 h-2.5 w-2.5 rounded-full bg-emerald-500 ring-2 ring-[#ECE0C9]"
            />
          </button>
        </nav>

        <!-- Right Content Area -->
        <main class="flex-1 p-3.5 sm:p-5 flex flex-col justify-between gap-4">
          <!-- AQUARIUM TAB -->
          <div v-if="activeTab === 'aquarium'" class="space-y-4">
            <AquariumTank
              v-if="profile"
              :aquarium="profile.aquarium"
              :catch-options="profile.catchOptions"
              :is-self="true"
              :coins="coins"
              :busy="busy"
              @upgrade="handleUpgradeAquarium"
              @place="handlePlaceInAquarium"
              @move-item="handleMoveAquariumItem"
            />
          </div>

          <!-- SQUARE ITEM GRID TABS -->
          <template v-else>
            <div>
              <div
                v-if="visibleItems.length === 0"
                class="flex flex-col items-center justify-center rounded-2xl border border-dashed border-[#CBB58E] bg-[#EFE5D1]/60 py-16 px-4 text-center dark:border-[#4E4234] dark:bg-white/5"
              >
                <p class="text-sm font-bold text-[#7B6445] dark:text-[#CBBBA0]">
                  Mục này hiện chưa có vật phẩm nào.
                </p>
                <RouterLink
                  to="/games/fishing"
                  class="mt-3 rounded-full bg-[#8A6D4A] px-4 py-1.5 text-xs font-bold text-[#FFF6E5] hover:brightness-110 transition"
                >
                  Đi câu cá ngay
                </RouterLink>
              </div>

              <!-- Reference-Style Square Rarity Grid (Artwork + Bottom-Right Qty only) -->
              <div
                v-else
                class="grid grid-cols-4 sm:grid-cols-5 md:grid-cols-6 gap-2.5 sm:gap-3"
              >
                <div v-for="item in visibleItems" :key="item.key" class="min-w-0">
                  <button
                    type="button"
                    @click="selectedItemKey = item.key"
                    :title="item.name"
                    class="group relative aspect-square w-full rounded-xl border-2 p-1.5 flex items-center justify-center shadow-inner transition-transform hover:scale-[1.04] active:scale-[0.98] cursor-pointer overflow-hidden"
                    :class="[
                      tileClasses(item.rarity, item.isShiny),
                      selectedItemKey === item.key ? 'ring-2 ring-[#F7DC88] ring-offset-1 ring-offset-[#F5ECDB]' : '',
                    ]"
                  >
                  <!-- Subtle inner diagonal gloss -->
                  <span class="pointer-events-none absolute inset-0 bg-gradient-to-br from-white/15 via-transparent to-black/20" />

                  <!-- Shiny tiny corner marker -->
                  <span
                    v-if="item.isShiny"
                    class="absolute top-1 left-1 z-10 h-2 w-2 rounded-full bg-[#FCE38A] shadow-[0_0_6px_#FCE38A]"
                  />

                  <!-- Artwork -->
                  <FishArtwork
                    v-if="item.kind === 'fish' && item.fishItem"
                    :code="item.fishItem.code"
                    :shiny="Boolean(item.isShiny)"
                    :size="64"
                    class="relative z-10 w-[82%] h-[82%] drop-shadow-sm group-hover:scale-105 transition-transform"
                  />

                  <!-- Silver Hook + Coiled Pink Earthworm (Mồi thường) -->
                  <img v-else-if="item.kind === 'chalkboard'" :src="boardIcon" alt="Bảng phấn" class="relative z-10 w-[84%]" />
                  <svg v-else-if="item.iconKind === 'bait'" viewBox="0 0 64 64" class="relative z-10 w-[76%] h-[76%]" fill="none">
                    <!-- Silver steel hook -->
                    <circle cx="43" cy="14" r="5" stroke="#CBD5E1" stroke-width="3.6" />
                    <path d="M40 18 L38 38 C38 47 26 49 22 41 C19 35 21 26 26 21 L29 29 C26 32 26 37 28 40" stroke="#94A3B8" stroke-width="5.2" stroke-linecap="round" stroke-linejoin="round" />
                    <path d="M40 18 L38 38 C38 47 26 49 22 41 C19 35 21 26 26 21" stroke="#E2E8F0" stroke-width="2.2" stroke-linecap="round" />
                    <path d="M26 20 L22 28 L29 28 Z" fill="#CBD5E1" />
                    <!-- Coiled segmented pink earthworm -->
                    <path d="M12 46 C16 44 17 34 22 33 C27 32 23 48 30 49 C36 50 37 36 42 36 C45 36 46 42 48 45" stroke="#D97A73" stroke-width="6.5" stroke-linecap="round" stroke-linejoin="round" />
                    <path d="M12 46 C16 44 17 34 22 33 C27 32 23 48 30 49 C36 50 37 36 42 36 C45 36 46 42 48 45" stroke="#F6B4AE" stroke-width="3.6" stroke-linecap="round" stroke-linejoin="round" />
                    <path d="M18 39 L20 36 M25 41 L27 44 M34 45 L36 42 M40 37 L42 39" stroke="#C9645D" stroke-width="1.4" stroke-linecap="round" opacity="0.65" />
                  </svg>

                  <!-- Gold-Plated Hook + Golden Shimmer Worm (Mồi câu xịn) -->
                  <svg v-else-if="item.iconKind === 'premium_bait'" viewBox="0 0 64 64" class="relative z-10 w-[76%] h-[76%]" fill="none">
                    <!-- Subtle golden halo -->
                    <circle cx="32" cy="34" r="22" fill="#F6D365" opacity="0.22" />
                    <!-- Gold-plated hook -->
                    <circle cx="43" cy="14" r="5" stroke="#FDE68A" stroke-width="3.8" />
                    <path d="M40 18 L38 38 C38 47 26 49 22 41 C19 35 21 26 26 21 L29 29 C26 32 26 37 28 40" stroke="#B7791F" stroke-width="5.6" stroke-linecap="round" stroke-linejoin="round" />
                    <path d="M40 18 L38 38 C38 47 26 49 22 41 C19 35 21 26 26 21" stroke="#FBE082" stroke-width="2.6" stroke-linecap="round" />
                    <path d="M26 20 L22 28 L29 28 Z" fill="#FCE694" />
                    <!-- Coiled segmented golden-plated earthworm -->
                    <path d="M12 46 C16 44 17 34 22 33 C27 32 23 48 30 49 C36 50 37 36 42 36 C45 36 46 42 48 45" stroke="#B4761E" stroke-width="6.6" stroke-linecap="round" stroke-linejoin="round" />
                    <path d="M12 46 C16 44 17 34 22 33 C27 32 23 48 30 49 C36 50 37 36 42 36 C45 36 46 42 48 45" stroke="#F6CF65" stroke-width="3.8" stroke-linecap="round" stroke-linejoin="round" />
                    <path d="M18 39 L20 36 M25 41 L27 44 M34 45 L36 42 M40 37 L42 39" stroke="#9C5F12" stroke-width="1.4" stroke-linecap="round" opacity="0.6" />
                    <!-- Tiny golden sparkle -->
                    <path d="M16 17 L17.5 21 L21.5 22.5 L17.5 24 L16 28 L14.5 24 L10.5 22.5 L14.5 21 Z" fill="#FFF4B8" />
                  </svg>

                  <svg v-else-if="item.iconKind === 'skin_key'" viewBox="0 0 64 64" class="relative z-10 w-[68%] h-[68%]" fill="none">
                    <circle cx="22" cy="34" r="11" stroke="#F5D57A" stroke-width="5.5" />
                    <path d="M33 34 L54 34 M46 34 L46 43 M53 34 L53 41" stroke="#F5D57A" stroke-width="5" stroke-linecap="round" />
                    <circle cx="22" cy="34" r="3.2" fill="#FFF5D1" />
                  </svg>

                  <svg v-else-if="item.iconKind === 'luck_potion'" viewBox="0 0 64 64" class="relative z-10 w-[68%] h-[68%]" fill="none">
                    <rect x="26" y="10" width="12" height="8" rx="2.5" fill="#E6D2A8" />
                    <path d="M27 18 L37 18 L48 44 C50 49 46 54 40 54 L24 54 C18 54 14 49 16 44 Z" fill="#6FD1B8" />
                    <path d="M19 41 L45 41 L48 44 C50 49 46 54 40 54 L24 54 C18 54 14 49 16 44 Z" fill="#A5F0DC" opacity="0.7" />
                    <circle cx="28" cy="46" r="2.5" fill="#FFFFFF" opacity="0.85" />
                    <circle cx="36" cy="39" r="2" fill="#FFFFFF" opacity="0.7" />
                  </svg>

                  <!-- Bottom-right Quantity Badge -->
                  <span
                    class="absolute bottom-0.5 right-1.5 z-10 text-xs font-black tracking-tight text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.85)]"
                  >
                    {{ item.kind === 'chalkboard' && economyStore.summary?.chalkboardActive ? '✓' : item.qty }}
                  </span>
                  </button>
                </div>
              </div>
            </div>

            <!-- Subtle Bottom Bar -->
            <div class="flex flex-wrap items-center justify-between gap-2 border-t border-[#D9C7A8] dark:border-[#493E30] pt-3 text-xs text-[#6B5438] dark:text-[#CBBBA0]">
              <span>
                Đang hiển thị <strong>{{ visibleItems.length }}</strong> ô vật phẩm · Bấm vào ô để xem chi tiết
              </span>
            </div>
          </template>
        </main>
      </div>
    </div>

    <!-- Item Detail Popup Modal (Reference Image 3 Style) -->
    <Transition name="holyy-fade">
      <div
        v-if="selectedItem"
        class="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4 backdrop-blur-[1px]"
        @click.self="selectedItemKey = null"
      >
        <div class="w-full max-w-md overflow-hidden rounded-2xl border-2 border-[#C8AE7D] bg-[#F6EEDD] shadow-2xl dark:border-[#6B5A40] dark:bg-[#241F1A]">
          <!-- Warm Gold/Ochre Header Band -->
          <div class="relative flex items-center gap-3.5 bg-gradient-to-b from-[#9B7A4B] to-[#806238] px-4 py-4 text-[#FFF6E5]">
            <button
              type="button"
              @click="selectedItemKey = null"
              class="absolute top-2.5 right-2.5 flex h-7 w-7 items-center justify-center rounded-full bg-black/20 text-[#FFF6E5] hover:bg-black/35 transition cursor-pointer"
              aria-label="Đóng"
            >
              <X class="h-4 w-4" />
            </button>

            <!-- Item Thumbnail -->
            <div
              class="relative flex h-[74px] w-[74px] shrink-0 items-center justify-center rounded-xl border-2 shadow-inner"
              :class="tileClasses(selectedItem.rarity, selectedItem.isShiny)"
            >
              <FishArtwork
                v-if="selectedItem.kind === 'fish' && selectedItem.fishItem"
                :code="selectedItem.fishItem.code"
                :shiny="Boolean(selectedItem.isShiny)"
                :size="60"
              />
              <img v-else-if="selectedItem.kind === 'chalkboard'" :src="boardIcon" alt="Bảng phấn" class="w-16" />
              <svg v-else-if="selectedItem.iconKind === 'bait'" viewBox="0 0 64 64" class="w-14 h-14" fill="none">
                <circle cx="43" cy="14" r="5" stroke="#CBD5E1" stroke-width="3.6" />
                <path d="M40 18 L38 38 C38 47 26 49 22 41 C19 35 21 26 26 21 L29 29 C26 32 26 37 28 40" stroke="#94A3B8" stroke-width="5.2" stroke-linecap="round" stroke-linejoin="round" />
                <path d="M40 18 L38 38 C38 47 26 49 22 41 C19 35 21 26 26 21" stroke="#E2E8F0" stroke-width="2.2" stroke-linecap="round" />
                <path d="M26 20 L22 28 L29 28 Z" fill="#CBD5E1" />
                <path d="M12 46 C16 44 17 34 22 33 C27 32 23 48 30 49 C36 50 37 36 42 36 C45 36 46 42 48 45" stroke="#D97A73" stroke-width="6.5" stroke-linecap="round" stroke-linejoin="round" />
                <path d="M12 46 C16 44 17 34 22 33 C27 32 23 48 30 49 C36 50 37 36 42 36 C45 36 46 42 48 45" stroke="#F6B4AE" stroke-width="3.6" stroke-linecap="round" stroke-linejoin="round" />
                <path d="M18 39 L20 36 M25 41 L27 44 M34 45 L36 42 M40 37 L42 39" stroke="#C9645D" stroke-width="1.4" stroke-linecap="round" opacity="0.65" />
              </svg>
              <svg v-else-if="selectedItem.iconKind === 'premium_bait'" viewBox="0 0 64 64" class="w-14 h-14" fill="none">
                <circle cx="32" cy="34" r="22" fill="#F6D365" opacity="0.24" />
                <circle cx="43" cy="14" r="5" stroke="#FDE68A" stroke-width="3.8" />
                <path d="M40 18 L38 38 C38 47 26 49 22 41 C19 35 21 26 26 21 L29 29 C26 32 26 37 28 40" stroke="#B7791F" stroke-width="5.6" stroke-linecap="round" stroke-linejoin="round" />
                <path d="M40 18 L38 38 C38 47 26 49 22 41 C19 35 21 26 26 21" stroke="#FBE082" stroke-width="2.6" stroke-linecap="round" />
                <path d="M26 20 L22 28 L29 28 Z" fill="#FCE694" />
                <path d="M12 46 C16 44 17 34 22 33 C27 32 23 48 30 49 C36 50 37 36 42 36 C45 36 46 42 48 45" stroke="#B4761E" stroke-width="6.6" stroke-linecap="round" stroke-linejoin="round" />
                <path d="M12 46 C16 44 17 34 22 33 C27 32 23 48 30 49 C36 50 37 36 42 36 C45 36 46 42 48 45" stroke="#F6CF65" stroke-width="3.8" stroke-linecap="round" stroke-linejoin="round" />
                <path d="M18 39 L20 36 M25 41 L27 44 M34 45 L36 42 M40 37 L42 39" stroke="#9C5F12" stroke-width="1.4" stroke-linecap="round" opacity="0.6" />
                <path d="M16 17 L17.5 21 L21.5 22.5 L17.5 24 L16 28 L14.5 24 L10.5 22.5 L14.5 21 Z" fill="#FFF4B8" />
              </svg>
              <svg v-else-if="selectedItem.iconKind === 'skin_key'" viewBox="0 0 64 64" class="w-12 h-12" fill="none">
                <circle cx="22" cy="34" r="11" stroke="#F5D57A" stroke-width="5.5" />
                <path d="M33 34 L54 34 M46 34 L46 43 M53 34 L53 41" stroke="#F5D57A" stroke-width="5" stroke-linecap="round" />
              </svg>
              <svg v-else-if="selectedItem.iconKind === 'luck_potion'" viewBox="0 0 64 64" class="w-12 h-12" fill="none">
                <rect x="26" y="10" width="12" height="8" rx="2.5" fill="#E6D2A8" />
                <path d="M27 18 L37 18 L48 44 C50 49 46 54 40 54 L24 54 C18 54 14 49 16 44 Z" fill="#6FD1B8" />
              </svg>
              <span class="absolute bottom-0.5 right-1.5 text-xs font-black text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.85)]">
                {{ selectedItem.qty }}
              </span>
            </div>

            <div class="min-w-0 pr-6">
              <h3 class="text-lg font-black leading-snug tracking-tight">
                <template v-if="selectedItem.kind === 'bait'">Thường</template>
                <template v-else-if="selectedItem.kind === 'premium_bait'">Xịn</template>
                <template v-else>{{ selectedItem.name }}</template>
              </h3>
              <p class="mt-0.5 text-xs font-semibold text-[#F1DFBA]">
                {{ selectedItem.subtitle }}
              </p>
              <div class="mt-2 inline-flex items-center gap-1 rounded-full bg-black/20 px-2.5 py-0.5 text-[10px] font-bold text-[#FCECC6]">
                <span>Nguồn: {{ selectedItem.sourceLabel }}</span>
              </div>
            </div>
          </div>

          <!-- Cream Detail Body -->
          <div class="space-y-4 p-5 text-[#4A3620] dark:text-[#EADCC4]">
            <div>
              <div class="border-b border-[#D8C5A3] dark:border-[#4E4234] pb-1.5 text-xs font-black uppercase tracking-wider text-[#7A613E] dark:text-[#D1B88E]">
                Chi tiết vật phẩm
              </div>
              <p class="mt-2.5 text-sm leading-relaxed">
                {{ selectedItem.description }}
              </p>
            </div>

            <!-- Compact Stats Line -->
            <div class="flex flex-wrap gap-2 text-xs font-bold">
              <span v-if="selectedItem.kind === 'chalkboard'" role="status"
                class="rounded-lg bg-[#155643] text-white px-2.5 py-1">
                {{ economyStore.summary?.chalkboardActive ? '✓ Đang dùng' : 'Chưa kích hoạt' }}
              </span>
              <span v-else class="rounded-lg bg-[#EAE0CB] dark:bg-white/10 px-2.5 py-1">
                Số lượng: {{ selectedItem.qty }}
              </span>
              <span
                v-if="selectedItem.kind === 'fish' && selectedItem.unitPrice"
                class="rounded-lg bg-[#F1E2BD] dark:bg-amber-900/35 px-2.5 py-1 text-[#7D5717] dark:text-amber-200"
              >
                Giá bán: {{ selectedItem.unitPrice.toLocaleString('vi-VN') }} <RewardIcon />
              </span>
              <span
                v-if="selectedItem.kind === 'bait' || selectedItem.kind === 'premium_bait'"
                class="rounded-lg bg-[#F1E2BD] dark:bg-amber-900/35 px-2.5 py-1 text-[#7D5717] dark:text-amber-200"
              >
                Giá mua: {{ selectedItem.unitPrice }} <RewardIcon /> / <RewardIcon :kind="selectedItem.kind === 'premium_bait' ? 'premium' : 'bait'" />
              </span>
            </div>

            <!-- Contextual Actions -->
            <div class="flex flex-wrap items-center justify-end gap-2 pt-1">
              <template v-if="selectedItem.kind === 'bait' || selectedItem.kind === 'premium_bait'">
                <button
                  type="button"
                  :disabled="busy || !selectedItem.unitPrice || coins < selectedItem.unitPrice"
                  @click="handleBuyOneBait(selectedItem.kind === 'premium_bait')"
                  class="rounded-xl bg-[#B48A3B] px-4 py-2 text-xs font-black text-[#FFF9EC] hover:brightness-110 transition cursor-pointer disabled:opacity-50"
                >
                  + Mua 1 ({{ selectedItem.unitPrice }} <RewardIcon />)
                </button>
                <RouterLink
                  to="/games/fishing"
                  class="rounded-xl border border-[#BFA579] bg-[#E9DEC8] px-4 py-2 text-xs font-black text-[#4F3920] hover:bg-[#DFD2B8] transition"
                >
                  Đi câu cá
                </RouterLink>
              </template>

              <template v-else-if="selectedItem.kind === 'skin_key'">
                <button
                  type="button"
                  @click="selectedItemKey = null; showRoulette = true"
                  class="rounded-xl bg-[#8A6D4A] px-4 py-2 text-xs font-black text-[#FFF6E5] hover:brightness-110 transition cursor-pointer"
                >
                  Quay Skin ngay
                </button>
              </template>

              <button v-else-if="selectedItem.kind === 'chalkboard'" type="button"
                :disabled="busy" :aria-pressed="economyStore.summary?.chalkboardActive"
                class="w-full rounded-xl bg-[#155643] px-4 py-3 text-sm font-black text-white hover:brightness-110 cursor-pointer disabled:opacity-60"
                @click="toggleChalkboard">
                {{ economyStore.summary?.chalkboardActive ? 'Tắt Bảng phấn' : 'Kích hoạt Bảng phấn' }}
              </button>

              <template v-else-if="selectedItem.kind === 'luck_potion'">
                <button
                  v-if="luckPotions > 0"
                  type="button"
                  :disabled="busy"
                  @click="handleUseLuckPotion"
                  class="rounded-xl bg-emerald-700 px-4 py-2 text-xs font-black text-white hover:brightness-110 transition cursor-pointer disabled:opacity-50"
                >
                  Dùng ngay (15 phút)
                </button>
                <RouterLink
                  v-else
                  to="/arcade"
                  class="rounded-xl bg-[#8A6D4A] px-4 py-2 text-xs font-black text-[#FFF6E5] hover:brightness-110 transition"
                >
                  Quay Vòng Quay
                </RouterLink>
              </template>

            </div>
          </div>
        </div>
      </div>
    </Transition>

    <FishSalePicker v-if="saleTarget" :open="true" :code="saleTarget.code" :name="saleTarget.name"
      :shiny="saleTarget.shiny" :price="saleTarget.price" @close="saleTarget = null" @sold="handleSelectedSale" />

    <SkinRouletteModal
      v-if="profile"
      :open="showRoulette"
      :skin-keys="skinKeys"
      :skins-catalog="profile.skins"
      @close="showRoulette = false"
      @spun="handleSpun"
      @equipped="handleEquippedFromModal"
    />
  </div>
</template>
