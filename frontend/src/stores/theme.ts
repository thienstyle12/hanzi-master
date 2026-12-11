import { defineStore } from 'pinia'
import { computed, ref } from 'vue'

export type HolyyTheme = 'light' | 'dark'

const THEME_STORAGE_KEY = 'holyy_theme_v1'

function loadSavedTheme(): HolyyTheme {
  if (typeof window === 'undefined') return 'light'
  try {
    const raw = localStorage.getItem(THEME_STORAGE_KEY)
    if (raw === 'dark' || raw === 'light') return raw
  } catch {
    // ignore storage errors
  }
  return 'light'
}

export const useThemeStore = defineStore('theme', () => {
  const theme = ref<HolyyTheme>(loadSavedTheme())
  const isDark = computed(() => theme.value === 'dark')

  function applyTheme() {
    if (typeof document === 'undefined') return
    document.documentElement.classList.toggle('dark', isDark.value)
    document.documentElement.style.colorScheme = theme.value
  }

  function init() {
    theme.value = loadSavedTheme()
    applyTheme()
  }

  function setTheme(next: HolyyTheme) {
    theme.value = next
    try {
      localStorage.setItem(THEME_STORAGE_KEY, next)
    } catch {
      // ignore storage errors
    }
    applyTheme()
  }

  function toggleTheme() {
    setTheme(isDark.value ? 'light' : 'dark')
  }

  return {
    theme,
    isDark,
    init,
    setTheme,
    toggleTheme,
  }
})
