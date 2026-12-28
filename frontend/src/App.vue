<script setup lang="ts">
import {
  ArrowLeft,
  Backpack,
  BarChart3,
  BookOpen,
  ChevronDown,
  ClipboardCheck,
  Compass,
  Eye,
  EyeOff,
  Flame,
  Gamepad2,
  Languages,
  LogIn,
  LogOut,
  Menu,
  ShieldCheck,
  Snowflake,
  Sparkles,
  Users,
  Volume2,
  VolumeX,
  X,
} from 'lucide-vue-next'
import { computed, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { RouterLink, RouterView, useRoute, useRouter } from 'vue-router'
import CollapsibleHeader from './components/CollapsibleHeader.vue'
import VietnamClock from './components/VietnamClock.vue'
import FoxCompanion from './components/FoxCompanion.vue'
import FoxLogo from './components/FoxLogo.vue'
import ProfileModal from './components/ProfileModal.vue'
import HeaderMailbox from './components/HeaderMailbox.vue'
import SnowfallOverlay from './components/SnowfallOverlay.vue'
import UserAvatar from './components/UserAvatar.vue'
import { useAuthStore } from './stores/auth'
import { useCurriculumStore } from './stores/curriculum'
import { useEconomyStore } from './stores/economy'
import { useMusicStore } from './stores/music'
import { usePlacementStore } from './stores/placement'
import { useProfileModalStore } from './stores/profileModal'
import { useSrsStore } from './stores/srs'
import { useThemeStore } from './stores/theme'

const store = useCurriculumStore()
const auth = useAuthStore()
const srsStore = useSrsStore()
const economyStore = useEconomyStore()
const placement = usePlacementStore()
const profileModal = useProfileModalStore()
const themeStore = useThemeStore()
const musicStore = useMusicStore()
const router = useRouter()
const route = useRoute()

themeStore.init()

const menuOpen = ref(false)
const trackMenuOpen = ref(false)
let trackMenuCloseTimer: number | null = null

function handleSelectTrack(trackId: typeof musicStore.currentTrackId) {
  musicStore.selectTrack(trackId)
  if (trackMenuCloseTimer !== null) window.clearTimeout(trackMenuCloseTimer)
  trackMenuCloseTimer = window.setTimeout(() => {
    trackMenuOpen.value = false
    trackMenuCloseTimer = null
  }, 650)
}

function toggleTrackMenu() {
  if (trackMenuCloseTimer !== null) {
    window.clearTimeout(trackMenuCloseTimer)
    trackMenuCloseTimer = null
  }
  trackMenuOpen.value = !trackMenuOpen.value
}
const SNOW_KEY = 'holyy_snow_enabled_v1'
const snowEnabled = ref(
  typeof window === 'undefined' ? true : localStorage.getItem(SNOW_KEY) !== '0',
)

function toggleSnow() {
  snowEnabled.value = !snowEnabled.value
  try {
    localStorage.setItem(SNOW_KEY, snowEnabled.value ? '1' : '0')
  } catch {
    // ignore storage errors
  }
}

const tailDragging = ref(false)
const tailPullY = ref(0)
const tailReleasing = ref(false)
const tailSnowed = ref(true)
const tailSnowBurst = ref(false)
const TAIL_PULL_THRESHOLD = 26
const TAIL_MAX_PULL = 54
let tailSnowTimer: number | null = null
let tailBurstTimer: number | null = null
let tailStartY = 0
let tailPointerId: number | null = null

const tailReadyToToggle = computed(() => tailPullY.value >= TAIL_PULL_THRESHOLD)

function shakeTailSnow() {
  tailSnowed.value = false
  tailSnowBurst.value = true
  if (tailSnowTimer !== null) window.clearTimeout(tailSnowTimer)
  if (tailBurstTimer !== null) window.clearTimeout(tailBurstTimer)
  tailBurstTimer = window.setTimeout(() => {
    tailSnowBurst.value = false
    tailBurstTimer = null
  }, 900)
  tailSnowTimer = window.setTimeout(() => {
    tailSnowed.value = true
    tailSnowTimer = null
  }, 3 * 60 * 1000)
}

function onTailPointerDown(e: PointerEvent) {
  if (e.button !== 0 && e.pointerType === 'mouse') return
  e.preventDefault()
  const el = e.currentTarget as HTMLElement | null
  el?.setPointerCapture?.(e.pointerId)
  tailPointerId = e.pointerId
  tailStartY = e.clientY
  tailDragging.value = true
  tailReleasing.value = false
  tailPullY.value = 0
}

function onTailPointerMove(e: PointerEvent) {
  if (!tailDragging.value || e.pointerId !== tailPointerId) return
  const dy = Math.max(0, e.clientY - tailStartY)
  // Soft elastic resistance so pulling feels tactile
  const resisted = dy <= TAIL_PULL_THRESHOLD ? dy : TAIL_PULL_THRESHOLD + (dy - TAIL_PULL_THRESHOLD) * 0.55
  tailPullY.value = Math.min(TAIL_MAX_PULL, resisted)
}

function onTailPointerUp(e: PointerEvent) {
  if (!tailDragging.value || e.pointerId !== tailPointerId) return
  const el = e.currentTarget as HTMLElement | null
  try {
    el?.releasePointerCapture?.(e.pointerId)
  } catch {
    // ignore release errors
  }
  const shouldToggle = tailPullY.value >= TAIL_PULL_THRESHOLD
  tailDragging.value = false
  tailPointerId = null
  tailPullY.value = 0
  tailReleasing.value = true

  if (shouldToggle) {
    themeStore.toggleTheme()
    shakeTailSnow()
  }

  window.setTimeout(() => {
    tailReleasing.value = false
  }, 460)
}

function onVolumeInput(e: Event) {
  const raw = Number((e.target as HTMLInputElement).value)
  musicStore.setVolume(raw / 100)
}

onBeforeUnmount(() => {
  if (tailSnowTimer !== null) window.clearTimeout(tailSnowTimer)
  if (tailBurstTimer !== null) window.clearTimeout(tailBurstTimer)
  if (trackMenuCloseTimer !== null) window.clearTimeout(trackMenuCloseTimer)
})

const hasMenuBadge = computed(
  () =>
    auth.isAuthenticated &&
    (economyStore.unclaimedQuestCount > 0 || (srsStore.summary?.dueCount ?? 0) > 0),
)

onMounted(async () => {
  await auth.init()
  if (auth.isAuthenticated) {
    await Promise.all([srsStore.loadSummary(), economyStore.loadSummary()])
  }
})

watch(
  () => auth.isAuthenticated,
  async (loggedIn) => {
    if (loggedIn) {
      await Promise.all([srsStore.loadSummary(), economyStore.loadSummary()])
    } else {
      srsStore.reset()
      economyStore.reset()
    }
  },
)

watch(
  () => route.fullPath,
  () => {
    menuOpen.value = false
  },
)

const showBackButton = computed(() => {
  if (route.name === 'roadmap') return false
  if (route.name === 'placement' && !placement.hasVisitedOnboarding) return false
  return true
})

async function goBackToRoadmap() {
  menuOpen.value = false
  if (
    route.name === 'fishing-game' ||
    route.name === 'archery-game' ||
    route.name === 'dungeon-game'
  ) {
    await router.push('/arcade')
    return
  }
  if (!placement.hasVisitedOnboarding) {
    await router.push('/placement')
    return
  }
  await router.push('/')
}

async function handleLogout() {
  menuOpen.value = false
  auth.logout()
  srsStore.reset()
  economyStore.reset()
  await router.push('/')
}
</script>

<template>
  <div class="xmas-shell min-h-screen flex flex-col text-stone-900">
    <!-- Gentle diagonal snowfall overlay -->
    <SnowfallOverlay v-if="snowEnabled && !route.path.startsWith('/lessons/')" />

    <CollapsibleHeader>
        <div class="flex w-full items-center justify-between gap-2 sm:w-auto sm:flex-1">
          <RouterLink to="/" class="group flex items-center gap-2.5 shrink-0">
            <div class="relative transition-transform duration-300 group-hover:scale-105 group-hover:-rotate-3">
              <FoxLogo :size="40" />
            </div>
            <div>
              <div class="flex items-center gap-1.5">
                <span class="holyy-gradient-text text-lg font-extrabold tracking-tight sm:text-xl">
                  Holyy
                </span>
                <span class="holyy-seal h-5 w-5 text-[11px]" title="Holyy Hán tự">狐</span>
              </div>
              <div class="text-[11px] font-bold uppercase tracking-wider text-stone-600 dark:text-stone-400">Học chữ Hán</div>
            </div>
          </RouterLink>

          <HeaderMailbox v-if="auth.isAuthenticated" :key="auth.user?.id" @open="menuOpen = false" />

          <!-- Mobile menu and fox tail pull share the header row so the tail stays visible. -->
          <div class="relative flex shrink-0 items-center sm:hidden">
            <button
              type="button"
              @click="menuOpen = !menuOpen"
              class="holyy-nav-pill holyy-nav-pill--parchment relative px-3 py-2"
              aria-label="Mở menu tính năng"
              :aria-expanded="menuOpen"
              title="Menu tính năng"
            >
              <X v-if="menuOpen" class="h-4 w-4 text-stone-800" />
              <Menu v-else class="h-4 w-4 text-stone-800" />
              <span
                v-if="hasMenuBadge && !menuOpen"
                class="absolute -top-0.5 -right-0.5 h-2.5 w-2.5 rounded-full bg-rose-600 ring-2 ring-white"
              />
            </button>

            <div
              role="button"
              tabindex="0"
              @pointerdown="onTailPointerDown"
              @pointermove="onTailPointerMove"
              @pointerup="onTailPointerUp"
              @pointercancel="onTailPointerUp"
              @keydown.enter.prevent="themeStore.toggleTheme"
              @keydown.space.prevent="themeStore.toggleTheme"
              class="fox-tail-anchor ml-1 relative -mb-3 flex flex-col items-center cursor-grab active:cursor-grabbing select-none touch-none focus:outline-none group"
              :class="[
                !tailDragging && !tailReleasing ? 'fox-tail-sway' : '',
                tailReleasing ? 'fox-tail-bounce' : '',
              ]"
              :style="
                tailDragging
                  ? { transform: `translateY(${(tailPullY * 0.18).toFixed(1)}px)` }
                  : undefined
              "
              :title="themeStore.isDark ? 'Kéo đuôi cáo xuống để bật giao diện Sáng' : 'Kéo đuôi cáo xuống để bật giao diện Tối'"
              :aria-label="themeStore.isDark ? 'Kéo xuống để đổi sang giao diện Sáng' : 'Kéo xuống để đổi sang giao diện Tối'"
            >
              <span
                class="relative block h-12 w-8 transition-transform duration-150"
                :class="[
                  tailReadyToToggle
                    ? 'drop-shadow-[0_0_10px_rgba(251,191,36,0.65)] scale-105'
                    : 'drop-shadow-[0_4px_6px_rgba(68,38,16,0.18)] group-hover:scale-105',
                ]"
                :style="
                  tailDragging
                    ? { transform: `scaleY(${(1 + tailPullY * 0.003).toFixed(3)}) scaleX(${(1 - tailPullY * 0.0012).toFixed(3)})` }
                    : undefined
                "
              >
                <img src="/sprites/fox-tail.png" alt="" draggable="false" class="pointer-events-none h-full w-full object-contain" />
                <img
                  v-if="tailSnowed"
                  src="/sprites/fox-tail.png"
                  alt=""
                  draggable="false"
                  class="fox-tail-snow-cover pointer-events-none absolute inset-0 h-full w-full object-contain"
                />
                <span v-if="tailSnowBurst" class="fox-tail-snow-burst" aria-hidden="true">
                  <i
                    v-for="flake in 7"
                    :key="flake"
                    :style="{
                      '--flake-x': `${(flake - 4) * 8}px`,
                      '--flake-y': `${flake * 2 + 15}px`,
                      'animation-delay': `${flake * 25}ms`,
                    }"
                  />
                </span>
              </span>
            </div>
          </div>
        </div>

        <!-- Mobile: stretched full-width row with labels; Desktop: single-row right bar -->
        <div
          class="grid w-full items-center gap-2 sm:flex sm:w-auto sm:justify-end sm:gap-1.5 md:gap-2.5"
          :class="auth.isAuthenticated ? 'grid-cols-3' : 'grid-cols-2'"
        >
          <button
            type="button"
            @click="store.togglePinyin"
            class="holyy-nav-pill w-full justify-center max-sm:px-1 py-2 sm:w-auto sm:py-1.5"
            :class="store.showPinyin ? 'holyy-nav-pill--amber' : 'holyy-nav-pill--jade'"
            :aria-pressed="store.showPinyin"
            :title="store.showPinyin ? 'Ẩn Pinyin' : 'Hiện Pinyin'"
          >
            <Eye v-if="store.showPinyin" class="h-3.5 w-3.5 shrink-0" />
            <EyeOff v-else class="h-3.5 w-3.5 shrink-0" />
            <span class="truncate">Pinyin</span>
          </button>

          <RouterLink
            v-if="auth.isAuthenticated"
            to="/arcade"
            class="holyy-nav-pill holyy-nav-pill--gold w-full justify-center py-2 sm:w-auto sm:py-1.5"
            :aria-label="`Ví Holyy, ${economyStore.coins} xu`"
            title="Số Xu hiện có của bạn (dùng để mở bài học & mua mồi câu)"
          >
            <img src="./assets/minigames/fox-coin.svg" alt="" class="h-5 w-5 shrink-0" />
            <span class="truncate">{{ economyStore.coins }}</span>
          </RouterLink>

          <button
            v-if="auth.isAuthenticated"
            type="button"
            @click="profileModal.openOwnProfile()"
            title="Hồ sơ · Bể cá động · Skin & Bạn bè"
            class="holyy-nav-pill holyy-nav-pill--parchment w-full min-w-0 justify-center gap-1.5 px-2.5 py-1.5 sm:w-auto sm:justify-start cursor-pointer"
          >
            <UserAvatar
              :display-name="auth.user?.displayName"
              :avatar-url="auth.user?.avatarUrl"
              :skin-image-url="auth.user?.equippedSkinImageUrl"
              :skin-rarity="auth.user?.equippedSkinRarity"
              size="xs"
            />
            <span class="max-w-[96px] truncate text-xs font-extrabold sm:max-md:hidden md:max-w-[120px] md:pr-1">
              {{ auth.user?.displayName }}
            </span>
          </button>

          <RouterLink
            v-else
            to="/login"
            class="holyy-nav-pill holyy-nav-pill--ink w-full justify-center py-2 sm:w-auto sm:px-3.5 sm:py-1.5"
          >
            <LogIn class="h-3.5 w-3.5 shrink-0 text-amber-300" />
            <span>Đăng nhập</span>
          </RouterLink>

          <!-- Desktop Menu Button + Hanging Swaying Fox Tail Theme Pull -->
          <div class="relative hidden sm:inline-flex items-center">
            <button
              type="button"
              @click="menuOpen = !menuOpen"
              class="holyy-nav-pill holyy-nav-pill--parchment relative px-2.5"
              aria-label="Mở menu tính năng"
              :aria-expanded="menuOpen"
              title="Menu tính năng"
            >
              <X v-if="menuOpen" class="h-4 w-4 text-stone-800" />
              <Menu v-else class="h-4 w-4 text-stone-800" />
              <span
                v-if="hasMenuBadge && !menuOpen"
                class="absolute -top-0.5 -right-0.5 h-2.5 w-2.5 rounded-full bg-rose-600 ring-2 ring-white"
              />
            </button>

            <!-- Soft Swaying Fox Tail hanging right beside the 3-bar menu button (drag down to toggle theme) -->
            <div
              role="button"
              tabindex="0"
              @pointerdown="onTailPointerDown"
              @pointermove="onTailPointerMove"
              @pointerup="onTailPointerUp"
              @pointercancel="onTailPointerUp"
              @keydown.enter.prevent="themeStore.toggleTheme"
              @keydown.space.prevent="themeStore.toggleTheme"
              class="fox-tail-anchor ml-1.5 relative -mb-14 flex flex-col items-center cursor-grab active:cursor-grabbing select-none touch-none focus:outline-none group"
              :class="[
                !tailDragging && !tailReleasing ? 'fox-tail-sway' : '',
                tailReleasing ? 'fox-tail-bounce' : '',
              ]"
              :style="
                tailDragging
                  ? { transform: `translateY(${(tailPullY * 0.18).toFixed(1)}px)` }
                  : undefined
              "
              :title="themeStore.isDark ? 'Kéo đuôi cáo xuống để bật giao diện Sáng' : 'Kéo đuôi cáo xuống để bật giao diện Tối'"
              :aria-label="themeStore.isDark ? 'Kéo xuống để đổi sang giao diện Sáng' : 'Kéo xuống để đổi sang giao diện Tối'"
            >
              <!-- User-provided fluffy fox tail image, snowed over until pulled -->
              <span
                class="relative block h-20 w-12 -mt-0.5 transition-transform duration-150"
                :class="[
                  tailReadyToToggle
                    ? 'drop-shadow-[0_0_10px_rgba(251,191,36,0.65)] scale-105'
                    : 'drop-shadow-[0_4px_6px_rgba(68,38,16,0.18)] group-hover:scale-105',
                ]"
                :style="
                  tailDragging
                    ? { transform: `scaleY(${(1 + tailPullY * 0.003).toFixed(3)}) scaleX(${(1 - tailPullY * 0.0012).toFixed(3)})` }
                    : undefined
                "
              >
                <img src="/sprites/fox-tail.png" alt="" draggable="false" class="pointer-events-none h-full w-full object-contain" />
                <img
                  v-if="tailSnowed"
                  src="/sprites/fox-tail.png"
                  alt=""
                  draggable="false"
                  class="fox-tail-snow-cover pointer-events-none absolute inset-0 h-full w-full object-contain"
                />
                <span v-if="tailSnowBurst" class="fox-tail-snow-burst" aria-hidden="true">
                  <i
                    v-for="flake in 7"
                    :key="flake"
                    :style="{
                      '--flake-x': `${(flake - 4) * 8}px`,
                      '--flake-y': `${flake * 2 + 15}px`,
                      'animation-delay': `${flake * 25}ms`,
                    }"
                  />
                </span>
              </span>
            </div>
          </div>
        </div>
    </CollapsibleHeader>

    <!-- 3-Bar Hamburger Menu Backdrop & Dropdown -->
    <div
      v-if="menuOpen"
      class="fixed inset-0 z-40 bg-stone-950/20 backdrop-blur-[1px]"
      @click="menuOpen = false"
    />
    <Transition name="holyy-fade">
      <nav
        v-if="menuOpen"
        class="holyy-menu no-snow-cap fixed right-4 top-16 sm:right-6 z-50 w-72 sm:w-80 border-3 border-[#14110F] dark:border-[#FED7AA] bg-white dark:bg-[#1A1511] p-4 shadow-[7px_7px_0_#EA580C] space-y-2"
        aria-label="Menu chính"
      >
        <div class="flex items-center justify-between px-2 pb-1.5 border-b border-stone-200/80">
          <div class="flex items-center gap-2">
            <FoxLogo :size="22" />
            <VietnamClock />
          </div>
          <button
            type="button"
            @click="menuOpen = false"
            class="rounded-full p-1 text-stone-500 hover:bg-stone-100"
            aria-label="Đóng menu"
          >
            <X class="h-4 w-4" />
          </button>
        </div>

        <div class="space-y-1">
          <!-- Music Control Card inside Menu (Volume slider + collapsible "v" track picker) -->
          <div
            class="rounded-2xl px-3 py-2.5 space-y-2"
            :class="
              themeStore.isDark
                ? 'bg-[var(--night-raised)] text-stone-100'
                : 'bg-[#FFF7ED] text-[#14110F]'
            "
          >
            <div class="flex items-center gap-2.5">
              <button
                type="button"
                @click="musicStore.toggleMusic"
                class="shrink-0 cursor-pointer hover:opacity-80 transition"
                :title="musicStore.enabled && musicStore.volume > 0 ? 'Tắt nhạc' : 'Bật nhạc'"
                aria-label="Bật hoặc tắt nhạc nền"
              >
                <Volume2
                  v-if="musicStore.enabled && musicStore.volume > 0"
                  class="h-4 w-4 text-[#EA580C] dark:text-[#FDBA74]"
                />
                <VolumeX v-else class="h-4 w-4 opacity-55" />
              </button>
              <input
                type="range"
                min="0"
                max="100"
                step="1"
                :value="musicStore.enabled ? Math.round(musicStore.volume * 100) : 0"
                @input="onVolumeInput"
                class="flex-1 h-1.5 rounded-full appearance-none cursor-pointer accent-[#EA580C] bg-[#FED7AA] dark:bg-stone-600/80"
                aria-label="Âm lượng nhạc nền"
              />
              <span class="w-8 text-right text-[11px] font-extrabold tabular-nums opacity-75 shrink-0">
                {{ musicStore.enabled && musicStore.volume > 0 ? `${Math.round(musicStore.volume * 100)}%` : '0%' }}
              </span>
            </div>

            <!-- "v" Chevron Toggle to expand track selector -->
            <button
              type="button"
              @click="toggleTrackMenu"
              class="flex w-full items-center justify-center py-0.5 text-[#9A3412] dark:text-[#FDBA74] hover:opacity-80 transition cursor-pointer"
              :aria-expanded="trackMenuOpen"
              aria-label="Chọn bài nhạc"
              :title="trackMenuOpen ? 'Ẩn danh sách nhạc' : 'Chọn bài nhạc'"
            >
              <ChevronDown
                class="h-4 w-4 transition-transform duration-500 ease-out"
                :class="{ 'rotate-180': trackMenuOpen }"
              />
            </button>

            <div
              class="grid transition-[grid-template-rows,opacity] duration-500 ease-[cubic-bezier(0.22,1,0.36,1)]"
              :class="trackMenuOpen ? 'grid-rows-[1fr] opacity-100' : 'grid-rows-[0fr] opacity-0 pointer-events-none'"
            >
              <div class="overflow-hidden">
                <div class="space-y-1 pt-1 border-t border-[#FDBA74]/60 dark:border-white/10">
                  <button
                    v-for="track in musicStore.tracks"
                    :key="track.id"
                    type="button"
                    @click="handleSelectTrack(track.id)"
                    class="flex w-full items-center justify-between px-2.5 py-1.5 text-left text-xs font-bold transition cursor-pointer"
                    :class="
                      musicStore.currentTrackId === track.id
                        ? 'bg-[#EA580C] text-white'
                        : themeStore.isDark
                          ? 'hover:bg-white/10 text-stone-200'
                          : 'hover:bg-[#FFEDD5] text-[#14110F]'
                    "
                  >
                    <span class="truncate">{{ track.title }}</span>
                    <span v-if="musicStore.currentTrackId === track.id" class="text-[10px] font-black ml-2">♪</span>
                  </button>
                </div>
              </div>
            </div>
          </div>

          <!-- Snowfall Effect Toggle inside Menu -->
          <button
            type="button"
            @click="toggleSnow"
            class="flex w-full items-center justify-between rounded-2xl px-3 py-2 text-xs font-bold transition cursor-pointer"
            :class="
              themeStore.isDark
                ? 'text-stone-100 hover:bg-stone-800/70'
                : 'text-stone-800 hover:bg-[#EDF4F2]'
            "
          >
            <span class="flex items-center gap-2">
              <Snowflake class="h-4 w-4 text-sky-400" />
              <span>Hiệu ứng tuyết rơi</span>
            </span>
            <span
              class="rounded-full px-2 py-0.5 text-[10px] font-black"
              :class="snowEnabled ? 'bg-[#2E6B52] text-white' : 'bg-stone-300 text-stone-700'"
            >
              {{ snowEnabled ? 'BẬT' : 'TẮT' }}
            </span>
          </button>

          <RouterLink
            to="/"
            @click="menuOpen = false"
            class="flex items-center justify-between rounded-2xl px-3 py-2.5 text-sm font-bold transition"
            :class="route.name === 'roadmap' ? 'bg-stone-900 text-white' : 'text-stone-800 hover:bg-amber-50'"
          >
            <span class="flex items-center gap-2.5">
              <BookOpen class="h-4 w-4" />
              <span>Lộ trình học</span>
            </span>
          </RouterLink>

          <RouterLink
            to="/placement"
            @click="menuOpen = false"
            class="flex items-center justify-between rounded-2xl px-3 py-2.5 text-sm font-bold transition"
            :class="route.name === 'placement' ? 'bg-rose-600 text-white' : 'text-stone-800 hover:bg-amber-50'"
          >
            <span class="flex items-center gap-2.5">
              <Compass class="h-4 w-4" />
              <span>Đo trình độ / Đổi HSK</span>
            </span>
            <span
              class="rounded-full px-2 py-0.5 text-[11px] font-extrabold"
              :class="route.name === 'placement' ? 'bg-white/20 text-white' : 'bg-amber-100 text-amber-900'"
            >
              {{ placement.hasVisitedOnboarding ? placement.selectedLevelLabel : 'Mới' }}
            </span>
          </RouterLink>

          <RouterLink
            to="/translate"
            @click="menuOpen = false"
            class="flex items-center justify-between rounded-2xl px-3 py-2.5 text-sm font-bold transition"
            :class="route.name === 'translate' ? 'bg-rose-600 text-white' : 'text-stone-800 hover:bg-amber-50'"
          >
            <span class="flex items-center gap-2.5">
              <Languages class="h-4 w-4" :class="route.name === 'translate' ? 'text-white' : 'text-rose-600'" />
              <span>Dịch chữ, ảnh và giọng nói</span>
            </span>
          </RouterLink>

          <RouterLink
            to="/mock-exams"
            @click="menuOpen = false"
            class="flex items-center justify-between rounded-2xl px-3 py-2.5 text-sm font-bold transition"
            :class="
              route.name === 'mock-exams' || route.name === 'mock-exam-take'
                ? 'bg-amber-500 text-stone-950'
                : 'text-stone-800 hover:bg-amber-50'
            "
          >
            <span class="flex items-center gap-2.5">
              <ClipboardCheck class="h-4 w-4" />
              <span>Thi thử HSK 1 (40 câu)</span>
            </span>
          </RouterLink>

          <RouterLink
            to="/arcade"
            @click="menuOpen = false"
            class="flex items-center justify-between rounded-2xl px-3 py-2.5 text-sm font-bold transition"
            :class="
              route.name === 'arcade' ||
              route.name === 'fishing-game' ||
              route.name === 'archery-game' ||
              route.name === 'dungeon-game'
                ? 'bg-amber-500 text-stone-950'
                : 'text-stone-800 hover:bg-amber-50'
            "
          >
            <span class="flex items-center gap-2.5">
              <Gamepad2 class="h-4 w-4" />
              <span>Mini Game &amp; Nhiệm vụ</span>
            </span>
            <span
              v-if="auth.isAuthenticated && economyStore.unclaimedQuestCount > 0"
              class="flex h-5 min-w-5 items-center justify-center rounded-full bg-rose-600 px-1.5 text-[11px] font-extrabold text-white"
            >
              {{ economyStore.unclaimedQuestCount }}
            </span>
          </RouterLink>

          <template v-if="auth.isAuthenticated">
            <RouterLink
              to="/bag"
              @click="menuOpen = false"
              class="flex items-center justify-between rounded-2xl px-3 py-2.5 text-sm font-bold transition"
              :class="route.name === 'bag' ? 'bg-amber-600 text-white' : 'text-stone-800 hover:bg-amber-50'"
            >
              <span class="flex items-center gap-2.5">
                <Backpack class="h-4 w-4" :class="route.name === 'bag' ? 'text-white' : 'text-amber-600'" />
                <span>Túi đồ</span>
              </span>
              <span
                v-if="economyStore.luckBuffRemainingSeconds > 0"
                class="rounded-full bg-emerald-500 px-2 py-0.5 text-[10px] font-black text-white"
              >
                🧪 ×2
              </span>
            </RouterLink>

            <RouterLink
              to="/friends"
              @click="menuOpen = false"
              class="flex items-center justify-between rounded-2xl px-3 py-2.5 text-sm font-bold transition"
              :class="route.name === 'friends' ? 'bg-cyan-600 text-white' : 'text-stone-800 hover:bg-cyan-50'"
            >
              <span class="flex items-center gap-2.5">
                <Users class="h-4 w-4" :class="route.name === 'friends' ? 'text-white' : 'text-cyan-600'" />
                <span>Bạn bè</span>
              </span>
            </RouterLink>

            <RouterLink
              to="/review"
              @click="menuOpen = false"
              class="flex items-center justify-between rounded-2xl px-3 py-2.5 text-sm font-bold transition"
              :class="route.name === 'review' ? 'bg-amber-500 text-stone-950' : 'text-stone-800 hover:bg-amber-50'"
            >
              <span class="flex items-center gap-2.5">
                <Sparkles class="h-4 w-4 text-rose-600" />
                <span>Ôn tập FSRS</span>
              </span>
              <span class="inline-flex items-center gap-1 rounded-full bg-amber-100 px-2 py-0.5 text-[11px] font-extrabold text-amber-900">
                <Flame class="h-3 w-3 text-amber-700" />
                {{ srsStore.summary?.streakDays ?? auth.user?.streakDays ?? 0 }}d · Ôn ({{ srsStore.summary?.dueCount ?? 0 }})
              </span>
            </RouterLink>

            <RouterLink
              to="/dashboard"
              @click="menuOpen = false"
              class="flex items-center justify-between rounded-2xl px-3 py-2.5 text-sm font-bold transition"
              :class="route.name === 'dashboard' ? 'bg-indigo-600 text-white' : 'text-stone-800 hover:bg-indigo-50'"
            >
              <span class="flex items-center gap-2.5">
                <BarChart3 class="h-4 w-4" />
                <span>Thống kê &amp; Chữ hay quên</span>
              </span>
            </RouterLink>

            <RouterLink
              v-if="auth.isAdmin"
              to="/admin"
              @click="menuOpen = false"
              class="flex items-center justify-between rounded-2xl px-3 py-2.5 text-sm font-bold transition"
              :class="route.name === 'admin' ? 'bg-stone-800 text-white' : 'text-stone-800 hover:bg-stone-100'"
            >
              <span class="flex items-center gap-2.5">
                <ShieldCheck class="h-4 w-4" />
                <span>Quản trị</span>
              </span>
            </RouterLink>

            <div class="pt-2 mt-2 border-t border-stone-200/80">
              <button
                type="button"
                @click="handleLogout"
                class="flex w-full items-center gap-2.5 rounded-2xl px-3 py-2.5 text-sm font-bold text-rose-700 hover:bg-rose-50 transition"
              >
                <LogOut class="h-4 w-4" />
                <span>Đăng xuất ({{ auth.user?.displayName }})</span>
              </button>
            </div>
          </template>

          <template v-else>
            <div class="pt-2 mt-2 border-t border-stone-200/80">
              <RouterLink
                to="/login"
                @click="menuOpen = false"
                class="holyy-btn holyy-btn-primary w-full justify-center py-2.5 text-sm"
              >
                <LogIn class="h-4 w-4" />
                <span>Đăng nhập bằng Google</span>
              </RouterLink>
            </div>
          </template>
        </div>
      </nav>
    </Transition>

    <main class="mx-auto w-full max-w-6xl flex-1 px-4 py-6 sm:px-6">
      <div v-if="showBackButton" class="mb-4">
        <button
          type="button"
          @click="goBackToRoadmap"
          class="holyy-btn holyy-btn-ghost px-3.5 py-2 text-xs"
        >
          <ArrowLeft class="h-4 w-4" />
          Quay lại
        </button>
      </div>

      <RouterView v-slot="{ Component }">
        <Transition name="holyy-fade" mode="out-in">
          <component :is="Component" />
        </Transition>
      </RouterView>
      <FoxCompanion v-if="auth.user?.equippedSkinImageUrl" :src="auth.user.equippedSkinImageUrl" />
    </main>

    <footer class="mt-10 border-t border-stone-200/80 bg-stone-50/80 backdrop-blur-xs">
      <div class="mx-auto flex max-w-6xl flex-col gap-3 px-4 py-5 text-xs text-stone-500 sm:flex-row sm:items-center sm:justify-between sm:px-6">
        <div class="flex items-center gap-2.5">
          <FoxLogo :size="24" />
          <span>
            <strong class="text-stone-800">Holyy 狐</strong> — Đồng hành chinh phục Hán tự · Giáng sinh an lành 圣诞快乐
          </span>
        </div>
        <div class="flex flex-wrap items-center gap-4 font-medium">
          <RouterLink to="/arcade" class="hover:text-rose-700">Nhiệm vụ &amp; Mini Game</RouterLink>
          <RouterLink to="/mock-exams" class="hover:text-rose-700">Thi thử HSK 1</RouterLink>
          <RouterLink to="/translate" class="hover:text-rose-700">Dịch Trung – Việt</RouterLink>
          <RouterLink to="/placement" class="hover:text-rose-700">Đo trình độ &amp; HSK</RouterLink>
          <RouterLink to="/" class="hover:text-rose-700">Lộ trình học</RouterLink>
          <RouterLink to="/review" class="hover:text-rose-700">Ôn tập FSRS</RouterLink>
        </div>
      </div>
    </footer>
    <ProfileModal />
  </div>
