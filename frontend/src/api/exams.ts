import { apiFetch } from './client'

export type ExamSection = 'LISTENING' | 'READING'

export interface ExamVisualScene {
  emoji?: string
  captionVi?: string
  tagZh?: string
}

export interface ExamOptionItem {
  key: string
  emoji?: string
  labelVi?: string
  labelZh?: string
}

export interface MockExamSummary {
  id: number
  code: string
  title: string
  hskLevel: string
  description: string | null
  listeningDurationSec: number
  readingDurationSec: number
  totalQuestions: number
  passScore: number
  bestScore: number | null
  everPassed: boolean | null
  attemptCount: number
}

export interface ExamQuestionItem {
  id: number
  questionNumber: number
  section: ExamSection
  partNumber: number
  partTitle: string
  questionType: 'TRUE_FALSE' | 'MULTIPLE_CHOICE' | 'STAR_QA' | 'CLOZE' | string
  audioScriptZh: string | null
  audioScriptPinyin: string | null
  promptZh: string | null
  promptPinyin: string | null
  visualScene: ExamVisualScene | null
  options: ExamOptionItem[]
  points: number
}

export interface MockExamDetail {
  id: number
  code: string
  title: string
  hskLevel: string
  description: string | null
  listeningDurationSec: number
  readingDurationSec: number
  totalQuestions: number
  passScore: number
  questions: ExamQuestionItem[]
}

export interface PartBreakdown {
  section: ExamSection
  partNumber: number
  partTitle: string
  correctCount: number
  totalCount: number
  score: number
  maxScore: number
}

export interface QuestionReviewItem {
  questionNumber: number
  section: ExamSection
  partNumber: number
  partTitle: string
  questionType: string
  userAnswer: string
  correctAnswer: string
  correct: boolean
  audioScriptZh: string | null
  audioScriptPinyin: string | null
  promptZh: string | null
  promptPinyin: string | null
  visualScene: ExamVisualScene | null
  options: ExamOptionItem[]
  explanationVi: string
  points: number
}

export interface ExamSubmitResponse {
  attemptId: number | null
  examId: number
  examTitle: string
  listeningScore: number
  readingScore: number
  totalScore: number
  maxScore: number
  passScore: number
  passed: boolean
  correctCount: number
  totalQuestions: number
  durationSeconds: number
  streakDays: number
  partBreakdowns: PartBreakdown[]
  reviews: QuestionReviewItem[]
}

export interface ExamAttemptSummary {
  id: number
  examId: number
  examTitle: string
  listeningScore: number
  readingScore: number
  totalScore: number
  passed: boolean
  correctCount: number
  totalQuestions: number
  durationSeconds: number
  submittedAt: string
}

export const examsApi = {
  listExams: () => apiFetch<MockExamSummary[]>('/api/v1/exams'),
  getExam: (examId: number) => apiFetch<MockExamDetail>(`/api/v1/exams/${examId}`),
  submitExam: (examId: number, answers: Record<number, string>, durationSeconds: number) =>
    apiFetch<ExamSubmitResponse>(`/api/v1/exams/${examId}/submit`, {
      method: 'POST',
      body: JSON.stringify({ answers, durationSeconds }),
    }),
  getMyAttempts: () => apiFetch<ExamAttemptSummary[]>('/api/v1/exams/attempts/me'),
}
