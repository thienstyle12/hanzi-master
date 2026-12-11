import { apiFetch } from './client'

export type TranslationDirection = 'AUTO' | 'ZH_TO_VI' | 'VI_TO_ZH'

export interface VocabBreakdownItem {
  hanzi: string
  pinyin: string
  meaningVi: string
  noteVi: string
}

export interface TranslationResult {
  mode: 'TEXT' | 'IMAGE' | 'VOICE' | string
  sourceText: string
  sourceLang: string
  targetLang: string
  translatedText: string
  pinyin: string
  vocabBreakdown: VocabBreakdownItem[]
  grammarNoteVi: string
  alternatives: string[]
  engine: string
}

export interface TranslationStatus {
  aiEnabled: boolean
  model: string
}

export const translationApi = {
  getStatus: () => apiFetch<TranslationStatus>('/api/v1/translate/status'),

  translateText: (text: string, direction: TranslationDirection = 'AUTO') =>
    apiFetch<TranslationResult>('/api/v1/translate/text', {
      method: 'POST',
      body: JSON.stringify({ text, direction }),
    }),

  translateImage: (file: File, direction: TranslationDirection = 'AUTO') => {
    const formData = new FormData()
    formData.append('file', file)
    formData.append('direction', direction)
    return apiFetch<TranslationResult>('/api/v1/translate/image', {
      method: 'POST',
      body: formData,
    })
  },

  translateVoice: (file: Blob, filename: string, direction: TranslationDirection = 'AUTO') => {
    const formData = new FormData()
    formData.append('file', file, filename)
    formData.append('direction', direction)
    return apiFetch<TranslationResult>('/api/v1/translate/voice', {
      method: 'POST',
      body: formData,
    })
  },
}
