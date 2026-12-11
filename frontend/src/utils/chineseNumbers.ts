const DIGITS = ['零', '一', '二', '三', '四', '五', '六', '七', '八', '九']
const SMALL_UNITS = ['', '十', '百', '千']

function convertFourDigitChunk(chunk: number, omitLeadingOneInTen: boolean): string {
  if (chunk === 0) return ''
  let res = ''
  let needZero = false

  for (let pos = 3; pos >= 0; pos--) {
    const divisor = Math.pow(10, pos)
    const d = Math.floor(chunk / divisor) % 10
    if (d === 0) {
      if (res.length > 0) {
        needZero = true
      }
    } else {
      if (needZero) {
        res += '零'
        needZero = false
      }
      if (pos === 1 && d === 1 && omitLeadingOneInTen && res.length === 0) {
        res += '十'
      } else {
        res += DIGITS[d] + SMALL_UNITS[pos]
      }
    }
  }
  return res
}

/**
 * Chuyển số nguyên từ 0 đến 1.000.000.000 sang chữ Hán chuẩn để đọc bằng Web Speech (zh-CN).
 */
export function numberToChinese(num: number): string {
  const n = Math.floor(num)
  if (!Number.isFinite(n) || n < 0) return '零'
  if (n === 0) return '零'

  const yi = Math.floor(n / 100_000_000)
  const wan = Math.floor((n % 100_000_000) / 10_000)
  const ge = n % 10_000

  let result = ''
  if (yi > 0) {
    result += convertFourDigitChunk(yi, true) + '亿'
  }

  if (wan > 0) {
    if (yi > 0 && wan < 1000) {
      result += '零'
    }
    result += convertFourDigitChunk(wan, yi === 0) + '万'
  } else if (yi > 0 && ge > 0) {
    result += '零'
  }

  if (ge > 0) {
    if (wan > 0 && ge < 1000) {
      result += '零'
    }
    result += convertFourDigitChunk(ge, yi === 0 && wan === 0)
  }

  return result
}

export function formatVietnameseNumber(n: number): string {
  return Math.floor(n).toLocaleString('vi-VN')
}

export interface ArcheryTierSpec {
  tierIndex: number
  label: string
  rangeText: string
  min: number
  max: number
  rewardCoins: number
  hskNote: string
}

export const ARCHERY_TIERS: ArcheryTierSpec[] = [
  { tierIndex: 0, label: 'Mức 1', rangeText: '0 – 100', min: 0, max: 100, rewardCoins: 3, hskNote: 'Số đếm nhập môn' },
  { tierIndex: 1, label: 'Mức 2', rangeText: '101 – 1.000', min: 101, max: 1_000, rewardCoins: 4, hskNote: 'Hàng trăm & 千' },
  { tierIndex: 2, label: 'Mức 3', rangeText: '1.001 – 10.000', min: 1_001, max: 10_000, rewardCoins: 5, hskNote: 'Hàng nghìn & 万' },
  { tierIndex: 3, label: 'Mức 4', rangeText: '10.001 – 100.000', min: 10_001, max: 100_000, rewardCoins: 6, hskNote: 'Mười vạn (十万)' },
  { tierIndex: 4, label: 'Mức 5', rangeText: '100.001 – 1.000.000', min: 100_001, max: 1_000_000, rewardCoins: 7, hskNote: 'Trăm vạn (百万)' },
  { tierIndex: 5, label: 'Mức 6', rangeText: '1.000.001 – 10.000.000', min: 1_000_001, max: 10_000_000, rewardCoins: 8, hskNote: 'Nghìn vạn (千万)' },
  { tierIndex: 6, label: 'Mức 7', rangeText: '10.000.001 – 100.000.000', min: 10_000_001, max: 100_000_000, rewardCoins: 9, hskNote: 'Chạm mốc 1 Ức (一亿)' },
  { tierIndex: 7, label: 'Mức 8', rangeText: '100.000.001 – 1 tỷ', min: 100_000_001, max: 1_000_000_000, rewardCoins: 10, hskNote: 'Thử thách tối đa 十亿' },
]

function randomIntInclusive(min: number, max: number): number {
  return Math.floor(Math.random() * (max - min + 1)) + min
}

function clampToTier(val: number, tier: ArcheryTierSpec): number {
  return Math.max(tier.min, Math.min(tier.max, val))
}

function buildSmartDistractor(target: number, tier: ArcheryTierSpec, existing: Set<number>): number {
  for (let attempt = 0; attempt < 25; attempt++) {
    const mode = attempt % 4
    let candidate = target
    const span = Math.max(10, Math.floor((tier.max - tier.min) / 8))

    if (mode === 0) {
      // Near digit swap / offset in leading magnitude
      const step = Math.max(1, Math.pow(10, Math.max(0, String(target).length - 2)))
      const delta = (Math.random() < 0.5 ? -1 : 1) * step * randomIntInclusive(1, 3)
      candidate = clampToTier(target + delta, tier)
    } else if (mode === 1) {
      // Swap last digits or reverse tens/ones when >= 10
      const delta = (Math.random() < 0.5 ? -1 : 1) * randomIntInclusive(1, Math.min(18, span))
      candidate = clampToTier(target + delta, tier)
    } else if (mode === 2) {
      // Zero-trap variation
      const power = Math.max(1, Math.pow(10, Math.max(0, String(target).length - 1)))
      const factor = Math.max(1, Math.floor(target / power))
      candidate = clampToTier(factor * power + randomIntInclusive(1, Math.max(9, Math.floor(power / 4))), tier)
    } else {
      candidate = randomIntInclusive(tier.min, tier.max)
    }

    if (candidate !== target && !existing.has(candidate)) {
      return candidate
    }
  }

  let fallback = randomIntInclusive(tier.min, tier.max)
  while (existing.has(fallback)) {
    fallback = clampToTier(fallback + 1, tier)
    if (existing.has(fallback)) {
      fallback = randomIntInclusive(tier.min, tier.max)
    }
  }
  return fallback
}

export interface ArcheryRound {
  targetNumber: number
  targetChinese: string
  options: number[]
}

export function generateArcheryRound(tierIndex: number): ArcheryRound {
  const tier = ARCHERY_TIERS[Math.max(0, Math.min(ARCHERY_TIERS.length - 1, tierIndex))]
  const targetNumber = randomIntInclusive(tier.min, tier.max)
  const used = new Set<number>([targetNumber])

  const d1 = buildSmartDistractor(targetNumber, tier, used)
  used.add(d1)
  const d2 = buildSmartDistractor(targetNumber, tier, used)
  used.add(d2)

  const options = [targetNumber, d1, d2]
  for (let i = options.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1))
    ;[options[i], options[j]] = [options[j], options[i]]
  }

  return {
    targetNumber,
    targetChinese: numberToChinese(targetNumber),
    options,
  }
}
