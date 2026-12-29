<script setup lang="ts">
import RewardText from '../components/RewardText.vue'
import RewardIcon from '../components/RewardIcon.vue'
import { showCoinChange } from '../utils/showCoinChange'
import { computed, nextTick, onBeforeUnmount, onMounted, ref } from 'vue'
import FishingLandscape from '../components/FishingLandscape.vue'
import BaitShop from '../components/BaitShop.vue'
import { Volume2, VolumeX, X } from 'lucide-vue-next'
import type HanziWriter from 'hanzi-writer'
import { useWritingTheme } from '../utils/writingTheme'
import { createFishingAudio } from '../utils/fishingAudio'
import {
  minigameApi,
  luckEffect,
  type FishItem,
  type FishRarity,
  type FishingCatchResult,
  type FishingChallenge,
  type FishingState,
  type SellFishResult,
} from '../api/economy'
import { useEconomyStore } from '../stores/economy'
import { useMusicStore } from '../stores/music'
import { usePlacementStore } from '../stores/placement'
import FishArtwork from '../components/FishArtwork.vue'
import CitrusSpin from '../components/CitrusSpin.vue'
import FishingDialog from '../components/FishingDialog.vue'
import potionIcon from '../assets/minigames/wheel-potion.svg'
import shopIcon from '../assets/minigames/fishing-shop-color.png'
import bookIcon from '../assets/minigames/fishing-book-color.png'
import FishDetailModal from '../components/FishDetailModal.vue'
import { getFishArtSpec, getShinyArtSpec } from '../data/fishArtworkCatalog'
import FishingSchool from '../components/FishingSchool.vue'

type Phase = 'IDLE' | 'CASTING' | 'WAITING' | 'TIMING' | 'LOADING_CHALLENGE' | 'CHALLENGE' | 'RESULT'
type FishingPanel = 'shop' | 'codex'
const fishingLevels = ['HSK1', 'HSK2', 'HSK3', 'HSK4'] as const
type HskFishingZone = typeof fishingLevels[number]

interface AmbientFish {
  code: string
  topPct: number
  size: number
  durationSec: number
  delaySec: number
  direction: 'ltr' | 'rtl'
  opacity: number
  tiltDeg: number
}

interface AmbientBubble {
  leftPct: number
  bottomPct: number
  size: number
  durationSec: number
  delaySec: number
  opacity: number
}

const { createWriter, chalkboard } = useWritingTheme()

const AMBIENT_BUBBLES: AmbientBubble[] = [
  { leftPct: 14, bottomPct: 8, size: 3.5, durationSec: 11, delaySec: 0, opacity: 0.45 },
  { leftPct: 26, bottomPct: 18, size: 2.5, durationSec: 13, delaySec: 2.4, opacity: 0.35 },
  { leftPct: 38, bottomPct: 5, size: 4, durationSec: 10, delaySec: 4.1, opacity: 0.4 },
  { leftPct: 51, bottomPct: 12, size: 3, durationSec: 12, delaySec: 1.5, opacity: 0.5 },
  { leftPct: 62, bottomPct: 20, size: 2.5, durationSec: 14, delaySec: 3.2, opacity: 0.35 },
  { leftPct: 74, bottomPct: 9, size: 3.8, durationSec: 11.5, delaySec: 5.5, opacity: 0.42 },
  { leftPct: 84, bottomPct: 16, size: 2.8, durationSec: 13.5, delaySec: 0.8, opacity: 0.38 },
  { leftPct: 45, bottomPct: 28, size: 2.2, durationSec: 15, delaySec: 6.2, opacity: 0.32 },
  { leftPct: 69, bottomPct: 34, size: 2.6, durationSec: 12.5, delaySec: 7.4, opacity: 0.3 },
]

const FISHING_ZONES: Record<
  HskFishingZone,
  {
    code: HskFishingZone
    shortLabel: string
    buttonLabel: string
    titleVi: string
    emoji: string
    depthLabel: string
    skyTop: string
    skyBottom: string
    waterTop: string
    waterMid: string
    waterDeep: string
    waveColor: string
    rayColor: string
    ambientFish: AmbientFish[]
    rodTip: { x: number; y: number }
    idleBobber: { x: number; y: number }
    waterSpot: { x: number; y: number }
    castCtrl: { x: number; y: number }
  }
> = {
  HSK1: {
    code: 'HSK1',
    shortLabel: 'HSK 1',
    buttonLabel: 'HSK 1',
    titleVi: 'Ao Làng Hoàng Hôn',
    emoji: '🌅',
    depthLabel: '9m',
    skyTop: '#F9D6AF',
    skyBottom: '#FFC080',
    waterTop: '#E0BD8D',
    waterMid: '#B4A579',
    waterDeep: '#817C59',
    waveColor: '#DDD6BD',
    rayColor: '#FFF5B8',
    ambientFish: [
      { code: 'GOBY_FISH', topPct: 34, size: 42, durationSec: 22, delaySec: -4, direction: 'ltr', opacity: 0.82, tiltDeg: 4 },
      { code: 'TILAPIA', topPct: 48, size: 50, durationSec: 26, delaySec: -14, direction: 'rtl', opacity: 0.86, tiltDeg: -3 },
      { code: 'KOI_LOTUS', topPct: 62, size: 58, durationSec: 30, delaySec: -8, direction: 'ltr', opacity: 0.9, tiltDeg: 2 },
      { code: 'RIVER_CARP', topPct: 74, size: 46, durationSec: 24, delaySec: -18, direction: 'rtl', opacity: 0.78, tiltDeg: -4 },
      { code: 'SQUID_MINI', topPct: 38, size: 34, durationSec: 28, delaySec: -11, direction: 'rtl', opacity: 0.65, tiltDeg: 6 },
      { code: 'GOLD_SEAHORSE', topPct: 55, size: 30, durationSec: 25, delaySec: -20, direction: 'ltr', opacity: 0.68, tiltDeg: -2 },
    ],
    rodTip: { x: 186, y: 106 },
    idleBobber: { x: 196, y: 248 },
    waterSpot: { x: 240, y: 300 },
    castCtrl: { x: 222, y: 204 },
  },
  HSK2: {
    code: 'HSK2',
    shortLabel: 'HSK 2',
    buttonLabel: 'HSK 2',
    titleVi: 'Suối Rừng Bích Ngọc',
    emoji: '🏞️',
    depthLabel: '16m',
    skyTop: '#DCE7E2',
    skyBottom: '#C4D7D0',
    waterTop: '#A6C0B9',
    waterMid: '#7FA19B',
    waterDeep: '#5A7B78',
    waveColor: '#C5DBD4',
    rayColor: '#E6F9E8',
    ambientFish: [
      { code: 'H2_MINNOW', topPct: 33, size: 40, durationSec: 21, delaySec: -3, direction: 'rtl', opacity: 0.82, tiltDeg: -3 },
      { code: 'H2_JADE_TROUT', topPct: 47, size: 52, durationSec: 25, delaySec: -12, direction: 'ltr', opacity: 0.88, tiltDeg: 2 },
      { code: 'H2_GOLD_BARBEL', topPct: 60, size: 46, durationSec: 28, delaySec: -19, direction: 'rtl', opacity: 0.82, tiltDeg: -2 },
      { code: 'H2_WATERFALL_KOI', topPct: 73, size: 60, durationSec: 32, delaySec: -7, direction: 'ltr', opacity: 0.86, tiltDeg: 3 },
      { code: 'H2_STREAM_LOACH', topPct: 42, size: 44, durationSec: 27, delaySec: -5, direction: 'ltr', opacity: 0.68, tiltDeg: 5 },
      { code: 'H2_SILVER_MULLET', topPct: 66, size: 38, durationSec: 23, delaySec: -9, direction: 'rtl', opacity: 0.64, tiltDeg: -4 },
    ],
    rodTip: { x: 186, y: 106 },
    idleBobber: { x: 198, y: 244 },
    waterSpot: { x: 244, y: 302 },
    castCtrl: { x: 224, y: 200 },
  },
  HSK4: {
    code: 'HSK4',
    shortLabel: 'HSK 4',
    buttonLabel: 'HSK 4',
    titleVi: 'Rừng Rậm Amazon',
    emoji: '🌴',
    depthLabel: '45m',
    skyTop: '#80CBB5',
    skyBottom: '#FFE7A2',
    waterTop: '#84B58A',
    waterMid: '#367966',
    waterDeep: '#103D42',
    waveColor: '#D5E79D',
    rayColor: '#FFF4AD',
    ambientFish: [
      { code: 'H4_CARDINAL', topPct: 35, size: 36, durationSec: 18, delaySec: -5, direction: 'ltr', opacity: 0.84, tiltDeg: 3 },
      { code: 'H4_PIRANHA', topPct: 44, size: 45, durationSec: 22, delaySec: -20, direction: 'rtl', opacity: 0.86, tiltDeg: -3 },
      { code: 'H4_PINK_DOLPHIN', topPct: 55, size: 85, durationSec: 32, delaySec: -14, direction: 'ltr', opacity: 0.85, tiltDeg: 3 },
      { code: 'H4_ARAPAIMA', topPct: 67, size: 95, durationSec: 34, delaySec: -7, direction: 'rtl', opacity: 0.78, tiltDeg: -2 },
      { code: 'H4_ANGELFISH', topPct: 39, size: 38, durationSec: 24, delaySec: -2, direction: 'rtl', opacity: 0.68, tiltDeg: -5 },
      { code: 'H4_STINGRAY', topPct: 80, size: 62, durationSec: 31, delaySec: -13, direction: 'ltr', opacity: 0.74, tiltDeg: 1 },
    ],
    rodTip: { x: 186, y: 106 },
    idleBobber: { x: 196, y: 242 },
    waterSpot: { x: 238, y: 308 },
    castCtrl: { x: 220, y: 196 },
  },
  HSK3: {
    code: 'HSK3',
    shortLabel: 'HSK 3',
    buttonLabel: 'HSK 3',
    titleVi: 'Đảo Biển San Hô',
    emoji: '🏝️',
    depthLabel: '31m',
    skyTop: '#485E82',
    skyBottom: '#CCA9AB',
    waterTop: '#899FBF',
    waterMid: '#617FA1',
    waterDeep: '#425D7F',
    waveColor: '#BAC6D8',
    rayColor: '#FFF8B8',
    ambientFish: [
      { code: 'H3_MACKEREL_SILVER', topPct: 33, size: 44, durationSec: 22, delaySec: -5, direction: 'ltr', opacity: 0.84, tiltDeg: 3 },
      { code: 'H3_CLOWNFISH', topPct: 44, size: 38, durationSec: 25, delaySec: -20, direction: 'rtl', opacity: 0.86, tiltDeg: -3 },
      { code: 'H3_SHARK_WHALE', topPct: 55, size: 68, durationSec: 32, delaySec: -14, direction: 'ltr', opacity: 0.85, tiltDeg: 3 },
      { code: 'H3_MANTA_RAY', topPct: 67, size: 66, durationSec: 34, delaySec: -7, direction: 'rtl', opacity: 0.78, tiltDeg: -2 },
      { code: 'H3_FLYING_FISH', topPct: 39, size: 36, durationSec: 20, delaySec: -2, direction: 'rtl', opacity: 0.68, tiltDeg: -5 },
      { code: 'H3_BOTTLENOSE_MINI', topPct: 76, size: 54, durationSec: 31, delaySec: -13, direction: 'ltr', opacity: 0.74, tiltDeg: 1 },
    ],
    rodTip: { x: 186, y: 106 },
    idleBobber: { x: 196, y: 242 },
    waterSpot: { x: 238, y: 308 },
    castCtrl: { x: 220, y: 196 },
  },
}

const INTRO_DISMISSED_KEY = 'holyy_fishing_intro_dismissed_v1'

const introDismissed = ref(
  typeof window !== 'undefined' && localStorage.getItem(INTRO_DISMISSED_KEY) === '1',
)
const musicStore = useMusicStore()
const musicEnabled = computed(() => musicStore.enabled)

const fishingAudio = createFishingAudio()

function toggleMusic() {
  musicStore.toggleMusic()
}

function dismissIntroBanner() {
  introDismissed.value = true
  try {
    localStorage.setItem(INTRO_DISMISSED_KEY, '1')
  } catch {
    // ignore storage errors
  }
}

const economyStore = useEconomyStore()
const placementStore = usePlacementStore()

const fishingState = ref<FishingState | null>(null)
const initialZone: HskFishingZone = placementStore.selectedLevel
const selectedHsk = ref<HskFishingZone>(initialZone)
const codexZoneFilter = ref<'ALL' | HskFishingZone>(initialZone)
const codexCategoryFilter = ref<'all' | 'creature' | 'item'>('all')
const selectedCodexSpecies = ref<FishItem | null>(null)
const codexPreviewShiny = ref(false)
const activeZone = computed(() => FISHING_ZONES[selectedHsk.value])
const phase = ref<Phase>('IDLE')
const activeTab = ref<FishingPanel | null>(null)
const loadingState = ref(false)
const busyAction = ref(false)
const statusText = ref('Sẵn sàng thả cần! Khi mặt hồ động, canh đúng nhịp để giật cá.')
const toastMsg = ref<string | null>(null)
const toastKind = ref<'info' | 'success' | 'warn'>('info')

// Timing gauge bar state (green sweet spot) & 15s challenge timer
const markerPos = ref(0)
const sweetSpotStart = ref(38)
const sweetSpotWidth = ref(22)
const markerInSweetSpot = computed(
  () =>
    markerPos.value >= sweetSpotStart.value - 1.5 &&
    markerPos.value <= sweetSpotStart.value + sweetSpotWidth.value + 1.5
)
const challenge = ref<FishingChallenge | null>(null)
const challengeTimeLeft = ref(15)
const challengeTotalTime = ref(15)
const selectedOption = ref<string | null>(null)
const selectedTokenIndices = ref<number[]>([])
const catchResult = ref<FishingCatchResult | null>(null)
const catchArt = ref<HTMLElement>()
const shopButton = ref<HTMLButtonElement>()
const stowing = ref(false)
const detailKey = ref<string | null>(null)
const blindChars = ref<string[]>([])
const blindCharIndex = ref(0)
const detailEntry = computed(() => basketEntries.value.find((e) => e.key === detailKey.value) ?? null)

