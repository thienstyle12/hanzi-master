import { apiFetch } from './client'

export type LessonType = 'PHONETICS' | 'STANDARD'

export interface CourseSummary {
  id: number
  code: string
  title: string
  description: string | null
  orderIndex: number
  lessonCount: number
}

export interface LessonSummary {
  id: number
  lessonNumber: number
  orderIndex: number
  title: string
  lessonType: LessonType
  summary: string | null
  newVocabCount: number
  newHanziCount: number
}

export interface HanziCharacter {
  charValue: string
  pinyinDefault: string
  radical: string | null
  strokeCount: number | null
  decomposition: string | null
  meaningVi: string
  mnemonicVi: string | null
  confusableChars: string[]
}

export interface Vocabulary {
  id: number
  simplified: string
  pinyin: string
  partOfSpeech: string | null
  meaningVi: string
  audioUrl: string | null
  exampleSentenceZh: string | null
  exampleSentencePinyin: string | null
  exampleSentenceVi: string | null
}

export interface GrammarExample {
  zh: string
  pinyin: string
  vi: string
}

export interface GrammarPoint {
  id: number
  title: string
  pattern: string
  explanationVi: string
  examples: GrammarExample[]
}

export interface CumulativeStats {
  totalVocabUpToLesson: number
  totalHanziUpToLesson: number
}

export interface LessonDetail {
  id: number
  courseId: number
  courseTitle: string
  lessonNumber: number
  orderIndex: number
  title: string
  lessonType: LessonType
  summary: string | null
  newHanziCharacters: HanziCharacter[]
  vocabularies: Vocabulary[]
  grammarPoints: GrammarPoint[]
  cumulativeStats: CumulativeStats
}

export const curriculumApi = {
  getCourses: () => apiFetch<CourseSummary[]>('/api/v1/curriculum/courses'),
  getLessonsByCourse: (courseId: number) =>
    apiFetch<LessonSummary[]>(`/api/v1/curriculum/courses/${courseId}/lessons`),
  getLessonDetail: (lessonId: number) =>
    apiFetch<LessonDetail>(`/api/v1/curriculum/lessons/${lessonId}`),
}
