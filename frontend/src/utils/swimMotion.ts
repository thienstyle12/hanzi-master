import { getFishArtSpec } from '../data/fishArtworkCatalog'

export interface SwimMotion {
  yaw: number
  pitch: number
  beat: number
  thrust: number
  cadence: number
  depth: number
}

export function startStroke(code: string, index: number, direction: number): SwimMotion {
  const shape = getFishArtSpec(code).shape
  const glider = ['whale_shark', 'manta', 'turtle', 'dolphin', 'dragon'].includes(shape)
  const pulse = ['squid', 'octopus', 'seahorse', 'jellyfish'].includes(shape)
  const bottomDweller = ['snail', 'starfish', 'urchin'].includes(shape)
  const cadence = bottomDweller ? 1.6 : glider ? 3.1 : pulse ? 3.8 : shape === 'shrimp' ? 7.8 : 5.4
  return { yaw: direction > 0 ? 0 : Math.PI, pitch: 0, beat: index*2.39, thrust: .6,
    cadence: cadence * (.94 + index%4 * .055), depth: 0 }
}

// Ease into a turn and accelerate out with the next tail stroke.
export function advanceStroke(m: SwimMotion, dt: number, dir: number, pitch: number, drive: number) {
  const desired = dir > 0 ? 0 : Math.PI
  const step = dt * (drive > 1.4 ? 6.8 : 3.45)
  m.yaw += Math.max(-step, Math.min(step, desired - m.yaw))
  m.pitch += (pitch - m.pitch) * (1 - Math.exp(-dt*5))
  const turn = Math.sin(m.yaw)
  const impulse = 1 + .13 * Math.sin(m.beat * 2 - .7)
  m.thrust += (drive * impulse * (1 - .54 * turn) - m.thrust) * (1 - Math.exp(-dt * 5))
  m.beat += dt * m.cadence * (.43 + m.thrust*.62 + turn*.4)
  m.depth += dt * 1.45
  return Math.cos(m.yaw)
}
