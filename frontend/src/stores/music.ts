import { defineStore } from 'pinia'
import { ref } from 'vue'

const MUSIC_MUTED_KEY = 'holyy_fishing_music_muted_v1'
const MUSIC_VOLUME_KEY = 'holyy_fishing_music_volume_v1'
const BGM_TRACK_URL = '/audio/tieu-dao-du.mp3'

function loadSavedEnabled(): boolean {
  if (typeof window === 'undefined') return true
  try {
    return localStorage.getItem(MUSIC_MUTED_KEY) !== '1'
  } catch {
    return true
  }
}

function loadSavedVolume(): number {
  if (typeof window === 'undefined') return 0.45
  try {
    const raw = Number(localStorage.getItem(MUSIC_VOLUME_KEY))
    if (Number.isFinite(raw) && raw >= 0 && raw <= 1) return raw
  } catch {
    // ignore storage errors
  }
  return 0.45
}

export const useMusicStore = defineStore('music', () => {
  const enabled = ref(loadSavedEnabled())
  const volume = ref(loadSavedVolume())
  const playing = ref(false)

  let audio: HTMLAudioElement | null = null
  let fadeTimer: number | null = null

  function ensureAudio(): HTMLAudioElement | null {
    if (typeof window === 'undefined' || typeof Audio === 'undefined') return null
    if (!audio) {
      audio = new Audio(BGM_TRACK_URL)
      audio.loop = true
      audio.preload = 'metadata'
      audio.volume = 0
    }
    return audio
  }

  function clearFade() {
    if (fadeTimer !== null) {
      window.clearInterval(fadeTimer)
      fadeTimer = null
    }
  }

  function fadeTo(target: number, durationMs: number, onDone?: () => void) {
    const el = audio
    if (!el) return
    clearFade()
    const steps = 14
    const stepMs = Math.max(20, Math.floor(durationMs / steps))
    const startVol = el.volume
    const delta = (target - startVol) / steps
    let step = 0

    fadeTimer = window.setInterval(() => {
      step += 1
      el.volume = Math.max(0, Math.min(1, startVol + delta * step))
      if (step >= steps) {
        clearFade()
        el.volume = Math.max(0, Math.min(1, target))
        onDone?.()
      }
    }, stepMs)
  }

  function startMusic() {
    try {
      const el = ensureAudio()
      if (!el) return
      enabled.value = true
      try {
        localStorage.setItem(MUSIC_MUTED_KEY, '0')
      } catch {
        // ignore
      }
      if (playing.value && !el.paused) {
        el.volume = volume.value
        return
      }
      playing.value = true
      const p = el.play()
      if (p && typeof p.then === 'function') {
        p.then(() => {
          if (playing.value) fadeTo(volume.value, 650)
        }).catch(() => {
          playing.value = false
        })
      } else {
        fadeTo(volume.value, 650)
      }
    } catch {
      playing.value = false
    }
  }

  function stopMusic() {
    playing.value = false
    if (!audio) return
    const el = audio
    fadeTo(0, 280, () => {
      if (!playing.value) el.pause()
    })
  }

  function toggleMusic() {
    const next = !enabled.value
    enabled.value = next
    try {
      localStorage.setItem(MUSIC_MUTED_KEY, next ? '0' : '1')
    } catch {
      // ignore
    }
    if (next) {
      startMusic()
    } else {
      stopMusic()
    }
  }

  function setVolume(nextVal: number) {
    const clamped = Math.max(0, Math.min(1, Number(nextVal.toFixed(2))))
    volume.value = clamped
    try {
      localStorage.setItem(MUSIC_VOLUME_KEY, String(clamped))
    } catch {
      // ignore
    }
    clearFade()
    if (audio) {
      audio.volume = playing.value ? clamped : 0
    }
    if (clamped > 0 && !enabled.value) {
      enabled.value = true
      try {
        localStorage.setItem(MUSIC_MUTED_KEY, '0')
      } catch {
        // ignore
      }
      startMusic()
    }
  }

  return {
    enabled,
    volume,
    playing,
    startMusic,
    stopMusic,
    toggleMusic,
    setVolume,
  }
})
