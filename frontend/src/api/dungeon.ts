import { apiFetch } from './client'
import type { FishingChallenge } from './economy'
import type { SkinRarity } from './social'

export type DungeonMode = 'SOLO' | 'COOP'
export type DungeonHskLevel = 'HSK1' | 'HSK2' | 'HSK3' | 'HSK4'
export type DungeonCellType =
  | 'HIDDEN'
  | 'EMPTY'
  | 'ROCK'
  | 'SMALL_CHEST'
  | 'MINIBOSS'
  | 'FINAL_BOSS'
  | 'FINAL_CHEST'

export interface DungeonCell {
  row: number
  col: number
  type: DungeonCellType
  revealed: boolean
  visited: boolean
  cleared: boolean
  bossHp: number
  bossMaxHp: number
  chestCoins: number
}

export interface DungeonPlayer {
  userId: number
  displayName: string
  avatarUrl?: string | null
  equippedSkinImageUrl?: string | null
  equippedSkinRarity?: SkinRarity | null
  row: number
  col: number
  hearts: number
  energy: number
  maxEnergy: number
}

export interface FinalChestReward {
  keysEarned: number
  coinsEarned: number
  premiumBaitEarned: number
}

export interface DungeonSessionState {
  id: number
  roomCode: string
  mode: DungeonMode
  hskLevel: DungeonHskLevel
  status: 'WAITING' | 'IN_PROGRESS' | 'WON' | 'LOST' | 'ABANDONED'
  rowsCount: number
  colsCount: number
  hearts: number
  maxHearts: number
  host: DungeonPlayer
  guest?: DungeonPlayer | null
  finalBoss?: 'lion' | 'tiger' | 'leopard' | 'spider' | 'shark' | 'reaper' | null
  myRole: 'HOST' | 'GUEST'
  grid: DungeonCell[][]
  eventLog: string[]
  myFinalReward?: FinalChestReward | null
  lastEventMessage?: string | null
  coinsEarnedThisAction: number
  updatedAt: string
}

export interface WaitingCoopRoom {
  id: number
  roomCode: string
  hskLevel: DungeonHskLevel
  hostName: string
  hostSkinImageUrl?: string | null
  createdAt: string
}

export interface TicketBalance { tickets: number; coins: number; ticketPrice: number }

export interface DungeonLobby {
  balance: TicketBalance
  skinKeys: number
  premiumBait: number
  recentSessions: DungeonSessionState[]
  incomingCoopRooms: WaitingCoopRoom[]
}

export interface BossChallengeResponse {
  session: DungeonSessionState
  challenge: FishingChallenge
  isFinalBoss: boolean
  bossRow: number
  bossCol: number
  bossHp: number
  bossMaxHp: number
}

export const dungeonApi = {
  buyTickets: (quantity: number) => apiFetch<TicketBalance>('/api/v1/dungeon/tickets', {
    method: 'POST', body: JSON.stringify({ quantity }),
  }),
  dismissInvite: (id: number) => apiFetch<boolean>('/api/v1/dungeon/invites/' + id, { method: 'DELETE' }),
  getLobby: () => apiFetch<DungeonLobby>('/api/v1/dungeon/lobby'),
  start: (mode: DungeonMode, hskLevel: DungeonHskLevel, invitedFriendId?: number | null) =>
    apiFetch<DungeonSessionState>('/api/v1/dungeon/start', {
      method: 'POST',
      body: JSON.stringify({
        mode,
        hskLevel,
        invitedFriendId: invitedFriendId ?? null,
      }),
    }),
  join: (payload: { sessionId?: number; roomCode?: string }) =>
    apiFetch<DungeonSessionState>('/api/v1/dungeon/join', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),
  getSession: (sessionId: number) =>
    apiFetch<DungeonSessionState>(`/api/v1/dungeon/sessions/${sessionId}`),
  abandon: (sessionId: number) =>
    apiFetch<void>(`/api/v1/dungeon/sessions/${sessionId}/abandon`, {
      method: 'POST',
    }),
  move: (sessionId: number, row: number, col: number) =>
    apiFetch<DungeonSessionState>(`/api/v1/dungeon/sessions/${sessionId}/move`, {
      method: 'POST',
      body: JSON.stringify({ row, col }),
    }),
  startBossChallenge: (sessionId: number, row: number, col: number) =>
    apiFetch<BossChallengeResponse>(`/api/v1/dungeon/sessions/${sessionId}/boss/challenge`, {
      method: 'POST',
      body: JSON.stringify({ row, col }),
    }),
  resolveBossChallenge: (sessionId: number, challengeId: string, success: boolean) =>
    apiFetch<DungeonSessionState>(`/api/v1/dungeon/sessions/${sessionId}/boss/resolve`, {
      method: 'POST',
      body: JSON.stringify({ challengeId, success }),
    }),
}
