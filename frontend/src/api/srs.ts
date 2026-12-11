import { apiFetch } from './client'

export type SrsTargetType = 'HANZI' | 'VOCAB'
export type SrsDirection = 'RECOGNIZE' | 'RECALL'
export type SrsState = 'NEW' | 'LEARNING' | 'REVIEW' | 'RELEARNING'
export type LessonProgressStatus = 'LOCKED' | 'IN_PROGRESS' | 'COMPLETED'

export interface EnrollLessonResponse {
  lessonId: number
  newlyCreatedCards: number
  totalLessonCards: number
}

export interface SrsCard {
  cardId: number
  targetType: SrsTargetType
  targetId: string
  direction: SrsDirection
  state: SrsState
  reps: number
  lapses: number
  stability: number
  hanzi: string
  pinyin: string
  meaningVi: string
  radical: string | null
  strokeCount: number | null
  decomposition: string | null
  mnemonicVi: string | null
  confusableChars: string[]
  exampleSentenceZh: string | null
  exampleSentencePinyin: string | null
  exampleSentenceVi: string | null
  autoHard: boolean
  totalStrokes: number | null
  difficultyReason: string | null
  intervalPreviews: Record<'AGAIN' | 'HARD' | 'GOOD' | 'EASY', string>
}

export interface ReviewResult {
  cardId: number
  state: SrsState
  nextReviewAt: string
  intervalLabel: string
  streakDays: number
}

export interface SrsSummary {
  streakDays: number
  studiedToday: boolean
  dueCount: number
  newCount: number
  learningCount: number
  masteredCount: number
  totalCards: number
}

export interface LessonProgress {
  lessonId: number
  status: LessonProgressStatus
  masteryPercent: number
}

export interface WeakCharItem {
  charValue: string
  pinyin: string
  meaningVi: string
  radical: string | null
  strokeCount: number | null
  decomposition: string | null
  mnemonicVi: string | null
  confusableChars: string[]
  lapses: number
  reps: number
  stability: number
  difficulty: number
  state: SrsState
  autoHard: boolean
  reasonLabel: string
  dueNow: boolean
  nextReviewAt: string
}

export interface ForecastDay {
  dateIso: string
  labelVi: string
  dueCount: number
}

export interface LessonStatsItem {
  lessonId: number
  courseCode: string
  lessonNumber: number
  title: string
  status: LessonProgressStatus
  masteryPercent: number
  dueCards: number
  totalCards: number
}

export interface RecentSubmissionSummary {
  id: number
  lessonId: number
  lessonTitle: string
  mode: string
  score: number | null
  createdAt: string
}

export interface DashboardAnalytics {
  streakDays: number
  dueCount: number
  masteredCount: number
  learningCount: number
  relearningCount: number
  newCount: number
  totalCards: number
  totalHanziLearned: number
  totalHanziMastered: number
  totalHanziInCurriculum: number
  averageRetentionPercent: number
  totalSubmissions: number
  averageSubmissionScore: number | null
  weakCharacters: WeakCharItem[]
  upcomingForecast: ForecastDay[]
  lessonProgress: LessonStatsItem[]
  recentSubmissions: RecentSubmissionSummary[]
}

export interface BoostWeakCharsResponse {
  boostedCards: number
  totalDueCount: number
}

export const srsApi = {
  enrollLesson: (lessonId: number) =>
    apiFetch<EnrollLessonResponse>(`/api/v1/srs/lessons/${lessonId}/enroll`, { method: 'POST' }),

  getDueCards: (lessonId?: number, limit = 20) => {
    const params = new URLSearchParams({ limit: String(limit) })
    if (lessonId != null) {
      params.set('lessonId', String(lessonId))
    }
    return apiFetch<SrsCard[]>(`/api/v1/srs/due?${params.toString()}`)
  },

  submitReview: (cardId: number, rating: 1 | 2 | 3 | 4, dueImmediately = false) =>
    apiFetch<ReviewResult>('/api/v1/srs/review', {
      method: 'POST',
      body: JSON.stringify({ cardId, rating, dueImmediately }),
    }),

  recordStrokeResult: (payload: { charValue: string; totalMistakes: number; blindMode: boolean }) =>
    apiFetch<ReviewResult>('/api/v1/srs/stroke-result', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),

  getSummary: () => apiFetch<SrsSummary>('/api/v1/srs/summary'),

  getCourseProgress: (courseId: number) =>
    apiFetch<LessonProgress[]>(`/api/v1/srs/progress/courses/${courseId}`),

  getDashboard: () => apiFetch<DashboardAnalytics>('/api/v1/srs/dashboard'),

  boostWeakChars: (charValues: string[]) =>
    apiFetch<BoostWeakCharsResponse>('/api/v1/srs/weak-characters/boost-review', {
      method: 'POST',
      body: JSON.stringify({ charValues }),
    }),
}
