import { defineStore } from 'pinia'
import { computed, ref } from 'vue'

export type HskLevelCode = 'HSK1' | 'HSK2' | 'HSK3' | 'HSK4'

export interface PlacementTierBreakdown {
  hsk1Basic: number
  hsk1Upper: number
  hsk2: number
  hsk3: number
}

interface PersistedPlacementState {
  completed: boolean
  skipped: boolean
  assessedLevel: HskLevelCode | null
  selectedLevel: HskLevelCode
  recommendedStartLesson: number
  score: number
  maxScore: number
  tierBreakdown: PlacementTierBreakdown
  completedAt: string | null
}

const STORAGE_KEY = 'holyy_placement_v1'

const DEFAULT_BREAKDOWN: PlacementTierBreakdown = {
  hsk1Basic: 0,
  hsk1Upper: 0,
  hsk2: 0,
  hsk3: 0,
}

function loadState(): PersistedPlacementState {
  try {
    const raw = localStorage.getItem(STORAGE_KEY)
    if (raw) {
      const parsed = JSON.parse(raw) as Partial<PersistedPlacementState>
      return {
        completed: Boolean(parsed.completed),
        skipped: Boolean(parsed.skipped),
        assessedLevel: parsed.assessedLevel ?? null,
        selectedLevel: parsed.selectedLevel ?? 'HSK1',
        recommendedStartLesson:
          typeof parsed.recommendedStartLesson === 'number' && parsed.recommendedStartLesson >= 1
            ? parsed.recommendedStartLesson
            : 1,
        score: typeof parsed.score === 'number' ? parsed.score : 0,
        maxScore: typeof parsed.maxScore === 'number' ? parsed.maxScore : 20,
        tierBreakdown: { ...DEFAULT_BREAKDOWN, ...(parsed.tierBreakdown ?? {}) },
        completedAt: parsed.completedAt ?? null,
      }
    }
  } catch {
    // ignore corrupted localStorage
  }

  return {
    completed: false,
    skipped: false,
    assessedLevel: null,
    selectedLevel: 'HSK1',
    recommendedStartLesson: 1,
    score: 0,
    maxScore: 20,
    tierBreakdown: { ...DEFAULT_BREAKDOWN },
    completedAt: null,
  }
}

export const HSK_LEVEL_CATALOG: Record<
  HskLevelCode,
  {
    code: HskLevelCode
    label: string
    badge: string
    vocabTarget: string
    status: 'available' | 'coming_soon'
    description: string
  }
> = {
  HSK1: {
    code: 'HSK1',
    label: 'HSK 1 Chuẩn 3.0',
    badge: 'Đang mở đầy đủ',
    vocabTarget: '300 từ · 27 bài',
    status: 'available',
    description:
      'Làm chủ trọn bộ 300 mục từ vựng HSK 1 phiên bản 3.0, viết tay Hán tự, FSRS-4.5 và 9 cột mốc đọc hiểu.',
  },
  HSK2: {
    code: 'HSK2',
    label: 'HSK 2 Chuẩn 3.0',
    badge: 'Đang mở đầy đủ',
    vocabTarget: '330 từ · 27 bài',
    status: 'available',
    description:
      'Phủ 100% trọn bộ 277 mục từ vựng HSK 2 phiên bản 3.0, bổ ngữ xu hướng, bổ ngữ kết quả, câu phức và 9 cột mốc đọc dịch tổng hợp.',
  },
  HSK3: {
    code: 'HSK3',
    label: 'HSK 3 Chuẩn 3.0',
    badge: 'Đang mở đầy đủ',
    vocabTarget: '507 từ · 30 bài',
    status: 'available',
    description:
      'Phủ 100% trọn bộ 507 mục từ vựng HSK 3 phiên bản 3.0, câu chữ 把/被, liên từ phức và 10 cột mốc đọc hiểu tổng hợp.',
  },
  HSK4: {
    code: 'HSK4',
    label: 'HSK 4+ Nâng cao',
    badge: 'Đang phát triển',
    vocabTarget: '2.000+ từ',
    status: 'coming_soon',
    description:
      'Ngữ pháp trung cấp, thành ngữ thông dụng và luyện viết đoạn văn chuyên sâu.',
  },
}