const confirmingSale = ref(false)
function sellEntry(entry: BasketEntry, confirmed = false) {
  const precious = entry.isShiny || entry.item.rarity === 'SUPER_RARE' || entry.item.rarity === 'MYTHIC'
  if (precious && !confirmed) {
    confirmingSale.value = true
    return
  }
  confirmingSale.value = false
  void handleSellFish(entry.item, entry.qty, entry.isShiny)
}

// Animated bobber coordinates & water splash state
const bobberX = ref(FISHING_ZONES[initialZone].idleBobber.x)
const bobberY = ref(FISHING_ZONES[initialZone].idleBobber.y)
const splashActive = ref(false)
const approachMs = 850
const approachDelayMs = ref(0)
const writerContainer = ref<HTMLElement | null>(null)
let writerInstance: ReturnType<typeof HanziWriter.create> | null = null

let biteTimer: number | null = null
let escapeTimer: number | null = null
let timingRaf: number | null = null
let countdownTimer: number | null = null
let toastTimer: number | null = null
let castRaf: number | null = null
let splashTimer: number | null = null
let blindAdvanceTimer: number | null = null
let luckBuffTicker: number | null = null

const coins = computed(() => fishingState.value?.coins ?? economyStore.coins)
const bait = computed(() => fishingState.value?.fishingBait ?? economyStore.fishingBait)
const premiumBait = computed(() => fishingState.value?.premiumBait ?? 0)
const luckPotions = computed(() => fishingState.value?.luckPotions ?? economyStore.luckPotions)
const luckBuffRemainingSec = ref(0)
let luckDeadline = 0
function setLuckTimer(seconds: number) {
  luckDeadline = Date.now() + Math.max(0, seconds) * 1000
  updateLuckTimer()
}
function updateLuckTimer() {
  luckBuffRemainingSec.value = Math.max(0, Math.ceil((luckDeadline - Date.now()) / 1000))
}
const usePremiumBait = ref(false)
const baitPrice = computed(() => fishingState.value?.baitPrice ?? 20)
const inventory = computed(() => fishingState.value?.inventory ?? [])
const catalog = computed(() => fishingState.value?.catalog ?? [])

function formatCountdown(totalSec: number): string {
  const safe = Math.max(0, Math.floor(totalSec))
  const m = Math.floor(safe / 60)
  const s = safe % 60
  return `${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}`
}

function openCodexSpecies(species: FishItem) {
  codexPreviewShiny.value = false
  selectedCodexSpecies.value = species
}

const discoveredCount = computed(() => catalog.value.filter((f) => f.discovered).length)
const filteredCodexCatalog = computed(() =>
  catalog.value.filter((f) => {
    const zoneMatch = codexZoneFilter.value === 'ALL' || (f.zoneCode || 'HSK1') === codexZoneFilter.value
    const catMatch =
      codexCategoryFilter.value === 'all' || getFishArtSpec(f.code).category === codexCategoryFilter.value
    return zoneMatch && catMatch
  }),
)
const discoveredFilteredCount = computed(() => filteredCodexCatalog.value.filter((f) => f.discovered).length)
function discoveredCountForZone(zone: HskFishingZone) {
  return catalog.value.filter((f) => (f.zoneCode || 'HSK1') === zone && f.discovered).length
}
function totalCountForZone(zone: HskFishingZone) {
  return catalog.value.filter((f) => (f.zoneCode || 'HSK1') === zone).length || 36
}
interface BasketEntry {
  key: string
  item: FishItem
  isShiny: boolean
  qty: number
  unitPrice: number
}

const basketEntries = computed<BasketEntry[]>(() => {
  const list: BasketEntry[] = []
  for (const f of inventory.value) {
    if (getFishArtSpec(f.code).category === 'creature' && (f.shinyQuantity ?? 0) > 0) {
      list.push({
        key: `${f.code}-shiny`,
        item: f,
        isShiny: true,
        qty: f.shinyQuantity ?? 0,
        unitPrice: f.shinySellPrice ?? f.sellPrice * 3,
      })
    }
    if (f.quantity > 0) {
      list.push({
        key: `${f.code}-normal`,
        item: f,
        isShiny: false,
        qty: f.quantity,
        unitPrice: f.sellPrice,
      })
    }
  }
  return list
})

const assembledReorderText = computed(() => {
  if (!challenge.value?.reorderTokens) return ''
  return selectedTokenIndices.value.map((idx) => challenge.value!.reorderTokens![idx]).join('')
})

const challengeProgressPct = computed(() => {
  if (challengeTotalTime.value <= 0) return 0
  return Math.max(0, Math.min(100, (challengeTimeLeft.value / challengeTotalTime.value) * 100))
})

function rarityStyle(rarity: FishRarity) {
  switch (rarity) {
    case 'MYTHIC':
      return {
        badge: 'bg-gradient-to-r from-[#7C2D12] via-[#B91C1C] to-[#9333EA] text-white border-[#F59E0B]',
        card: 'bg-gradient-to-br from-[#FFF4EB] via-[#FDF2FF] to-[#FFFBEB] border-[#D97706]',
        text: 'text-[#9A3412]',
      }
    case 'SUPER_RARE':
      return {
        badge: 'bg-[#FFF3CD] text-[#92400E] border-[#EAB308]',
        card: 'bg-gradient-to-br from-[#FFFBEB] to-[#FEF3C7] border-[#F59E0B]',
        text: 'text-[#B45309]',
      }
    case 'RARE':
      return {
        badge: 'bg-[#EEF2FF] text-[#3730A3] border-[#A5B4FC]',
        card: 'bg-gradient-to-br from-[#F5F7FF] to-[#EEF2FF] border-[#818CF8]',
        text: 'text-[#4338CA]',
      }
    case 'COMMON':
      return {
        badge: 'bg-[#ECFDF5] text-[#065F46] border-[#6EE7B7]',
        card: 'bg-[#F3FCF8] border-[#6EE7B7]',
        text: 'text-[#047857]',
      }
    default:
      return {
        badge: 'bg-[#F5EFE6] text-[#6B5A4E] border-[#D6C7B2]',
        card: 'bg-[#FAF6F0] border-[#D6C7B2]',
        text: 'text-[#6B5A4E]',
      }
  }
}

function rarityTileStyle(rarity: FishRarity, discovered = true) {
  switch (rarity) {
    case 'MYTHIC':
      return {
        tile: discovered
          ? 'bg-gradient-to-br from-[#7E22CE]/75 via-[#BE185D]/65 to-[#D97706]/65 border-[#FDE047] shadow-[0_0_18px_rgba(232,121,249,0.45)] hover:brightness-110'
          : 'bg-gradient-to-br from-[#4C1D95]/55 via-[#831843]/50 to-[#78350F]/45 border-[#FDE047]/65 hover:brightness-110',
        showcase: 'bg-gradient-to-br from-[#7E22CE]/80 via-[#BE185D]/70 to-[#D97706]/70 border-[#FDE047]',
        pill: 'bg-[#FDE047]/95 text-[#6B21A8]',
        qText: 'text-[#FDE047]',
      }
    case 'SUPER_RARE':
      return {
        tile: discovered
          ? 'bg-gradient-to-br from-[#D97706]/75 to-[#F59E0B]/60 border-[#FDE047]/90 shadow-[0_0_14px_rgba(251,191,36,0.35)] hover:brightness-110'
          : 'bg-gradient-to-br from-[#78350F]/55 to-[#92400E]/45 border-[#FDE047]/55 hover:brightness-110',
        showcase: 'bg-gradient-to-br from-[#D97706]/80 to-[#F59E0B]/65 border-[#FDE047]',
        pill: 'bg-[#FEF08A]/95 text-[#78350F]',
        qText: 'text-[#FEF08A]',
      }
    case 'RARE':
      return {
        tile: discovered
          ? 'bg-gradient-to-br from-[#2563EB]/65 to-[#4338CA]/55 border-[#93C5FD]/85 hover:brightness-110'
          : 'bg-gradient-to-br from-[#1E3A8A]/50 to-[#312E81]/45 border-[#93C5FD]/50 hover:brightness-110',
        showcase: 'bg-gradient-to-br from-[#2563EB]/75 to-[#4338CA]/65 border-[#93C5FD]',
        pill: 'bg-[#DBEAFE]/95 text-[#1E3A8A]',
        qText: 'text-[#BFDBFE]',
      }
    case 'COMMON':
      return {
        tile: discovered
          ? 'bg-gradient-to-br from-[#0F766E]/65 to-[#059669]/55 border-[#5EEAD4]/75 hover:brightness-110'
          : 'bg-gradient-to-br from-[#134E4A]/50 to-[#065F46]/45 border-[#5EEAD4]/45 hover:brightness-110',
        showcase: 'bg-gradient-to-br from-[#0F766E]/75 to-[#059669]/65 border-[#5EEAD4]',
        pill: 'bg-[#CCFBF1]/95 text-[#0F766E]',
        qText: 'text-[#99F6E4]',
      }
    default:
      return {
        tile: discovered
          ? 'bg-[#64748B]/55 border-[#CBD5E1]/55 hover:bg-[#64748B]/70'
          : 'bg-[#334155]/45 border-[#94A3B8]/35 hover:bg-[#334155]/60',
        showcase: 'bg-[#64748B]/65 border-[#CBD5E1]/70',
        pill: 'bg-white/85 text-[#334155]',
        qText: 'text-white/75',
      }
  }
}

function closePanel() {
  activeTab.value = null
  detailKey.value = null
  toastMsg.value = null
}

function showToast(msg: string, kind: 'info' | 'success' | 'warn' = 'info') {
  toastMsg.value = msg
  toastKind.value = kind
  if (toastTimer) window.clearTimeout(toastTimer)
  toastTimer = window.setTimeout(() => {
    toastMsg.value = null
  }, 3600)
}

function clearTimers() {
  if (biteTimer) {
    window.clearTimeout(biteTimer)
    biteTimer = null
  }
  if (escapeTimer) {
    window.clearTimeout(escapeTimer)
    escapeTimer = null
  }
  if (timingRaf) {
    window.cancelAnimationFrame(timingRaf)
    timingRaf = null
  }
  if (countdownTimer) {
    window.clearInterval(countdownTimer)
    countdownTimer = null
  }
  if (blindAdvanceTimer) {
    window.clearTimeout(blindAdvanceTimer)
    blindAdvanceTimer = null
  }
  if (castRaf) {
    window.cancelAnimationFrame(castRaf)
    castRaf = null
  }
  if (splashTimer) {
    window.clearTimeout(splashTimer)
    splashTimer = null
  }
}

function resetBobberToIdle() {
  bobberX.value = activeZone.value.idleBobber.x
  bobberY.value = activeZone.value.idleBobber.y
  splashActive.value = false
}

function selectFishingZone(zone: HskFishingZone) {
  if (phase.value !== 'IDLE' && phase.value !== 'RESULT') return
  selectedHsk.value = zone
  codexZoneFilter.value = zone
  catchResult.value = null
  phase.value = 'IDLE'
  resetBobberToIdle()
  statusText.value = `Đã chuyển tới ${FISHING_ZONES[zone].titleVi} (${FISHING_ZONES[zone].shortLabel})!`
}

const linePathD = computed(() => {
  const tip = activeZone.value.rodTip
  const bx = bobberX.value
  const by = bobberY.value
  const sagX = (tip.x + bx) / 2 + (phase.value === 'CASTING' ? 14 : 0)
  const sagY = (tip.y + by) / 2 + (phase.value === 'TIMING' ? 0 : phase.value === 'CASTING' ? -18 : 6)
  return `M ${tip.x},${tip.y} Q ${sagX.toFixed(1)},${sagY.toFixed(1)} ${bx.toFixed(1)},${by.toFixed(1)}`
})

function cleanupWriter() {
  writerInstance = null
  if (writerContainer.value) {
    writerContainer.value.innerHTML = ''
  }
}

async function loadFishingState() {
  loadingState.value = true
  try {
    const state = await minigameApi.getFishingState()
    fishingState.value = state
    setLuckTimer(state.luckBuffRemainingSeconds ?? 0)
    economyStore.updateWallet(state.coins, state.fishingBait, state.premiumBait)
    economyStore.applyLuckBuff(
      state.luckPotions ?? 0,
      state.luckBuffExpiresAt ?? null,
      state.luckBuffRemainingSeconds ?? 0,
    )
  } finally {
    loadingState.value = false
  }
}

async function handleUseLuckPotion() {
  if (busyAction.value || luckPotions.value < 1 || luckBuffRemainingSec.value > 0) return
  busyAction.value = true
  try {
    const res = await minigameApi.useLuckPotion()
    setLuckTimer(res.luckBuffRemainingSeconds)
    economyStore.applyLuckBuff(res.luckPotions, res.luckBuffExpiresAt, res.luckBuffRemainingSeconds)
    await loadFishingState()
    showToast('🧪 Đã kích hoạt Thuốc May Mắn (15 phút). ' + luckEffect, 'success')
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không thể sử dụng Thuốc may mắn.', 'warn')
  } finally {
    busyAction.value = false
  }
}

function handleGlobalKeyDown(e: KeyboardEvent) {
  if (e.code === 'Space' && phase.value === 'TIMING') {
    e.preventDefault()
    attemptHookStrike()
  }
}

onMounted(async () => {
  window.addEventListener('keydown', handleGlobalKeyDown)
  luckBuffTicker = window.setInterval(updateLuckTimer, 500)
  await loadFishingState()
})

onBeforeUnmount(() => {
  window.removeEventListener('keydown', handleGlobalKeyDown)
  if (luckBuffTicker) {
    window.clearInterval(luckBuffTicker)
    luckBuffTicker = null
  }
  clearTimers()
  cleanupWriter()
  fishingAudio.dispose()
  if (toastTimer) window.clearTimeout(toastTimer)
})

