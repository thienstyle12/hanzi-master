export interface FishingAudioEngine {
  startMusic: () => void
  stopMusic: () => void
  isPlaying: () => boolean
  playCastPlop: () => void
  playBiteChime: () => void
  playCatchSparkle: () => void
  dispose: () => void
}

const FISHING_PLAYLIST = ['/audio/tieu-dao-du.mp3']

export function createFishingAudio(): FishingAudioEngine {
  let ctx: AudioContext | null = null
  let masterGain: GainNode | null = null
  let bgmAudio: HTMLAudioElement | null = null
  let fadeTimer: number | null = null
  let trackIndex = 0
  let playing = false
  const TARGET_VOLUME = 0.45

  function ensureBgmAudio(): HTMLAudioElement | null {
    if (typeof window === 'undefined' || typeof Audio === 'undefined') return null
    if (!bgmAudio) {
      bgmAudio = new Audio(FISHING_PLAYLIST[trackIndex])
      bgmAudio.loop = FISHING_PLAYLIST.length === 1
      bgmAudio.preload = 'metadata'
      bgmAudio.volume = 0
      bgmAudio.addEventListener('ended', () => {
        if (!playing || FISHING_PLAYLIST.length <= 1) return
        trackIndex = (trackIndex + 1) % FISHING_PLAYLIST.length
        if (bgmAudio) {
          bgmAudio.src = FISHING_PLAYLIST[trackIndex]
          void bgmAudio.play().catch(() => {})
        }
      })
    }
    return bgmAudio
  }

  function clearFadeTimer() {
    if (fadeTimer !== null) {
      window.clearInterval(fadeTimer)
      fadeTimer = null
    }
  }

  function fadeVolumeTo(audio: HTMLAudioElement, target: number, durationMs: number, onDone?: () => void) {
    clearFadeTimer()
    const steps = 16
    const stepMs = Math.max(20, Math.floor(durationMs / steps))
    const startVol = audio.volume
    const delta = (target - startVol) / steps
    let currentStep = 0

    fadeTimer = window.setInterval(() => {
      currentStep += 1
      const nextVol = Math.max(0, Math.min(1, startVol + delta * currentStep))
      audio.volume = nextVol
      if (currentStep >= steps) {
        clearFadeTimer()
        audio.volume = Math.max(0, Math.min(1, target))
        onDone?.()
      }
    }, stepMs)
  }

  function ensureContext(): AudioContext | null {
    if (typeof window === 'undefined') return null
    if (!ctx) {
      const AudioCtor =
        window.AudioContext ||
        (window as unknown as { webkitAudioContext?: typeof AudioContext }).webkitAudioContext
      if (!AudioCtor) return null

      ctx = new AudioCtor()
      masterGain = ctx.createGain()
      masterGain.gain.value = 0.22
      masterGain.connect(ctx.destination)
    }

    if (ctx.state === 'suspended') {
      void ctx.resume().catch(() => {})
    }
    return ctx
  }

  function startMusic() {
    try {
      const audio = ensureBgmAudio()
      if (!audio) return
      if (playing && !audio.paused) return
      playing = true
      const playPromise = audio.play()
      if (playPromise && typeof playPromise.then === 'function') {
        playPromise
          .then(() => {
            if (playing) {
              fadeVolumeTo(audio, TARGET_VOLUME, 900)
            }
          })
          .catch(() => {
            playing = false
          })
      } else {
        fadeVolumeTo(audio, TARGET_VOLUME, 900)
      }
    } catch {
      playing = false
    }
  }

  function stopMusic() {
    playing = false
    if (!bgmAudio) return
    const audio = bgmAudio
    fadeVolumeTo(audio, 0, 320, () => {
      if (!playing) {
        audio.pause()
      }
    })
  }

  function playCastPlop() {
    try {
      const audioCtx = ensureContext()
      if (!audioCtx || !masterGain) return
      const now = audioCtx.currentTime

      const osc = audioCtx.createOscillator()
      const gain = audioCtx.createGain()
      osc.type = 'sine'
      osc.frequency.setValueAtTime(240, now)
      osc.frequency.exponentialRampToValueAtTime(560, now + 0.09)
      osc.frequency.exponentialRampToValueAtTime(310, now + 0.22)

      gain.gain.setValueAtTime(0.0001, now)
      gain.gain.linearRampToValueAtTime(0.24, now + 0.015)
      gain.gain.exponentialRampToValueAtTime(0.0001, now + 0.24)

      osc.connect(gain)
      gain.connect(masterGain)
      osc.start(now)
      osc.stop(now + 0.26)
    } catch {
      // ignore
    }
  }

  function playBiteChime() {
    try {
      const audioCtx = ensureContext()
      if (!audioCtx || !masterGain) return
      const notes = [783.99, 1046.5]
      notes.forEach((hz, idx) => {
        const now = audioCtx.currentTime + idx * 0.09
        const osc = audioCtx.createOscillator()
        const gain = audioCtx.createGain()
        osc.type = 'sine'
        osc.frequency.setValueAtTime(hz, now)
        gain.gain.setValueAtTime(0.0001, now)
        gain.gain.linearRampToValueAtTime(0.18, now + 0.015)
        gain.gain.exponentialRampToValueAtTime(0.0001, now + 0.28)
        osc.connect(gain)
        gain.connect(masterGain!)
        osc.start(now)
        osc.stop(now + 0.3)
      })
    } catch {
      // ignore
    }
  }

  function playCatchSparkle() {
    try {
      const audioCtx = ensureContext()
      if (!audioCtx || !masterGain) return
      const notes = [523.25, 659.25, 783.99, 1046.5]
      notes.forEach((hz, idx) => {
        const now = audioCtx.currentTime + idx * 0.085
        const osc = audioCtx.createOscillator()
        const gain = audioCtx.createGain()
        osc.type = 'triangle'
        osc.frequency.setValueAtTime(hz, now)
        gain.gain.setValueAtTime(0.0001, now)
        gain.gain.linearRampToValueAtTime(0.18, now + 0.02)
        gain.gain.exponentialRampToValueAtTime(0.0001, now + 0.45)
        osc.connect(gain)
        gain.connect(masterGain!)
        osc.start(now)
        osc.stop(now + 0.48)
      })
    } catch {
      // ignore
    }
  }

  function dispose() {
    playing = false
    clearFadeTimer()
    if (bgmAudio) {
      bgmAudio.pause()
      bgmAudio.src = ''
      bgmAudio = null
    }
    if (ctx) {
      void ctx.close().catch(() => {})
      ctx = null
    }
    masterGain = null
  }

  return {
    startMusic,
    stopMusic,
    isPlaying: () => playing,
    playCastPlop,
    playBiteChime,
    playCatchSparkle,
    dispose,
  }
}
