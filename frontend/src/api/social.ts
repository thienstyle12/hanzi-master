import { apiFetch } from './client'
import type { FishRarity } from './economy'

export type SkinRarity = 'D' | 'C' | 'B' | 'A' | 'S'

export interface SkinItem {
  code: string
  nameVi: string
  rarity: SkinRarity
  rarityLabel: string
  borderColorHex: string
  rateLabel: string
  imageUrl: string
  owned: boolean
  quantity: number
  equipped: boolean
}

export interface SkinSpinResponse {
  wonSkin: SkinItem
  isNew: boolean
  duplicateBonusCoins: number
  remainingKeys: number
  coins: number
  winnerReelIndex: number
  reelItems: SkinItem[]
}

export interface AquariumSlotItem {
  slotType: 'CREATURE' | 'ITEM'
  slotIndex: number
  fishCode: string
  nameVi: string
  emoji: string
  rarity: FishRarity
  rarityLabel: string
  lengthCm: number
  isItem: boolean
  shiny?: boolean
  posX?: number | null
  posY?: number | null
}

export interface AquariumState {
  tier: 'SMALL' | 'MEDIUM' | 'LARGE'
  tierLabel: string
  maxLengthCm: number
  maxCreatures: number
  maxItems: number
  nextTier: string | null
  upgradeCost: number | null
  slots: AquariumSlotItem[]
}

export interface UnlockedCatchOption {
  code: string
  nameVi: string
  emoji: string
  rarity: FishRarity
  rarityLabel: string
  isItem: boolean
  minLengthCm: number
  maxLengthCm: number
  fitsCurrentTank: boolean
  shinyDiscovered?: boolean
  quantity: number
  shinyQuantity: number
}

export interface PublicUserHeader {
  id: number
  displayName: string
  email: string
  streakDays: number
  coins: number
  skinKeys: number
  premiumBait: number
  avatarUrl?: string | null
  equippedSkinCode?: string | null
  equippedSkinImageUrl?: string | null
  equippedSkinRarity?: SkinRarity | null
}

export interface SocialProfileResponse {
  user: PublicUserHeader
  isSelf: boolean
  skins: SkinItem[]
  aquarium: AquariumState
  catchOptions: UnlockedCatchOption[]
}

export interface FriendEntry {
  friendshipId: number
  userId: number
  displayName: string
  email: string
  streakDays: number
  avatarUrl?: string | null
  equippedSkinCode?: string | null
  equippedSkinImageUrl?: string | null
  equippedSkinRarity?: SkinRarity | null
  aquariumTier: string
  since: string
}

export interface FriendsOverviewResponse {
  friends: FriendEntry[]
  incomingRequests: FriendEntry[]
  outgoingRequests: FriendEntry[]
}

export interface UserSearchResult {
  userId: number
  displayName: string
  email: string
  avatarUrl?: string | null
  equippedSkinImageUrl?: string | null
  equippedSkinRarity?: SkinRarity | null
  relationshipStatus: 'NONE' | 'FRIEND' | 'PENDING_OUT' | 'PENDING_IN'
  friendshipId?: number | null
}

export const socialApi = {
  getOwnProfile: () => apiFetch<SocialProfileResponse>('/api/v1/social/profile'),
  getPublicProfile: (userId: number) =>
    apiFetch<SocialProfileResponse>(`/api/v1/social/profile/${userId}`),
  updateDisplayName: (displayName: string) =>
    apiFetch<SocialProfileResponse>('/api/v1/social/profile/name', {
      method: 'PATCH',
      body: JSON.stringify({ displayName }),
    }),
  spinSkinRoulette: () =>
    apiFetch<SkinSpinResponse>('/api/v1/social/skins/spin', { method: 'POST' }),
  equipSkin: (skinCode: string | null) =>
    apiFetch<SocialProfileResponse>('/api/v1/social/skins/equip', {
      method: 'POST',
      body: JSON.stringify({ skinCode }),
    }),
  upgradeAquarium: () =>
    apiFetch<SocialProfileResponse>('/api/v1/social/aquarium/upgrade', {
      method: 'POST',
    }),
  placeInAquarium: (
    slotType: 'CREATURE' | 'ITEM',
    slotIndex: number,
    fishCode: string | null,
    shiny = false,
    posX?: number,
    posY?: number,
  ) =>
    apiFetch<SocialProfileResponse>('/api/v1/social/aquarium/place', {
      method: 'POST',
      body: JSON.stringify({ slotType, slotIndex, fishCode, shiny, posX, posY }),
    }),
  moveAquariumItem: (slotIndex: number, posX: number, posY: number) =>
    apiFetch<SocialProfileResponse>('/api/v1/social/aquarium/items/position', {
      method: 'PATCH',
      body: JSON.stringify({ slotIndex, posX, posY }),
    }),
  getFriends: () => apiFetch<FriendsOverviewResponse>('/api/v1/social/friends'),
  searchUsers: (q: string) =>
    apiFetch<UserSearchResult[]>(`/api/v1/social/users/search?q=${encodeURIComponent(q)}`),
  sendFriendRequest: (targetUserId: number) =>
    apiFetch<FriendsOverviewResponse>('/api/v1/social/friends/request', {
      method: 'POST',
      body: JSON.stringify({ targetUserId }),
    }),
  acceptFriendRequest: (friendshipId: number) =>
    apiFetch<FriendsOverviewResponse>(`/api/v1/social/friends/${friendshipId}/accept`, {
      method: 'POST',
    }),
  declineFriendRequest: (friendshipId: number) =>
    apiFetch<FriendsOverviewResponse>(`/api/v1/social/friends/${friendshipId}/decline`, {
      method: 'POST',
    }),
  removeFriend: (friendshipId: number) =>
    apiFetch<FriendsOverviewResponse>(`/api/v1/social/friends/${friendshipId}`, {
      method: 'DELETE',
    }),
}