function castRod() {
  if (phase.value !== 'IDLE' && phase.value !== 'RESULT') return
  if (usePremiumBait.value && premiumBait.value < 1) {
    usePremiumBait.value = false
  }
  if (!usePremiumBait.value && bait.value < 1) {
    if (premiumBait.value > 0) {
      usePremiumBait.value = true
    } else {
      activeTab.value = 'shop'
      showToast('Bạn đã hết mồi. Chọn một gói để câu tiếp nhé!', 'info')
      return
    }
  }

  const zone = activeZone.value
  clearTimers()
  catchResult.value = null
  splashActive.value = false
  phase.value = 'CASTING'
  bobberX.value = zone.idleBobber.x
  bobberY.value = zone.idleBobber.y
  statusText.value = `Holyy đang vung cần tại ${zone.titleVi}...`

  if (musicEnabled.value && !musicStore.playing) {
    musicStore.startMusic()
  }

  // Smooth parabolic arc from rod tip down onto water surface (~580ms)
  const startTs = performance.now()
  const durationMs = 580
  const ctrlX = zone.castCtrl.x
  const ctrlY = zone.castCtrl.y

  const stepCast = (now: number) => {
    if (phase.value !== 'CASTING') return
    const rawT = Math.min(1, (now - startTs) / durationMs)
    const t = 1 - Math.pow(1 - rawT, 2.2) // smooth ease-out
    const inv = 1 - t
    bobberX.value = inv * inv * zone.idleBobber.x + 2 * inv * t * ctrlX + t * t * zone.waterSpot.x
    bobberY.value = inv * inv * zone.idleBobber.y + 2 * inv * t * ctrlY + t * t * zone.waterSpot.y

    if (rawT < 1) {
      castRaf = window.requestAnimationFrame(stepCast)
    } else {
      castRaf = null
      bobberX.value = zone.waterSpot.x
      bobberY.value = zone.waterSpot.y
      splashActive.value = true
      if (musicEnabled.value) {
        fishingAudio.playCastPlop()
      }
      splashTimer = window.setTimeout(() => {
        splashActive.value = false
        splashTimer = null
      }, 720)

      phase.value = 'WAITING'
      const delayMs = 1800 + Math.floor(Math.random() * 1800) // 1.8–3.6 seconds hidden wait
      statusText.value = `Holyy đã thả phao (${zone.titleVi})... Chờ mặt nước động!`

      // Time the silhouette to reach the hook as the strike window opens.
      approachDelayMs.value = delayMs - approachMs
      biteTimer = window.setTimeout(() => {
        startTimingBar()
      }, delayMs)
    }
  }

  castRaf = window.requestAnimationFrame(stepCast)
}

function startTimingBar() {
  clearTimers()
  phase.value = 'TIMING'
  bobberX.value = activeZone.value.waterSpot.x
  bobberY.value = activeZone.value.waterSpot.y + 5
  splashActive.value = true
  if (musicEnabled.value) {
    fishingAudio.playBiteChime()
  }
  sweetSpotWidth.value = 22
  sweetSpotStart.value = 18 + Math.floor(Math.random() * 58) // 18%..75%
  markerPos.value = 0
  statusText.value = '🐟 CÁ CẮN CÂU! Bấm nút Cá đúng nhịp để giật!'

  let direction = 1
  let lastTs = performance.now()
  const speedPerSec = 78

  const tick = (now: number) => {
    if (phase.value !== 'TIMING') return
    const dt = Math.min(0.05, (now - lastTs) / 1000)
    lastTs = now
    let next = markerPos.value + direction * speedPerSec * dt
    if (next >= 100) {
      next = 100
      direction = -1
    } else if (next <= 0) {
      next = 0
      direction = 1
    }
    markerPos.value = next
    timingRaf = window.requestAnimationFrame(tick)
  }

  timingRaf = window.requestAnimationFrame(tick)

  // Safety auto-escape if player never taps (deducts 1 bait)
  escapeTimer = window.setTimeout(() => {
    if (phase.value === 'TIMING') {
      clearTimers()
      void handleMissedFish('💨 Cá đã rỉa mất mồi vì chưa kịp giật (-1 mồi câu)!')
    }
  }, 10000)
}

async function handleMissedFish(message: string) {
  if (busyAction.value) return
  busyAction.value = true
  try {
    if (usePremiumBait.value) message = message.replace('1 mồi câu', '1 mồi câu xịn')
    await minigameApi.recordFishingMiss(usePremiumBait.value)
    await loadFishingState()
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Lỗi cập nhật mồi câu.', 'warn')
  } finally {
    busyAction.value = false
    resetBobberToIdle()
    phase.value = 'IDLE'
    statusText.value = message
    showToast(message, 'warn')
  }
}

function attemptHookStrike() {
  if (phase.value !== 'TIMING' || busyAction.value) return
  const hitGreenZone = markerInSweetSpot.value
  clearTimers()
  if (hitGreenZone) {
    void reelInAndStartChallenge()
  } else {
    void handleMissedFish('💨 Hụt mất rồi! Cá bơi mất (-1 mồi câu).')
  }
}

function cancelFishing() {
  clearTimers()
  cleanupWriter()
  resetBobberToIdle()
  phase.value = 'IDLE'
  statusText.value = 'Đã thu cần an toàn · Bạn không bị mất mồi câu.'
}

async function reelInAndStartChallenge() {
  if (phase.value !== 'TIMING') return
  clearTimers()
  phase.value = 'LOADING_CHALLENGE'
  statusText.value = 'Đang kéo cần... chuẩn bị vượt thử thách HSK!'

  try {
    const ch = await minigameApi.startFishingChallenge(selectedHsk.value)
    challenge.value = ch
    selectedOption.value = null
    selectedTokenIndices.value = []
    blindChars.value = []
    blindCharIndex.value = 0
    challengeTotalTime.value = ch.timeLimitSeconds || 15
    challengeTimeLeft.value = challengeTotalTime.value
    phase.value = 'CHALLENGE'

    if (ch.type === 'BLIND_WRITE' && ch.targetChar) {
      blindChars.value = Array.from(ch.targetChar)
      blindCharIndex.value = 0
      await nextTick()
      if (blindChars.value[0]) {
        mountBlindWriter(blindChars.value[0])
      }
    }

    const startTime = Date.now()
    const totalMs = challengeTotalTime.value * 1000
    countdownTimer = window.setInterval(() => {
      const elapsed = Date.now() - startTime
      const leftSec = Math.max(0, (totalMs - elapsed) / 1000)
      challengeTimeLeft.value = Number(leftSec.toFixed(1))
      if (leftSec <= 0) {
        finishChallenge(false, '⏰ Hết giờ! Cá đã tuột khỏi lưỡi câu (-1 mồi câu).')
      }
    }, 100)
  } catch (err: unknown) {
    phase.value = 'IDLE'
    showToast(err instanceof Error ? err.message : 'Không thể bắt đầu thử thách câu cá.', 'warn')
  }
}

function mountBlindWriter(char: string) {
  cleanupWriter()
  if (!writerContainer.value) return
  writerInstance = createWriter(writerContainer.value, char, {
    width: 220,
    height: 220,
    padding: 12,
    showOutline: false,
    showCharacter: false,
    showHintAfterMisses: 2,
    highlightOnComplete: true,
  })
  writerInstance.quiz({
    onComplete: () => {
      if (phase.value !== 'CHALLENGE') return
      if (blindCharIndex.value + 1 < blindChars.value.length) {
        blindCharIndex.value += 1
        const nextChar = blindChars.value[blindCharIndex.value]
        blindAdvanceTimer = window.setTimeout(() => {
          blindAdvanceTimer = null
          if (phase.value === 'CHALLENGE' && nextChar) {
            mountBlindWriter(nextChar)
          }
        }, 260)
      } else {
        finishChallenge(true)
      }
    },
  })
}

function revealBlindOutline() {
  writerInstance?.showOutline()
}

function chooseMcqOption(opt: string) {
  if (phase.value !== 'CHALLENGE' || !challenge.value || busyAction.value) return
  selectedOption.value = opt
  const normalize = (s: string) => s.trim().toLowerCase()
  const ok = normalize(opt) === normalize(challenge.value.correctAnswer)
  if (ok) {
    finishChallenge(true)
  } else {
    finishChallenge(
      false,
      `Chưa chính xác! Đáp án đúng là “${challenge.value.correctAnswer}” · Cá chạy mất (-1 mồi câu).`
    )
  }
}

function toggleReorderToken(idx: number) {
  const existing = selectedTokenIndices.value.indexOf(idx)
  if (existing >= 0) {
    selectedTokenIndices.value.splice(existing, 1)
  } else {
    selectedTokenIndices.value.push(idx)
  }
}

function submitReorder() {
  if (!challenge.value || phase.value !== 'CHALLENGE' || busyAction.value) return
  const clean = (s: string) => s.replace(/[\s，。！？,.!?]/g, '').trim()
  const ok = clean(assembledReorderText.value) === clean(challenge.value.correctAnswer)
  if (ok) {
    finishChallenge(true)
  } else {
    finishChallenge(
      false,
      `Thứ tự chưa đúng! Câu đúng là “${challenge.value.correctAnswer}” · Cá chạy mất (-1 mồi câu).`
    )
  }
}

async function finishChallenge(success: boolean, failReason?: string) {
  if (phase.value !== 'CHALLENGE' || !challenge.value || busyAction.value) return
  clearTimers()
  cleanupWriter()
  busyAction.value = true
  const currentId = challenge.value.challengeId

  try {
    const premium = usePremiumBait.value
    const result = await minigameApi.resolveFishingCatch(currentId, success, premium)
    catchResult.value = result
    challenge.value = null

    await loadFishingState()
    if (usePremiumBait.value && premiumBait.value < 1) {
      usePremiumBait.value = false
    }
    resetBobberToIdle()

    if (result.caught && result.fish) {
      phase.value = 'RESULT'
      if (musicEnabled.value) {
        fishingAudio.playCatchSparkle()
      }
      statusText.value = result.shiny
        ? `✨ TUYỆT ĐỈNH SHINY! Câu được ${result.fish.emoji} ${result.fish.nameVi}!`
        : `🎉 Câu được ${result.fish.emoji} ${result.fish.nameVi}!`
    } else {
      phase.value = 'IDLE'
      statusText.value = failReason || 'Cá tuột mất rồi! Bạn đã bị mất 1 mồi câu.'
      showToast(premium ? statusText.value.replace('1 mồi câu', '1 mồi câu xịn') : statusText.value, 'warn')
    }
  } catch (err: unknown) {
    resetBobberToIdle()
    phase.value = 'IDLE'
    challenge.value = null
    showToast(err instanceof Error ? err.message : 'Lỗi kết thúc câu cá.', 'warn')
  } finally {
    busyAction.value = false
  }
}

async function handleBuyBait(qty: number, premium: boolean) {
  if (busyAction.value) return
  busyAction.value = true
  try {
    const res = await minigameApi.buyBait(qty, premium)
    showCoinChange(-res.totalCost)
    economyStore.updateWallet(res.coins, res.fishingBait, res.premiumBait)
    if (fishingState.value) {
      fishingState.value.coins = res.coins
      fishingState.value.fishingBait = res.fishingBait
      fishingState.value.premiumBait = res.premiumBait
    }
    showToast(`Đã mua ${res.quantityBought} mồi câu ${premium ? 'xịn' : 'thường'} với giá ${res.totalCost} Xu!`, 'success')
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không đủ Xu để mua mồi.', 'warn')
  } finally {
    busyAction.value = false
  }
}

async function handleSellFish(item: FishItem, qty: number, isShiny = false) {
  if (busyAction.value) return
  busyAction.value = true
  try {
    const res = await minigameApi.sellFish({ fishCode: item.code, quantity: qty, shiny: isShiny })
    handleSelectedSale(res)
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không thể bán cá.', 'warn')
  } finally {
    busyAction.value = false
  }
}

async function handleQuickSale(rarities: FishRarity[], includeShiny: boolean) {
  if (busyAction.value || !rarities.length) return
  busyAction.value = true
  try {
    handleSelectedSale(await minigameApi.sellFish({ rarities, includeShiny }))
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không thể bán cá.', 'warn')
  } finally {
    busyAction.value = false
  }
}

function handleSelectedSale(result: SellFishResult) {
  showCoinChange(result.coinsEarned)
  economyStore.updateWallet(result.coins, bait.value, premiumBait.value)
  if (fishingState.value) {
    fishingState.value.coins = result.coins
    fishingState.value.inventory = result.inventory
    const stock = new Map(result.inventory.map(item => [item.code, item]))
    for (const item of fishingState.value.catalog) {
      const remaining = stock.get(item.code)
      item.quantity = remaining?.quantity ?? 0
      item.shinyQuantity = remaining?.shinyQuantity ?? 0
      item.minLengthCm = remaining?.minLengthCm ?? 0
      item.maxLengthCm = remaining?.maxLengthCm ?? 0
    }
  }
  if (!detailEntry.value) detailKey.value = null
  showToast(`Đã bán ${result.soldCount} vật phẩm (+${result.coinsEarned} Xu)!`, 'success')
}

async function stowCatch() {
  if (busyAction.value || stowing.value || !catchResult.value?.caught) return
  const art = catchArt.value
  const shop = shopButton.value
  try {
    if (!art?.animate || !shop || matchMedia('(prefers-reduced-motion: reduce)').matches) return
    const from = art.getBoundingClientRect()
    const bounds = shop.getBoundingClientRect()
    if (bounds.top < 0 || bounds.bottom > innerHeight) {
      shop.scrollIntoView({ block: 'center', behavior: 'instant' })
    }
    const to = shop.getBoundingClientRect()
    const dx = to.left + (to.width - from.width) / 2 - from.left
    const dy = to.top + (to.height - from.height) / 2 - from.top
    // Move the live artwork, including its canvas and shiny effects, outside the fading card.
    stowing.value = true
    await nextTick()
    if (!art.isConnected) return
    art.style.left = from.left + 'px'
    art.style.top = from.top + 'px'
    const flight = art.animate([
      { transform: 'translate(0, 0) scale(1)' },
      { transform: 'translate(0, -10px) scale(1.06)', offset: .16 },
      { transform: `translate(${dx * .43}px, ${dy * .55 - 36}px) rotate(-12deg) scale(.65)`, opacity: 1, offset: .58 },
      { transform: `translate(${dx}px, ${dy}px) scale(.22)`, opacity: 0 },
    ], { duration: 580, easing: 'ease-in-out', fill: 'forwards' })
    await flight.finished.catch(() => {})
    if (shop.isConnected) {
      shop.animate([{ scale: 1 }, { scale: 1.23 }, { scale: 1 }], { duration: 240 })
    }
  } finally {
    stowing.value = false
    catchResult.value = null
    phase.value = 'IDLE'
  }
}

