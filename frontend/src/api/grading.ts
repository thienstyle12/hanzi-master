import { apiFetch } from './client'

export interface GrammarErrorItem {
  originalSegment: string
  correctedSegment: string
  explanationVi: string
  errorType: string
}

export interface EssayFeedback {
  score: number
  usedRequiredVocab: string[]
  missingRequiredVocab: string[]
  outOfScopeWords: string[]
  grammarErrors: GrammarErrorItem[]
  naturalVersionZh: string | null
  naturalVersionPinyin: string | null
  encouragementVi: string
  gradingEngine: string
}

export interface SubmissionItem {
  id: number
  lessonId: number
  lessonTitle: string
  mode: string
  status: string
  rawText: string
  score: number | null
  feedback: EssayFeedback | null
  createdAt: string
  gradedAt: string | null
}

export interface QuotaInfo {
  usedToday: number
  dailyLimit: number
  remainingToday: number
}

export interface HandwritingWordResult {
  expectedWord: string
  recognizedWord: string
  status: 'CORRECT' | 'WRONG_CHAR' | 'MISSING' | 'UNCLEAR' | string
  noteVi: string
}

export interface HandwritingFeedback {
  score: number
  transcribedText: string
  wordResults: HandwritingWordResult[]
  wrongChars: string[]
  essayFeedback: EssayFeedback | null
  summaryVi: string
  gradingEngine: string
  fromCache: boolean
}

export interface HandwritingSubmission {
  id: number
  lessonId: number
  lessonTitle: string
  mode: 'HANDWRITING_WORD_LIST' | 'HANDWRITING_ESSAY'
  status: string
  imageUrl: string
  rawText: string
  score: number | null
  feedback: HandwritingFeedback | null
  userCorrectedText: string | null
  createdAt: string
  gradedAt: string | null
}

export interface SentenceCanvasCharResult {
  expectedChar: string
  status: 'CORRECT' | 'WRONG' | 'MISSING' | 'SELF_CHECK'
  commentVi: string
}

export interface SentenceCanvasGradeResponse {
  score: number
  recognizedSentence: string
  charResults: SentenceCanvasCharResult[]
  wrongChars: string[]
  overallCommentVi: string
  gradingSource: string
  blindMode: boolean
  masteryPercent: number
  streakDays: number
}

export const gradingApi = {
  submitEssay: (payload: {
    lessonId: number
    exerciseId?: number | null
    content: string
    requiredVocab?: string[]
  }) =>
    apiFetch<SubmissionItem>('/api/v1/grading/essay', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),

  getSubmissions: (lessonId?: number) => {
    const query = lessonId != null ? `?lessonId=${lessonId}` : ''
    return apiFetch<SubmissionItem[]>(`/api/v1/grading/submissions${query}`)
  },

  getQuota: () => apiFetch<QuotaInfo>('/api/v1/grading/quota'),

  submitHandwriting: (formData: FormData) =>
    apiFetch<HandwritingSubmission>('/api/v1/grading/handwriting', {
      method: 'POST',
      body: formData,
    }),

  gradeSentenceCanvas: (formData: FormData) =>
    apiFetch<SentenceCanvasGradeResponse>('/api/v1/grading/sentence-canvas', {
      method: 'POST',
      body: formData,
    }),

  selfCorrectSubmission: (submissionId: number, payload: { correctedText: string; noteVi?: string }) =>
    apiFetch<HandwritingSubmission>(`/api/v1/grading/submissions/${submissionId}/self-correct`, {
      method: 'POST',
      body: JSON.stringify(payload),
    }),

  getHandwritingHistory: (lessonId: number) =>
    apiFetch<HandwritingSubmission[]>(`/api/v1/grading/handwriting/history?lessonId=${lessonId}`),
}
