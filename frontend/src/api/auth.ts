import { apiFetch } from './client'

export type UserRole = 'USER' | 'ADMIN'
export type AuthProvider = 'LOCAL' | 'GOOGLE'

export interface UserProfile {
  id: number
  email: string
  displayName: string
  role: UserRole
  streakDays: number
  avatarUrl?: string | null
  authProvider?: AuthProvider
  equippedSkinCode?: string | null
  equippedSkinImageUrl?: string | null
  equippedSkinRarity?: 'D' | 'C' | 'B' | 'A' | 'S' | null
  skinKeys?: number
  premiumBait?: number
  aquariumTier?: 'SMALL' | 'MEDIUM' | 'LARGE' | string
}

export interface AuthResponse {
  accessToken: string
  refreshToken: string
  user: UserProfile
}

export interface AuthProvidersResponse {
  googleEnabled: boolean
  googleClientId: string
}

export const authApi = {
  getProviders: () => apiFetch<AuthProvidersResponse>('/api/v1/auth/providers'),
  loginWithGoogle: (idToken: string) =>
    apiFetch<AuthResponse>('/api/v1/auth/google', {
      method: 'POST',
      body: JSON.stringify({ idToken }),
    }),
  refresh: (refreshToken: string) =>
    apiFetch<AuthResponse>('/api/v1/auth/refresh', {
      method: 'POST',
      body: JSON.stringify({ refreshToken }),
    }),
  me: () => apiFetch<UserProfile>('/api/v1/auth/me'),
}
