import { apiDownload, apiFetch } from './client'
import type {
  CourseSummary,
  GrammarExample,
  GrammarPoint,
  HanziCharacter,
  LessonSummary,
  LessonType,
  Vocabulary,
} from './curriculum'

export interface CourseUpsertPayload {
  code: string
  title: string
  description?: string | null
  orderIndex: number
}

export interface LessonUpsertPayload {
  lessonNumber: number
  orderIndex: number
  title: string
  lessonType: LessonType
  summary?: string | null
}

export interface VocabCreatePayload {
  simplified: string
  pinyin: string
  partOfSpeech?: string | null
  meaningVi: string
  exampleSentenceZh?: string | null
  exampleSentencePinyin?: string | null
  exampleSentenceVi?: string | null
  orderIndex?: number | null
}

export interface HanziUpdatePayload {
  pinyinDefault: string
  radical?: string | null
  strokeCount?: number | null
  decomposition?: string | null
  meaningVi: string
  mnemonicVi?: string | null
  confusableChars: string[]
}

export interface GrammarCreatePayload {
  title: string
  pattern: string
  explanationVi: string
  examples: GrammarExample[]
  orderIndex?: number | null
}

export interface ImportRowError {
  rowNumber: number
  message: string
}

export interface ImportResult {
  rowsProcessed: number
  coursesCreated: number
  lessonsCreated: number
  lessonsUpdated: number
  vocabCreated: number
  vocabUpdated: number
  hanziAutoCreated: number
  errors: ImportRowError[]
}

export const adminApi = {
  createCourse: (payload: CourseUpsertPayload) =>
    apiFetch<CourseSummary>('/api/v1/admin/courses', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),

  createLesson: (courseId: number, payload: LessonUpsertPayload) =>
    apiFetch<LessonSummary>(`/api/v1/admin/courses/${courseId}/lessons`, {
      method: 'POST',
      body: JSON.stringify(payload),
    }),

  deleteLesson: (lessonId: number) =>
    apiFetch<void>(`/api/v1/admin/lessons/${lessonId}`, { method: 'DELETE' }),

  addVocabulary: (lessonId: number, payload: VocabCreatePayload) =>
    apiFetch<Vocabulary>(`/api/v1/admin/lessons/${lessonId}/vocabularies`, {
      method: 'POST',
      body: JSON.stringify(payload),
    }),

  deleteVocabulary: (vocabId: number) =>
    apiFetch<void>(`/api/v1/admin/vocabularies/${vocabId}`, { method: 'DELETE' }),

  updateHanzi: (charValue: string, payload: HanziUpdatePayload) =>
    apiFetch<HanziCharacter>(`/api/v1/admin/hanzi/${encodeURIComponent(charValue)}`, {
      method: 'PUT',
      body: JSON.stringify(payload),
    }),

  addGrammarPoint: (lessonId: number, payload: GrammarCreatePayload) =>
    apiFetch<GrammarPoint>(`/api/v1/admin/lessons/${lessonId}/grammar`, {
      method: 'POST',
      body: JSON.stringify(payload),
    }),

  deleteGrammarPoint: (grammarId: number) =>
    apiFetch<void>(`/api/v1/admin/grammar/${grammarId}`, { method: 'DELETE' }),

  importCurriculum: (file: File) => {
    const formData = new FormData()
    formData.append('file', file)
    return apiFetch<ImportResult>('/api/v1/admin/import/curriculum', {
      method: 'POST',
      body: formData,
    })
  },

  downloadTemplate: () => apiDownload('/api/v1/admin/import/template', 'holyy-curriculum-template.csv'),
}