</template>

<style scoped>
@keyframes foxTailSway {
  0%,
  100% {
    transform: rotate(-7deg);
  }
  50% {
    transform: rotate(7deg);
  }
}

@keyframes foxTailBounce {
  0% {
    transform: translateY(0) scaleY(1) rotate(0deg);
  }
  30% {
    transform: translateY(-3px) scaleY(0.95) rotate(-6deg);
  }
  65% {
    transform: translateY(2px) scaleY(1.03) rotate(4deg);
  }
  100% {
    transform: translateY(0) scaleY(1) rotate(0deg);
  }
}

.fox-tail-anchor {
  transform-origin: top center;
  z-index: 10;
}

.fox-tail-snow-cover {
  filter: brightness(0) invert(1) drop-shadow(0 0 2px rgba(255, 255, 255, 0.5));
}

.fox-tail-snow-burst {
  position: absolute;
  inset: 0;
  pointer-events: none;
}

.fox-tail-snow-burst i {
  position: absolute;
  left: 50%;
  top: 30%;
  width: 4px;
  height: 4px;
  border-radius: 50%;
  background: #fff;
  animation: foxSnowBurst 0.85s ease-out both;
}

.fox-tail-snow-burst i:nth-child(2n) {
  width: 3px;
  height: 3px;
}

@keyframes foxSnowBurst {
  from { opacity: 1; transform: translate(0, 0) scale(1); }
  to {
    opacity: 0;
    transform: translate(var(--flake-x), var(--flake-y)) scale(0.5);
  }
}

.fox-tail-sway {
  animation: foxTailSway 3.6s ease-in-out infinite;
}

.fox-tail-bounce {
  animation: foxTailBounce 0.46s cubic-bezier(0.34, 1.56, 0.64, 1);
}

@keyframes xmasTwinkle {
  0%,
  100% {
    opacity: 0.45;
  }
  50% {
    opacity: 1;
  }
}

.xmas-bulb-twinkle {
  animation: xmasTwinkle 2.8s ease-in-out infinite;
}

.xmas-shell {
  background-image:
    radial-gradient(circle at 12% 0%, rgba(196, 62, 62, 0.06), transparent 36%),
    radial-gradient(circle at 88% 0%, rgba(46, 107, 82, 0.07), transparent 38%);
}

:global(.dark) .xmas-shell {
  background-image:
    radial-gradient(circle at 14% 0%, rgba(204, 68, 68, 0.12), transparent 38%),
    radial-gradient(circle at 86% 0%, rgba(48, 122, 92, 0.14), transparent 40%);
}
</style>
