<script setup lang="ts">
import {
  ArrowLeft,
  BarChart3,
  BookOpen,
  ClipboardCheck,
  Coins,
  Compass,
  Eye,
  EyeOff,
  Flame,
  Gamepad2,
  Languages,
  LogIn,
  LogOut,
  Menu,
  Moon,
  ShieldCheck,
  Sparkles,
  Sun,
  X,
} from 'lucide-vue-next'
import { computed, onMounted, ref, watch } from 'vue'
import { RouterLink, RouterView, useRoute, useRouter } from 'vue-router'
import FoxLogo from './components/FoxLogo.vue'
import { useAuthStore } from './stores/auth'
import { useCurriculumStore } from './stores/curriculum'
import { useEconomyStore } from './stores/economy'
import { usePlacementStore } from './stores/placement'
import { useSrsStore } from './stores/srs'
import { useThemeStore } from './stores/theme'

const store = useCurriculumStore()
const auth = useAuthStore()
const srsStore = useSrsStore()
const economyStore = useEconomyStore()
const placement = usePlacementStore()
const themeStore = useThemeStore()
const router = useRouter()
const route = useRoute()

themeStore.init()

const menuOpen = ref(false)

const hasMenuBadge = computed(
  () =>
    auth.isAuthenticated &&
    (economyStore.unclaimedQuestCount > 0 || (srsStore.summary?.dueCount ?? 0) > 0),
)

