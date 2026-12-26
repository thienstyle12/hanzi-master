<script setup lang="ts">
import { fallbackSkin, skinImage } from '../data/skinImages'
import CitrusSpin from '../components/CitrusSpin.vue'
import { computed, onMounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import {
  Camera,
  Check,
  Coins,
  Fish,
  Flame,
  Pencil,
  Sparkles,
  X,
} from 'lucide-vue-next'
import AquariumTank from '../components/AquariumTank.vue'
import SkinRouletteModal from '../components/SkinRouletteModal.vue'
import UserAvatar from '../components/UserAvatar.vue'
import {
  socialApi,
  type SkinItem,
  type SkinRarity,
  type SkinSpinResponse,
  type SocialProfileResponse,
} from '../api/social'
import { useAuthStore } from '../stores/auth'
import { useEconomyStore } from '../stores/economy'

const route = useRoute()
const router = useRouter()
const auth = useAuthStore()
const economyStore = useEconomyStore()

const activeTab = ref<'aquarium' | 'skins'>('aquarium')
const profile = ref<SocialProfileResponse | null>(null)
const loading = ref(true)
const busy = ref(false)
const showRoulette = ref(false)
const showAvatarPicker = ref(false)
const editingName = ref(false)
const draftName = ref('')
const savingName = ref(false)
const toastMessage = ref<string | null>(null)
const toastType = ref<'success' | 'error'>('success')

const viewedUserId = computed(() => {
  const raw = route.query.userId
  if (!raw) return null
  const num = Number(raw)
  return Number.isFinite(num) && num > 0 ? num : null
})

const ownedSkins = computed(() => (profile.value?.skins ?? []).filter((s) => s.owned))

function showToast(msg: string, type: 'success' | 'error' = 'success') {
  toastMessage.value = msg
  toastType.value = type
  window.setTimeout(() => {
    if (toastMessage.value === msg) toastMessage.value = null
  }, 3800)
}

function rarityBorderColor(rarity: SkinRarity | string): string {
  switch (rarity) {
    case 'S':
      return '#EF4444'
    case 'A':
      return '#A855F7'
    case 'B':
      return '#3B82F6'
    case 'C':
      return '#22C55E'
    default:
      return '#CBD5E1'
  }
}

async function loadData() {
  loading.value = true
  try {
    if (viewedUserId.value) {
      activeTab.value = 'aquarium'
      profile.value = await socialApi.getPublicProfile(viewedUserId.value)
    } else {
      profile.value = await socialApi.getOwnProfile()
      if (route.query.tab === 'skins') activeTab.value = 'skins'
      if (route.query.openWheel === '1') {
        showRoulette.value = true
      }
    }
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không tải được dữ liệu hồ sơ.', 'error')
  } finally {
    loading.value = false
  }
}

onMounted(loadData)
watch(() => route.query.userId, loadData)

function startRename() {
  if (!profile.value?.isSelf) return
  draftName.value = profile.value.user.displayName
  editingName.value = true
}

function cancelRename() {
  editingName.value = false
}

async function submitRename() {
  const trimmed = draftName.value.trim()
  if (trimmed.length < 2 || trimmed.length > 120) {
    showToast('Tên hiển thị phải từ 2 đến 120 ký tự.', 'error')
    return
  }
  savingName.value = true
  try {
    profile.value = await socialApi.updateDisplayName(trimmed)
    await auth.refreshProfile()
    editingName.value = false
    showToast('Đã đổi tên hiển thị thành công!', 'success')
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không thể đổi tên lúc này.', 'error')
  } finally {
    savingName.value = false
  }
}

async function handleSelectAvatarSkin(skinCode: string | null) {
  if (!profile.value?.isSelf || busy.value) return
  busy.value = true
  try {
    profile.value = await socialApi.equipSkin(skinCode)
    await auth.refreshProfile()
    showAvatarPicker.value = false
    showToast(
      skinCode ? 'Đã đổi Avatar thành công!' : 'Đã chuyển về Avatar mặc định.',
      'success',
    )
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không thể thay Avatar.', 'error')
  } finally {
    busy.value = false
  }
}

async function handleEquipSkin(skin: SkinItem) {
  await handleSelectAvatarSkin(skin.equipped ? null : skin.code)
}

async function handleSpun(res: SkinSpinResponse) {
  await Promise.all([loadData(), economyStore.loadSummary(), auth.refreshProfile()])
  showToast(
    res.isNew
      ? `Chúc mừng! Bạn mở khóa Skin ${res.wonSkin.nameVi}!`
      : `Nhận ${res.wonSkin.nameVi} (trùng +${res.duplicateBonusCoins} Xu)!`,
    'success',
  )
}

async function handleEquippedFromModal() {
  await Promise.all([loadData(), auth.refreshProfile()])
  showRoulette.value = false
  showToast('Đã trang bị Skin mới làm Avatar!', 'success')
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
    showToast(err instanceof Error ? err.message : 'Không thể đặt vào bể cá.', 'error')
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

function backToOwnProfile() {
  router.push({ name: 'profile' })
}
</script>

<template>
  <div class="no-snow-cap mx-auto max-w-5xl px-4 py-6 sm:px-6 space-y-6">
    <!-- Toast -->
    <Transition name="holyy-fade">
      <div
        v-if="toastMessage"
        class="no-snow-cap holyy-toast rounded-2xl px-4 py-3 text-xs font-extrabold text-white shadow-xl"
        :class="toastType === 'success' ? 'bg-emerald-600' : 'bg-rose-600'"
      >
        {{ toastMessage }}
      </div>
    </Transition>

    <CitrusSpin v-if="loading" page />

    <template v-else-if="profile">
      <!-- Viewing Friend Banner -->
      <div
        v-if="!profile.isSelf"
        class="flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-amber-300/60 bg-[#FFF8EB] dark:bg-stone-800 dark:border-stone-700 px-4 py-2.5"
      >
        <span class="text-xs font-extrabold text-stone-800 dark:text-stone-200">
          👀 Bạn đang xem Hồ sơ của <strong>{{ profile.user.displayName }}</strong>
        </span>
        <button
          type="button"
          @click="backToOwnProfile"
          class="holyy-btn holyy-btn-primary text-xs py-1.5 px-3"
        >
          ← Về hồ sơ của tôi
        </button>
      </div>

      <!-- Profile Hero Card -->
      <div class="holyy-card rounded-[28px] relative overflow-hidden p-5 sm:p-7">
        <div class="flex flex-col sm:flex-row sm:items-center gap-4 sm:gap-5">
          <!-- Clickable Avatar with Edit Badge for Self -->
          <div class="relative shrink-0 self-start sm:self-center">
            <UserAvatar
              :display-name="profile.user.displayName"
              :avatar-url="profile.user.avatarUrl"
              :skin-image-url="profile.user.equippedSkinImageUrl"
              :skin-rarity="profile.user.equippedSkinRarity"
              size="xl"
            />
            <button
              v-if="profile.isSelf"
              type="button"
              @click="showAvatarPicker = true"
              class="absolute -bottom-1 -right-1 flex h-8 w-8 items-center justify-center rounded-full border-2 border-white bg-gradient-to-br from-amber-500 to-orange-600 text-white shadow-md hover:scale-105 transition cursor-pointer"
              title="Đổi Avatar"
              aria-label="Đổi Avatar"
            >
              <Camera class="h-4 w-4" />
            </button>
          </div>

          <div class="min-w-0 flex-1">
            <!-- Inline Rename -->
            <div v-if="editingName" class="flex flex-wrap items-center gap-2">
              <input
                v-model="draftName"
                type="text"
                maxlength="120"
                class="rounded-xl border-2 border-amber-400 bg-white dark:bg-stone-900 px-3 py-1.5 text-sm font-bold text-stone-900 dark:text-stone-100 outline-none"
                @keyup.enter="submitRename"
              />
              <button
                type="button"
                :disabled="savingName"
                @click="submitRename"
                class="inline-flex items-center gap-1 rounded-xl bg-emerald-600 px-3 py-1.5 text-xs font-black text-white hover:bg-emerald-700 cursor-pointer"
              >
                <Check class="h-3.5 w-3.5" /> Lưu
              </button>
              <button
                type="button"
                @click="cancelRename"
                class="inline-flex items-center gap-1 rounded-xl bg-stone-200 dark:bg-stone-700 px-2.5 py-1.5 text-xs font-black text-stone-700 dark:text-stone-200 cursor-pointer"
              >
                <X class="h-3.5 w-3.5" />
              </button>
            </div>
            <div v-else class="flex flex-wrap items-center gap-2">
              <h1 class="text-xl sm:text-2xl font-black text-stone-900 dark:text-stone-100">
                {{ profile.user.displayName }}
              </h1>
              <button
                v-if="profile.isSelf"
                type="button"
                @click="startRename"
                class="inline-flex items-center gap-1 rounded-lg bg-stone-100 dark:bg-stone-800 px-2 py-1 text-[11px] font-bold text-stone-600 dark:text-stone-300 hover:bg-amber-100 hover:text-amber-900 transition cursor-pointer"
                title="Đổi tên hiển thị"
              >
                <Pencil class="h-3 w-3" /> Đổi tên
              </button>
              <button
                v-if="profile.isSelf"
                type="button"
                @click="showAvatarPicker = true"
                class="inline-flex items-center gap-1 rounded-lg bg-stone-100 dark:bg-stone-800 px-2 py-1 text-[11px] font-bold text-stone-600 dark:text-stone-300 hover:bg-amber-100 hover:text-amber-900 transition cursor-pointer"
                title="Đổi Avatar"
              >
                <Camera class="h-3 w-3" /> Đổi Avatar
              </button>
            </div>

            <p v-if="profile.isSelf" class="text-xs text-stone-500 mt-0.5">
              {{ profile.user.email }}
            </p>

            <div class="mt-3 flex flex-wrap items-center gap-2">
              <span class="inline-flex items-center gap-1 rounded-full bg-orange-100 dark:bg-orange-950/50 px-2.5 py-1 text-xs font-extrabold text-orange-800 dark:text-orange-200">
                <Flame class="h-3.5 w-3.5 text-orange-500" /> {{ profile.user.streakDays }} ngày
              </span>
              <span
                v-if="profile.isSelf"
                class="inline-flex items-center gap-1 rounded-full bg-amber-100 dark:bg-amber-950/50 px-2.5 py-1 text-xs font-extrabold text-amber-900 dark:text-amber-200"
              >
                <Coins class="h-3.5 w-3.5 text-amber-600" /> {{ profile.user.coins.toLocaleString('vi-VN') }} Xu
              </span>
            </div>
          </div>
        </div>

        <!-- Tabs: Self has Aquarium + Skins; Public friend profile only shows Aquarium -->
        <div
          v-if="profile.isSelf"
          class="mt-6 flex flex-wrap gap-2 border-t border-stone-200/70 dark:border-stone-700/70 pt-4"
        >
          <button
            type="button"
            @click="activeTab = 'aquarium'"
            class="holyy-tab text-xs sm:text-sm py-2 px-4"
            :class="{ 'holyy-tab--active': activeTab === 'aquarium' }"
          >
            <Fish class="h-4 w-4" /> Bể cá động
          </button>
          <button
            type="button"
            @click="activeTab = 'skins'"
            class="holyy-tab text-xs sm:text-sm py-2 px-4"
            :class="{ 'holyy-tab--active': activeTab === 'skins' }"
          >
            <Sparkles class="h-4 w-4" /> Tủ Skin Holyy ({{ ownedSkins.length }}/{{ profile.skins.length }})
          </button>
        </div>
      </div>

      <!-- TAB 1: Dynamic 2.5D Aquarium -->
      <div v-if="!profile.isSelf || activeTab === 'aquarium'" class="holyy-card rounded-[28px] p-5 sm:p-6">
        <AquariumTank
          :aquarium="profile.aquarium"
          :catch-options="profile.catchOptions"
          :is-self="profile.isSelf"
          :coins="profile.user.coins"
          :busy="busy"
          @upgrade="handleUpgradeAquarium"
          @place="handlePlaceInAquarium"
          @move-item="handleMoveAquariumItem"
        />
      </div>

      <!-- TAB 2: Holyy Skins Collection (Self only) -->
      <div v-else-if="profile.isSelf && activeTab === 'skins'" class="holyy-card p-5 sm:p-6 space-y-4">
        <div class="flex flex-wrap items-center justify-between gap-2">
          <h2 class="text-base font-black text-stone-900 dark:text-stone-100">
            Bộ sưu tập Skin Holyy ({{ ownedSkins.length }}/{{ profile.skins.length }})
          </h2>
          <button
            type="button"
            @click="showRoulette = true"
            class="holyy-btn holyy-btn-gold text-xs py-2 px-3.5"
          >
            🔑 Quay Skin ({{ profile.user.skinKeys }} chìa)
          </button>
        </div>

        <div class="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 gap-3.5">
          <div
            v-for="skin in profile.skins"
            :key="skin.code"
            class="relative overflow-hidden rounded-2xl border bg-[#FFFDF8] dark:bg-stone-900 shadow-md transition flex flex-col justify-between"
            :class="
              skin.equipped
                ? 'ring-2 ring-amber-500 border-amber-400'
                : skin.owned
                  ? 'border-[#E6CDA6] dark:border-stone-700 hover:-translate-y-0.5'
                  : 'border-stone-200 dark:border-stone-800 opacity-90 saturate-75 hover:opacity-100 hover:saturate-100'
            "
          >
            <div class="relative p-3 flex items-center justify-center bg-[#FAF2E4]/70 dark:bg-stone-950/60">
              <img
                :src="skinImage(skin.imageUrl)" @error="fallbackSkin"
                :alt="skin.nameVi"
                class="h-28 w-28 rounded-xl object-contain"
              />
              <span
                v-if="skin.owned && skin.quantity > 1"
                class="absolute top-2 right-2 rounded-full bg-amber-500 px-1.5 py-0.5 text-[10px] font-black text-white shadow-xs"
              >
                ×{{ skin.quantity }}
              </span>
            </div>

            <div class="p-3 space-y-2 bg-[#FFFDF8] dark:bg-stone-900">
              <div class="truncate text-xs font-extrabold text-stone-900 dark:text-stone-100" :title="skin.nameVi">
                {{ skin.nameVi }}
              </div>
              <button
                v-if="skin.owned"
                type="button"
                :disabled="busy"
                @click="handleEquipSkin(skin)"
                class="w-full rounded-xl py-1.5 text-[11px] font-black transition cursor-pointer"
                :class="
                  skin.equipped
                    ? 'bg-amber-500 text-white hover:bg-amber-600'
                    : 'bg-[#F3E7D4] dark:bg-stone-800 text-[#4A2E14] dark:text-stone-200 hover:brightness-95'
                "
              >
                {{ skin.equipped ? '✓ Đang làm Avatar' : 'Trang bị Avatar' }}
              </button>
              <div v-else class="text-[11px] font-semibold text-stone-400 text-center py-1">
                Chưa sở hữu
              </div>
            </div>

            <!-- Rarity Bottom Color Strip -->
            <div
              class="h-[5px] w-full"
              :style="{
                backgroundColor: rarityBorderColor(skin.rarity),
                boxShadow: `0 0 8px ${rarityBorderColor(skin.rarity)}`,
              }"
            />
          </div>
        </div>
      </div>

      <!-- Quick Avatar Picker Modal -->
      <Teleport to="body">
        <div
          v-if="showAvatarPicker && profile.isSelf"
          class="fixed inset-0 z-50 flex items-center justify-center bg-black/55 backdrop-blur-xs p-4"
          @click.self="showAvatarPicker = false"
        >
          <div class="w-full max-w-md rounded-3xl border border-[#E6CDA6] bg-[#FFFDF8] dark:bg-stone-900 dark:border-stone-700 p-5 shadow-2xl space-y-4">
            <div class="flex items-center justify-between">
              <h3 class="text-base font-black text-stone-900 dark:text-stone-100">
                🦊 Chọn Avatar của bạn
              </h3>
              <button
                type="button"
                @click="showAvatarPicker = false"
                class="rounded-full p-1 text-stone-500 hover:bg-stone-100 dark:hover:bg-stone-800 cursor-pointer"
              >
                <X class="h-4 w-4" />
              </button>
            </div>

            <div class="grid max-h-80 grid-cols-2 gap-2.5 overflow-y-auto pr-1">
              <!-- Default Google / Letter Avatar -->
              <button
                type="button"
                @click="handleSelectAvatarSkin(null)"
                class="flex flex-col items-center gap-2 rounded-2xl border p-3 transition cursor-pointer"
                :class="
                  !profile.user.equippedSkinCode
                    ? 'border-amber-500 bg-amber-50/70 dark:bg-amber-950/30 ring-2 ring-amber-400'
                    : 'border-stone-200 dark:border-stone-700 hover:border-amber-300'
                "
              >
                <UserAvatar
                  :display-name="profile.user.displayName"
                  :avatar-url="profile.user.avatarUrl"
                  size="md"
                />
                <span class="text-xs font-extrabold text-stone-800 dark:text-stone-200">
                  Mặc định
                </span>
              </button>

              <!-- Owned Skins -->
              <button
                v-for="skin in ownedSkins"
                :key="skin.code"
                type="button"
                @click="handleSelectAvatarSkin(skin.code)"
                class="relative overflow-hidden flex flex-col items-center gap-2 rounded-2xl border p-3 transition cursor-pointer"
                :class="
                  skin.equipped
                    ? 'border-amber-500 bg-amber-50/70 dark:bg-amber-950/30 ring-2 ring-amber-400'
                    : 'border-stone-200 dark:border-stone-700 hover:border-amber-300'
                "
              >
                <UserAvatar
                  :display-name="profile.user.displayName"
                  :skin-image-url="skin.imageUrl"
                  :skin-rarity="skin.rarity"
                  size="md"
                />
                <span class="truncate w-full text-center text-xs font-extrabold text-stone-800 dark:text-stone-200">
                  {{ skin.nameVi }}
                </span>
                <span
                  class="absolute bottom-0 inset-x-0 h-[4px]"
                  :style="{ backgroundColor: rarityBorderColor(skin.rarity) }"
                />
              </button>
            </div>

            <div
              v-if="ownedSkins.length === 0"
              class="rounded-2xl bg-amber-50/80 dark:bg-stone-800 px-3.5 py-2.5 text-center text-xs text-stone-600 dark:text-stone-300"
            >
              Bạn chưa có Skin Holyy nào. Hãy tham gia <strong>Thám hiểm cùng Holyy</strong> kiếm Chìa để quay Skin tại mục Mini Game nhé!
            </div>
          </div>
        </div>
      </Teleport>

      <SkinRouletteModal
        v-if="profile.isSelf"
        :open="showRoulette"
        :skin-keys="profile.user.skinKeys"
        :skins-catalog="profile.skins"
        @close="showRoulette = false"
        @spun="handleSpun"
        @equipped="handleEquippedFromModal"
      />
    </template>
  </div>
</template>