async function sellCaughtImmediately() {
  const fish = catchResult.value?.fish
  const catchId = catchResult.value?.catchId
  if (!fish || !catchId || busyAction.value) return
  busyAction.value = true
  try {
    const result = await minigameApi.sellFish({ fishCode: fish.code, shiny: Boolean(catchResult.value?.shiny), catchId, quantity: 1 })
    handleSelectedSale(result)
    catchResult.value = null
    phase.value = 'IDLE'
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không thể bán cá.', 'warn')
  } finally {
    busyAction.value = false
  }
}
</script>

<template>
  <CitrusSpin v-if="loadingState && !fishingState" page />
  <div v-else class="no-snow-cap space-y-6 pb-12">
    <!-- Toast -->
    <div
      v-if="toastMsg && !activeTab"
      class="no-snow-cap holyy-toast px-5 py-3.5 rounded-2xl shadow-xl font-bold text-sm border max-w-md"
      :class="
        toastKind === 'success'
          ? 'bg-[#ECFDF5] border-[#10B981] text-[#065F46]'
          : toastKind === 'warn'
            ? 'bg-[#FFF4ED] border-[#EA580C] text-[#9A3412]'
            : 'bg-[#FFFDF7] border-[#D6C7B2] text-[#3F3128]'
      "
    >
      <RewardText :text="toastMsg" />
    </div>

    <!-- Minimalist Flat Top Bar & Zone Switcher -->
    <section class="rounded-3xl bg-[#F4F2EC]/90 dark:bg-[#23272A]/90 backdrop-blur-sm px-4 py-3.5 sm:px-5 flex flex-col lg:flex-row lg:items-center lg:justify-between gap-3.5 border border-[#E2DDD2]/80 dark:border-white/10">
      <div class="flex items-center gap-3">
        <span class="flex h-9 w-9 items-center justify-center rounded-full bg-[#DCE4DE] dark:bg-white/10 text-[#4F6258] dark:text-white/90">
          <svg viewBox="0 0 24 24" class="w-5 h-5" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round">
            <path d="M4 18L19 5" />
            <circle cx="14" cy="14" r="2.6" />
            <path d="M19 5v6" opacity="0.65" />
          </svg>
        </span>
        <div>
          <h1 class="text-lg sm:text-xl font-extrabold tracking-tight text-[#2E3532] dark:text-white/95">
            Holyy Câu Cá
          </h1>
          <p class="text-[11px] font-medium text-[#6C7771] dark:text-white/55">
            {{ activeZone.titleVi }} · Nhạc nền: {{ musicStore.currentTrack.title }}
          </p>
        </div>
      </div>

      <div class="flex flex-wrap items-center gap-2.5">
        <!-- Flat Monochromatic HSK Zone Switcher -->
        <div class="inline-flex flex-wrap rounded-full bg-[#E6E3DA] dark:bg-white/8 p-1 gap-1">
          <button
            v-for="zoneKey in fishingLevels"
            :key="zoneKey"
            class="px-3.5 py-1.5 rounded-full text-xs font-bold transition-all cursor-pointer"
            :class="
              selectedHsk === zoneKey
                ? 'bg-[#6F7E74] text-white'
                : 'text-[#5C6660] dark:text-white/65 hover:text-[#2E3532] dark:hover:text-white'
            "
            :disabled="phase !== 'IDLE' && phase !== 'RESULT'"
            :aria-pressed="selectedHsk === zoneKey"
            @click="selectFishingZone(zoneKey)"
          >
            {{ FISHING_ZONES[zoneKey].buttonLabel }}
          </button>
        </div>

      </div>
    </section>

    <!-- Minimalist 2D Flat Vector Fishing Stage (Fishing and Life–inspired) -->
    <section class="max-w-[520px] mx-auto w-full">
      <div class="overflow-hidden rounded-[28px] bg-[#A6A38A] shadow-sm">
        <div
          class="relative aspect-[4/5] w-full overflow-hidden transition-colors duration-700"
          style="container: fishing-stage / inline-size"
          :style="{
            background: `linear-gradient(180deg, ${activeZone.waterTop} 0%, ${activeZone.waterMid} 52%, ${activeZone.waterDeep} 100%)`,
          }"
        >
          <!-- Minimalist Horizon Sky, Soft Sun Disc & Layered Flat Hills -->
          <svg
            viewBox="0 0 420 525"
            class="pointer-events-none absolute inset-0 h-full w-full select-none"
            preserveAspectRatio="xMidYMid slice"
          >
            <defs>
              <linearGradient :id="`sky-grad-${activeZone.code}`" x1="0" y1="0" x2="0" y2="1">
                <stop offset="0%" :stop-color="activeZone.skyTop" />
                <stop offset="100%" :stop-color="activeZone.skyBottom" />
              </linearGradient>
              <linearGradient :id="`water-grad-${activeZone.code}`" x1="0" y1="0" x2="0" y2="1">
                <stop offset="0%" :stop-color="activeZone.waterTop" />
                <stop offset="50%" :stop-color="activeZone.waterMid" />
                <stop offset="100%" :stop-color="activeZone.waterDeep" />
              </linearGradient>
              <linearGradient :id="`ray-grad-${activeZone.code}`" x1="0" y1="0" x2="0" y2="1">
                <stop offset="0%" :stop-color="activeZone.rayColor" stop-opacity="0.22" />
                <stop offset="100%" :stop-color="activeZone.rayColor" stop-opacity="0" />
              </linearGradient>
            </defs>

            <!-- Sky Band -->
            <rect x="0" y="0" width="420" height="152" :fill="`url(#sky-grad-${activeZone.code})`" />

            <!-- Deep Water Gradient -->
            <rect x="0" y="152" width="420" height="373" :fill="`url(#water-grad-${activeZone.code})`" />

            <!-- Soft Diagonal Sun Shafts Underwater -->
            <polygon points="278,152 338,152 246,498 164,498" :fill="`url(#ray-grad-${activeZone.code})`" />
            <polygon points="145,152 188,152 98,438 48,438" :fill="`url(#ray-grad-${activeZone.code})`" opacity="0.7" />

            <FishingLandscape :zone="selectedHsk" />
            <!-- Minimal Flat Waterline Surface Strip -->
            <path
              d="M0 152 Q52 148 105 152 T210 152 T315 152 T420 152 L420 157 Q368 160 315 157 T210 157 T105 157 T0 157 Z"
              :fill="activeZone.waveColor"
              opacity="0.58"
            />
            <path
              d="M0 165 Q70 162 140 165 T280 165 T420 165"
              fill="none"
              :stroke="activeZone.waveColor"
              stroke-width="1.2"
              opacity="0.35"
            />
          </svg>

          <!-- The school shares the bobber's coordinate system. -->
          <div class="pointer-events-none absolute inset-0 overflow-hidden select-none">
            <FishingSchool :key="activeZone.code" :fish="activeZone.ambientFish"
              :bite-spot="phase === 'WAITING' || phase === 'TIMING' ? activeZone.waterSpot : undefined" />

            <!-- Minimal Geometric Floating Bubbles -->
            <span
              v-for="(b, idx) in AMBIENT_BUBBLES"
              :key="`bubble-${idx}`"
              class="flat-bubble-rise absolute rounded-full bg-white"
              :style="{
                left: `${b.leftPct}%`,
                bottom: `${b.bottomPct}%`,
                width: `${b.size}px`,
                height: `${b.size}px`,
                opacity: b.opacity,
                animationDuration: `${b.durationSec}s`,
                animationDelay: `${b.delaySec}s`,
              }"
            />
          </div>

          <!-- Minimal Live SVG Layer: Diagonal White Line, Hook, Geometric Light Ray & Concentric Ripples -->
          <svg
            viewBox="0 0 420 525"
            class="pointer-events-none absolute inset-0 z-10 h-full w-full select-none"
          >
            <!-- Soft Diagonal Light Streak on Bite / Catch Success -->
            <polygon
              v-if="phase === 'TIMING' || (phase === 'RESULT' && catchResult?.caught)"
              :points="`${bobberX - 2},${bobberY} ${bobberX + 12},${bobberY - 122} ${bobberX + 4},${bobberY - 122}`"
              :fill="activeZone.rayColor"
              opacity="0.7"
              class="flat-ray-pulse"
            />

            <!-- Concentric Translucent White Ripples (Inspired by Reference Images) -->
            <template v-if="phase === 'WAITING' || phase === 'TIMING' || (phase === 'RESULT' && catchResult?.caught)">
              <circle
                :cx="bobberX"
                :cy="bobberY"
                r="14"
                :fill="phase === 'TIMING' ? activeZone.rayColor : '#FFFFFF'"
                :fill-opacity="phase === 'TIMING' ? 0.45 : 0.25"
                :stroke="phase === 'TIMING' ? activeZone.rayColor : '#FFFFFF'"
                stroke-width="1.2"
                stroke-opacity="0.55"
                class="holyy-ripple"
                :style="{ transformOrigin: `${bobberX}px ${bobberY}px` }"
              />
              <circle
                :cx="bobberX"
                :cy="bobberY"
                r="26"
                fill="#FFFFFF"
                fill-opacity="0.14"
                stroke="#FFFFFF"
                stroke-width="1"
                stroke-opacity="0.35"
                class="holyy-ripple holyy-ripple-delayed"
                :style="{ transformOrigin: `${bobberX}px ${bobberY}px` }"
              />
            </template>

            <!-- Thin Crisp White Fishing Line (connected directly to fox rod tip) -->
            <path
              :d="linePathD"
              fill="none"
              stroke="#FFFFFF"
              stroke-width="1.5"
              stroke-linecap="round"
              opacity="0.92"
            />

            <!-- Foreground Layer: Wooden Dock/Boat & Orange Fox in Conical Hat (always above water gradient) -->
            <g class="select-none">
              <!-- Subtle soft reflection ripple under the dock/boat -->
              <ellipse cx="58" cy="158" rx="56" ry="3.5" fill="#FFFFFF" opacity="0.22" />

              <!-- The four boats share the same rod anchor. -->
              <g v-if="selectedHsk === 'HSK1'">
                <!-- Support pilings submerged slightly at waterline -->
                <rect x="20" y="148" width="6" height="16" rx="2" fill="#6A5342" />
                <rect x="78" y="148" width="6" height="16" rx="2" fill="#6A5342" />
                <!-- Boat / Dock shadow underside -->
                <path d="M-4 146 L104 146 Q112 146 116 140 L108 153 Q96 158 80 158 L-4 158 Z" fill="#715846" />
                <!-- Top wooden deck planks -->
                <path d="M-4 141 L106 141 Q113 141 118 134 L120 137 Q114 147 104 147 L-4 147 Z" fill="#8C6E56" />
                <rect x="-4" y="141" width="108" height="3.2" fill="#A38266" />
                <!-- Small wooden bait bucket beside the fox -->
                <path d="M22 132 L34 132 L32.5 141 L23.5 141 Z" fill="#9E7B5F" />
                <rect x="21" y="131" width="14" height="2.4" rx="1" fill="#BA9878" />
                <rect x="23" y="137.5" width="10" height="1.4" fill="#6A5342" opacity="0.65" />
              </g>

              <g v-else-if="selectedHsk === 'HSK2'">
                <path fill="#553e28" d="M6 140h117l-4 16H10Z"/>
                <g v-for="y in [141,148,155]" :key="y" :transform="`translate(0 ${y})`">
                  <rect x="3" y="-4" width="124" height="8" rx="4" fill="#b08a49"/>
                  <rect x="7" y="-4" width="117" height="3" rx="1.5" fill="#ebcf80"/>
                  <circle cx="123" r="3.4" fill="#f4d898"/>
                  <circle cx="123" r="2" fill="#9c753d"/>
                  <path stroke="#846333" stroke-width="2" d="M35-4v8M65-4v8M96-4v8"/>
                </g>
                <path stroke="#645038" stroke-width="4" d="M19 137v22m6-22v22m78-22v22m6-22v22"/>
                <path fill="#cb914b" d="M21 137l2-13q6-7 15 0l2 13Z"/>
                <path stroke="#805533" stroke-width="2" d="M21 130h18m-16-6h15"/>
                <path d="M98 132l-49 41" stroke="#70452b" stroke-width="3" stroke-linecap="round"/>
                <path d="M67 155l4 6-23 19-6-8Z" fill="#97633f"/>
              </g>
              <g v-else-if="selectedHsk === 'HSK4'">
                <path d="M-6 133Q56 151 126 132Q111 159 86 159H24Q5 156-6 133" fill="#603929"/>
                <path d="M0 138Q67 153 120 138L109 148Q67 159 10 149Z" fill="#da7435"/>
                <path d="M-4 134Q64 153 126 132" fill="none" stroke="#f6c368" stroke-width="3"/>
                <path d="M74 145l6 6 5-7 6 6 5-8 5 6 4-7M6 140l5 7 5-5 6 7 6-5 6 7" fill="none" stroke="#266256" stroke-width="3"/>
                <path d="M48 127L19 168" stroke="#8e532e" stroke-width="3" stroke-linecap="round"/>
                <path d="M30 151L21 156L9 174L19 178L30 160Z" fill="#bb733c"/>
                <path d="M30 151L9 174L19 178Z" fill="#f1b35e"/>
              </g>
              <g v-else>
                <path d="M28 139V59" stroke="#4c3941" stroke-width="3"/>
                <path fill="#e8774a" d="M30 59l24 5-24 5Z"/>
                <path fill="#fff3d9" d="M31 72Q54 75 93 100L32 123Z"/>
                <path fill="#df805b" d="M32 91l61 9-61 5Z"/>
                <path fill="#e3cab3" d="M24 88L2 132l22-4Z"/>
                <path d="M2 136l79 5 48-8-16 19-19 6H21Z" fill="#243e58"/>
                <path fill="#fff2d2" d="M2 134l77 5 52-9-6 9-43 8-72-3Z"/>
                <path fill="#b34d32" d="M10 144l72 3 43-8-4 5-40 7-68-3Z"/>
                <circle cx="97" cy="145" r="9" fill="#db713d"/>
                <circle cx="97" cy="145" r="5" fill="#314957"/>
                <path stroke="#fff0cc" stroke-width="4" d="M97 135v5m0 10v5m-10-10h5m10 0h5"/>
              </g>

              <!-- Curved Bamboo Fishing Rod extending from fox paws to exact activeZone.rodTip -->
              <path
                :d="`M 74 130 Q 134 112 ${activeZone.rodTip.x} ${activeZone.rodTip.y}`"
                fill="none"
                stroke="#6E5035"
                stroke-width="2.6"
                stroke-linecap="round"
              />
              <path
                :d="`M 74 130 Q 134 112 ${activeZone.rodTip.x} ${activeZone.rodTip.y}`"
                fill="none"
                stroke="#B89468"
                stroke-width="1.2"
                stroke-linecap="round"
                opacity="0.7"
              />
              <!-- Tiny rod tip knob meeting the line -->
              <circle :cx="activeZone.rodTip.x" :cy="activeZone.rodTip.y" r="1.8" fill="#5A402A" />

              <!-- Flat Lineless Orange Fox sitting calmly on dock/boat -->
              <g>
                <!-- Bushy curled orange tail with cream tip -->
                <path
                  d="M52 137 C38 138 35 124 44 120 C49 118 54 125 56 132 Z"
                  fill="#D66D2E"
                />
                <path
                  d="M44 120 C40 122 38 126 40 130 C44 128 47 125 48 121 Z"
                  fill="#F6EADF"
                />

                <!-- Seated Body -->
                <path
                  d="M51 141 C50 126 57 118 65 118 C73 118 78 126 77 141 Z"
                  fill="#E47B38"
                />
                <!-- Soft cream chest fur -->
                <path
                  d="M62 121 C68 121 73 127 72 139 L63 139 C60 133 60 126 62 121 Z"
                  fill="#F7ECE0"
                />
                <!-- Small seated paws dangling slightly & holding rod -->
                <ellipse cx="73" cy="142" rx="4.2" ry="2.6" fill="#C95E24" />
                <path d="M67 128 L76 130" stroke="#E47B38" stroke-width="4.2" stroke-linecap="round" />
                <circle cx="77" cy="130" r="2.2" fill="#F7ECE0" />

                <!-- Fox Ears (peeking under conical hat) -->
                <path d="M55 112 L51 100 L60 107 Z" fill="#D96F2E" />
                <path d="M69 112 L75 101 L76 112 Z" fill="#E47B38" />

                <!-- Fox Head (flat lineless profile looking right toward water) -->
                <path
                  d="M53 115 C53 106 60 102 68 103 C74 104 79 108 82 112 C78 117 72 120 65 120 C58 120 53 118 53 115 Z"
                  fill="#E47B38"
                />
                <!-- Cream cheek & snout patch -->
                <path
                  d="M62 119 C67 114 75 112 82 112 C78 117 72 120 65 120 Z"
                  fill="#F7ECE0"
                />
                <!-- Tiny calm eye & nose dot -->
                <path d="M68 110.5 Q70.2 109.2 72.2 110.6" fill="none" stroke="#4D3426" stroke-width="1.3" stroke-linecap="round" />
                <circle cx="81.6" cy="112" r="1.6" fill="#423027" />

                <!-- Iconic Flat Bamboo Conical Hat (Nón lá) -->
                <polygon points="64,90 42,107 87,104" fill="#DEC18B" />
                <polygon points="64,90 65,105.5 87,104" fill="#EBD3A4" opacity="0.72" />
                <path d="M42 107 Q65 111 87 104" fill="none" stroke="#BFA06B" stroke-width="1.4" stroke-linecap="round" />
                <!-- Minimalist hat strap under chin -->
                <path d="M59 107 L65 118" fill="none" stroke="#A88255" stroke-width="0.9" opacity="0.65" />
              </g>
            </g>

            <!-- Minimal Hook / Bobber Dot -->
            <g :transform="`translate(${bobberX}, ${bobberY})`">
              <g
                :class="
                  phase === 'TIMING'
                    ? 'holyy-bite-jiggle'
                    : phase === 'WAITING'
                      ? 'holyy-float-bob'
                      : 'holyy-sway'
                "
              >
                <!-- The mouth shares the bobber's origin, including its tug animation. -->
                <g v-if="phase === 'WAITING' || phase === 'TIMING'" aria-hidden="true"
                  class="bite-shadow" :class="{ approaching: phase === 'WAITING' }"
                  :style="{ animationDelay: approachDelayMs + 'ms', animationDuration: approachMs + 'ms' }">
                  <g class="bite-body">
                    <path d="M0 -1 Q8 -11 22 -11 Q29 -18 40 -17 L36 -9
                      Q44 -6 51 -3 L51 3 Q44 6 40 7 L44 12 Q36 12 32 10
                      Q19 14 7 8 Q2 5 0 2 L6 0 Z" />
                    <path class="bite-tail" d="M48 -4 Q53 -1 60 -7 Q65 -11 70 -11
                      Q68 -5 64 0 Q68 5 70 11 Q65 11 60 7 Q53 1 48 4 Z" />
                    <path class="bite-fin" d="M15 7 Q19 16 29 17 L24 7 Z" />
                  </g>
                </g>
                <circle v-if="phase === 'TIMING'" cx="0" cy="0" r="10" :fill="activeZone.rayColor" opacity="0.55" />
                <circle cx="0" cy="0" r="4.5" fill="#FFFFFF" opacity="0.95" />
                <circle cx="0" cy="0" r="2" :fill="phase === 'TIMING' ? '#E5A93B' : activeZone.waterDeep" opacity="0.8" />
              </g>
            </g>

            <!-- Minimal Splash Dots on Cast Landing -->
            <g v-if="splashActive" :transform="`translate(${bobberX}, ${bobberY})`">
              <circle cx="-12" cy="-6" r="2" fill="#FFFFFF" opacity="0.8" class="holyy-splash-left" />
              <circle cx="12" cy="-8" r="1.8" fill="#FFFFFF" opacity="0.75" class="holyy-splash-right" />
              <circle cx="0" cy="-12" r="2.2" fill="#FFFFFF" opacity="0.85" class="holyy-splash-up" />
            </g>

            <!-- Minimalist Bite Question Mark / Indicator -->
            <g v-if="phase === 'TIMING'" :transform="`translate(${bobberX}, ${bobberY - 22})`">
              <text
                x="0"
                y="0"
                text-anchor="middle"
                font-size="18"
                font-weight="700"
                fill="#FFFFFF"
                opacity="0.95"
              >
                ?
              </text>
            </g>

            <!-- Minimalist 'Success' Watermark on Catch -->
            <g v-if="phase === 'RESULT' && catchResult?.caught" :transform="`translate(${bobberX + 54}, ${bobberY + 10})`">
              <text
                x="0"
                y="0"
                text-anchor="middle"
                font-size="22"
                font-weight="300"
                fill="#FFFFFF"
                letter-spacing="1.5"
                opacity="0.9"
              >
                Success
              </text>
            </g>
          </svg>

          <!-- Top-Left Minimal Translucent Utility Icons (Music Toggle & Cancel) -->
          <div class="absolute top-3.5 left-3.5 z-20 flex items-center gap-2">
            <button
              type="button"
              @click="toggleMusic"
              class="flex h-9 w-9 items-center justify-center rounded-full border border-[#CFC4AC]/55 bg-[#FFF9E8]/70 text-[#35433B] shadow-sm hover:bg-[#FFF9E8]/90 transition cursor-pointer backdrop-blur-[2px]"
              :title="musicEnabled ? `Tắt nhạc ${musicStore.currentTrack.title}` : `Bật nhạc ${musicStore.currentTrack.title}`"
              :aria-label="musicEnabled ? 'Tắt nhạc' : 'Bật nhạc'"
            >
              <Volume2 v-if="musicEnabled" class="h-4 w-4" />
              <VolumeX v-else class="h-4 w-4 opacity-70" />
            </button>

            <button
              v-if="phase === 'CASTING' || phase === 'WAITING'"
              type="button"
              class="rounded-full border border-[#CFC4AC]/55 bg-[#FFF9E8]/70 px-3 py-1.5 text-[11px] font-semibold text-[#35433B] shadow-sm hover:bg-[#FFF9E8]/90 transition cursor-pointer backdrop-blur-[2px]"
              @click="cancelFishing"
            >
              Thu cần
            </button>
          </div>

          <div class="fish-tools">
            <button ref="shopButton" type="button" title="Cửa hàng mồi" aria-label="Cửa hàng mồi" aria-haspopup="dialog"
              :disabled="phase !== 'IDLE' && phase !== 'RESULT'" @click="activeTab = 'shop'">
              <img :src="shopIcon" alt="" />
            </button>
            <button type="button" title="Sổ cá" aria-label="Sổ cá" aria-haspopup="dialog"
              :disabled="phase !== 'IDLE' && phase !== 'RESULT'" @click="activeTab = 'codex'">
              <img :src="bookIcon" alt="" />
            </button>
          </div>

          <!-- Dismissible Subtle Intro Note (positioned in open sky gap, never overlaps fox) -->
          <div
            v-if="!introDismissed && (phase === 'IDLE' || phase === 'RESULT')"
            class="absolute top-3.5 left-16 right-32 z-20 hidden sm:flex items-center justify-between gap-2 rounded-2xl bg-black/50 px-3 py-1.5 text-[10px] leading-snug text-white/95 backdrop-blur-[2px]"
          >
            <span class="truncate sm:whitespace-normal">
              Thư giãn cùng <strong>{{ musicStore.currentTrack.title }}</strong> · Canh gợn sóng để giật cá.
            </span>
            <button
              type="button"
              @click="dismissIntroBanner"
              class="flex h-5 w-5 shrink-0 items-center justify-center rounded-full bg-white/15 hover:bg-white/25 text-white transition cursor-pointer"
              aria-label="Đóng"
            >
              <X class="h-3 w-3" />
            </button>
          </div>

          <!-- Minimal Center Status Text during Waiting / Timing -->
          <div
            v-if="phase === 'WAITING' || phase === 'CASTING'"
            class="pointer-events-none absolute top-14 left-1/2 -translate-x-1/2 z-20 rounded-full bg-black/15 px-3.5 py-1 text-[11px] font-medium text-white/90 backdrop-blur-[2px] whitespace-nowrap"
          >
            {{ phase === 'CASTING' ? 'Đang thả dây câu...' : 'Đang chờ cá cắn câu...' }}
          </div>

          <!-- Minimal Timing Gauge Pill when TIMING -->
          <div
            v-if="phase === 'TIMING'"
            class="absolute bottom-6 left-5 right-28 z-20 flex flex-col gap-1.5"
          >
            <div class="text-[11px] font-semibold text-white/95 tracking-wide">
              {{ markerInSweetSpot ? 'Đúng nhịp — Bấm ngay!' : 'Canh đúng nhịp (hoặc Space)' }}
            </div>
            <div class="relative h-3.5 w-full rounded-full bg-white/20 backdrop-blur-[2px] overflow-hidden">
              <div
                class="absolute inset-y-0 rounded-full bg-[#F7F0A8]/85 transition-colors"
                :style="{ left: `${sweetSpotStart}%`, width: `${sweetSpotWidth}%` }"
              />
              <div
                class="absolute top-0 bottom-0 w-1.5 -translate-x-1/2 rounded-full bg-white shadow-xs"
                :style="{ left: `${markerPos}%` }"
              />
            </div>
          </div>

          <!-- Bottom-Right Translucent Flat Action Controls (Signature Fishing and Life Layout) -->
          <div class="absolute bottom-4 right-4 z-20 flex items-end gap-2.5">
            <!-- Premium bait -->
            <button
              v-if="premiumBait > 0"
              type="button"
              :disabled="phase !== 'IDLE' && phase !== 'RESULT'"
              :aria-pressed="usePremiumBait"
              aria-label="Dùng mồi câu xịn"
              @click="usePremiumBait = !usePremiumBait"
              class="premium-bait mb-1"
              :title="`Mồi xịn: ${premiumBait} (${usePremiumBait ? 'Đang dùng' : 'Bấm để bật'})`"
            >
              <span class="premium-worm" aria-hidden="true">🪱</span>
              <svg v-if="usePremiumBait" class="bait-glints" viewBox="0 0 48 48" aria-hidden="true">
                <path v-for="point in ['M9 5','M39 12','M12 33']" :key="point"
                  :d="point + ' q.8 5 5 6 q-4.2 1-5 6 q-.8-5-5-6 q4.2-1 5-6Z'" />
              </svg>
            </button>

            <!-- Depth Indicator + Large Translucent Circular Fishing Rod Button -->
            <div class="flex flex-col items-center gap-1.5">
              <button
                class="luck-bottle" type="button" :class="{ active: luckBuffRemainingSec > 0 }"
                :disabled="busyAction || luckBuffRemainingSec > 0 || !luckPotions"
                :aria-label="luckBuffRemainingSec ? 'May mắn còn ' + formatCountdown(luckBuffRemainingSec) : 'Dùng thuốc may mắn, còn ' + luckPotions + ' lọ'"
                :title="luckBuffRemainingSec ? luckEffect : (luckPotions ? 'Dùng 1 lọ trong 15 phút. ' + luckEffect : 'Đã hết thuốc may mắn')"
                @click="handleUseLuckPotion">
                <template v-if="luckBuffRemainingSec">
                  <svg viewBox="0 0 60 60" aria-hidden="true">
                    <path v-for="n in 4" :key="n" :transform="'rotate(' + n*90 + ' 30 30)'"
                      d="M30 28C21 22 13 13 20 7Q26 3 30 10Q35 3 40 7C47 13 39 22 30 28" />
                  </svg>
                  <span>{{ formatCountdown(luckBuffRemainingSec) }}</span>
                </template>
                <template v-else>
                  <img :src="potionIcon" alt="" />
                  <b>{{ luckPotions }}</b>
                </template>
              </button>
              <!-- Depth Readout -->
              <div class="flex flex-col items-center leading-none text-white/90 select-none">
                <span class="rounded-full bg-black/30 px-2 py-0.5 text-[11px] font-bold tracking-wide">{{ activeZone.depthLabel }}</span>
                <svg viewBox="0 0 24 12" class="w-5 h-3 mt-0.5" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round">
                  <path d="M2 5 Q7 1 12 5 T22 5" opacity="0.85" />
                  <path d="M12 6 v5 M9.5 8.5 L12 11 L14.5 8.5" opacity="0.9" />
                </svg>
              </div>

              <!-- IDLE / RESULT: Cast Rod Button -->
              <button
                v-if="phase === 'IDLE' || phase === 'RESULT'"
                type="button"
                @click="castRod"
                class="group relative flex h-[76px] w-[76px] items-center justify-center rounded-full bg-white/20 border-2 border-white/40 text-white hover:bg-white/30 active:scale-95 transition-all cursor-pointer backdrop-blur-[2px]"
                title="Thả cần câu"
                aria-label="Thả cần câu"
              >
                <svg viewBox="0 0 64 64" class="w-11 h-11 opacity-95" fill="none" stroke="currentColor" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round">
                  <line x1="16" y1="50" x2="48" y2="14" />
                  <line x1="22" y1="43" x2="42" y2="21" stroke-width="1.6" opacity="0.65" />
                  <circle cx="38" cy="40" r="7" stroke-width="2.8" />
                  <circle cx="38" cy="40" r="2.2" fill="currentColor" stroke="none" />
                </svg>
              </button>

              <!-- CASTING / WAITING / LOADING: Calm Translucent Ring -->
              <div
                v-else-if="phase === 'CASTING' || phase === 'WAITING' || phase === 'LOADING_CHALLENGE'"
                class="flex h-[76px] w-[76px] items-center justify-center rounded-full bg-white/15 border-2 border-white/30 text-white/90 backdrop-blur-[2px]"
                :class="phase === 'WAITING' ? 'holyy-bob' : ''"
              >
                <svg viewBox="0 0 64 64" class="w-10 h-10 opacity-80" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round">
                  <line x1="16" y1="50" x2="48" y2="14" />
                  <circle cx="38" cy="40" r="7" stroke-width="2.6" />
                </svg>
              </div>

              <!-- TIMING: Strike Button -->
              <button
                v-else-if="phase === 'TIMING'"
                type="button"
                @click="attemptHookStrike"
                class="relative flex h-[76px] w-[76px] items-center justify-center rounded-full border-2 text-white hover:scale-105 active:scale-95 transition-all cursor-pointer backdrop-blur-[2px]"
                :class="
                  markerInSweetSpot
                    ? 'bg-[#F7F0A8]/55 border-white'
                    : 'bg-white/25 border-white/60'
                "
                title="Giật cần ngay!"
                aria-label="Giật cần"
              >
                <span
                  v-if="markerInSweetSpot"
                  class="pointer-events-none absolute inset-0 rounded-full border-2 border-[#FFF8B8] animate-ping opacity-70"
                />
                <svg viewBox="0 0 64 64" class="w-11 h-11" fill="none" stroke="currentColor" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round">
                  <line x1="16" y1="50" x2="48" y2="14" />
                  <circle cx="38" cy="40" r="7" stroke-width="2.8" />
                  <circle cx="38" cy="40" r="2.5" fill="currentColor" stroke="none" />
                </svg>
              </button>
            </div>
          </div>

          <!-- Subtle Bottom-Left Bait Readout -->
          <div
            v-if="phase === 'IDLE' || phase === 'RESULT' || phase === 'WAITING'"
            class="pointer-events-none absolute bottom-4 left-4 z-20 flex items-center gap-2 text-[11px] font-medium text-white/85"
          >
            <span class="rounded-full bg-white/15 px-2.5 py-1 backdrop-blur-[2px]">
              <RewardIcon :kind="usePremiumBait ? 'premium' : 'bait'" /> {{ usePremiumBait ? premiumBait : bait }}
            </span>
          </div>
        </div>
      </div>
    </section>

    <!-- Challenge Modal (Silent only!) -->
    <div
      v-if="phase === 'CHALLENGE' && challenge"
      class="fixed inset-0 z-50 bg-black/65 flex items-center justify-center p-4"
    >
      <div class="holyy-card w-full max-w-xl p-6 space-y-5 bg-[#FFFDF8] border-2 border-[#D97706]">
        <div class="flex items-center justify-between gap-3">
          <div class="flex items-center gap-2">
            <span class="px-3 py-1 rounded-full bg-[#FFF3CD] text-[#92400E] text-xs font-black border border-[#F3D179]">
              ⚡ Thử thách giật cá · {{ challenge.hskScope }}
            </span>
            <span class="px-2.5 py-1 rounded-full bg-[#EAF7FB] text-[#0E6D82] text-xs font-bold">
              Không cần nói
            </span>
          </div>
          <div
            class="text-sm font-black px-3 py-1 rounded-xl border"
            :class="
              challengeTimeLeft <= 3.5
                ? 'bg-[#FEE2E2] text-[#B91C1C] border-[#FCA5A5]'
                : 'bg-[#FFF7ED] text-[#C2410C] border-[#FDBA74]'
            "
          >
            ⏱ {{ challengeTimeLeft.toFixed(1) }}s
          </div>
        </div>

        <!-- Countdown Bar -->
        <div class="w-full h-2.5 rounded-full bg-[#EFE5D6] overflow-hidden">
          <div
            class="h-full transition-all duration-100 rounded-full"
            :class="challengeTimeLeft <= 3.5 ? 'bg-[#DC2626]' : 'bg-[#EA580C]'"
            :style="{ width: `${challengeProgressPct}%` }"
          />
        </div>

        <!-- Prompt -->
        <div class="rounded-2xl bg-[#FAF4EA] border border-[#E8DACA] p-4 space-y-2 text-center">
          <div class="text-sm font-bold text-[#5C4B41]">{{ challenge.promptVi }}</div>
          <div v-if="challenge.promptZh" class="text-2xl sm:text-3xl font-black text-[#1E1612] tracking-wide">
            {{ challenge.promptZh }}
          </div>
          <div v-if="challenge.hintPinyin" class="text-xs font-semibold text-[#9A3412]">
            Pinyin gợi ý: {{ challenge.hintPinyin }}
          </div>
        </div>

        <!-- MCQ: TRANSLATE_ZH_VI / TRANSLATE_VI_ZH / CLOZE -->
        <div
          v-if="
            challenge.type === 'TRANSLATE_ZH_VI' ||
            challenge.type === 'TRANSLATE_VI_ZH' ||
            challenge.type === 'CLOZE'
          "
          class="grid grid-cols-1 sm:grid-cols-2 gap-3"
        >
          <button
            v-for="opt in challenge.options ?? []"
            :key="opt"
            class="holyy-choice p-4 text-left font-bold text-base"
            :class="{ 'holyy-choice--selected': selectedOption === opt }"
            :disabled="busyAction"
            @click="chooseMcqOption(opt)"
          >
            {{ opt }}
          </button>
        </div>

        <!-- REORDER -->
        <div v-else-if="challenge.type === 'REORDER'" class="space-y-4">
          <div class="min-h-[56px] rounded-2xl border-2 border-dashed border-[#D6C7B2] bg-white p-3 flex flex-wrap gap-2 items-center justify-center">
            <span v-if="selectedTokenIndices.length === 0" class="text-xs text-[#9C8B7E] font-semibold">
              Bấm các thẻ từ bên dưới theo đúng thứ tự câu...
            </span>
            <button
              v-for="idx in selectedTokenIndices"
              :key="`picked-${idx}`"
              class="px-3 py-1.5 rounded-xl bg-[#FFF3CD] border border-[#E7BC52] text-[#7A4B00] font-black text-base"
              @click="toggleReorderToken(idx)"
            >
              {{ challenge.reorderTokens?.[idx] }}
            </button>
          </div>

          <div class="flex flex-wrap gap-2 justify-center">
            <button
              v-for="(tok, idx) in challenge.reorderTokens ?? []"
              :key="`pool-${idx}`"
              class="px-3.5 py-2 rounded-xl border font-bold text-base transition-all"
              :class="
                selectedTokenIndices.includes(idx)
                  ? 'bg-[#EFE7DA] border-[#D8CBB8] text-[#A8988A] opacity-50 cursor-not-allowed'
                  : 'bg-white border-[#D6C7B2] text-[#1E1612] hover:border-[#C8431D]'
              "
              :disabled="selectedTokenIndices.includes(idx)"
              @click="toggleReorderToken(idx)"
            >
              {{ tok }}
            </button>
          </div>

          <div class="flex items-center justify-end gap-3">
            <button
              class="holyy-btn holyy-btn-soft text-xs"
              @click="selectedTokenIndices = []"
            >
              Xóa chọn lại
            </button>
            <button
              class="holyy-btn holyy-btn-primary"
              :disabled="selectedTokenIndices.length === 0 || busyAction"
              @click="submitReorder"
            >
              ⚡ Xác nhận giật cá
            </button>
          </div>
        </div>

        <!-- BLIND_WRITE -->
        <div v-else-if="challenge.type === 'BLIND_WRITE'" class="flex flex-col items-center space-y-3">
          <div v-if="blindChars.length > 1" class="flex flex-col items-center gap-2">
            <div class="text-xs font-bold text-[#7B695E]">
              Tiến độ viết mù: chữ {{ blindCharIndex + 1 }} / {{ blindChars.length }}
            </div>
            <div class="flex items-center gap-2">
              <span
                v-for="(ch, idx) in blindChars"
                :key="`${ch}-${idx}`"
                class="hanzi-font flex h-10 w-10 items-center justify-center rounded-xl border-2 text-lg font-black transition-all"
                :class="
                  idx < blindCharIndex
                    ? 'border-[#16A34A] bg-[#ECFDF5] text-[#15803D]'
                    : idx === blindCharIndex
                      ? 'border-[#C8431D] bg-[#FFF4ED] text-[#C8431D] scale-105 shadow-xs'
                      : 'border-[#E5D7C4] bg-[#FAF4EA] text-[#A8988A]'
                "
              >
                {{ idx < blindCharIndex ? ch : '?' }}
              </span>
            </div>
          </div>
          <div v-else class="text-xs text-[#7B695E] font-semibold">
            Bộ thủ: <strong>{{ challenge.radical || '—' }}</strong> ·
            Số nét: <strong>{{ challenge.strokeCount ?? '?' }}</strong>
          </div>
          <div
            ref="writerContainer"
            class="w-[220px] h-[220px] rounded-2xl border-2 border-[#DECBB3] shadow-inner flex items-center justify-center"
            :class="{ 'chalkboard-surface': chalkboard }" style="background-color: #fff8eb"
          />
          <div class="flex items-center gap-3">
            <button class="holyy-btn holyy-btn-soft text-xs" @click="revealBlindOutline">
              👁️ Gợi ý nét mờ
            </button>
          </div>
        </div>

        <div class="pt-2 border-t border-[#EFE3D2] flex items-center justify-between text-xs text-[#7B695E]">
          <span>⚠️ Trả lời sai, hết giờ hoặc bỏ cuộc sẽ mất 1 <RewardIcon :kind="usePremiumBait ? 'premium' : 'bait'" />.</span>
          <button
            class="font-extrabold text-[#C8431D] hover:underline"
            @click="finishChallenge(false, 'Bạn đã bỏ cuộc giữa chừng (-1 mồi câu).')"
          >
            Bỏ cuộc (-1 <RewardIcon :kind="usePremiumBait ? 'premium' : 'bait'" />)
          </button>
        </div>
      </div>
    </div>

    <!-- Catch Result Modal -->
    <div
      v-if="phase === 'RESULT' && catchResult?.caught && catchResult.fish"
      class="fixed inset-0 z-50 bg-black/65 flex flex-col items-center overflow-y-auto p-4 transition-opacity duration-150"
      :class="{ 'opacity-0': stowing }"
      role="dialog" aria-modal="true" :aria-label="catchResult.fish.nameVi"
    >
      <div
        class="holyy-card my-auto shrink-0 w-full max-w-md p-6 text-center space-y-4 border-2"
        :class="
          catchResult.shiny
            ? 'bg-gradient-to-br from-[#FDF4FF] via-[#FFFBEB] to-[#ECFEFF] border-[#D946EF] shadow-[0_0_32px_rgba(217,70,239,0.45)]'
            : rarityStyle(catchResult.fish.rarity).card
        "
      >
        <div class="flex flex-wrap items-center justify-center gap-2">
          <span
            v-if="catchResult.shiny"
            class="px-3 py-1 rounded-full text-xs font-black bg-gradient-to-r from-fuchsia-600 via-amber-500 to-cyan-500 text-white shadow animate-pulse"
          >
            ✨ SHINY (1%) · {{ getShinyArtSpec(catchResult.fish.code).shinyLabelVi }}
          </span>
          <span
            class="px-3 py-1 rounded-full text-xs font-black border"
            :class="rarityStyle(catchResult.fish.rarity).badge"
          >
            {{ catchResult.fish.rarityLabel }}
          </span>
          <span
            v-if="catchResult.fish.zoneNameVi"
            class="px-2.5 py-1 rounded-full text-xs font-bold bg-white/80 text-[#5C4B41] border border-[#DFC9A6]"
          >
            {{ catchResult.fish.zoneNameVi }}
          </span>
          <span
            v-if="catchResult.newDiscovery"
            class="px-2.5 py-1 rounded-full text-xs font-black bg-[#FEF08A] text-[#854D0E] border border-[#EAB308]"
          >
            ✨ Khám phá mới · +30 <RewardIcon />
          </span>
        </div>

        <div
          class="mx-auto w-40 h-40 rounded-3xl border-2 shadow-inner flex flex-col items-center justify-center relative"
          :class="
            catchResult.shiny
              ? 'bg-gradient-to-br from-slate-900 via-indigo-950 to-purple-950 border-amber-300 shadow-[0_0_24px_rgba(56,189,248,0.5)]'
              : rarityTileStyle(catchResult.fish.rarity, true).showcase
          "
        >
          <Teleport to="body" :disabled="!stowing">
            <div ref="catchArt" class="grid pointer-events-none" :class="{ 'fixed z-[9999]': stowing }">
              <FishArtwork live :code="catchResult.fish.code" :shiny="Boolean(catchResult.shiny)" :size="128" />
            </div>
          </Teleport>
        </div>
        <h3 class="text-2xl font-black text-[#1E1612]">
          <span v-if="catchResult.shiny" class="text-fuchsia-600">✨ Shiny </span>{{ catchResult.fish.nameVi }}
        </h3>
        <div
          v-if="!catchResult.fish.isItem && catchResult.caughtLengthCm"
          class="inline-flex items-center gap-1.5 rounded-full bg-cyan-100 border border-cyan-300 px-3 py-1 text-xs font-black text-cyan-900"
        >
          📏 Chiều dài: {{ (catchResult.caughtLengthCm / 100).toFixed(2) }}m ({{ catchResult.caughtLengthCm }} cm)
        </div>
        <p class="text-sm text-[#5C4B41] leading-relaxed">{{ catchResult.fish.loreVi }}</p>

        <div class="rounded-xl bg-white/80 border border-[#E5D7C4] py-2.5 px-4 inline-flex items-center gap-2 font-black text-[#8F5300]">
          <span>{{ catchResult.shiny ? 'Giá Shiny (×3):' : 'Giá thu mua tại Shop:' }}</span>
          <span><RewardIcon /> {{ catchResult.fish.sellPrice }}</span>
        </div>

        <div class="pt-2 grid grid-cols-2 gap-3">
          <button
            type="button"
            class="holyy-btn holyy-btn-gold w-full flex-col gap-0.5 py-3 px-3 rounded-2xl text-sm font-black"
            :disabled="busyAction || stowing"
            @click="sellCaughtImmediately"
          >
            <span>Bán ngay</span>
            <span class="text-xs font-extrabold opacity-85">(+{{ catchResult.fish.sellPrice }} <RewardIcon />)</span>
          </button>
          <button
            type="button"
            class="holyy-btn holyy-btn-primary w-full flex-col gap-0.5 py-3 px-3 rounded-2xl text-sm font-black"
            :disabled="busyAction || stowing"
            @click="stowCatch"
          >
            <span>🧺 Cất giỏ</span>
            <span class="text-xs font-extrabold opacity-90">&amp; Câu tiếp</span>
          </button>
        </div>
      </div>
    </div>
  </div>

  <FishingDialog v-if="activeTab" :label="activeTab === 'shop' ? 'Cửa hàng mồi' : 'Sổ cá'" @close="closePanel">
    <BaitShop v-if="activeTab === 'shop'"
      :bait="bait" :premium-bait="premiumBait" :coins="coins" :price="baitPrice" :busy="busyAction"
      :premium-price="fishingState?.premiumBaitPrice"
      :entries="basketEntries" :notice="toastMsg" :kind="toastKind"
      @buy="handleBuyBait" @quick-sell="handleQuickSale" @inspect="detailKey = $event" @close="closePanel" />
    <section v-else class="fish-panel">
      <header class="flex items-center gap-3 px-4 py-3">
        <img :src="bookIcon" width="42" height="42" alt="" />
        <h2 class="font-black text-lg sm:text-xl">Sổ cá</h2>
        <span class="text-sm font-bold">{{ discoveredCount }}/{{ catalog.length }}</span>
        <button class="fish-close" type="button" aria-label="Đóng" @click="closePanel"><X :size="20" /></button>
      </header>
      <div v-if="toastMsg" role="status" class="fish-notice" :class="toastKind"><RewardText :text="toastMsg" /></div>

        <div class="fish-pages">
          <div class="space-y-4">
            <!-- Zone Tabs -->
            <div class="flex flex-wrap items-center justify-between gap-2">
              <div class="grid w-full grid-cols-2 sm:grid-cols-3 gap-1 rounded-xl bg-[#F4ECE0] dark:bg-[#2B211B] p-1 border border-[#E5D7C4] dark:border-[#4A3A30]">
                <button
                  type="button"
                  @click="codexZoneFilter = 'ALL'"
                  class="px-3 py-1.5 rounded-lg text-xs font-extrabold transition cursor-pointer"
                  :class="
                    codexZoneFilter === 'ALL'
                      ? 'bg-[#6F7E74] text-white'
                      : 'text-[#5C6660] dark:text-[#DFD2C3] hover:text-[#2E3532]'
                  "
                >
                  🗺️ Tất cả ({{ discoveredCount }}/{{ catalog.length }})
                </button>
                <button
                  v-for="zoneKey in fishingLevels"
                  :key="`codex-${zoneKey}`"
                  type="button"
                  @click="codexZoneFilter = zoneKey"
                  class="px-3 py-1.5 rounded-lg text-xs font-extrabold transition cursor-pointer"
                  :class="
                    codexZoneFilter === zoneKey
                      ? 'bg-[#6F7E74] text-white'
                      : 'text-[#5C6660] dark:text-[#DFD2C3] hover:text-[#2E3532]'
                  "
                >
                  {{ FISHING_ZONES[zoneKey].emoji }} <span class="hidden sm:inline">{{ FISHING_ZONES[zoneKey].titleVi }}</span><span class="sm:hidden">{{ zoneKey }}</span> ({{ discoveredCountForZone(zoneKey) }}/{{ totalCountForZone(zoneKey) }})
                </button>
              </div>
            </div>

            <!-- Frosted Flat Water Collection Showcase Board -->
            <div
              class="rounded-2xl p-3 sm:p-5 text-white space-y-4 transition-colors duration-500"
              :style="{
                background: `linear-gradient(#10202780, #10202766), linear-gradient(180deg, ${activeZone.waterTop}, ${activeZone.waterDeep})`,
              }"
            >
              <!-- Reference-Style Top Bar: Category Filter + Discovery Counter -->
              <div class="rounded-2xl bg-black/15 backdrop-blur-xs px-3 py-2 flex flex-wrap items-center justify-between gap-2.5">


                <!-- All / Creature (Fish Icon) / Item (Shell Icon) Switcher -->
                <div class="inline-flex items-center gap-1 rounded-xl bg-black/20 p-1">
                  <button
                    type="button"
                    @click="codexCategoryFilter = 'all'"
                    class="px-3 py-1.5 rounded-lg text-xs font-extrabold transition cursor-pointer"
                    :class="codexCategoryFilter === 'all' ? 'bg-white/25 text-white shadow-xs' : 'text-white/70 hover:text-white'"
                    title="Tất cả"
                  >
                    Tất cả
                  </button>
                  <button
                    type="button"
                    @click="codexCategoryFilter = 'creature'"
                    class="px-3 py-1.5 rounded-lg text-xs font-extrabold inline-flex items-center gap-1.5 transition cursor-pointer"
                    :class="codexCategoryFilter === 'creature' ? 'bg-white/25 text-white shadow-xs' : 'text-white/70 hover:text-white'"
                    title="Sinh vật biển & nước ngọt"
                  >
                    <svg viewBox="0 0 24 16" class="w-4 h-3 fill-current"><path d="M1 8C4 3 12 2 17 6.5L22 2.5V13.5L17 9.5C12 14 4 13 1 8ZM6 7A1.2 1.2 0 1 0 6 9.4A1.2 1.2 0 1 0 6 7Z" /></svg>
                    <span class="hidden sm:inline">Sinh vật</span>
                  </button>
                  <button
                    type="button"
                    @click="codexCategoryFilter = 'item'"
                    class="px-3 py-1.5 rounded-lg text-xs font-extrabold inline-flex items-center gap-1.5 transition cursor-pointer"
                    :class="codexCategoryFilter === 'item' ? 'bg-white/25 text-white shadow-xs' : 'text-white/70 hover:text-white'"
                    title="Vật phẩm & bảo vật"
                  >
                    <svg viewBox="0 0 24 20" class="w-4 h-3.5 fill-current"><path d="M3 12C3 5.5 7.5 2 12 2C16.5 2 21 5.5 21 12C19.5 15 16.5 17 12 17C7.5 17 4.5 15 3 12ZM8 17H16L14.5 19.5H9.5L8 17Z" /></svg>
                    <span class="hidden sm:inline">Vật phẩm</span>
                  </button>
                </div>

                <!-- Counter -->
                <div class="inline-flex items-center gap-1.5 text-sm font-black text-white">
                  <svg viewBox="0 0 24 16" class="w-4 h-3 fill-current opacity-95"><path d="M1 8C4 3 12 2 17 6.5L22 2.5V13.5L17 9.5C12 14 4 13 1 8ZM6 7A1.2 1.2 0 1 0 6 9.4A1.2 1.2 0 1 0 6 7Z" /></svg>
                  <span>{{ discoveredFilteredCount }}/{{ filteredCodexCatalog.length }}</span>
                </div>
              </div>

              <!-- Reference-Style Square Tile Grid with Rarity Color Coding -->
              <div class="grid grid-cols-2 min-[420px]:grid-cols-3 sm:grid-cols-4 md:grid-cols-6 gap-2.5 sm:gap-3">
                <button
                  v-for="species in filteredCodexCatalog"
                  :key="species.code"
                  type="button"
                  @click="openCodexSpecies(species)"
                  :title="species.discovered ? species.nameVi : 'Chưa khám phá — Bấm để xem gợi ý'"
                  class="group relative aspect-square rounded-2xl border-2 p-2 flex items-center justify-center overflow-hidden transition-all hover:scale-[1.03] cursor-pointer"
                  :class="rarityTileStyle(species.rarity, species.discovered).tile"
                >
                  <!-- Top-left Rarity Label Pill -->
                  <span
                    class="absolute top-1.5 left-1.5 z-10 px-1.5 py-0.5 rounded-md text-[9px] font-black leading-none shadow-xs"
                    :class="rarityTileStyle(species.rarity, species.discovered).pill"
                  >
                    {{ species.rarityLabel }}
                  </span>

                  <!-- Top-right Shiny Discovered Badge -->
                  <span
                    v-if="!species.isItem && species.shinyDiscovered"
                    class="absolute top-1.5 right-1.5 z-10 px-1.5 py-0.5 rounded-md text-[9px] font-black leading-none bg-gradient-to-r from-fuchsia-500 to-amber-400 text-white shadow-xs"
                    title="Đã câu được bản Shiny!"
                  >
                    ✨
                  </span>

                  <!-- Center Flat Vector Artwork when discovered, or '?' when locked -->
                  <FishArtwork
                    v-if="species.discovered"
                    :code="species.code"
                    :size="84"
                    class="w-[74%] h-[74%] group-hover:scale-105"
                  />
                  <span
                    v-else
                    class="text-4xl font-black drop-shadow-sm select-none group-hover:scale-110 transition-transform"
                    :class="rarityTileStyle(species.rarity, false).qText"
                  >
                    ?
                  </span>

                  <!-- Bottom-left Category Icon (Fish for creatures, Scallop Shell for items) -->
                  <div class="absolute bottom-1.5 left-2 z-10 text-white/90 drop-shadow">
                    <svg
                      v-if="getFishArtSpec(species.code).category === 'creature'"
                      viewBox="0 0 24 16"
                      class="w-4 h-2.5 fill-current"
                    >
                      <path d="M1 8C4 3 12 2 17 6.5L22 2.5V13.5L17 9.5C12 14 4 13 1 8ZM6 7A1.2 1.2 0 1 0 6 9.4A1.2 1.2 0 1 0 6 7Z" />
                    </svg>
                    <svg
                      v-else
                      viewBox="0 0 24 20"
                      class="w-3.5 h-3 fill-current"
                    >
                      <path d="M3 12C3 5.5 7.5 2 12 2C16.5 2 21 5.5 21 12C19.5 15 16.5 17 12 17C7.5 17 4.5 15 3 12ZM8 17H16L14.5 19.5H9.5L8 17Z" />
                    </svg>
                  </div>
                </button>
              </div>
            </div>
          </div>

        </div>
    </section>
  </FishingDialog>

  <FishingDialog v-if="selectedCodexSpecies" label="Thông tin loài" @close="selectedCodexSpecies = null">
    <div class="relative max-h-full overflow-y-auto w-full max-w-sm rounded-3xl border-2 border-[#8CB1BD]/60 bg-gradient-to-b from-[#5A7F8A] to-[#43646E] dark:from-[#263C44] dark:to-[#1B2C33] p-6 text-center text-white shadow-2xl space-y-4">
      <button
        type="button"
        class="absolute top-3.5 right-3.5 w-8 h-8 rounded-full bg-white/15 hover:bg-white/25 flex items-center justify-center transition cursor-pointer"
        aria-label="Đóng thông tin loài"
        @click="selectedCodexSpecies = null"
      >
        <X class="w-4 h-4 text-white" />
      </button>

      <div class="flex flex-wrap items-center justify-center gap-2 pt-1">
        <span
          class="px-3 py-1 rounded-full text-xs font-black shadow-xs"
          :class="rarityTileStyle(selectedCodexSpecies.rarity, selectedCodexSpecies.discovered).pill"
        >
          {{ selectedCodexSpecies.rarityLabel }}
        </span>
        <span
          v-if="selectedCodexSpecies.zoneNameVi"
          class="px-2.5 py-1 rounded-full text-xs font-bold bg-black/25 border border-white/15"
        >
          {{ selectedCodexSpecies.zoneNameVi }}
        </span>
      </div>

      <div
        class="mx-auto w-40 h-40 rounded-3xl border-2 flex items-center justify-center"
        :class="
          codexPreviewShiny && selectedCodexSpecies.shinyDiscovered
            ? 'bg-gradient-to-br from-slate-900 via-indigo-950 to-purple-950 border-amber-300 shadow-[0_0_24px_rgba(56,189,248,0.45)]'
            : rarityTileStyle(selectedCodexSpecies.rarity, selectedCodexSpecies.discovered).showcase
        "
      >
        <FishArtwork
          v-if="selectedCodexSpecies.discovered"
          live
          :code="selectedCodexSpecies.code"
          :shiny="codexPreviewShiny && Boolean(selectedCodexSpecies.shinyDiscovered)"
          :size="136"
        />
        <span
          v-else
          class="text-6xl font-black drop-shadow select-none"
          :class="rarityTileStyle(selectedCodexSpecies.rarity, false).qText"
        >
          ?
        </span>
      </div>

      <!-- Toggle Normal vs Shiny inside Codex Modal -->
      <div
        v-if="selectedCodexSpecies.discovered && getFishArtSpec(selectedCodexSpecies.code).category === 'creature'"
        class="inline-flex items-center gap-1 rounded-xl bg-black/25 p-1 border border-white/15"
      >
        <button
          type="button"
          @click="codexPreviewShiny = false"
          class="px-3 py-1 rounded-lg text-xs font-extrabold transition cursor-pointer"
          :class="!codexPreviewShiny ? 'bg-white/25 text-white shadow-xs' : 'text-white/70 hover:text-white'"
        >
          Bản thường
        </button>
        <button
          type="button"
          :disabled="!selectedCodexSpecies.shinyDiscovered"
          @click="codexPreviewShiny = true"
          class="px-3 py-1 rounded-lg text-xs font-extrabold transition"
          :class="
            !selectedCodexSpecies.shinyDiscovered
              ? 'text-white/40 cursor-not-allowed'
              : codexPreviewShiny
                ? 'bg-gradient-to-r from-fuchsia-500 to-amber-500 text-white shadow-xs cursor-pointer'
                : 'text-amber-200 hover:bg-white/10 cursor-pointer'
          "
        >
          {{ selectedCodexSpecies.shinyDiscovered ? '✨ Bản Shiny' : '🔒 Shiny (1%)' }}
        </button>
      </div>

      <h3 class="text-xl font-black">
        {{
          selectedCodexSpecies.discovered
            ? `${codexPreviewShiny && selectedCodexSpecies.shinyDiscovered ? '✨ Shiny ' : ''}${selectedCodexSpecies.nameVi}`
            : 'Chưa khám phá'
        }}
      </h3>
      <p class="text-sm text-white/85 leading-relaxed">
        {{
          selectedCodexSpecies.discovered
            ? codexPreviewShiny && selectedCodexSpecies.shinyDiscovered
              ? `${selectedCodexSpecies.loreVi} (Chủ đề: ${getShinyArtSpec(selectedCodexSpecies.code).shinyLabelVi})`
              : selectedCodexSpecies.loreVi
            : `Hãy thả cần tại ${selectedCodexSpecies.zoneNameVi || 'hồ Holyy'} để mở khóa loài này vào bộ sưu tập!`
        }}
      </p>

      <div class="rounded-2xl bg-black/20 border border-white/15 py-2.5 px-4 flex flex-wrap items-center justify-around gap-2 text-xs font-bold">
        <span>
          Giá:
          <strong class="text-[#FDE047]">
            {{ codexPreviewShiny && selectedCodexSpecies.shinyDiscovered ? (selectedCodexSpecies.shinySellPrice || selectedCodexSpecies.sellPrice * 3) : selectedCodexSpecies.sellPrice }} <RewardIcon />
          </strong>
        </span>
        <span>
          🎣 Đã câu:
          <strong>
            {{ selectedCodexSpecies.totalCaught }} lần
            <template v-if="!selectedCodexSpecies.isItem && selectedCodexSpecies.shinyTotalCaught"> ({{ selectedCodexSpecies.shinyTotalCaught }} ✨)</template>
          </strong>
        </span>
        <span v-if="!selectedCodexSpecies.isItem && selectedCodexSpecies.discovered && (selectedCodexSpecies.maxLengthCm ?? 0) > 0">
          📏 Dài: <strong>{{ ((selectedCodexSpecies.minLengthCm || 0) / 100).toFixed(2) }}m – {{ ((selectedCodexSpecies.maxLengthCm || 0) / 100).toFixed(2) }}m</strong>
        </span>
      </div>
    </div>
  </FishingDialog>
  <FishDetailModal
    v-if="detailEntry"
    :key="detailEntry.key"
    :item="detailEntry.item"
    :shiny="detailEntry.isShiny"
    :qty="detailEntry.qty"
    :price="detailEntry.unitPrice"
    :tile-class="rarityTileStyle(detailEntry.item.rarity, true).showcase"
    :pill-class="rarityTileStyle(detailEntry.item.rarity, true).pill"
    :busy="busyAction"
    @close="detailKey = null"
    @sold="handleSelectedSale"
    @sell-all="sellEntry(detailEntry)"
  />
  <FishingDialog v-if="confirmingSale && detailEntry" label="Xác nhận bán" @close="confirmingSale = false">
    <section class="fish-panel max-w-sm p-5 text-center gap-4">
      <h2 class="text-xl font-black">Bán vật phẩm quý?</h2>
      <p>{{ detailEntry.qty }} × {{ detailEntry.isShiny ? 'Shiny ' : '' }}{{ detailEntry.item.nameVi }}</p>
      <div class="flex gap-3">
        <button class="holyy-btn holyy-btn-ghost flex-1 py-2" autofocus @click="confirmingSale = false">Giữ lại</button>
        <button class="holyy-btn holyy-btn-seal flex-1 py-2" @click="sellEntry(detailEntry, true)">
          Bán · <RewardIcon /> {{ detailEntry.qty * detailEntry.unitPrice }}
        </button>
      </div>
    </section>
  </FishingDialog>