const userInitial = computed(() => {
  const name = (auth.user?.displayName || auth.user?.email || 'U').trim()
  return name.slice(0, 1).toLowerCase()
})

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
  if (route.name === 'fishing-game' || route.name === 'archery-game') {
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
  <div class="min-h-screen flex flex-col text-stone-900">
    <header class="sticky top-0 z-30 border-b border-stone-200/80 bg-stone-50/90 backdrop-blur-md">
      <div class="mx-auto flex max-w-6xl flex-col gap-2.5 px-4 py-2.5 sm:flex-row sm:items-center sm:justify-between sm:gap-3 sm:px-6">
        <div class="flex w-full items-center justify-between gap-2 sm:w-auto">
          <RouterLink to="/" class="group flex items-center gap-2.5 shrink-0">
            <div class="transition-transform duration-300 group-hover:scale-105 group-hover:-rotate-3">
              <FoxLogo :size="40" />
            </div>
            <div>
              <div class="flex items-center gap-1.5">
                <span class="holyy-gradient-text text-lg font-extrabold tracking-tight sm:text-xl">
                  Holyy
                </span>
                <span class="holyy-seal h-5 w-5 text-[11px]" title="Holyy Hán tự">狐</span>
              </div>
              <div class="text-[11px] font-medium text-stone-500">Học chữ Hán · HSK 3.0</div>
            </div>
          </RouterLink>

          <!-- Mobile Menu Button -->
          <button
            type="button"
            @click="menuOpen = !menuOpen"
            class="holyy-nav-pill holyy-nav-pill--parchment relative px-3 py-2 sm:hidden"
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
        </div>

        <!-- Mobile: stretched full-width row with labels; Desktop: single-row right bar -->
        <div
          class="grid w-full items-center gap-2 sm:flex sm:w-auto sm:justify-end sm:gap-2.5"
          :class="auth.isAuthenticated ? 'grid-cols-3' : 'grid-cols-2'"
        >
          <button
            type="button"
            @click="store.togglePinyin"
            class="holyy-nav-pill w-full justify-center py-2 sm:w-auto sm:py-1.5"
            :class="store.showPinyin ? 'holyy-nav-pill--amber' : 'holyy-nav-pill--jade'"
            title="Mặc định ẩn Pinyin giúp bạn tập phản xạ trực tiếp với mặt chữ Hán"
          >
            <Eye v-if="store.showPinyin" class="h-3.5 w-3.5 shrink-0" />
            <EyeOff v-else class="h-3.5 w-3.5 shrink-0" />
            <span class="truncate">
              {{ store.showPinyin ? 'Hiện Pinyin' : 'Cai Pinyin' }}
            </span>
          </button>

          <RouterLink
            v-if="auth.isAuthenticated"
            to="/arcade"
            class="holyy-nav-pill holyy-nav-pill--gold w-full justify-center py-2 sm:w-auto sm:py-1.5"
            title="Số Xu hiện có của bạn (dùng để mở bài học & mua mồi câu)"
          >
            <Coins class="h-3.5 w-3.5 shrink-0 text-amber-900" />
            <span class="truncate">{{ economyStore.coins }} Xu</span>
          </RouterLink>

          <div
            v-if="auth.isAuthenticated"
            class="flex w-full min-w-0 items-center justify-center gap-1.5 rounded-xl bg-white/90 px-2.5 py-1.5 ring-1 ring-stone-200/80 sm:w-auto sm:justify-start sm:rounded-full sm:py-1"
          >
            <img
              v-if="auth.user?.avatarUrl"
              :src="auth.user.avatarUrl"
              :alt="auth.user.displayName"
              referrerpolicy="no-referrer"
              class="h-6 w-6 shrink-0 rounded-full object-cover ring-1 ring-rose-200"
            />
            <span
              v-else
              class="flex h-6 w-6 shrink-0 items-center justify-center rounded-full bg-violet-600 text-xs font-extrabold text-white"
            >
              {{ userInitial }}
            </span>
            <span class="max-w-[96px] truncate text-xs font-semibold text-stone-800 sm:max-w-[120px] sm:pr-1">
              {{ auth.user?.displayName }}
            </span>
          </div>

          <RouterLink
            v-else
            to="/login"
            class="holyy-nav-pill holyy-nav-pill--ink w-full justify-center py-2 sm:w-auto sm:px-3.5 sm:py-1.5"
          >
            <LogIn class="h-3.5 w-3.5 shrink-0 text-amber-300" />
            <span>Đăng nhập</span>
          </RouterLink>

          <!-- Desktop Menu Button -->
          <button
            type="button"
            @click="menuOpen = !menuOpen"
            class="holyy-nav-pill holyy-nav-pill--parchment relative hidden px-2.5 sm:inline-flex"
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
        </div>
      </div>
    </header>

    <!-- 3-Bar Hamburger Menu Backdrop & Dropdown -->
    <div
      v-if="menuOpen"
      class="fixed inset-0 z-40 bg-stone-950/20 backdrop-blur-[1px]"
      @click="menuOpen = false"
    />
    <Transition name="holyy-fade">
      <nav
        v-if="menuOpen"
        class="fixed right-4 top-16 sm:right-6 z-50 w-72 sm:w-80 rounded-3xl border border-stone-200 bg-[#FFFDF8] p-4 shadow-2xl space-y-2"
        aria-label="Menu tính năng Holyy"
      >
        <div class="flex items-center justify-between px-2 pb-1.5 border-b border-stone-200/80">
          <div class="flex items-center gap-2">
            <FoxLogo :size="22" />
            <span class="text-xs font-extrabold uppercase tracking-wider text-stone-600">
              Menu tính năng Holyy
            </span>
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
          <!-- Light / Dark Theme Toggle inside Menu -->
          <button
            type="button"
            @click="themeStore.toggleTheme"
            class="flex w-full items-center justify-between rounded-2xl px-3 py-2.5 text-sm font-bold transition"
            :class="themeStore.isDark ? 'text-stone-100 hover:bg-stone-800/70' : 'text-stone-800 hover:bg-amber-50'"
          >
            <span class="flex items-center gap-2.5">
              <Moon v-if="themeStore.isDark" class="h-4 w-4 text-amber-400" />
              <Sun v-else class="h-4 w-4 text-amber-600" />
              <span>{{ themeStore.isDark ? 'Giao diện Tối' : 'Giao diện Sáng' }}</span>
            </span>
            <span
              class="holyy-switch-track relative inline-flex h-5 w-9 shrink-0 items-center rounded-full transition-colors"
              :class="{ 'holyy-switch-track--on': themeStore.isDark }"
            >
              <span
                class="holyy-switch-thumb inline-block h-4 w-4 transform rounded-full transition-transform"
                :class="themeStore.isDark ? 'translate-x-4' : 'translate-x-0.5'"
              />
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
              <span>Dịch AI (Chữ · Ảnh · Voice)</span>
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
              route.name === 'arcade' || route.name === 'fishing-game' || route.name === 'archery-game'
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
                <span>Đăng nhập / Đăng ký</span>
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
    </main>

    <footer class="mt-10 border-t border-stone-200/80 bg-stone-50/80 backdrop-blur-xs">
      <div class="mx-auto flex max-w-6xl flex-col gap-3 px-4 py-5 text-xs text-stone-500 sm:flex-row sm:items-center sm:justify-between sm:px-6">
        <div class="flex items-center gap-2.5">
          <FoxLogo :size="24" />
          <span>
            <strong class="text-stone-800">Holyy 狐</strong> — Đồng hành chinh phục Hán tự &amp; HSK 3.0 bằng FSRS-4.5
          </span>
        </div>
        <div class="flex flex-wrap items-center gap-4 font-medium">
          <RouterLink to="/arcade" class="hover:text-rose-700">Nhiệm vụ &amp; Mini Game</RouterLink>
          <RouterLink to="/mock-exams" class="hover:text-rose-700">Thi thử HSK 1</RouterLink>
          <RouterLink to="/translate" class="hover:text-rose-700">Dịch AI</RouterLink>
          <RouterLink to="/placement" class="hover:text-rose-700">Đo trình độ &amp; HSK</RouterLink>
          <RouterLink to="/" class="hover:text-rose-700">Lộ trình học</RouterLink>
          <RouterLink to="/review" class="hover:text-rose-700">Ôn tập FSRS</RouterLink>
        </div>
      </div>
    </footer>
  </div>
</template>
