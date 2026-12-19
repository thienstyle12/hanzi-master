import { apiFetch } from './client'

export type ExerciseType =
  | 'REORDER'
  | 'CLOZE'
  | 'CONFUSABLE_PICK'
  | 'RADICAL_BUILD'
  | 'DICTATION'
  | 'TRANSLATION'
  | 'SENTENCE_WRITE'
  | 'PASSAGE_TRANSLATION'
  | 'ESSAY'

export interface ExerciseItem {
  id: number | null
  lessonId: number
  type: ExerciseType
  difficulty: number
  prompt: Record<string, unknown>
  requiredVocabWords: string[]
  maxLessonOrderIndex: number
  orderIndex: number
}

export interface SentenceUsageExplanation {
  fullSentenceZh: string
  structureVi: string
  contextVi: string
  notesVi: string
  vocabHighlights: string[]
}

export interface CheckAnswerResponse {
  correct: boolean
  normalizedUserAnswer: string
  acceptedAnswers: string[]
  explanationPinyin: string | null
  explanationVi: string | null
  streakDays: number
  usageExplanation?: SentenceUsageExplanation | null
}

export interface DialogueLine {
  turnIndex: number
  speakerLabel: string
  sentenceZh: string
  pinyin: string
  meaningVi: string
  situationTipVi: string
}

export interface DialoguePractice {
  lessonId: number
  lessonNumber: number
  lessonTitle: string
  scenarioTitleVi: string
  scenarioDescVi: string
  lines: DialogueLine[]
}

export interface DialogueCharResult {
  charValue: string
  status: 'CORRECT' | 'NEAR' | 'MISSED' | string
  tipVi: string
}

export interface DialogueEvaluateResponse {
  score: number
  verdict: 'EXCELLENT' | 'GOOD' | 'NEEDS_PRACTICE' | string
  recognizedZh: string
  pronunciationNoteVi: string
  intonationNoteVi: string
  encouragementVi: string
  charResults: DialogueCharResult[]
  evaluationEngine: string
  streakDays: number
}

export interface SentenceWriteItem {
  id: string
  sentenceZh: string
  pinyin: string | null
  meaningVi: string | null
  highlightVocab: string[]
}

export interface CharacterStrokeStat {
  charValue: string
  mistakes: number
  blindMode: boolean
}

export interface SentenceWriteSubmitResponse {
  totalChars: number
  perfectChars: number
  totalMistakes: number
  accuracyPercent: number
  streakDays: number
  lessonMasteryPercent: number
  weakChars: string[]
}

export interface PassageTranslationGradeResponse {
  score: number
  verdict: string
  feedbackVi: string
  missingPointsVi: string[]
  mistranslationsVi: string[]
  referenceVi: string
  gradingEngine: string
  streakDays: number
}

export const exercisesApi = {
  getLessonExercises: (lessonId: number) =>
    apiFetch<ExerciseItem[]>(`/api/v1/exercises/lessons/${lessonId}`),

  getSentenceWriteItems: (lessonId: number) =>
    apiFetch<SentenceWriteItem[]>(`/api/v1/exercises/lessons/${lessonId}/sentence-write`),

  checkAnswer: (exerciseId: number, answer: string) =>
    apiFetch<CheckAnswerResponse>(`/api/v1/exercises/${exerciseId}/check`, {
      method: 'POST',
      body: JSON.stringify({ answer }),
    }),

  gradePassageTranslation: (exerciseId: number, userTranslationVi: string) =>
    apiFetch<PassageTranslationGradeResponse>(`/api/v1/exercises/${exerciseId}/grade-passage`, {
      method: 'POST',
      body: JSON.stringify({ userTranslationVi }),
    }),

  submitSentenceWrite: (payload: {
    lessonId: number
    sentenceZh: string
    charStats: CharacterStrokeStat[]
  }) =>
    apiFetch<SentenceWriteSubmitResponse>('/api/v1/exercises/sentence-write/submit', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),

  getDialoguePractice: (lessonId: number) =>
    apiFetch<DialoguePractice>(`/api/v1/exercises/lessons/${lessonId}/dialogue-practice`),

  evaluateDialogueLine: (formData: FormData) =>
    apiFetch<DialogueEvaluateResponse>('/api/v1/exercises/dialogue/evaluate', {
      method: 'POST',
      body: formData,
    }),
}
