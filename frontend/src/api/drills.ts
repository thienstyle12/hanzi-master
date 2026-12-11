import { apiFetch } from './client'
import type { SrsTargetType } from './srs'

export type DrillMode = 'MIXED' | 'CONFUSABLE' | 'MEANING' | 'HANZI' | 'LISTENING'

export interface DrillQuestion {
  questionId: string
  drillType: string
  targetType: SrsTargetType
  targetId: string
  promptText: string
  promptSubtext: string
  audioText: string
  options: string[]
  correctOption: string
  explanationPinyin: string
  explanationMeaning: string
  explanationMnemonic: string | null
}

export interface DrillAnswerItem {
  targetType: SrsTargetType
  targetId: string
  drillType: string
  correct: boolean
}

export interface DrillSubmitResponse {
  correctCount: number
  totalCount: number
  scorePercent: number
  streakDays: number
  lessonMasteryPercent: number
  weakTargets: string[]
}

export const drillsApi = {
  getLessonDrills: (lessonId: number, mode: DrillMode = 'MIXED', count = 10) =>
    apiFetch<DrillQuestion[]>(`/api/v1/drills/lessons/${lessonId}?mode=${mode}&count=${count}`),

  submitDrills: (lessonId: number, answers: DrillAnswerItem[]) =>
    apiFetch<DrillSubmitResponse>('/api/v1/drills/submit', {
      method: 'POST',
      body: JSON.stringify({ lessonId, answers }),
    }),
}
