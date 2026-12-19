<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref, watch } from 'vue'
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
import AquariumTank from './AquariumTank.vue'
import SkinRouletteModal from './SkinRouletteModal.vue'
import SnowfallOverlay from './SnowfallOverlay.vue'
import UserAvatar from './UserAvatar.vue'
import {
  socialApi,
  type SkinItem,
  type SkinRarity,
  type SkinSpinResponse,
  type SocialProfileResponse,
} from '../api/social'
import { useAuthStore } from '../stores/auth'
import { useEconomyStore } from '../stores/economy'
import { useProfileModalStore } from '../stores/profileModal'

const auth = useAuthStore()
const economyStore = useEconomyStore()
const profileModal = useProfileModalStore()

const profile = ref<SocialProfileResponse | null>(null)
const loading = ref(false)
const busy = ref(false)
const showRoulette = ref(false)
const showAvatarPicker = ref(false)
const editingName = ref(false)
const draftName = ref('')
const savingName = ref(false)
const toastMessage = ref<string | null>(null)
const toastType = ref<'success' | 'error'>('success')
let toastTimer: number | null = null

const ownedSkins = computed(() => (profile.value?.skins ?? []).filter((s) => s.owned))

function showToast(msg: string, type: 'success' | 'error' = 'success') {
  toastMessage.value = msg
  toastType.value = type
  if (toastTimer) window.clearTimeout(toastTimer)
  toastTimer = window.setTimeout(() => {
    toastMessage.value = null
  }, 3600)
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
  if (!profileModal.isOpen) return
  loading.value = true
  editingName.value = false
  showAvatarPicker.value = false
  try {
    if (profileModal.targetUserId) {
      profileModal.activeTab = 'aquarium'
      profile.value = await socialApi.getPublicProfile(profileModal.targetUserId)
    } else {
      profile.value = await socialApi.getOwnProfile()
    }
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không tải được dữ liệu hồ sơ.', 'error')
  } finally {
    loading.value = false
  }
}

watch(
  () => [profileModal.isOpen, profileModal.targetUserId],
  ([open]) => {
    if (open) {
      void loadData()
    } else {
      showAvatarPicker.value = false
      showRoulette.value = false
      editingName.value = false
    }
  },
)

function handleEscape(e: KeyboardEvent) {
  if (e.key === 'Escape' && profileModal.isOpen && !showAvatarPicker.value && !showRoulette.value) {
    profileModal.close()
  }
}

onMounted(() => window.addEventListener('keydown', handleEscape))
onBeforeUnmount(() => {
  window.removeEventListener('keydown', handleEscape)
  if (toastTimer) window.clearTimeout(toastTimer)
})

