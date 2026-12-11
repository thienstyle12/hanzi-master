import { apiFetch } from './client'

export interface DailyQuestItem {
  questCode: string
  titleVi: string
  descriptionVi: string
  categoryTag?: string
  progress: number
  target: number
  rewardCoins: number
  rewardBait?: number
  claimed: boolean
  claimable: boolean
  comingSoon: boolean
}

export interface DailyMilestoneItem {
  code: string
  titleVi: string
  requiredQuests: number
  rewardCoins: number
  rewardBait: number
  unlocked: boolean
  claimed: boolean
  claimable: boolean
}

export interface WeeklyCheckinDay {
  day: number
  rewardCoins: number
  rewardBait: number
  claimed: boolean
  isToday: boolean
}

export interface WeeklyCheckin {
  currentDay: number
  checkedInToday: boolean
  days: WeeklyCheckinDay[]
}

export interface CoinTransactionItem {
  id: number
  delta: number
  reason: string
  note: string | null
  createdAt: string
}

export interface EconomySummary {
  coins: number
  fishingBait: number
  baitPrice: number
  freeLessonLimit: number
  lessonUnlockCost: number
  completedQuestCount?: number
  totalQuestCount?: number
  unlockedLessonIds: number[]
  dailyQuests: DailyQuestItem[]
  dailyMilestones?: DailyMilestoneItem[]
  weeklyCheckin?: WeeklyCheckin
  recentTransactions: CoinTransactionItem[]
}

export interface UnlockLessonResult {
  lessonId: number
  unlocked: boolean
  costPaid: number
  remainingCoins: number
}

export type FishRarity = 'JUNK' | 'COMMON' | 'RARE' | 'SUPER_RARE' | 'MYTHIC'

export interface FishItem {
  code: string
  nameVi: string
  emoji: string
  rarity: FishRarity
  rarityLabel: string
  rateLabel: string
  sellPrice: number
  loreVi: string
  quantity: number
  totalCaught: number
  discovered: boolean
}

export interface FishingState {
  coins: number
  fishingBait: number
  baitPrice: number
  inventory: FishItem[]
  catalog: FishItem[]
}

export interface BuyBaitResult {
  quantityBought: number
  totalCost: number
  coins: number
  fishingBait: number
}

export type FishingChallengeType =
  | 'TRANSLATE_ZH_VI'
  | 'TRANSLATE_VI_ZH'
  | 'CLOZE'
  | 'REORDER'
  | 'BLIND_WRITE'

export interface FishingChallenge {
  challengeId: string
  type: FishingChallengeType
  hskScope: string
  timeLimitSeconds: number
  promptVi: string
  promptZh: string | null
  hintPinyin: string | null
  options: string[] | null
  correctAnswer: string
  reorderTokens: string[] | null
  targetChar: string | null
  radical: string | null
  strokeCount: number | null
}

export interface FishingCatchResult {
  caught: boolean
  baitRemaining: number
  coins: number
  fish: FishItem | null
  newDiscovery: boolean
}

export interface SellFishResult {
  soldCount: number
  coinsEarned: number
  coins: number
  inventory: FishItem[]
}

export interface ArcheryHitResult {
  tierIndex: number
  coinsEarned: number
  coins: number
}

export const economyApi = {
  getSummary: () => apiFetch<EconomySummary>('/api/v1/economy/summary'),
  unlockLesson: (lessonId: number) =>
    apiFetch<UnlockLessonResult>(`/api/v1/economy/lessons/${lessonId}/unlock`, { method: 'POST' }),
  claimQuest: (questCode: string) =>
    apiFetch<EconomySummary>(`/api/v1/economy/quests/${questCode}/claim`, { method: 'POST' }),
  claimMilestone: (milestoneCode: string) =>
    apiFetch<EconomySummary>(`/api/v1/economy/milestones/${milestoneCode}/claim`, { method: 'POST' }),
  claimWeeklyCheckin: () =>
    apiFetch<EconomySummary>('/api/v1/economy/weekly-checkin', { method: 'POST' }),
}

export const minigameApi = {
  getFishingState: () => apiFetch<FishingState>('/api/v1/games/fishing/state'),
  buyBait: (quantity: number) =>
    apiFetch<BuyBaitResult>('/api/v1/games/fishing/buy-bait', {
      method: 'POST',
      body: JSON.stringify({ quantity }),
    }),
  startFishingChallenge: (hskLevel: string) =>
    apiFetch<FishingChallenge>(`/api/v1/games/fishing/challenge?hskLevel=${encodeURIComponent(hskLevel)}`, {
      method: 'POST',
    }),
  resolveFishingCatch: (challengeId: string, success: boolean) =>
    apiFetch<FishingCatchResult>('/api/v1/games/fishing/catch', {
      method: 'POST',
      body: JSON.stringify({ challengeId, success }),
    }),
  sellFish: (payload: { fishCode?: string; quantity?: number; sellAll?: boolean }) =>
    apiFetch<SellFishResult>('/api/v1/games/fishing/sell', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),
  recordArcheryHit: (tierIndex: number) =>
    apiFetch<ArcheryHitResult>('/api/v1/games/archery/hit', {
      method: 'POST',
      body: JSON.stringify({ tierIndex }),
    }),
}
