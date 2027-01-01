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
  rewardTickets: number
  rewardSkinKeys: number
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

export interface LuckyWheelSlice {
  index: number
  code: string
  label: string
  rewardType: 'COIN' | 'BAIT' | 'LUCK_POTION' | 'CHALKBOARD' | string
  amount: number
  weightPercent: number
}

export interface LuckyWheelState {
  spunToday: boolean
  extraSpinCost?: number
  slices: LuckyWheelSlice[]
}

export interface LuckyWheelSpinResult {
  sliceIndex: number
  code: string
  label: string
  rewardType: 'COIN' | 'BAIT' | 'LUCK_POTION' | 'CHALKBOARD' | string
  amount: number
  freeSpin?: boolean
  costPaid?: number
  coins: number
  fishingBait: number
  luckPotions?: number
  summary: EconomySummary
}

export interface CoinTransactionItem {
  id: number
  delta: number
  reason: string
  note: string | null
  createdAt: string
}

export interface GiftMail {
  id: number
  title: string
  body: string
  sentDate: string
  rewardCoins: number
  items?: {
    fishingBait: number
    premiumBait: number
    luckPotions: number
    dungeonTickets: number
    skinKeys: number
  }
  expiresAt: string
  claimedAt: string | null
}

export interface EconomySummary {
  inbox?: GiftMail[]
  chalkboardOwned: boolean
  chalkboardActive: boolean
  coins: number
  fishingBait: number
  premiumBait?: number
  skinKeys?: number
  luckPotions?: number
  luckBuffExpiresAt?: string | null
  luckBuffRemainingSeconds?: number
  baitPrice: number
  freeLessonLimit: number
  lessonUnlockCost: number
  completedQuestCount?: number
  totalQuestCount?: number
  unlockedLessonIds: number[]
  dailyQuests: DailyQuestItem[]
  dailyMilestones?: DailyMilestoneItem[]
  weeklyCheckin?: WeeklyCheckin
  luckyWheel?: LuckyWheelState
  archeryDailyEarned?: number
  archeryDailyCap?: number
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
  zoneCode?: 'HSK1' | 'HSK2' | 'HSK3' | 'HSK4' | string
  zoneNameVi?: string
  quantity: number
  totalCaught: number
  discovered: boolean
  isItem?: boolean
  minLengthCm?: number
  maxLengthCm?: number
  shinyQuantity?: number
  shinyTotalCaught?: number
  shinyDiscovered?: boolean
  shinySellPrice?: number
}

// One unit is 0.01 percentage points, as in FishCatalog.Rates.
export interface FishingRates {
  junk: number
  common: number
  rare: number
  superRare: number
  mythic: number
}

export const baitDescriptions = {
  standard: 'Mồi câu bình dân, ước mơ cá lớn',
  premium: 'Mồi câu danh giá thu hút vô số loài thủy quái đáng yêu',
}
export const luckEffect = 'Tăng 1,5 lần tỉ lệ Hiếm, Siêu hiếm và Bí ẩn cho cả hai loại mồi.'

export interface FishingState {
  coins: number
  fishingBait: number
  premiumBait?: number
  luckPotions?: number
  luckBuffExpiresAt?: string | null
  luckBuffRemainingSeconds?: number
  baitPrice: number
  premiumBaitPrice: number
  standardRates: FishingRates
  premiumRates: FishingRates
  luckyStandardRates: FishingRates
  luckyPremiumRates: FishingRates
  inventory: FishItem[]
  catalog: FishItem[]
}

export interface UseLuckPotionResult {
  luckPotions: number
  luckBuffExpiresAt: string | null
  luckBuffRemainingSeconds: number
}

export interface BuyBaitResult {
  quantityBought: number
  totalCost: number
  coins: number
  fishingBait: number
  premiumBait: number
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
  premiumBaitRemaining?: number
  coins: number
  fish: FishItem | null
  newDiscovery: boolean
  caughtLengthCm?: number | null
  shiny?: boolean
  catchId?: number | null
}

export interface FishingCatchItem {
  id: number
  lengthCm: number | null
  shiny: boolean
  caughtAt: string | null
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
  dailyCoinsEarned: number
  dailyCoinCap: number
}

export const economyApi = {
  claimMail: (id: number) =>
    apiFetch<EconomySummary>('/api/v1/economy/mail/' + id + '/claim', { method: 'POST' }),
  setChalkboard: (active: boolean) =>
    apiFetch<EconomySummary>('/api/v1/economy/chalkboard?active=' + active, { method: 'POST' }),
  getSummary: () => apiFetch<EconomySummary>('/api/v1/economy/summary'),
  unlockLesson: (lessonId: number) =>
    apiFetch<UnlockLessonResult>(`/api/v1/economy/lessons/${lessonId}/unlock`, { method: 'POST' }),
  claimQuest: (questCode: string) =>
    apiFetch<EconomySummary>(`/api/v1/economy/quests/${questCode}/claim`, { method: 'POST' }),
  claimMilestone: (milestoneCode: string) =>
    apiFetch<EconomySummary>(`/api/v1/economy/milestones/${milestoneCode}/claim`, { method: 'POST' }),
  claimWeeklyCheckin: () =>
    apiFetch<EconomySummary>('/api/v1/economy/weekly-checkin', { method: 'POST' }),
  spinLuckyWheelTen: () =>
    apiFetch<{ rewards: LuckyWheelSlice[]; freeSpin: boolean; costPaid: number; summary: EconomySummary }>(
      '/api/v1/economy/wheel/spin-ten', { method: 'POST' },
    ),
  spinLuckyWheel: () =>
    apiFetch<LuckyWheelSpinResult>('/api/v1/economy/wheel/spin', { method: 'POST' }),
}

export const minigameApi = {
  getFishingState: () => apiFetch<FishingState>('/api/v1/games/fishing/state'),
  buyBait: (quantity: number, premium = false) =>
    apiFetch<BuyBaitResult>('/api/v1/games/fishing/buy-bait', {
      method: 'POST',
      body: JSON.stringify({ quantity, premium }),
    }),
  useLuckPotion: () =>
    apiFetch<UseLuckPotionResult>('/api/v1/games/fishing/use-luck-potion', {
      method: 'POST',
    }),
  startFishingChallenge: (hskLevel: string) =>
    apiFetch<FishingChallenge>(`/api/v1/games/fishing/challenge?hskLevel=${encodeURIComponent(hskLevel)}`, {
      method: 'POST',
    }),
  resolveFishingCatch: (challengeId: string, success: boolean, usePremiumBait = false) =>
    apiFetch<FishingCatchResult>('/api/v1/games/fishing/catch', {
      method: 'POST',
      body: JSON.stringify({ challengeId, success, usePremiumBait }),
    }),
  recordFishingMiss: (usePremiumBait = false) =>
    apiFetch<FishingCatchResult>(`/api/v1/games/fishing/miss?usePremiumBait=${usePremiumBait ? 'true' : 'false'}`, {
      method: 'POST',
    }),
  getFishingCatches: (code: string) =>
    apiFetch<FishingCatchItem[]>(`/api/v1/games/fishing/catches/${encodeURIComponent(code)}`),
  sellFish: (payload: { fishCode?: string; quantity?: number; sellAll?: boolean; shiny?: boolean; catchId?: number; rarities?: FishRarity[]; includeShiny?: boolean }) =>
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
