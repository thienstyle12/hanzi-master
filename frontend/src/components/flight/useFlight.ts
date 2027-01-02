import { computed, onBeforeUnmount, onMounted, ref, shallowRef, watch } from 'vue'
import { apiFetch } from '../../api/client'
import { usePlacementStore } from '../../stores/placement'
import { useEconomyStore } from '../../stores/economy'
import { columnIndex, courseTime, Flight, type Question, period } from './physics'

import { project, watchPilots, type Pilot } from './motion'
interface Room {
  code: string
  seat: string
  level: number
  capacity: number
  matchmaking: boolean
  now: number
  startsAt: number
  round: number
  ready: number[]
  paid: boolean
  result: '' | 'WIN' | 'LOSE' | 'DRAW' | 'CANCELLED'
  credit: number
  players: Pilot[]
  questions: Question[]
}

async function request<T>(action: string, data: object) {
  return apiFetch<T>('/api/v1/games/flight/' + action, {
    method: 'POST', body: JSON.stringify(data),
    keepalive: action === 'leave',
    signal: AbortSignal.timeout(action === 'enter' ? 60000 : 5000),
  })
}

function leave(room: Room) {
  if (room.capacity === 1) return
  void request('leave', { code: room.code, seat: room.seat }).catch(() => {})
}

