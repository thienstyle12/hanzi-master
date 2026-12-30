import { resolveApiUrl, TOKEN_KEYS } from '../../api/client'
import { tickRate } from './physics'

export interface Pilot {
  number: number
  name: string
  self: boolean
  y: number
  score: number
  out: boolean
  tick: number
  speed: number
}

// Fetch keeps the bearer token in the header instead of the stream URL.
export async function watchPilots(code: string, seat: string, signal: AbortSignal, update: (pilot: Pilot) => void) {
  const response = await fetch(resolveApiUrl('/api/v1/games/flight/watch'), {
    method: 'POST',
    headers: {
      Authorization: 'Bearer ' + localStorage.getItem(TOKEN_KEYS.access),
      'Content-Type': 'application/json',
      Accept: 'text/event-stream',
    },
    body: JSON.stringify({ code, seat }), signal,
  })
  if (!response.ok || !response.body) return
  const reader = response.body.pipeThrough(new TextDecoderStream()).getReader()
  let pending = ''
  while (!signal.aborted) {
    const { value, done } = await reader.read()
    if (done) break
    const lines = (pending + value).split('\n')
    pending = lines.pop() ?? ''
    for (const line of lines) {
      if (line.startsWith('data:') && !signal.aborted) update(JSON.parse(line.slice(5)))
    }
  }
}

// Extrapolate briefly while a tap or the next authoritative position is in transit.
export function project(p: Pilot, seconds: number) {
  const age = Math.max(0, Math.min(.48, seconds - p.tick / tickRate))
  const dt = !p.speed && p.tick < 150 && p.y === .5 ? 0 : age
  const y = Math.min(.965, Math.max(.035, p.y + p.speed * dt + .825 * dt * dt))
  const angle = Math.min(36, (p.speed + 1.65 * dt) * 44)
  return { ...p, y, angle }
}