</template>

<style scoped>
.fish-tools {
  position: absolute;
  top: 12px;
  right: 12px;
  z-index: 20;
  display: flex;
  gap: 9px;
}
.fish-tools button, .fish-close {
  display: grid;
  place-items: center;
  position: relative;
  cursor: pointer;
}
.fish-tools button {
  width: 46px;
  height: 46px;
  border-radius: 12px;
  filter: drop-shadow(0 2px 1px #34200c4d);
}
.fish-tools img { width: 100%; height: 100%; transform: scale(1.17); }
.luck-bottle {
  position: relative; display: grid; place-items: center; width: 48px; height: 48px;
  background: #ffffff32; border: 1px solid #fff9; border-radius: 50%; cursor: pointer;
  transition: transform .18s; backdrop-filter: blur(3px);
}
.luck-bottle:disabled { cursor: default; }
.luck-bottle:disabled:not(.active) { opacity: .6; }
.luck-bottle:enabled:hover { transform: scale(1.08); }
.luck-bottle img { width: 32px; }
.luck-bottle b { position: absolute; right: -4px; bottom: -2px; background: #185b47; color: white; font-size: 11px; min-width: 18px; padding: 1px 4px; border-radius: 12px; }
.luck-bottle.active { width: 54px; height: 54px; background: #168358; border-color: #a4ffc8; box-shadow: inset 0 2px 6px #98ffaf66, 0 0 14px #49e69266; }
.luck-bottle svg { position: absolute; inset: 0; width: 100%; height: 100%; fill: #cbffae55; transform: rotate(31deg); }
.luck-bottle span { position: relative; color: white; font: 800 12px var(--font-sans); font-variant-numeric: tabular-nums; text-shadow: 0 1px 3px #083c1b; }
.premium-bait {
  position: relative;
  display: grid;
  place-items: center;
  width: 44px;
  height: 44px;
  border-radius: 50%;
  border: 1px solid #fff7cf88;
  background: #fff9dc29;
  backdrop-filter: blur(2px);
  cursor: pointer;
}
.premium-bait:disabled { cursor: default; }
.premium-bait:focus-visible { outline: 3px solid #fff; outline-offset: 3px; }
.premium-worm {
  font-size: 23px;
  line-height: 1;
  user-select: none;
  opacity: .46;
  filter: brightness(0) invert(91%) sepia(43%) saturate(610%) hue-rotate(336deg);
}
.premium-bait[aria-pressed="true"] {
  border-color: #fff1a0;
  background: radial-gradient(#965313c9, #693b09df);
  box-shadow: inset 0 0 7px #ffc740b0, 0 0 11px #ffce49a8;
}
.premium-bait[aria-pressed="true"] .premium-worm {
  opacity: 1;
  filter: hue-rotate(76deg) saturate(2.2) brightness(1.5) drop-shadow(0 0 3px #ffe865);
}
.bait-glints {
  position: absolute;
  width: 112%;
  pointer-events: none;
  fill: #fffad2;
  filter: drop-shadow(0 0 2px #ffce31);
}
@media (prefers-reduced-motion: no-preference) {
  .premium-worm { transition: opacity .2s, filter .2s; }
  .bait-glints path {
    transform-box: fill-box;
    transform-origin: center;
    animation: bait-glint 1.65s ease-in-out infinite;
  }
  .bait-glints path:nth-child(2) { animation-delay: -.55s; }
  .bait-glints path:nth-child(3) { animation-delay: -1.1s; }
}
@keyframes bait-glint {
  0%, 80%, 100% { opacity: 0; transform: scale(.25); }
  37% { opacity: 1; transform: scale(1.15); }
}
.fish-tools button:disabled { opacity: .55; cursor: default; }
.fish-panel {
  --edge: var(--night-ink, #261815);
  display: flex;
  flex-direction: column;
  width: min(100%, 860px);
  max-height: min(90dvh, 900px);
  background: var(--night-panel, #fffaf0);
  border: 3px solid var(--edge);
  box-shadow: 6px 6px #ec7127;
  color: var(--night-paper, #342017);
}
.fish-panel header {
  border-bottom: 2px solid var(--edge);
  background: linear-gradient(115deg, #ff9c41, #ffcd78);
  color: #301808;
}
.fish-panel header img { transform: scale(1.15); }
.fish-close {
  margin-left: auto;
  width: 40px;
  height: 40px;
  border: 2px solid #281b15;
  background: #fff;
  box-shadow: 2px 3px #281b15;
}
.fish-pages { padding: clamp(10px, 2vw, 22px); overflow-y: auto; overscroll-behavior: contain; }
.fish-notice { background: #dcfce7; color: #14532d; padding: 10px; text-align: center; font-size: .85rem; font-weight: 700; }
.fish-notice.warn { background: #ffedd5; color: #9a3412; }
.fish-tools button:focus-visible, .fish-panel button:focus-visible { outline: 3px solid #ed6713; outline-offset: 2px; }
@media (prefers-reduced-motion: no-preference) {
  .fish-tools button, .fish-close { transition: transform .16s; }
  @media (hover: hover) and (pointer: fine) {
    .fish-tools button:enabled:hover, .fish-close:hover { transform: translateY(-3px) scale(1.05); }
  }
  .fish-tools button:enabled:active, .fish-close:active { transform: translateY(2px); box-shadow: none; }
}

@keyframes holyyBob {
  0%,
  100% {
    transform: translateY(0);
  }
  50% {
    transform: translateY(-5px);
  }
}

@keyframes holyySway {
  0%,
  100% {
    transform: translateX(-1.5px) translateY(0);
  }
  50% {
    transform: translateX(1.5px) translateY(-1px);
  }
}

@keyframes holyyFloatBob {
  0%,
  100% {
    transform: translateY(0);
  }
  50% {
    transform: translateY(3px);
  }
}

.bite-shadow { fill: #000; opacity: .88; }
.bite-shadow.approaching {
  animation-name: approachHook;
  animation-fill-mode: both;
  animation-timing-function: linear;
}
@keyframes approachHook {
  0% { opacity: 0; transform: translate(130px, 58px) rotate(20deg) scale(.72); }
  35% { opacity: .65; transform: translate(74px, 40px) rotate(26deg) scale(.88); }
  78% { opacity: .83; transform: translate(21px, 8px) rotate(15deg); }
  100% { opacity: .88; transform: translate(0, 0) rotate(9deg); }
}
.bite-body { animation: tugHook .56s ease-in-out infinite alternate; }
.bite-tail { transform-origin: 49px 0; animation: flickTail .22s ease-in-out infinite alternate; }
.bite-fin { transform-origin: 17px 7px; animation: fanFin .38s ease-in-out infinite alternate; }
@keyframes tugHook { from { transform: rotate(4deg); } to { transform: rotate(13deg); } }
@keyframes flickTail {
  from { transform: rotate(-14deg) scaleX(.78); }
  to { transform: rotate(14deg); }
}
@keyframes fanFin { from { transform: rotate(-15deg); } to { transform: rotate(12deg); } }
@media (prefers-reduced-motion: reduce) {
  .bite-shadow.approaching { display: none; }
  .bite-body, .bite-tail, .bite-fin, .holyy-bite-jiggle { animation: none; }
}

@keyframes holyyBiteJiggle {
  0%,
  100% {
    transform: translateY(0) scale(1);
  }
  25% {
    transform: translateY(4px) translateX(-1.5px) scale(0.96);
  }
  75% {
    transform: translateY(2px) translateX(1.5px) scale(1.04);
  }
}

@keyframes holyyRipple {
  0% {
    transform: scale(0.6);
    opacity: 0.9;
  }
  100% {
    transform: scale(1.55);
    opacity: 0;
  }
}

@keyframes holyySplashLeft {
  0% {
    transform: translate(0, 0) scale(1);
    opacity: 0.95;
  }
  100% {
    transform: translate(-12px, -14px) scale(0.4);
    opacity: 0;
  }
}

@keyframes holyySplashRight {
  0% {
    transform: translate(0, 0) scale(1);
    opacity: 0.95;
  }
  100% {
    transform: translate(12px, -15px) scale(0.4);
    opacity: 0;
  }
}

@keyframes holyySplashUp {
  0% {
    transform: translateY(0) scale(1);
    opacity: 0.95;
  }
  100% {
    transform: translateY(-18px) scale(0.35);
    opacity: 0;
  }
}

@keyframes flatBubbleRise {
  0% {
    transform: translateY(0) scale(0.8);
    opacity: 0;
  }
  18% {
    opacity: 0.45;
  }
  85% {
    opacity: 0.28;
  }
  100% {
    transform: translateY(-290px) scale(1.1);
    opacity: 0;
  }
}

@keyframes flatRayPulse {
  0%,
  100% {
    opacity: 0.45;
  }
  50% {
    opacity: 0.85;
  }
}

.flat-bubble-rise {
  animation-name: flatBubbleRise;
  animation-timing-function: ease-in-out;
  animation-iteration-count: infinite;
}

.flat-ray-pulse {
  animation: flatRayPulse 1.6s ease-in-out infinite;
}

.holyy-bob {
  animation: holyyBob 1.8s ease-in-out infinite;
}

.holyy-sway {
  animation: holyySway 2.8s ease-in-out infinite;
}

.holyy-float-bob {
  animation: holyyFloatBob 1.6s ease-in-out infinite;
}

.holyy-bite-jiggle {
  animation: holyyBiteJiggle 0.28s ease-in-out infinite;
}

.holyy-ripple {
  animation: holyyRipple 1.5s ease-out infinite;
}

.holyy-ripple-delayed {
  animation-delay: 0.75s;
}

.holyy-splash-left {
  animation: holyySplashLeft 0.65s ease-out infinite;
}

.holyy-splash-right {
  animation: holyySplashRight 0.65s ease-out infinite;
}

.holyy-splash-up {
  animation: holyySplashUp 0.65s ease-out infinite;
}
</style>
