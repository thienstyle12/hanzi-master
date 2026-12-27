import { onBeforeUnmount, ref } from 'vue'

/** Short synthesized effects. Music and the wheel's mute control are independent. */
export function useWheelAudio() {
  const muted = ref(false)
  let ctx: AudioContext | undefined
  let bus: GainNode | undefined

  function play(score: (time: number) => void) {
    if (muted.value || !window.AudioContext) return
    try {
      if (!ctx) {
        ctx = new AudioContext()
        bus = ctx.createGain()
        bus.gain.value = .38
        bus.connect(ctx.destination)
      }
      if (ctx.state === 'suspended') void ctx.resume().catch(() => {})
      score(ctx.currentTime + .01)
    } catch {
      // Audio may be unavailable in embedded browsers. Spins still work.
    }
  }

  function note(t: number, hz: number, duration: number, gain: number,
                type: OscillatorType = 'sine', end = hz) {
    if (!ctx || !bus) return
    const osc = ctx.createOscillator()
    const envelope = ctx.createGain()
    osc.type = type
    osc.frequency.setValueAtTime(hz, t)
    osc.frequency.exponentialRampToValueAtTime(end, t + duration)
    envelope.gain.setValueAtTime(.0001, t)
    envelope.gain.exponentialRampToValueAtTime(gain, t + .004)
    envelope.gain.exponentialRampToValueAtTime(.0001, t + duration)
    osc.connect(envelope).connect(bus)
    osc.start(t)
    osc.stop(t + duration)
  }

  function chime(notes: number[], step = .075) {
    play(t => notes.forEach((hz, i) => {
      note(t + step*i, hz, .38, .4)
      note(t + step*i, hz * 2, .16, .09)
    }))
  }
  function toggle() {
    muted.value = !muted.value
    if (bus && ctx) bus.gain.setTargetAtTime(muted.value ? 0 : .38, ctx.currentTime, .009)
    if (!muted.value) chime([659, 988])
  }

  function pull() {
    play(t => {
      note(t, 310, .18, .46, 'triangle', 100)
      note(t + .29, 170, .18, .7, 'triangle', 55)
      note(t + .32, 995, .09, .3, 'triangle', 370)
    })
  }

  function spin(degrees: number, sliceAngle: number, startAngle: number) {
    // A tooth passes the pointer at each sector boundary. Use the same
    // cubic-bezier(.14,.62,.12,1) as the rotor to slow the clicks in sync.
    const curve = (u: number, a: number, b: number) =>
      3 * (1-u)**2 * u * a + 3 * (1-u) * u**2 * b + u**3
    play(t => {
      const first = sliceAngle / 2 - (startAngle - Math.round(startAngle / sliceAngle) * sliceAngle)
      for (let d = first; d < degrees; d += sliceAngle) {
        let lo = 0, hi = 1
        for (let i = 0; i < 14; i++) {
          const mid = (lo + hi) / 2
          if (curve(mid, .62, 1) * degrees < d) lo = mid
          else hi = mid
        }
        const at = t + 3.65 * curve(hi, .14, .12)
        note(at, 1340, .032, .26, 'triangle', 410)
        note(at, 460, .05, .14, 'sine', 175)
      }
      note(t + 3.65, 330, .18, .4, 'triangle', 220)
    })
  }

  function prize(kind: string, amount: number) {
    if (kind === 'COIN') chime(amount >= 100 ? [659, 784, 988, 1319, 1568] : [988, 1319, 1568])
    else if (kind === 'LUCK_POTION') chime([587, 880, 1175, 1760])
    else chime([523, 659, 784])
  }

  onBeforeUnmount(() => { void ctx?.close().catch(() => {}) })
  return { muted, toggle, pull, spin, prize, open: () => chime([523, 659, 784, 1047]),
    finish: () => chime([784, 988, 1175, 1568]), accept: () => chime([988, 1319], .045) }
}
