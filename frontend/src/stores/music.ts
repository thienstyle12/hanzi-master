import { defineStore } from 'pinia'
import { computed, ref } from 'vue'

export interface MusicTrack {
  id: 'tieu-dao-tu-tai' | 'tuyet-bon-phuong' | 'ha-son-ninh-tinh'
  title: string
  url: string
}

export const MUSIC_TRACKS: MusicTrack[] = [
  {
    id: 'tuyet-bon-phuong',
    title: 'Tuyết bốn phương',
    url: '/audio/tuyet-bon-phuong.mp3',
  },
  {
    id: 'tieu-dao-tu-tai',
    title: 'Tiêu dao tự tại',
    url: '/audio/tieu-dao-du.mp3',
  },
  {
    id: 'ha-son-ninh-tinh',
    title: 'Hà Sơn Ninh Tĩnh',
    url: '/audio/ha-son-ninh-tinh.mp3',
  },
]

const MUSIC_MUTED_KEY = 'holyy_music_enabled_v2'
const MUSIC_VOLUME_KEY = 'holyy_music_volume_v2'
const MUSIC_TRACK_KEY = 'holyy_music_track_v2'

function loadSavedEnabled(): boolean {
  if (typeof window === 'undefined') return false
  try {
    return localStorage.getItem(MUSIC_MUTED_KEY) === '1'
  } catch {
    return false
  }
}

function loadSavedVolume(): number {
  if (typeof window === 'undefined') return 0
  try {
    const raw = localStorage.getItem(MUSIC_VOLUME_KEY)
    if (raw === null) return 0
    const parsed = Number(raw)
    if (Number.isFinite(parsed) && parsed >= 0 && parsed <= 1) return parsed
  } catch {
    // ignore storage errors
  }
  return 0
}

function loadSavedTrackId(): MusicTrack['id'] {
  if (typeof window === 'undefined') return 'tuyet-bon-phuong'
  try {
    const raw = localStorage.getItem(MUSIC_TRACK_KEY)
    const saved = MUSIC_TRACKS.find(track => track.id === raw)
    if (saved) return saved.id
  } catch {
    // ignore storage errors
  }
  return 'tuyet-bon-phuong'
}

export const useMusicStore = defineStore('music', () => {
  const enabled = ref(loadSavedEnabled())
  const volume = ref(loadSavedVolume())
  const currentTrackId = ref<MusicTrack['id']>(loadSavedTrackId())
  const playing = ref(false)

  const currentTrack = computed<MusicTrack>(
    () => MUSIC_TRACKS.find((t) => t.id === currentTrackId.value) ?? MUSIC_TRACKS[0]!,
  )

  let audio: HTMLAudioElement | null = null
  let fadeTimer: number | null = null
  let playbackRequest = 0

  function ensureAudio(): HTMLAudioElement | null {
    if (typeof window === 'undefined' || typeof Audio === 'undefined') return null
    if (!audio) {
      audio = new Audio(currentTrack.value.url)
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

  function persistEnabled(val: boolean) {
    enabled.value = val
    try {
      localStorage.setItem(MUSIC_MUTED_KEY, val ? '1' : '0')
    } catch {
      // ignore
    }
  }

  function startMusic() {
    try {
      const el = ensureAudio()
      if (!el) return
      if (el.getAttribute('src') !== currentTrack.value.url) {
        el.pause()
        el.src = currentTrack.value.url
        el.load()
      }
      persistEnabled(true)
      const targetVol = volume.value > 0 ? volume.value : 0
      if (targetVol <= 0) {
        // Keep volume at 0 until user raises slider
        el.volume = 0
        playing.value = false
        return
      }
      if (playing.value && !el.paused) {
        el.volume = targetVol
        return
      }
      const request = ++playbackRequest
      playing.value = true
      const p = el.play()
      if (p && typeof p.then === 'function') {
        p.then(() => {
          if (request === playbackRequest && playing.value) fadeTo(targetVol, 650)
        }).catch(() => {
          if (request === playbackRequest) playing.value = false
        })
      } else {
        fadeTo(targetVol, 650)
      }
    } catch {
      playing.value = false
    }
  }

  function stopMusic() {
    const request = ++playbackRequest
    playing.value = false
    if (!audio) return
    const el = audio
    fadeTo(0, 280, () => {
      if (request === playbackRequest && !playing.value) el.pause()
    })
  }

  function toggleMusic() {
    if (enabled.value && volume.value > 0) {
      persistEnabled(false)
      stopMusic()
      return
    }
    if (volume.value <= 0) {
      setVolume(0.4)
      return
    }
    startMusic()
  }

  function selectTrack(trackId: MusicTrack['id']) {
    if (currentTrackId.value === trackId && audio) return
    const wasAudible = enabled.value && volume.value > 0
    playbackRequest += 1
    clearFade()
    playing.value = false
    const el = ensureAudio()
    if (el) {
      el.pause()
      el.volume = 0
    }
    currentTrackId.value = trackId
    try {
      localStorage.setItem(MUSIC_TRACK_KEY, trackId)
    } catch {
      // ignore
    }
    if (!el) return
    el.src = currentTrack.value.url
    el.load()
    if (wasAudible) {
      startMusic()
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
    if (clamped <= 0) {
      persistEnabled(false)
      stopMusic()
      return
    }
    const el = ensureAudio()
    if (el) {
      if (el.getAttribute('src') !== currentTrack.value.url) {
        el.src = currentTrack.value.url
      }
      el.volume = clamped
    }
    persistEnabled(true)
    if (el && el.paused) {
      startMusic()
    }
  }

  return {
    tracks: MUSIC_TRACKS,
    currentTrackId,
    currentTrack,
    enabled,
    volume,
    playing,
    startMusic,
    stopMusic,
    toggleMusic,
    selectTrack,
    setVolume,
  }
})