export function useFlight() {
  const economy = useEconomyStore()
  const level = ref(Number(usePlacementStore().selectedLevel.slice(-1)) || 1)
  const capacity = ref(1)
  const invite = ref('')
  const error = ref('')
  const busy = ref(false)
  const room = shallowRef<Room>()
  const readyRequested = ref(false)
  const lastMiss = shallowRef<Question>()
  const flight = ref(new Flight())
  const questions = shallowRef<Question[]>([])
  const countdown = ref(0)
  const elapsedTime = ref(0)
  const seconds = computed(() => courseTime(elapsedTime.value))
  const active = computed(() => !!room.value?.startsAt)
  const replayLobby = computed(() => !active.value && (room.value?.round ?? 0) > 0)
  const motions = shallowRef<Record<number, Pilot>>({})
  const others = computed(() => room.value?.players.filter(p => !p.self).map(p => {
    const live = motions.value[p.number]
    return project(live && live.tick >= p.tick && !p.out ? live : p, elapsedTime.value)
  }) ?? [])
  const finished = computed(() => room.value?.capacity === 1
    ? !!flight.value.loss : !!room.value?.result)
  const question = computed(() => questions.value[Math.floor(seconds.value / period) % questions.value.length])
  const column = computed(() => questions.value[columnIndex(seconds.value) % questions.value.length])
  const missed = computed(() => questions.value[Math.floor(courseTime(flight.value.elapsed) / period) % questions.value.length])
  let generation = 0
  let launchAt = 0
  let frame = 0
  let timer = 0
  let lastSync = 0
  let taps: number[] = []
  let stream: AbortController | undefined
  let syncing = false
  let urgent = false

  function stopStream() {
    stream?.abort()
    stream = undefined
    motions.value = {}
  }

  function reset() {
    generation++
    stopStream()
    syncing = urgent = false
    window.clearTimeout(timer)
    cancelAnimationFrame(frame)
    if (room.value) leave(room.value)
    taps = []
    room.value = undefined
    readyRequested.value = false
    lastMiss.value = undefined
    busy.value = false
    error.value = ''
    questions.value = []
    elapsedTime.value = countdown.value = 0
    flight.value = new Flight()
  }

  function tick() {
    const elapsed = (performance.now() - launchAt) / 1000
    countdown.value = Math.max(0, Math.ceil(-elapsed))
    elapsedTime.value = Math.max(0, elapsed)
    if (elapsed >= 0) flight.value.advance(elapsed, questions.value)
    if (!finished.value) frame = requestAnimationFrame(tick)
  }

  function receive(next: Room, sent: number) {
    if (next.result === 'CANCELLED' && !next.round) {
      reset()
      error.value = 'Trận đã hủy vì có người mất kết nối hoặc thiếu xu. Không trừ phí.'
      void economy.loadSummary()
      return
    }
    const previous = room.value?.startsAt
    if ((next.paid && !room.value?.paid) || (next.result && !room.value?.result)) void economy.loadSummary()
    if (next.startsAt || room.value?.round !== next.round) readyRequested.value = false
    if (previous && !next.startsAt) {
      lastMiss.value = flight.value.loss && next.result === 'LOSE' ? missed.value : undefined
    }
    lastSync = performance.now()
    error.value = ''
    level.value = next.level
    room.value = next
    if (next.questions.length) questions.value = next.questions
    if (!next.startsAt) {
      if (!previous) return
      stopStream()
      cancelAnimationFrame(frame)
      questions.value = []
      flight.value = new Flight()
      elapsedTime.value = countdown.value = 0
      taps = []
      return
    }
    if (previous !== next.startsAt) {
      cancelAnimationFrame(frame)
      stopStream()
      if (next.capacity > 1) {
        stream = new AbortController()
        void watchPilots(next.code, next.seat, stream.signal, pilot => {
          const old = motions.value[pilot.number]
          if (!old || old.tick <= pilot.tick) motions.value = { ...motions.value, [pilot.number]: pilot }
        }).catch(() => { /* Normal sync responses also carry peer positions. */ })
      }
      launchAt = lastSync + next.startsAt - next.now - (next.capacity === 1 ? 0 : Math.min(250, (lastSync - sent) / 2))
      tick()
    }
    if (next.result) {
      cancelAnimationFrame(frame)
      stopStream()
    }
  }

  // Only one heartbeat in flight. The local plane never waits for the network.
  async function sync(id: number) {
    const current = room.value
    if (id !== generation || !current) return
    syncing = true
    urgent = false
    const f = flight.value
    const sent = performance.now()
    try {
      const tick = f.tick
      const next = await request<Room>('sync', {
        code: current.code, seat: current.seat, tick, taps, needDeck: !questions.value.length,
        round: current.round, ready: readyRequested.value,
      })
      if (id !== generation) return
      if (next.paid) taps = taps.filter(t => t >= tick)
      receive(next, sent)
      if (next.result && !replayLobby.value) return
    } catch (e) {
      if (id !== generation) return
      if (performance.now() - lastSync > 12000 || (e instanceof Error && e.message.includes('rời phòng'))) {
        reset()
        error.value = 'Mất kết nối với phòng. Hãy vào lại.'
        return
      }
      error.value = 'Đang kết nối lại…'
    } finally {
      if (id === generation) syncing = false
    }
    schedule(id)
  }

  function schedule(id: number) {
    const delay = error.value ? 1100 : !active.value ? 750 : countdown.value
      ? Math.min(500, Math.max(30, launchAt - performance.now() + 20)) : 260
    window.clearTimeout(timer)
    timer = window.setTimeout(() => sync(id), urgent && !error.value ? 16 : delay)
  }

  function readyUp() {
    if (!replayLobby.value || readyRequested.value) return
    readyRequested.value = true
    urgent = true
    if (!syncing) schedule(generation)
  }

  async function enter(matchmaking = false, code = '') {
    if (busy.value) return
    reset()
    const id = generation
    busy.value = true
    const sent = performance.now()
    try {
      const next = await request<Room>('enter', {
        level: level.value, capacity: matchmaking ? 3 : capacity.value, matchmaking, code,
      })
      if (id !== generation) return leave(next)
      receive(next, sent)
      invite.value = ''
      if (next.capacity > 1) schedule(id)
    } catch (e) {
      if (id === generation) error.value = e instanceof Error ? e.message : 'Không thể vào phòng.'
    } finally {
      if (id === generation) busy.value = false
    }
  }

  function flap() {
    if (!active.value || countdown.value || finished.value || flight.value.loss) return
    flight.value.advance((performance.now() - launchAt) / 1000, questions.value)
    if (room.value?.capacity !== 1 && taps[taps.length - 1] !== flight.value.tick) {
      taps.push(flight.value.tick)
      urgent = true
      if (!syncing) schedule(generation)
    }
    flight.value.flap()
  }

  function keydown(e: KeyboardEvent) {
    if (!active.value) return
    if (e.code === 'Escape') reset()
    if (!finished.value && (e.code === 'Space' || e.code === 'ArrowUp')) {
      e.preventDefault()
      if (!e.repeat) flap()
    }
  }

  watch(active, (playing, _, onCleanup) => {
    if (!playing) return
    const previous = document.body.style.overflow
    document.body.style.overflow = 'hidden'
    onCleanup(() => { document.body.style.overflow = previous })
  })
  onMounted(() => {
    window.addEventListener('keydown', keydown)
    window.addEventListener('pagehide', reset)
  })
  onBeforeUnmount(() => {
    window.removeEventListener('keydown', keydown)
    window.removeEventListener('pagehide', reset)
    reset()
  })
  return { level, capacity, invite, error, busy, room, flight, countdown, seconds, active, others, column,
    finished, question, missed, reset, enter, flap, replayLobby, readyRequested, readyUp, lastMiss }
}
