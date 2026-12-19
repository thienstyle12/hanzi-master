import { ref } from 'vue'

export type SpeechStatus = 'idle' | 'playing'

export interface SpeakOptions {
  lang?: string
  rate?: number
  pitch?: number
  onEnd?: () => void
}

const activeKey = ref<string | null>(null)
const status = ref<SpeechStatus>('idle')

let chunks: string[] = []
let chunkIndex = 0
let currentLang = 'zh-CN'
let currentRate = 0.85
let currentPitch = 1.0
let currentOnEnd: (() => void) | null = null
let playbackToken = 0
let pagehideRegistered = false

function ensurePagehideListener() {
  if (pagehideRegistered || typeof window === 'undefined') return
  window.addEventListener('pagehide', stopHolyySpeech)
  pagehideRegistered = true
}

function splitIntoSpeechChunks(text: string): string[] {
  const normalized = text.replace(/\r\n?/g, '\n').trim()
  if (!normalized) return []

  const matches = normalized.match(/[^。！？!?；;，,、\n]+[。！？!?；;，,、\n]*/g)
  if (!matches) return [normalized]

  const cleaned = matches
    .map((part) => part.trim())
    .filter((part) => /[\p{L}\p{N}\p{Script=Han}]/u.test(part))

  return cleaned.length > 0 ? cleaned : [normalized]
}

function resetInternalState() {
  activeKey.value = null
  status.value = 'idle'
  chunks = []
  chunkIndex = 0
  currentOnEnd = null
}

function speakFromCurrentChunk(token: number) {
  if (token !== playbackToken) return
  if (typeof window === 'undefined' || !('speechSynthesis' in window)) {
    resetInternalState()
    return
  }

  if (chunkIndex >= chunks.length) {
    const onDone = currentOnEnd
    resetInternalState()
    onDone?.()
    return
  }

  const chunk = chunks[chunkIndex]
  const utter = new SpeechSynthesisUtterance(chunk)
  utter.lang = currentLang
  utter.rate = currentRate
  utter.pitch = currentPitch

  utter.onend = () => {
    if (token !== playbackToken) return
    chunkIndex++
    speakFromCurrentChunk(token)
  }

  utter.onerror = () => {
    if (token !== playbackToken) return
    stopHolyySpeech()
  }

  window.speechSynthesis.speak(utter)
}

export function stopHolyySpeech() {
  playbackToken++
  if (typeof window !== 'undefined' && 'speechSynthesis' in window) {
    window.speechSynthesis.cancel()
  }
  resetInternalState()
}

export function toggleSpeak(
  key: string,
  text: string | null | undefined,
  options?: SpeakOptions,
) {
  ensurePagehideListener()
  if (!text?.trim() || typeof window === 'undefined' || !('speechSynthesis' in window)) return

  if (activeKey.value === key && status.value === 'playing') {
    stopHolyySpeech()
    return
  }

  stopHolyySpeech()
  const prepared = splitIntoSpeechChunks(text.trim())
  if (prepared.length === 0) return

  chunks = prepared
  chunkIndex = 0
  currentLang = options?.lang ?? 'zh-CN'
  currentRate = options?.rate ?? 0.85
  currentPitch = options?.pitch ?? 1.0
  currentOnEnd = options?.onEnd ?? null
  activeKey.value = key
  status.value = 'playing'
  playbackToken++
  speakFromCurrentChunk(playbackToken)
}

export function playFresh(
  key: string,
  text: string | null | undefined,
  options?: SpeakOptions,
) {
  stopHolyySpeech()
  toggleSpeak(key, text, options)
}

export function isPlaying(key: string): boolean {
  return activeKey.value === key && status.value === 'playing'
}

export function isActive(key: string): boolean {
  return activeKey.value === key && status.value !== 'idle'
}

export function getLabel(key: string, idleLabel = 'Nghe'): string {
  return isPlaying(key) ? 'Dừng' : idleLabel
}

export function getTitle(key: string, idleTitle = 'Nghe phát âm'): string {
  return isPlaying(key) ? 'Bấm để dừng' : idleTitle
}

export function useHolyySpeech() {
  return {
    activeKey,
    status,
    toggleSpeak,
    playFresh,
    stopSpeech: stopHolyySpeech,
    isPlaying,
    isActive,
    getLabel,
    getTitle,
  }
}