function startRename() {
  if (!profile.value?.isSelf) return
  draftName.value = profile.value.user.displayName
  editingName.value = true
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
</script>

<template>
  <Teleport to="body">
    <Transition name="holyy-fade">
      <div
        v-if="profileModal.isOpen"
        class="fixed inset-0 z-50 flex items-center justify-center bg-[#1A120C]/60 backdrop-blur-md p-3 sm:p-6"
        @click.self="profileModal.close()"
      >
        <div class="relative w-full max-w-4xl max-h-[90vh]">
          <!-- Diagonal white snowfall inside Profile Modal -->
          <div class="pointer-events-none fixed inset-0 z-30 overflow-hidden" aria-hidden="true">
            <SnowfallOverlay />
          </div>

          <button
            type="button"
            @click="profileModal.close()"
            class="absolute -top-3 -right-3 z-40 flex h-9 w-9 items-center justify-center rounded-full bg-white dark:bg-[#1E2E32] border border-[#C6D8DF] dark:border-white/25 text-stone-600 dark:text-stone-100 shadow-md hover:scale-105 transition cursor-pointer"
            aria-label="Đóng hồ sơ"
          >
            <X class="h-4 w-4" />
          </button>

          <div
            class="relative z-10 max-h-[90vh] overflow-y-auto hide-scrollbar rounded-[32px] border-2 border-white/75 dark:border-[#8AB2C2]/35 bg-gradient-to-b from-[#F4F9F8] via-[#EEF4F2] to-[#E5EEEB] dark:from-[#16272B] dark:via-[#142226] dark:to-[#101B1E] p-5 sm:p-7 shadow-[0_28px_80px_rgba(12,26,30,0.5)] space-y-5"
            style="
              background-image:
                url(&quot;data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='140' height='14' viewBox='0 0 140 14'%3E%3Cpath d='M0 0h140v5c-12 4-22-0.5-34 3s-20 4-32 0.5-20 3.5-34 1-24 3.5-40-1.5z' fill='%23ffffff' fill-opacity='0.65'/%3E%3C/svg%3E&quot;);
              background-repeat: repeat-x;
              background-position: top left;
              background-size: 140px 14px;
            "
          >

          <!-- Inner Toast -->
          <Transition name="holyy-fade">
            <div
              v-if="toastMessage"
              class="fixed bottom-6 right-6 z-[70] rounded-full px-4 py-2.5 text-xs font-extrabold text-white shadow-xl"
              :class="toastType === 'success' ? 'bg-emerald-600' : 'bg-rose-600'"
            >
              {{ toastMessage }}
            </div>
          </Transition>

          <div v-if="loading" class="rounded-[24px] bg-white/75 dark:bg-stone-900/60 p-12 text-center text-sm font-bold text-stone-500">
            Holyy đang mở hồ sơ...
          </div>

          <template v-else-if="profile">
            <!-- Friend Banner -->
            <div
              v-if="!profile.isSelf"
              class="flex flex-wrap items-center justify-between gap-3 rounded-[22px] border border-amber-300/60 bg-[#FFF8EB] dark:bg-stone-800/90 dark:border-stone-700 px-4 py-2.5"
            >
              <span class="text-xs font-extrabold text-stone-800 dark:text-stone-200">
                👀 Bạn đang xem Hồ sơ của <strong>{{ profile.user.displayName }}</strong>
              </span>
              <button
                type="button"
                @click="profileModal.openOwnProfile()"
                class="rounded-full bg-gradient-to-r from-amber-500 to-orange-600 text-white text-xs font-black py-1.5 px-3.5 shadow hover:brightness-110 transition cursor-pointer"
              >
                ← Về hồ sơ của tôi
              </button>
            </div>

            <!-- Soft-Rounded Snow-Dusted Christmas Profile Hero Card -->
            <div class="holyy-card rounded-[26px] p-5 sm:p-6 shadow-sm">
              <div class="flex flex-col sm:flex-row sm:items-center gap-4 sm:gap-5">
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
                  >
                    <Camera class="h-4 w-4" />
                  </button>
                </div>

                <div class="min-w-0 flex-1">
                  <div v-if="editingName" class="flex flex-wrap items-center gap-2">
                    <input
                      v-model="draftName"
                      type="text"
                      maxlength="120"
                      class="rounded-2xl border-2 border-amber-400 bg-white dark:bg-stone-900 px-3.5 py-1.5 text-sm font-bold text-stone-900 dark:text-stone-100 outline-none"
                      @keyup.enter="submitRename"
                    />
                    <button
                      type="button"
                      :disabled="savingName"
                      @click="submitRename"
                      class="inline-flex items-center gap-1 rounded-2xl bg-emerald-600 px-3 py-1.5 text-xs font-black text-white hover:bg-emerald-700 cursor-pointer"
                    >
                      <Check class="h-3.5 w-3.5" /> Lưu
                    </button>
                    <button
                      type="button"
                      @click="editingName = false"
                      class="inline-flex items-center gap-1 rounded-2xl bg-stone-200 dark:bg-stone-700 px-2.5 py-1.5 text-xs font-black text-stone-700 dark:text-stone-200 cursor-pointer"
                    >
                      <X class="h-3.5 w-3.5" />
                    </button>
                  </div>

                  <div v-else class="flex flex-wrap items-center gap-2">
                    <h2 class="text-xl sm:text-2xl font-black text-stone-900 dark:text-stone-100">
                      {{ profile.user.displayName }}
                    </h2>
                    <button
                      v-if="profile.isSelf"
                      type="button"
                      @click="startRename"
                      class="inline-flex items-center gap-1 rounded-full bg-stone-100 dark:bg-stone-800 px-2.5 py-1 text-[11px] font-bold text-stone-600 dark:text-stone-300 hover:bg-amber-100 hover:text-amber-900 transition cursor-pointer"
                    >
                      <Pencil class="h-3 w-3" /> Đổi tên
                    </button>
                    <button
                      v-if="profile.isSelf"
                      type="button"
                      @click="showAvatarPicker = true"
                      class="inline-flex items-center gap-1 rounded-full bg-stone-100 dark:bg-stone-800 px-2.5 py-1 text-[11px] font-bold text-stone-600 dark:text-stone-300 hover:bg-amber-100 hover:text-amber-900 transition cursor-pointer"
                    >
                      <Camera class="h-3 w-3" /> Đổi Avatar
                    </button>
                  </div>

                  <p v-if="profile.isSelf" class="text-xs text-stone-500 mt-0.5">
                    {{ profile.user.email }}
                  </p>

                  <div class="mt-3 flex flex-wrap items-center gap-2">
                    <span class="inline-flex items-center gap-1 rounded-full bg-orange-100 dark:bg-orange-950/50 px-3 py-1 text-xs font-extrabold text-orange-800 dark:text-orange-200">
                      <Flame class="h-3.5 w-3.5 text-orange-500" /> {{ profile.user.streakDays }} ngày
                    </span>
                    <span
                      v-if="profile.isSelf"
                      class="inline-flex items-center gap-1 rounded-full bg-amber-100 dark:bg-amber-950/50 px-3 py-1 text-xs font-extrabold text-amber-900 dark:text-amber-200"
                    >
                      <Coins class="h-3.5 w-3.5 text-amber-600" /> {{ profile.user.coins.toLocaleString('vi-VN') }} Xu
                    </span>
                  </div>
                </div>
              </div>

              <!-- Soft Pill Tabs -->
              <div
                v-if="profile.isSelf"
                class="mt-5 flex flex-wrap gap-2 border-t border-stone-200/70 dark:border-stone-700/70 pt-4"
              >
                <button
                  type="button"
                  @click="profileModal.activeTab = 'aquarium'"
                  class="holyy-tab rounded-full text-xs sm:text-sm py-2 px-4"
                  :class="{ 'holyy-tab--active': profileModal.activeTab === 'aquarium' }"
                >
                  <Fish class="h-4 w-4" /> Bể cá động
                </button>
                <button
                  type="button"
                  @click="profileModal.activeTab = 'skins'"
                  class="holyy-tab rounded-full text-xs sm:text-sm py-2 px-4"
                  :class="{ 'holyy-tab--active': profileModal.activeTab === 'skins' }"
                >
                  <Sparkles class="h-4 w-4" /> Tủ Skin Holyy ({{ ownedSkins.length }}/{{ profile.skins.length }})
                </button>
              </div>
            </div>

            <!-- TAB 1: Dynamic 2.5D Aquarium -->
            <div
              v-if="!profile.isSelf || profileModal.activeTab === 'aquarium'"
              class="rounded-[26px] border border-[#E6D6BE] dark:border-stone-700/80 bg-white/85 dark:bg-stone-900/75 p-4 sm:p-6 shadow-sm"
            >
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

            <!-- TAB 2: Holyy Skins Collection -->
            <div
              v-else-if="profile.isSelf && profileModal.activeTab === 'skins'"
              class="rounded-[26px] border border-[#E6D6BE] dark:border-stone-700/80 bg-white/85 dark:bg-stone-900/75 p-5 sm:p-6 shadow-sm space-y-4"
            >
              <div class="flex flex-wrap items-center justify-between gap-2">
                <h3 class="text-base font-black text-stone-900 dark:text-stone-100">
                  Bộ sưu tập Skin Holyy ({{ ownedSkins.length }}/{{ profile.skins.length }})
                </h3>
                <button
                  type="button"
                  @click="showRoulette = true"
                  class="holyy-btn holyy-btn-gold rounded-full text-xs py-2 px-4"
                >
                  🔑 Quay Skin ({{ profile.user.skinKeys }} chìa)
                </button>
              </div>

              <div class="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 gap-3.5">
                <div
                  v-for="skin in profile.skins"
                  :key="skin.code"
                  class="relative overflow-hidden rounded-[22px] border bg-[#FFFDF8] dark:bg-stone-900 shadow-md transition flex flex-col justify-between"
                  :class="
                    skin.equipped
                      ? 'ring-2 ring-amber-500 border-amber-400'
                      : skin.owned
                        ? 'border-[#E6CDA6] dark:border-stone-700 hover:-translate-y-0.5'
                        : 'border-stone-200 dark:border-stone-800 opacity-55 grayscale-[60%]'
                  "
                >
                  <div class="relative p-3 flex items-center justify-center bg-[#FAF2E4]/70 dark:bg-stone-950/60">
                    <img
                      :src="skin.imageUrl"
                      :alt="skin.nameVi"
                      class="h-24 w-24 sm:h-28 sm:w-28 rounded-2xl object-cover"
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
          </template>
          </div>
        </div>
      </div>
    </Transition>

    <!-- Sub-Modal: Quick Avatar Picker -->
    <div
      v-if="profileModal.isOpen && showAvatarPicker && profile?.isSelf"
      class="fixed inset-0 z-[60] flex items-center justify-center bg-black/55 backdrop-blur-xs p-4"
      @click.self="showAvatarPicker = false"
    >
      <div class="w-full max-w-md rounded-[28px] border border-[#E6CDA6] bg-[#FFFDF8] dark:bg-stone-900 dark:border-stone-700 p-5 shadow-2xl space-y-4">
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

    <SkinRouletteModal
      v-if="profileModal.isOpen && profile?.isSelf"
      :open="showRoulette"
      :skin-keys="profile.user.skinKeys"
      :skins-catalog="profile.skins"
      @close="showRoulette = false"
      @spun="handleSpun"
      @equipped="handleEquippedFromModal"
    />
  </Teleport>
</template>