export const usePlacementStore = defineStore('placement', () => {
  const initial = loadState()

  const completed = ref(initial.completed)
  const skipped = ref(initial.skipped)
  const assessedLevel = ref<HskLevelCode | null>(initial.assessedLevel)
  const selectedLevel = ref<HskLevelCode>(initial.selectedLevel)
  const recommendedStartLesson = ref(initial.recommendedStartLesson)
  const score = ref(initial.score)
  const maxScore = ref(initial.maxScore)
  const tierBreakdown = ref<PlacementTierBreakdown>(initial.tierBreakdown)
  const completedAt = ref<string | null>(initial.completedAt)

  const hasVisitedOnboarding = computed(() => completed.value || skipped.value)

  const selectedLevelLabel = computed(() => {
    switch (selectedLevel.value) {
      case 'HSK1':
        return 'HSK 1'
      case 'HSK2':
        return 'HSK 2'
      case 'HSK3':
        return 'HSK 3'
      case 'HSK4':
        return 'HSK 4+'
    }
  })

  function persist() {
    try {
      const payload: PersistedPlacementState = {
        completed: completed.value,
        skipped: skipped.value,
        assessedLevel: assessedLevel.value,
        selectedLevel: selectedLevel.value,
        recommendedStartLesson: recommendedStartLesson.value,
        score: score.value,
        maxScore: maxScore.value,
        tierBreakdown: tierBreakdown.value,
        completedAt: completedAt.value,
      }
      localStorage.setItem(STORAGE_KEY, JSON.stringify(payload))
    } catch {
      // ignore storage quota errors
    }
  }

  function saveAssessment(payload: {
    assessedLevel: HskLevelCode
    selectedLevel: HskLevelCode
    recommendedStartLesson: number
    score: number
    maxScore: number
    tierBreakdown: PlacementTierBreakdown
  }) {
    completed.value = true
    skipped.value = false
    assessedLevel.value = payload.assessedLevel
    selectedLevel.value = payload.selectedLevel
    recommendedStartLesson.value = payload.recommendedStartLesson
    score.value = payload.score
    maxScore.value = payload.maxScore
    tierBreakdown.value = { ...payload.tierBreakdown }
    completedAt.value = new Date().toISOString()
    persist()
  }

  function selectLevel(level: HskLevelCode, startLesson?: number) {
    completed.value = true
    skipped.value = false
    selectedLevel.value = level
    if (typeof startLesson === 'number' && startLesson >= 1) {
      recommendedStartLesson.value = startLesson
    } else if (level === 'HSK1' && recommendedStartLesson.value < 1) {
      recommendedStartLesson.value = 1
    }
    if (!completedAt.value) {
      completedAt.value = new Date().toISOString()
    }
    persist()
  }

  function startFromZero() {
    completed.value = true
    skipped.value = false
    assessedLevel.value = 'HSK1'
    selectedLevel.value = 'HSK1'
    recommendedStartLesson.value = 1
    score.value = 0
    maxScore.value = 20
    tierBreakdown.value = { ...DEFAULT_BREAKDOWN }
    completedAt.value = new Date().toISOString()
    persist()
  }

  function skipOnboarding() {
    skipped.value = true
    if (!selectedLevel.value) {
      selectedLevel.value = 'HSK1'
    }
    persist()
  }

  function resetPlacement() {
    completed.value = false
    skipped.value = false
    assessedLevel.value = null
    selectedLevel.value = 'HSK1'
    recommendedStartLesson.value = 1
    score.value = 0
    maxScore.value = 20
    tierBreakdown.value = { ...DEFAULT_BREAKDOWN }
    completedAt.value = null
    try {
      localStorage.removeItem(STORAGE_KEY)
    } catch {
      // ignore
    }
  }

  return {
    completed,
    skipped,
    assessedLevel,
    selectedLevel,
    recommendedStartLesson,
    score,
    maxScore,
    tierBreakdown,
    completedAt,
    hasVisitedOnboarding,
    selectedLevelLabel,
    saveAssessment,
    selectLevel,
    startFromZero,
    skipOnboarding,
    resetPlacement,
  }
})
