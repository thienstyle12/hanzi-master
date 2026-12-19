<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, onMounted, ref } from 'vue'
import { Volume2, VolumeX, X } from 'lucide-vue-next'
import HanziWriter from 'hanzi-writer'
import { createFishingAudio } from '../utils/fishingAudio'
import {
  minigameApi,
  type FishItem,
  type FishRarity,
  type FishingCatchResult,
  type FishingChallenge,
  type FishingState,
} from '../api/economy'
import { useEconomyStore } from '../stores/economy'
import { useMusicStore } from '../stores/music'
import { usePlacementStore } from '../stores/placement'
import FishArtwork from '../components/FishArtwork.vue'
import { getFishArtSpec, getShinyArtSpec } from '../data/fishArtworkCatalog'
import { getSpriteDefaultFacing } from '../data/fishSpriteCatalog'

type Phase = 'IDLE' | 'CASTING' | 'WAITING' | 'TIMING' | 'LOADING_CHALLENGE' | 'CHALLENGE' | 'RESULT'
type BottomTab = 'shop' | 'basket' | 'codex'
type HskFishingZone = 'HSK1' | 'HSK2' | 'HSK3'

const FOX_TAIL_PATH = 'M53 138 C45 127 41 111 34 99 C29 89 18 90 11 98 C2 108 11 122 18 132 C26 143 22 153 15 164 C6 178 9 192 21 198 C34 204 48 188 55 173 C64 155 66 144 60 140 C58 139 55 138 53 138 Z'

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
    sunColor: string
    hillFar: string
    hillNear: string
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
    skyTop: '#EDE6D6',
    skyBottom: '#DFD6BE',
    waterTop: '#CFC9AB',
    waterMid: '#B5AE88',
    waterDeep: '#8E8A67',
    sunColor: '#FBF3D9',
    hillFar: '#D2CAB2',
    hillNear: '#B8B196',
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
    sunColor: '#F1F8F4',
    hillFar: '#B3C9C2',
    hillNear: '#8EAFA7',
    waveColor: '#C5DBD4',
    rayColor: '#E6F9E8',
    ambientFish: [
      { code: 'H2_MINNOW', topPct: 33, size: 40, durationSec: 21, delaySec: -3, direction: 'rtl', opacity: 0.82, tiltDeg: -3 },
      { code: 'H2_JADE_TROUT', topPct: 47, size: 52, durationSec: 25, delaySec: -12, direction: 'ltr', opacity: 0.88, tiltDeg: 2 },
      { code: 'H2_GOLD_BARBEL', topPct: 60, size: 46, durationSec: 28, delaySec: -19, direction: 'rtl', opacity: 0.82, tiltDeg: -2 },
      { code: 'H2_WATERFALL_KOI', topPct: 73, size: 60, durationSec: 32, delaySec: -7, direction: 'ltr', opacity: 0.86, tiltDeg: 3 },
      { code: 'H2_STREAM_LOACH', topPct: 42, size: 44, durationSec: 27, delaySec: -15, direction: 'ltr', opacity: 0.68, tiltDeg: 5 },
      { code: 'H2_SILVER_MULLET', topPct: 66, size: 38, durationSec: 23, delaySec: -9, direction: 'rtl', opacity: 0.64, tiltDeg: -4 },
    ],
    rodTip: { x: 186, y: 106 },
    idleBobber: { x: 198, y: 244 },
    waterSpot: { x: 244, y: 302 },
    castCtrl: { x: 224, y: 200 },
  },
  HSK3: {
    code: 'HSK3',
    shortLabel: 'HSK 3',
    buttonLabel: 'HSK 3',
    titleVi: 'Đảo Biển San Hô',
    emoji: '🏝️',
    depthLabel: '31m',
    skyTop: '#CBD3E0',
    skyBottom: '#B1BDCE',
    waterTop: '#96A4BA',
    waterMid: '#7C8BA5',
    waterDeep: '#5D6E89',
    sunColor: '#EEF2F8',
    hillFar: '#A3B0C4',
    hillNear: '#8595AE',
    waveColor: '#BAC6D8',
    rayColor: '#FFF8B8',
    ambientFish: [
      { code: 'H3_MACKEREL_SILVER', topPct: 33, size: 44, durationSec: 22, delaySec: -5, direction: 'ltr', opacity: 0.84, tiltDeg: 3 },
      { code: 'H3_CLOWNFISH', topPct: 44, size: 38, durationSec: 25, delaySec: -16, direction: 'rtl', opacity: 0.86, tiltDeg: -3 },
      { code: 'H3_SHARK_WHALE', topPct: 55, size: 68, durationSec: 32, delaySec: -10, direction: 'ltr', opacity: 0.85, tiltDeg: 3 },
      { code: 'H3_MANTA_RAY', topPct: 68, size: 66, durationSec: 34, delaySec: -20, direction: 'rtl', opacity: 0.78, tiltDeg: -2 },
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
const initialZone: HskFishingZone =
  placementStore.selectedLevel === 'HSK3' || placementStore.selectedLevel === 'HSK4'
    ? 'HSK3'
    : placementStore.selectedLevel === 'HSK2'
      ? 'HSK2'
      : 'HSK1'
const selectedHsk = ref<HskFishingZone>(initialZone)
const codexZoneFilter = ref<'ALL' | HskFishingZone>(initialZone)
const codexCategoryFilter = ref<'all' | 'creature' | 'item'>('all')
const selectedCodexSpecies = ref<FishItem | null>(null)
const codexPreviewShiny = ref(false)
const activeZone = computed(() => FISHING_ZONES[selectedHsk.value])
const phase = ref<Phase>('IDLE')
const activeTab = ref<BottomTab>('shop')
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
const blindChars = ref<string[]>([])
const blindCharIndex = ref(0)

// Animated bobber coordinates & water splash state
const bobberX = ref(FISHING_ZONES[initialZone].idleBobber.x)
const bobberY = ref(FISHING_ZONES[initialZone].idleBobber.y)
const splashActive = ref(false)
const foxTailSnowed = ref(true)
const foxTailSnowBurst = ref(false)
const biteShadowIndex = ref<number | null>(null)
const biteShadowStart = ref({ x: 50, y: 70 })
const biteShadowApproaching = ref(false)

const writerContainer = ref<HTMLElement | null>(null)
let writerInstance: ReturnType<typeof HanziWriter.create> | null = null

let biteTimer: number | null = null
let escapeTimer: number | null = null
let timingRaf: number | null = null
let countdownTimer: number | null = null
let toastTimer: number | null = null
let castRaf: number | null = null
let splashTimer: number | null = null
let foxTailSnowTimer: number | null = null
let foxTailBurstTimer: number | null = null
let blindAdvanceTimer: number | null = null
let luckBuffTicker: number | null = null

const coins = computed(() => fishingState.value?.coins ?? economyStore.coins)
const bait = computed(() => fishingState.value?.fishingBait ?? economyStore.fishingBait)
const premiumBait = computed(() => fishingState.value?.premiumBait ?? 0)
const luckPotions = computed(() => fishingState.value?.luckPotions ?? economyStore.luckPotions)
const luckBuffRemainingSec = ref(0)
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
    if ((f.shinyQuantity ?? 0) > 0) {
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

const totalBasketCount = computed(() => basketEntries.value.reduce((acc, e) => acc + e.qty, 0))
const totalBasketValue = computed(() =>
  basketEntries.value.reduce((acc, e) => acc + e.qty * e.unitPrice, 0),
)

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
  biteShadowIndex.value = null
  biteShadowApproaching.value = false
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
    luckBuffRemainingSec.value = Math.max(0, state.luckBuffRemainingSeconds ?? 0)
    economyStore.updateWallet(state.coins, state.fishingBait)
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
  if (busyAction.value || luckPotions.value < 1) return
  busyAction.value = true
  try {
    const res = await minigameApi.useLuckPotion()
    luckBuffRemainingSec.value = Math.max(0, res.luckBuffRemainingSeconds)
    economyStore.applyLuckBuff(res.luckPotions, res.luckBuffExpiresAt, res.luckBuffRemainingSeconds)
    await loadFishingState()
    showToast('🧪 Đã kích hoạt Thuốc May Mắn: ×2 tỉ lệ cá Siêu hiếm & Bí ẩn trong 5 phút!', 'success')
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
  luckBuffTicker = window.setInterval(() => {
    if (luckBuffRemainingSec.value > 0) {
      luckBuffRemainingSec.value = Math.max(0, luckBuffRemainingSec.value - 1)
    }
  }, 1000)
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
  if (foxTailSnowTimer) window.clearTimeout(foxTailSnowTimer)
  if (foxTailBurstTimer) window.clearTimeout(foxTailBurstTimer)
})

function shakeFoxTailSnow() {
  foxTailSnowed.value = false
  foxTailSnowBurst.value = true
  if (foxTailSnowTimer) window.clearTimeout(foxTailSnowTimer)
  if (foxTailBurstTimer) window.clearTimeout(foxTailBurstTimer)
  foxTailBurstTimer = window.setTimeout(() => {
    foxTailSnowBurst.value = false
    foxTailBurstTimer = null
  }, 900)
  foxTailSnowTimer = window.setTimeout(() => {
    foxTailSnowed.value = true
    foxTailSnowTimer = null
  }, 3 * 60 * 1000)
}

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
      showToast('Bạn hết mồi câu rồi! Hãy mua thêm mồi ở Cửa hàng bên dưới.', 'warn')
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
  biteShadowIndex.value = Math.floor(Math.random() * activeZone.value.ambientFish.length)
  biteShadowStart.value = { x: 12 + Math.random() * 76, y: 62 + Math.random() * 25 }
  biteShadowApproaching.value = false
  void nextTick(() => {
    window.requestAnimationFrame(() => {
      biteShadowApproaching.value = true
    })
  })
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
  shakeFoxTailSnow()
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
  writerInstance = HanziWriter.create(writerContainer.value, char, {
    width: 220,
    height: 220,
    padding: 12,
    showOutline: false,
    showCharacter: false,
    showHintAfterMisses: 2,
    highlightOnComplete: true,
    strokeColor: '#1E1612',
    drawingColor: '#C8431D',
    highlightColor: '#D99B07',
    outlineColor: '#EADFD0',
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
    const result = await minigameApi.resolveFishingCatch(currentId, success, usePremiumBait.value)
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
      showToast(statusText.value, 'warn')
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

async function handleBuyBait(qty: number) {
  if (busyAction.value) return
  busyAction.value = true
  try {
    const res = await minigameApi.buyBait(qty)
    showToast(`Đã mua +${res.quantityBought} mồi câu với giá ${res.totalCost} Xu!`, 'success')
    await loadFishingState()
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
    showToast(
      `Đã bán ${res.soldCount}x ${isShiny ? '✨ Shiny ' : ''}${item.nameVi} thu về +${res.coinsEarned} Xu!`,
      'success',
    )
    await loadFishingState()
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không thể bán cá.', 'warn')
  } finally {
    busyAction.value = false
  }
}

async function handleSellAllFish() {
  if (busyAction.value || totalBasketCount.value === 0) return
  busyAction.value = true
  try {
    const res = await minigameApi.sellFish({ sellAll: true })
    showToast(`Đã bán sạch giỏ (${res.soldCount} con), nhận +${res.coinsEarned} Xu!`, 'success')
    await loadFishingState()
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không thể bán giỏ cá.', 'warn')
  } finally {
    busyAction.value = false
  }
}

async function sellCaughtImmediately() {
  const fish = catchResult.value?.fish
  if (!fish) return
  await handleSellFish(fish, 1, Boolean(catchResult.value?.shiny))
  catchResult.value = null
  phase.value = 'IDLE'
}
</script>

<template>
  <div class="space-y-6 pb-12">
    <!-- Toast -->
    <div
      v-if="toastMsg"
      class="fixed bottom-5 right-5 z-50 px-5 py-3.5 rounded-2xl shadow-xl font-bold text-sm border max-w-md"
      :class="
        toastKind === 'success'
          ? 'bg-[#ECFDF5] border-[#10B981] text-[#065F46]'
          : toastKind === 'warn'
            ? 'bg-[#FFF4ED] border-[#EA580C] text-[#9A3412]'
            : 'bg-[#FFFDF7] border-[#D6C7B2] text-[#3F3128]'
      "
    >
      {{ toastMsg }}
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
            v-for="zoneKey in (['HSK1', 'HSK2', 'HSK3'] as HskFishingZone[])"
            :key="zoneKey"
            class="px-3.5 py-1.5 rounded-full text-xs font-bold transition-all cursor-pointer"
            :class="
              selectedHsk === zoneKey
                ? 'bg-[#6F7E74] text-white'
                : 'text-[#5C6660] dark:text-white/65 hover:text-[#2E3532] dark:hover:text-white'
            "
            :disabled="phase !== 'IDLE' && phase !== 'RESULT'"
            @click="selectFishingZone(zoneKey)"
          >
            {{ FISHING_ZONES[zoneKey].buttonLabel }}
          </button>
        </div>

        <div class="px-3.5 py-1.5 rounded-full bg-[#EAE5D8] dark:bg-white/10 text-[#5C533D] dark:text-[#EFE6CE] font-bold text-xs flex items-center gap-1.5">
          <span class="h-2 w-2 rounded-full bg-[#D8B45E]" />
          <span>{{ coins }} Xu</span>
        </div>
        <div class="px-3.5 py-1.5 rounded-full bg-[#E4ECE8] dark:bg-white/10 text-[#415950] dark:text-[#CDE4DB] font-bold text-xs flex items-center gap-1.5">
          <span class="h-2 w-2 rounded-full bg-[#77A393]" />
          <span>{{ bait }} Mồi</span>
        </div>
        <button
          v-if="luckPotions > 0"
          type="button"
          :disabled="busyAction"
          @click="handleUseLuckPotion"
          class="px-3 py-1.5 rounded-full bg-[#E0EFEA] dark:bg-emerald-900/40 text-[#2E6254] dark:text-emerald-200 font-bold text-xs flex items-center gap-1.5 hover:opacity-90 transition cursor-pointer"
          title="Dùng 1 lọ để ×2 tỉ lệ cá Siêu hiếm & Bí ẩn trong 5 phút"
        >
          <span>Thuốc MM ({{ luckPotions }})</span>
        </button>
        <div
          v-if="luckBuffRemainingSec > 0"
          class="px-3 py-1.5 rounded-full bg-[#5B8A7E] text-white font-bold text-xs flex items-center gap-1.5"
        >
          <span>×2 May mắn · {{ formatCountdown(luckBuffRemainingSec) }}</span>
        </div>
      </div>
    </section>

    <!-- Minimalist 2D Flat Vector Fishing Stage (Fishing and Life–inspired) -->
    <section class="max-w-[520px] mx-auto w-full">
      <div class="overflow-hidden rounded-[28px] bg-[#A6A38A] shadow-sm">
        <div
          class="relative aspect-[4/5] w-full overflow-hidden transition-colors duration-700"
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
                <stop offset="0%" :stop-color="activeZone.sunColor" stop-opacity="0.22" />
                <stop offset="100%" :stop-color="activeZone.sunColor" stop-opacity="0" />
              </linearGradient>
            </defs>

            <!-- Sky Band -->
            <rect x="0" y="0" width="420" height="152" :fill="`url(#sky-grad-${activeZone.code})`" />

            <!-- Soft Flat Sun Disc -->
            <circle cx="318" cy="76" r="30" :fill="activeZone.sunColor" opacity="0.86" />
            <circle cx="318" cy="76" r="46" :fill="activeZone.sunColor" opacity="0.24" />

            <!-- Minimal Distant Flat Hills / Island -->
            <path d="M0 152 Q92 108 192 140 Q290 116 420 144 L420 156 L0 156 Z" :fill="activeZone.hillFar" opacity="0.65" />
            <path d="M0 152 Q128 124 252 146 Q346 128 420 148 L420 158 L0 158 Z" :fill="activeZone.hillNear" opacity="0.45" />

            <!-- Deep Water Gradient -->
            <rect x="0" y="152" width="420" height="373" :fill="`url(#water-grad-${activeZone.code})`" />

            <!-- Soft Diagonal Sun Shafts Underwater -->
            <polygon points="278,152 338,152 246,498 164,498" :fill="`url(#ray-grad-${activeZone.code})`" />
            <polygon points="145,152 188,152 98,438 48,438" :fill="`url(#ray-grad-${activeZone.code})`" opacity="0.7" />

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

          <!-- Ambient Drifting Flat Vector Fish (Lineless Art) -->
          <div class="pointer-events-none absolute inset-0 overflow-hidden select-none">
            <template v-for="(fish, idx) in activeZone.ambientFish" :key="`${activeZone.code}-${fish.code}-${idx}`">
              <div
                v-if="phase !== 'TIMING' || idx !== biteShadowIndex"
                class="absolute"
                :class="fish.direction === 'ltr' ? 'flat-swim-ltr' : 'flat-swim-rtl'"
                :style="{
                  top: `${fish.topPct}%`,
                  opacity: fish.opacity,
                  animationDuration: `${fish.durationSec}s`,
                  animationDelay: `${fish.delaySec}s`,
                }"
              >
                <div
                  class="fish-shadow"
                  :style="{
                    transform: `scaleX(${(fish.direction === 'ltr' ? 1 : -1) * getSpriteDefaultFacing(fish.code)}) rotate(${fish.tiltDeg}deg)`,
                  }"
                >
                  <FishArtwork :code="fish.code" :size="fish.size" />
                </div>
              </div>
            </template>

            <div
              v-if="phase === 'TIMING' && biteShadowIndex !== null"
              class="bite-shadow absolute z-[5]"
              :style="{
                left: `${biteShadowApproaching ? (bobberX / 420) * 100 : biteShadowStart.x}%`,
                top: `${biteShadowApproaching ? (bobberY / 525) * 100 : biteShadowStart.y}%`,
                width: `${activeZone.ambientFish[biteShadowIndex]?.size ?? 42}px`,
              }"
            >
              <FishArtwork
                :code="activeZone.ambientFish[biteShadowIndex]?.code ?? 'GOBY_FISH'"
                :size="activeZone.ambientFish[biteShadowIndex]?.size ?? 42"
              />
            </div>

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

              <!-- Flat Lineless Wooden Boat / Dock -->
              <g>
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
                <!-- Long, plume-shaped tail, gently swaying from its base -->
                <g class="fox-tail-sway">
                  <path :d="FOX_TAIL_PATH" fill="#D96E31" />
                  <path d="M13 105 C8 101 8 95 13 92 C12 98 18 102 24 104 C31 109 36 118 40 128 C33 122 28 117 23 115 C18 112 15 109 13 105 Z" fill="#EE8A4D" opacity="0.86" />
                  <path d="M15 145 C21 151 28 151 35 147 C31 156 25 162 20 166 C15 163 12 155 15 145 Z" fill="#C95E2C" opacity="0.52" />
                  <path d="M10 174 C17 177 20 184 27 188 C36 191 45 183 51 174 C48 188 36 199 25 199 C14 196 8 186 10 174 Z" fill="#F2D9B9" />
                  <path v-if="foxTailSnowed" :d="FOX_TAIL_PATH" fill="#F4F9FC" class="fox-tail-snow" />
                  <g v-if="foxTailSnowed" class="fox-tail-snow-drift">
                    <path d="M10 103 C14 98 18 101 21 99 C26 97 30 101 32 105 C37 102 41 106 43 111 C38 110 35 114 30 111 C25 115 21 111 17 114 C13 112 10 108 10 103 Z" fill="#FFFFFF" />
                    <path d="M10 158 C15 153 19 157 23 154 C29 154 32 158 36 161 C31 164 27 160 22 165 C17 164 13 162 10 158 Z" fill="#FFFFFF" />
                  </g>
                </g>
                <g v-if="foxTailSnowBurst" class="fox-snow-flurry">
                  <circle cx="10" cy="109" r="2.7" fill="#FFFFFF" />
                  <circle cx="31" cy="98" r="2" fill="#F8FCFF" />
                  <circle cx="48" cy="132" r="2.4" fill="#FFFFFF" />
                  <circle cx="13" cy="162" r="2.1" fill="#FFFFFF" />
                  <circle cx="37" cy="188" r="2.5" fill="#F8FCFF" />
                  <path d="M16 92 l2 3 3 1-3 1-2 3-1-3-3-1 3-1z" fill="#FFFFFF" />
                  <path d="M51 159 l1.5 2.5 2.5 1-2.5 1-1.5 2.5-1-2.5-2.5-1 2.5-1z" fill="#FFFFFF" />
                </g>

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
              class="flex h-9 w-9 items-center justify-center rounded-full bg-white/20 text-white hover:bg-white/30 transition cursor-pointer backdrop-blur-[2px]"
              :title="musicEnabled ? `Tắt nhạc ${musicStore.currentTrack.title}` : `Bật nhạc ${musicStore.currentTrack.title}`"
              :aria-label="musicEnabled ? 'Tắt nhạc' : 'Bật nhạc'"
            >
              <Volume2 v-if="musicEnabled" class="h-4 w-4" />
              <VolumeX v-else class="h-4 w-4 opacity-70" />
            </button>

            <button
              v-if="phase === 'CASTING' || phase === 'WAITING'"
              type="button"
              class="rounded-full bg-white/20 px-3 py-1.5 text-[11px] font-semibold text-white hover:bg-white/30 transition cursor-pointer backdrop-blur-[2px]"
              @click="cancelFishing"
            >
              Thu cần
            </button>
          </div>

          <!-- Top-Right Translucent Flat Slot Icons (Reference Chest / Inventory Style) -->
          <div class="absolute top-3.5 right-3.5 z-20 flex items-center gap-1.5">
            <button
              type="button"
              @click="activeTab = 'shop'"
              class="h-8 min-w-[32px] px-2 rounded-lg bg-white/18 border border-white/25 text-white/95 text-[11px] font-semibold flex items-center justify-center gap-1 hover:bg-white/28 transition cursor-pointer backdrop-blur-[2px]"
              title="Mở cửa hàng mồi câu"
            >
              <span class="opacity-90">🪙</span>
              <span>{{ coins }}</span>
            </button>
            <button
              type="button"
              @click="activeTab = 'basket'"
              class="h-8 min-w-[32px] px-2 rounded-lg bg-white/18 border border-white/25 text-white/95 text-[11px] font-semibold flex items-center justify-center gap-1 hover:bg-white/28 transition cursor-pointer backdrop-blur-[2px]"
              title="Mở giỏ cá"
            >
              <svg viewBox="0 0 24 16" class="w-3.5 h-2.5 fill-current opacity-90">
                <path d="M1 8C4 3 12 2 17 6.5L22 2.5V13.5L17 9.5C12 14 4 13 1 8ZM6 7A1.2 1.2 0 1 0 6 9.4A1.2 1.2 0 1 0 6 7Z" />
              </svg>
              <span>{{ totalBasketCount }}</span>
            </button>
            <button
              type="button"
              @click="activeTab = 'codex'"
              class="h-8 w-8 rounded-lg bg-white/18 border border-white/25 text-white/95 flex items-center justify-center hover:bg-white/28 transition cursor-pointer backdrop-blur-[2px]"
              title="Mở bách khoa thủy sinh"
            >
              <svg viewBox="0 0 20 20" class="w-3.5 h-3.5 fill-current opacity-90">
                <path d="M3 4.5A1.5 1.5 0 0 1 4.5 3h11A1.5 1.5 0 0 1 17 4.5v11a1.5 1.5 0 0 1-1.5 1.5h-11A1.5 1.5 0 0 1 3 15.5v-11Zm2 .5v2h10V5H5Zm0 4v2h10V9H5Zm0 4v2h6v-2H5Z" />
              </svg>
            </button>
          </div>

          <!-- Dismissible Subtle Intro Note (positioned in open sky gap, never overlaps fox) -->
          <div
            v-if="!introDismissed && (phase === 'IDLE' || phase === 'RESULT')"
            class="absolute top-3.5 left-14 right-36 z-20 flex items-center justify-between gap-2 rounded-2xl bg-black/15 px-3 py-1.5 text-[10px] leading-snug text-white/95 backdrop-blur-[2px]"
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
            <!-- Small Radar / Premium Bait Toggle -->
            <button
              v-if="premiumBait > 0"
              type="button"
              @click="usePremiumBait = !usePremiumBait"
              class="mb-1 flex h-11 w-11 items-center justify-center rounded-full border transition cursor-pointer backdrop-blur-[2px]"
              :class="
                usePremiumBait
                  ? 'bg-[#F7F0A8]/45 border-white text-white'
                  : 'bg-white/18 border-white/30 text-white/85 hover:bg-white/28'
              "
              :title="`Mồi xịn: ${premiumBait} (${usePremiumBait ? 'Đang bật ×10' : 'Bấm để bật'})`"
            >
              <svg viewBox="0 0 24 16" class="w-5 h-3.5 fill-current">
                <path d="M1 8C4 3 12 2 17 6.5L22 2.5V13.5L17 9.5C12 14 4 13 1 8ZM6 7A1.2 1.2 0 1 0 6 9.4A1.2 1.2 0 1 0 6 7Z" />
              </svg>
            </button>

            <!-- Depth Indicator + Large Translucent Circular Fishing Rod Button -->
            <div class="flex flex-col items-center gap-1.5">
              <!-- Depth Readout -->
              <div class="flex flex-col items-center leading-none text-white/90 select-none">
                <span class="text-[11px] font-medium tracking-wide">{{ activeZone.depthLabel }}</span>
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
              Mồi: {{ usePremiumBait ? `Xịn ${premiumBait}` : bait }}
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
            style="background-color: #fff8eb"
          />
          <div class="flex items-center gap-3">
            <button class="holyy-btn holyy-btn-soft text-xs" @click="revealBlindOutline">
              👁️ Gợi ý nét mờ
            </button>
          </div>
        </div>

        <div class="pt-2 border-t border-[#EFE3D2] flex items-center justify-between text-xs text-[#7B695E]">
          <span>⚠️ Trả lời sai, hết giờ hoặc bỏ cuộc sẽ mất 1 mồi câu.</span>
          <button
            class="font-extrabold text-[#C8431D] hover:underline"
            @click="finishChallenge(false, 'Bạn đã bỏ cuộc giữa chừng (-1 mồi câu).')"
          >
            Bỏ cuộc (-1 mồi)
          </button>
        </div>
      </div>
    </div>

    <!-- Catch Result Modal -->
    <div
      v-if="phase === 'RESULT' && catchResult?.caught && catchResult.fish"
      class="fixed inset-0 z-50 bg-black/65 flex items-center justify-center p-4"
    >
      <div
        class="holyy-card w-full max-w-md p-6 text-center space-y-4 border-2"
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
            ✨ Khám phá mới!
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
          <FishArtwork :code="catchResult.fish.code" :shiny="Boolean(catchResult.shiny)" :size="128" />
        </div>
        <h3 class="text-2xl font-black text-[#1E1612]">
          <span v-if="catchResult.shiny" class="text-fuchsia-600">✨ Shiny </span>{{ catchResult.fish.nameVi }}
        </h3>
        <div
          v-if="catchResult.caughtLengthCm"
          class="inline-flex items-center gap-1.5 rounded-full bg-cyan-100 border border-cyan-300 px-3 py-1 text-xs font-black text-cyan-900"
        >
          📏 Chiều dài: {{ (catchResult.caughtLengthCm / 100).toFixed(2) }}m ({{ catchResult.caughtLengthCm }} cm)
        </div>
        <p class="text-sm text-[#5C4B41] leading-relaxed">{{ catchResult.fish.loreVi }}</p>

        <div class="rounded-xl bg-white/80 border border-[#E5D7C4] py-2.5 px-4 inline-flex items-center gap-2 font-black text-[#8F5300]">
          <span>{{ catchResult.shiny ? 'Giá Shiny (×3):' : 'Giá thu mua tại Shop:' }}</span>
          <span>🪙 {{ catchResult.fish.sellPrice }} Xu</span>
        </div>

        <div class="pt-2 grid grid-cols-2 gap-3">
          <button
            type="button"
            class="holyy-btn holyy-btn-gold w-full flex-col gap-0.5 py-3 px-3 rounded-2xl text-sm font-black"
            @click="sellCaughtImmediately"
          >
            <span>🪙 Bán ngay</span>
            <span class="text-xs font-extrabold opacity-85">(+{{ catchResult.fish.sellPrice }} Xu)</span>
          </button>
          <button
            type="button"
            class="holyy-btn holyy-btn-primary w-full flex-col gap-0.5 py-3 px-3 rounded-2xl text-sm font-black"
            @click="phase = 'IDLE'"
          >
            <span>🧺 Cất giỏ</span>
            <span class="text-xs font-extrabold opacity-90">&amp; Câu tiếp</span>
          </button>
        </div>
      </div>
    </div>

    <!-- Shop / Basket / Codex Panel (Minimal Flat Surface) -->
    <section class="rounded-3xl bg-[#F4F2EC]/92 dark:bg-[#23272A]/90 backdrop-blur-sm p-4 sm:p-6 space-y-5 border border-[#E2DDD2]/80 dark:border-white/10">
      <div class="border-b border-[#E3DFD5] dark:border-white/10 pb-3.5">
        <div class="grid grid-cols-1 sm:flex sm:flex-wrap gap-2 w-full">
          <button
            class="px-4 py-2 rounded-full text-xs sm:text-sm font-bold transition-all cursor-pointer w-full sm:w-auto justify-center inline-flex items-center gap-1.5"
            :class="
              activeTab === 'shop'
                ? 'bg-[#6F7E74] text-white'
                : 'bg-[#E8E5DC] dark:bg-white/8 text-[#59635D] dark:text-white/70 hover:bg-[#DDDACF]'
            "
            @click="activeTab = 'shop'"
          >
            <span>Cửa hàng mồi</span>
          </button>
          <button
            class="px-4 py-2 rounded-full text-xs sm:text-sm font-bold transition-all cursor-pointer w-full sm:w-auto justify-center inline-flex items-center gap-1.5"
            :class="
              activeTab === 'basket'
                ? 'bg-[#6F7E74] text-white'
                : 'bg-[#E8E5DC] dark:bg-white/8 text-[#59635D] dark:text-white/70 hover:bg-[#DDDACF]'
            "
            @click="activeTab = 'basket'"
          >
            <span>Giỏ cá ({{ totalBasketCount }})</span>
          </button>
          <button
            class="px-4 py-2 rounded-full text-xs sm:text-sm font-bold transition-all cursor-pointer w-full sm:w-auto justify-center inline-flex items-center gap-1.5"
            :class="
              activeTab === 'codex'
                ? 'bg-[#6F7E74] text-white'
                : 'bg-[#E8E5DC] dark:bg-white/8 text-[#59635D] dark:text-white/70 hover:bg-[#DDDACF]'
            "
            @click="activeTab = 'codex'"
          >
            <span>Bách khoa ({{ discoveredCount }}/{{ catalog.length || 108 }})</span>
          </button>
        </div>
      </div>

      <!-- TAB 1: Bait Shop -->
      <div v-if="activeTab === 'shop'" class="space-y-4">
        <div class="rounded-2xl bg-[#FFF8EB] border border-[#EAD4B0] p-4 flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
          <div>
            <div class="font-black text-[#1E1612]">🪱 Mồi câu Holyy thượng hạng</div>
            <div class="text-xs text-[#6B5A4E] mt-1">
              Giá: <strong>{{ baitPrice }} Xu / 1 mồi</strong>
            </div>
          </div>
          <div class="text-sm font-black text-[#B93815]">
            Đang có: {{ bait }} mồi
          </div>
        </div>

        <div class="grid grid-cols-1 sm:grid-cols-3 gap-4">
          <div
            v-for="pack in [
              { qty: 1, title: 'Gói Câu Thử', badge: '1 mồi' },
              { qty: 5, title: 'Gói Chiều Tà', badge: '5 mồi' },
              { qty: 10, title: 'Gói Cần Thủ', badge: '10 mồi' },
            ]"
            :key="pack.qty"
            class="rounded-2xl border border-[#EAE0D2] bg-white p-4 flex flex-col justify-between gap-3"
          >
            <div>
              <div class="flex items-center justify-between">
                <span class="font-black text-[#1E1612]">{{ pack.title }}</span>
                <span class="px-2 py-0.5 rounded-lg bg-[#FFF1EB] text-[#B93815] text-xs font-extrabold">
                  🪱 {{ pack.badge }}
                </span>
              </div>
              <div class="mt-2 text-sm font-bold text-[#8F5300]">
                Giá: {{ pack.qty * baitPrice }} Xu
              </div>
            </div>
            <button
              class="holyy-btn holyy-btn-gold w-full justify-center py-3 text-sm font-black rounded-xl"
              :disabled="busyAction || coins < pack.qty * baitPrice"
              @click="handleBuyBait(pack.qty)"
            >
              Mua {{ pack.qty }} mồi ({{ pack.qty * baitPrice }} Xu)
            </button>
          </div>
        </div>
      </div>

      <!-- TAB 2: Basket & Sell (High-Contrast Flat Design for Light & Dark Modes) -->
      <div v-else-if="activeTab === 'basket'" class="space-y-4">
        <div class="flex flex-wrap items-center justify-between gap-3 rounded-2xl bg-[#ECE8DE] dark:bg-[#2E3439] p-4 border border-[#DCD7CB] dark:border-white/10">
          <div class="text-sm text-[#414A46] dark:text-stone-200">
            Trong giỏ đang có <strong>{{ totalBasketCount }} con</strong> · Tổng giá trị:
            <strong class="text-[#8F6518] dark:text-[#F4D078]">🪙 {{ totalBasketValue }} Xu</strong>
          </div>
          <button
            type="button"
            class="inline-flex w-full sm:w-auto items-center justify-center rounded-xl bg-[#C4933E] hover:bg-[#B28332] px-4 py-2.5 text-xs sm:text-sm font-bold text-white transition cursor-pointer disabled:opacity-45"
            :disabled="busyAction || totalBasketCount === 0"
            @click="handleSellAllFish"
          >
            Bán tất cả (+{{ totalBasketValue }} Xu)
          </button>
        </div>

        <div
          v-if="basketEntries.length === 0"
          class="py-8 text-center text-sm text-[#6C7570] dark:text-stone-400 rounded-2xl border border-dashed border-[#CFCAC0] dark:border-white/15"
        >
          Giỏ cá đang trống! Hãy thả cần câu ở trên để thu thập tôm, cua, cá hiếm và bán lấy Xu nhé.
        </div>

        <div v-else class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-3.5">
          <div
            v-for="entry in basketEntries"
            :key="entry.key"
            class="rounded-2xl border p-4 flex flex-col justify-between gap-3.5 transition-colors"
            :class="
              entry.isShiny
                ? 'bg-[#FAF3FC] dark:bg-[#312A38] border-[#C98EE0] dark:border-[#B274CA]/60'
                : 'bg-white dark:bg-[#2C3237] border-[#E0DCD2] dark:border-white/12'
            "
          >
            <div class="flex items-start gap-3">
              <div
                class="w-15 h-15 shrink-0 rounded-2xl border flex items-center justify-center relative"
                :class="
                  entry.isShiny
                    ? 'bg-gradient-to-br from-[#453159] via-[#2C3A57] to-[#4E3C2D] border-[#F0CA6C]'
                    : rarityTileStyle(entry.item.rarity, true).showcase
                "
              >
                <FishArtwork :code="entry.item.code" :shiny="entry.isShiny" :size="48" />
              </div>
              <div class="min-w-0">
                <div class="flex flex-wrap items-center gap-1.5">
                  <h4 class="font-bold text-sm text-[#2A312E] dark:text-stone-100 leading-snug">
                    <span v-if="entry.isShiny" class="text-fuchsia-500 dark:text-fuchsia-300">✨ </span>{{ entry.item.nameVi }}
                  </h4>
                  <span
                    v-if="entry.isShiny"
                    class="px-2 py-0.5 rounded-full text-[10px] font-bold bg-[#B453C8] text-white"
                  >
                    SHINY ×3
                  </span>
                  <span
                    class="px-2 py-0.5 rounded-full text-[10px] font-black shadow-xs"
                    :class="rarityTileStyle(entry.item.rarity, true).pill"
                  >
                    {{ entry.item.rarityLabel }}
                  </span>
                </div>
                <div class="text-xs font-medium text-[#5E6863] dark:text-stone-300 mt-1.5 space-y-0.5">
                  <div>
                    Số lượng: <strong class="text-[#2A312E] dark:text-white">{{ entry.qty }}</strong> ·
                    Giá: <strong class="text-[#9E701C] dark:text-[#F4D078]">{{ entry.unitPrice }} Xu/con</strong>
                  </div>
                  <div v-if="entry.item.zoneNameVi" class="text-[11px] text-[#7A847E] dark:text-stone-400">
                    {{ entry.item.zoneNameVi }}
                  </div>
                </div>
              </div>
            </div>

            <div class="flex gap-2">
              <button
                type="button"
                class="flex-1 inline-flex items-center justify-center rounded-xl border border-[#D4CFC4] dark:border-white/15 bg-[#EAE7DF] hover:bg-[#DFDBD1] dark:bg-[#3F474E] dark:hover:bg-[#4B545C] text-[#2F3633] dark:text-white px-3 py-2.5 text-xs font-bold transition cursor-pointer disabled:opacity-45"
                :disabled="busyAction"
                @click="handleSellFish(entry.item, 1, entry.isShiny)"
              >
                Bán 1 (+{{ entry.unitPrice }} Xu)
              </button>
              <button
                v-if="entry.qty > 1"
                type="button"
                class="flex-1 inline-flex items-center justify-center rounded-xl bg-[#C4933E] hover:bg-[#B28332] text-white px-3 py-2.5 text-xs font-bold transition cursor-pointer disabled:opacity-45"
                :disabled="busyAction"
                @click="handleSellFish(entry.item, entry.qty, entry.isShiny)"
              >
                Bán hết (+{{ entry.qty * entry.unitPrice }} Xu)
              </button>
            </div>
          </div>
        </div>
      </div>

      <!-- TAB 3: Codex (108 illustrated species across 3 zones) -->
      <div v-else class="space-y-4">
        <!-- Zone Tabs -->
        <div class="flex flex-wrap items-center justify-between gap-2">
          <div class="inline-flex flex-wrap gap-1.5 rounded-xl bg-[#F4ECE0] dark:bg-[#2B211B] p-1 border border-[#E5D7C4] dark:border-[#4A3A30]">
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
              🗺️ Tất cả ({{ discoveredCount }}/{{ catalog.length || 108 }})
            </button>
            <button
              v-for="zoneKey in (['HSK1', 'HSK2', 'HSK3'] as HskFishingZone[])"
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
              {{ FISHING_ZONES[zoneKey].emoji }} {{ FISHING_ZONES[zoneKey].titleVi }} ({{ discoveredCountForZone(zoneKey) }}/{{ totalCountForZone(zoneKey) }})
            </button>
          </div>
        </div>

        <!-- Frosted Flat Water Collection Showcase Board -->
        <div
          class="rounded-3xl p-3.5 sm:p-5 text-white space-y-4 transition-colors duration-500"
          :style="{
            background: `linear-gradient(180deg, ${activeZone.waterTop} 0%, ${activeZone.waterDeep} 100%)`,
          }"
        >
          <!-- Reference-Style Top Bar: Category Filter + Discovery Counter -->
          <div class="rounded-2xl bg-black/15 backdrop-blur-xs px-3 py-2 flex flex-wrap items-center justify-between gap-2.5">
            <span class="text-xs font-extrabold tracking-wide text-white/90">
              Bộ sưu tập thủy sinh
            </span>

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
          <div class="grid grid-cols-3 sm:grid-cols-4 md:grid-cols-6 gap-2.5 sm:gap-3">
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
                v-if="species.shinyDiscovered"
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

      <!-- Codex Detail Modal when clicking any tile -->
      <div
        v-if="selectedCodexSpecies"
        class="fixed inset-0 z-50 bg-black/65 backdrop-blur-xs flex items-center justify-center p-4"
        @click.self="selectedCodexSpecies = null"
      >
        <div class="relative w-full max-w-sm rounded-3xl border-2 border-[#8CB1BD]/60 bg-gradient-to-b from-[#5A7F8A] to-[#43646E] dark:from-[#263C44] dark:to-[#1B2C33] p-6 text-center text-white shadow-2xl space-y-4">
          <button
            type="button"
            class="absolute top-3.5 right-3.5 w-8 h-8 rounded-full bg-white/15 hover:bg-white/25 flex items-center justify-center transition cursor-pointer"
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
            v-if="selectedCodexSpecies.discovered"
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
              🪙 Giá:
              <strong class="text-[#FDE047]">
                {{ codexPreviewShiny && selectedCodexSpecies.shinyDiscovered ? (selectedCodexSpecies.shinySellPrice || selectedCodexSpecies.sellPrice * 3) : selectedCodexSpecies.sellPrice }} Xu
              </strong>
            </span>
            <span>
              🎣 Đã câu:
              <strong>
                {{ selectedCodexSpecies.totalCaught }} lần
                <template v-if="selectedCodexSpecies.shinyTotalCaught"> ({{ selectedCodexSpecies.shinyTotalCaught }} ✨)</template>
              </strong>
            </span>
            <span v-if="selectedCodexSpecies.discovered && (selectedCodexSpecies.maxLengthCm ?? 0) > 0">
              📏 Dài: <strong>{{ ((selectedCodexSpecies.minLengthCm || 0) / 100).toFixed(2) }}m – {{ ((selectedCodexSpecies.maxLengthCm || 0) / 100).toFixed(2) }}m</strong>
            </span>
          </div>
        </div>
      </div>
    </section>
  </div>
