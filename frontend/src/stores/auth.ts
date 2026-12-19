import { defineStore } from 'pinia'
import { computed, ref } from 'vue'
import { authApi, type AuthResponse, type LoginPayload, type RegisterPayload, type UserProfile } from '../api/auth'
import { TOKEN_KEYS } from '../api/client'

function readStoredUser(): UserProfile | null {
  const raw = localStorage.getItem(TOKEN_KEYS.user)
  if (!raw) return null
  try {
    return JSON.parse(raw) as UserProfile
  } catch {
    return null
  }
}

export const useAuthStore = defineStore('auth', () => {
  const accessToken = ref<string | null>(localStorage.getItem(TOKEN_KEYS.access))
  const refreshToken = ref<string | null>(localStorage.getItem(TOKEN_KEYS.refresh))
  const user = ref<UserProfile | null>(readStoredUser())
  const loading = ref(false)
  const error = ref<string | null>(null)

  const isAuthenticated = computed(() => Boolean(accessToken.value && user.value))
  const isAdmin = computed(() => user.value?.role === 'ADMIN')

  function applySession(data: AuthResponse) {
    accessToken.value = data.accessToken
    refreshToken.value = data.refreshToken
    user.value = data.user
    localStorage.setItem(TOKEN_KEYS.access, data.accessToken)
    localStorage.setItem(TOKEN_KEYS.refresh, data.refreshToken)
    localStorage.setItem(TOKEN_KEYS.user, JSON.stringify(data.user))
  }

  function logout() {
    accessToken.value = null
    refreshToken.value = null
    user.value = null
    localStorage.removeItem(TOKEN_KEYS.access)
    localStorage.removeItem(TOKEN_KEYS.refresh)
    localStorage.removeItem(TOKEN_KEYS.user)
    if (typeof window !== 'undefined') {
      window.google?.accounts?.id?.disableAutoSelect?.()
    }
  }

  async function login(payload: LoginPayload) {
    loading.value = true
    error.value = null
    try {
      const data = await authApi.login(payload)
      applySession(data)
    } catch (err) {
      error.value = err instanceof Error ? err.message : 'Đăng nhập thất bại'
      throw err
    } finally {
      loading.value = false
    }
  }

  async function loginWithGoogle(idToken: string) {
    loading.value = true
    error.value = null
    try {
      const data = await authApi.loginWithGoogle(idToken)
      applySession(data)
    } catch (err) {
      error.value = err instanceof Error ? err.message : 'Đăng nhập Google thất bại'
      throw err
    } finally {
      loading.value = false
    }
  }

  async function register(payload: RegisterPayload) {
    loading.value = true
    error.value = null
    try {
      const data = await authApi.register(payload)
      applySession(data)
    } catch (err) {
      error.value = err instanceof Error ? err.message : 'Đăng ký thất bại'
      throw err
    } finally {
      loading.value = false
    }
  }

  async function init() {
    if (!accessToken.value) return
    try {
      const profile = await authApi.me()
      user.value = profile
      localStorage.setItem(TOKEN_KEYS.user, JSON.stringify(profile))
    } catch {
      if (refreshToken.value) {
        try {
          const data = await authApi.refresh(refreshToken.value)
          applySession(data)
          return
        } catch {
          logout()
        }
      } else {
        logout()
      }
    }
  }

  async function refreshProfile() {
    if (!accessToken.value) return null
    try {
      const profile = await authApi.me()
      user.value = profile
      localStorage.setItem(TOKEN_KEYS.user, JSON.stringify(profile))
      return profile
    } catch {
      return null
    }
  }

  return {
    accessToken,
    refreshToken,
    user,
    loading,
    error,
    isAuthenticated,
    isAdmin,
    login,
    loginWithGoogle,
    register,
    logout,
    init,
    refreshProfile,
  }
})
