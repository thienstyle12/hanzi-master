export interface FishingAudioEngine {
  startMusic: () => void
  stopMusic: () => void
  isPlaying: () => boolean
  playCastPlop: () => void
  playBiteChime: () => void
  playCatchSparkle: () => void
  dispose: () => void
}

// Cozy chill lakeside progression: Cmaj7 -> Am7 -> Fmaj7 -> G6
const CHORDS_HZ: number[][] = [
  [261.63, 329.63, 392.0, 493.88], // Cmaj7
  [220.0, 261.63, 329.63, 392.0],  // Am7
  [174.61, 220.0, 261.63, 329.63], // Fmaj7
  [196.0, 246.94, 293.66, 329.63], // G6
]

// Eastern pentatonic notes (C5, D5, E5, G5, A5, C6)
const PENTATONIC_HZ = [523.25, 587.33, 659.25, 783.99, 880.0, 1046.5]
const MELODY_PATTERN = [0, 2, 3, -1, 4, 3, 2, -1, 1, 2, 3, -1, 4, 5, 3, -1]

export function createFishingAudio(): FishingAudioEngine {
  let ctx: AudioContext | null = null
  let masterGain: GainNode | null = null
  let musicBus: GainNode | null = null
  let filterNode: BiquadFilterNode | null = null
  let delayNode: DelayNode | null = null
  let waterSource: AudioBufferSourceNode | null = null
  let waterLfo: OscillatorNode | null = null
  let schedulerId: number | null = null
  let playing = false
  let stepIndex = 0

  function ensureContext(): AudioContext | null {
    if (typeof window === 'undefined') return null
    if (!ctx) {
      const AudioCtor =
        window.AudioContext ||
        (window as unknown as { webkitAudioContext?: typeof AudioContext }).webkitAudioContext
      if (!AudioCtor) return null

      ctx = new AudioCtor()
      masterGain = ctx.createGain()
      masterGain.gain.value = 0.24
      masterGain.connect(ctx.destination)

      musicBus = ctx.createGain()
      musicBus.gain.value = 0.0001

      filterNode = ctx.createBiquadFilter()
      filterNode.type = 'lowpass'
      filterNode.frequency.value = 1150
      filterNode.Q.value = 0.5

      delayNode = ctx.createDelay(1.0)
      delayNode.delayTime.value = 0.34
      const delayFeedback = ctx.createGain()
      delayFeedback.gain.value = 0.28
      const delayWet = ctx.createGain()
      delayWet.gain.value = 0.25

      filterNode.connect(musicBus)
      filterNode.connect(delayNode)
      delayNode.connect(delayFeedback)
      delayFeedback.connect(delayNode)
      delayNode.connect(delayWet)
      delayWet.connect(musicBus)

      musicBus.connect(masterGain)
    }

    if (ctx.state === 'suspended') {
      void ctx.resume().catch(() => {})
    }
    return ctx
  }

  function startAmbientWater(audioCtx: AudioContext) {
    if (waterSource || !musicBus) return
    const sampleRate = audioCtx.sampleRate
    const length = sampleRate * 3
    const buffer = audioCtx.createBuffer(1, length, sampleRate)
    const data = buffer.getChannelData(0)

    // Smooth brown-ish noise for gentle lakeside water lapping
    let lastOut = 0
    for (let i = 0; i < length; i++) {
      const white = Math.random() * 2 - 1
      lastOut = (lastOut + 0.025 * white) / 1.025
      data[i] = lastOut * 2.8
    }

    const src = audioCtx.createBufferSource()
    src.buffer = buffer
    src.loop = true

    const waterFilter = audioCtx.createBiquadFilter()
    waterFilter.type = 'lowpass'
    waterFilter.frequency.value = 340

    const waterGain = audioCtx.createGain()
    waterGain.gain.value = 0.032

    // Gentle wave swell LFO
    const lfo = audioCtx.createOscillator()
    lfo.type = 'sine'
    lfo.frequency.value = 0.14
    const lfoDepth = audioCtx.createGain()
    lfoDepth.gain.value = 0.015
    lfo.connect(lfoDepth)
    lfoDepth.connect(waterGain.gain)

    src.connect(waterFilter)
    waterFilter.connect(waterGain)
    waterGain.connect(musicBus)

    src.start()
    lfo.start()
    waterSource = src
    waterLfo = lfo
  }

  function stopAmbientWater() {
    try {
      waterSource?.stop()
      waterSource?.disconnect()
    } catch {
      // ignore already stopped
    }
    try {
      waterLfo?.stop()
      waterLfo?.disconnect()
    } catch {
      // ignore already stopped
    }
    waterSource = null
    waterLfo = null
  }

  function triggerWarmTone(
    audioCtx: AudioContext,
    freq: number,
    durationSec: number,
    peakGain: number,
    wave: OscillatorType,
    delayOffsetSec = 0,
  ) {
    if (!filterNode) return
    const now = audioCtx.currentTime + delayOffsetSec
    const osc = audioCtx.createOscillator()
    const env = audioCtx.createGain()

    osc.type = wave
    osc.frequency.setValueAtTime(freq, now)

    env.gain.setValueAtTime(0.0001, now)
    env.gain.linearRampToValueAtTime(peakGain, now + 0.06)
    env.gain.exponentialRampToValueAtTime(0.0001, now + durationSec)

    osc.connect(env)
    env.connect(filterNode)

    osc.start(now)
    osc.stop(now + durationSec + 0.05)
  }

  function scheduleBeat() {
    if (!playing || !ctx || !filterNode) return
    if (ctx.state === 'suspended') {
      void ctx.resume().catch(() => {})
    }

    // Play a soft warm pad chord every 4 steps (~5.6s)
    if (stepIndex % 4 === 0) {
      const chordIdx = Math.floor(stepIndex / 4) % CHORDS_HZ.length
      const chord = CHORDS_HZ[chordIdx]
      chord.forEach((hz, idx) => {
        triggerWarmTone(ctx!, hz, 5.2, 0.055, 'sine', idx * 0.05)
      })
    }

    // Gentle pentatonic plucked melody note
    const noteIdx = MELODY_PATTERN[stepIndex % MELODY_PATTERN.length]
    if (noteIdx >= 0) {
      const baseHz = PENTATONIC_HZ[noteIdx]
      triggerWarmTone(ctx, baseHz, 1.55, 0.068, 'triangle', 0.02)
      if (stepIndex % 6 === 2) {
        const harmony = PENTATONIC_HZ[Math.min(PENTATONIC_HZ.length - 1, noteIdx + 1)]
        triggerWarmTone(ctx, harmony, 1.25, 0.03, 'sine', 0.48)
      }
    }

    stepIndex = (stepIndex + 1) % 64
  }

  function startMusic() {
    try {
      const audioCtx = ensureContext()
      if (!audioCtx || !musicBus) return
      if (!playing) {
        playing = true
        startAmbientWater(audioCtx)
        const now = audioCtx.currentTime
        musicBus.gain.cancelScheduledValues(now)
        musicBus.gain.setValueAtTime(Math.max(0.0001, musicBus.gain.value), now)
        musicBus.gain.linearRampToValueAtTime(0.85, now + 0.7)

        scheduleBeat()
        if (schedulerId !== null) window.clearInterval(schedulerId)
        schedulerId = window.setInterval(scheduleBeat, 1350)
      }
    } catch {
      // ignore Web Audio blocks
    }
  }

  function stopMusic() {
    playing = false
    if (schedulerId !== null) {
      window.clearInterval(schedulerId)
      schedulerId = null
    }
    if (ctx && musicBus) {
      try {
        const now = ctx.currentTime
        musicBus.gain.cancelScheduledValues(now)
        musicBus.gain.setValueAtTime(Math.max(0.0001, musicBus.gain.value), now)
        musicBus.gain.linearRampToValueAtTime(0.0001, now + 0.3)
      } catch {
        // ignore
      }
    }
    window.setTimeout(() => {
      if (!playing) stopAmbientWater()
    }, 340)
  }

  function playCastPlop() {
    try {
      const audioCtx = ensureContext()
      if (!audioCtx || !masterGain) return
      const now = audioCtx.currentTime

      // Soft bubble plop sweep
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
    stopMusic()
    stopAmbientWater()
    if (ctx) {
      void ctx.close().catch(() => {})
      ctx = null
    }
    masterGain = null
    musicBus = null
    filterNode = null
    delayNode = null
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