</template>

<style scoped>
.fox-tail-sway {
  transform-box: view-box;
  transform-origin: 53px 138px;
  animation: foxTailSway 3.8s ease-in-out infinite;
}

@keyframes foxTailSway {
  0%, 100% { transform: rotate(-3deg); }
  50% { transform: rotate(3deg); }
}

.fox-tail-snow {
  filter: drop-shadow(0 1px 1px rgba(255, 255, 255, 0.45));
}

.fox-tail-snow-drift {
  pointer-events: none;
}

.fox-snow-flurry {
  transform-origin: 32px 121px;
  animation: foxTailSnowBurst 0.85s ease-out both;
}

@keyframes foxTailSnowBurst {
  0% { opacity: 1; transform: scale(0.7) translate(0, 0); }
  100% { opacity: 0; transform: scale(1.15) translate(-5px, -14px); }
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

@keyframes flatSwimLtr {
  0% {
    transform: translateX(-80px);
  }
  100% {
    transform: translateX(560px);
  }
}

@keyframes flatSwimRtl {
  0% {
    transform: translateX(560px);
  }
  100% {
    transform: translateX(-80px);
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

.flat-swim-ltr {
  animation-name: flatSwimLtr;
  animation-timing-function: linear;
  animation-iteration-count: infinite;
}

.flat-swim-rtl {
  animation-name: flatSwimRtl;
  animation-timing-function: linear;
  animation-iteration-count: infinite;
}

.fish-shadow,
.bite-shadow {
  filter: brightness(0) opacity(0.24);
}

.bite-shadow {
  transform: translate(-50%, -50%);
  transition:
    left 1.15s cubic-bezier(0.2, 0.7, 0.25, 1),
    top 1.15s cubic-bezier(0.2, 0.7, 0.25, 1);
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
