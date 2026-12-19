<script setup lang="ts">
import { computed, nextTick, onMounted, onUnmounted, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import HanziWriter from 'hanzi-writer'
import {
  Copy,
  DoorOpen,
  Heart,
  LogOut,
  PlusCircle,
  Search,
  Sparkles,
  Swords,
  User as UserIcon,
  Users,
  Volume2,
  X,
  Zap,
} from 'lucide-vue-next'
import {
  dungeonApi,
  type BossChallengeResponse,
  type DungeonCell,
  type DungeonHskLevel,
  type DungeonLobby,
  type DungeonSessionState,
} from '../api/dungeon'
import { socialApi, type FriendEntry } from '../api/social'
import type { FishingChallenge } from '../api/economy'
import DungeonTileSprite from '../components/DungeonTileSprite.vue'
import FoxLogo from '../components/FoxLogo.vue'
import UserAvatar from '../components/UserAvatar.vue'
import dungeonCardHsk1 from '../assets/minigames/dungeon-card-hsk1.jpg'
import dungeonCardHsk2 from '../assets/minigames/dungeon-card-hsk2.jpg'
import dungeonCardHsk3 from '../assets/minigames/dungeon-card-hsk3.jpg'
import { useEconomyStore } from '../stores/economy'
import { useAuthStore } from '../stores/auth'
import { playFresh } from '../utils/speech'

const route = useRoute()
const economyStore = useEconomyStore()
const authStore = useAuthStore()

const lobby = ref<DungeonLobby | null>(null)
const friends = ref<FriendEntry[]>([])
const session = ref<DungeonSessionState | null>(null)
const actionBusy = ref(false)
const toastMessage = ref<string | null>(null)
const toastType = ref<'success' | 'error'>('success')

// Minimal Lobby & Mode Popup state
const selectedHsk = ref<DungeonHskLevel>('HSK1')
const modePopupOpen = ref(false)
const popupStep = ref<'MODE' | 'COOP'>('MODE')
const coopTab = ref<'CREATE' | 'FIND'>('CREATE')
const joinRoomCode = ref('')

// Reveal cloud poof & event log spellbook drawer
const poofKeys = ref<Set<string>>(new Set())
const showEventBook = ref(false)

// Boss combat state
const activeBossCombat = ref<BossChallengeResponse | null>(null)
const bossChallenge = computed<FishingChallenge | null>(
  () => activeBossCombat.value?.challenge ?? null,
)
const challengeTimeLeft = ref(15)
const challengeTotalTime = ref(15)
const selectedOption = ref<string | null>(null)
const selectedTokenIndices = ref<number[]>([])
const blindChars = ref<string[]>([])
const blindCharIndex = ref(0)
const writerContainer = ref<HTMLElement | null>(null)

let countdownTimer: number | null = null
let blindAdvanceTimer: number | null = null
let pollTimer: number | null = null

const HSK_CARDS: {
  level: DungeonHskLevel
  title: string
  image: string
  footerGradient: string
  ctaLabel: string
  ctaClass: string
  wallGradient: string
  hiddenTile: string
  litTile: string
}[] = [
  {
    level: 'HSK1',
    title: 'HSK 1 · Thảo Nguyên Cỏ Xanh',
    image: dungeonCardHsk1,
    footerGradient: 'linear-gradient(180deg, #3D6E37 0%, #274B25 100%)',
    ctaLabel: 'Bắt đầu →',
    ctaClass: 'bg-gradient-to-b from-[#F48533] to-[#DA6519] text-white shadow-[0_3px_0_#9A3D08]',
    wallGradient: 'linear-gradient(180deg, #1E3A2F 0%, #14532D 50%, #0F291E 100%)',
    hiddenTile: 'bg-[#1D3B2A] border-t-[#3E6B4F] border-b-[#0D1E15] border-x-[#152B1E] hover:brightness-110',
    litTile: 'bg-[#2C4C38] border-[#182E20] shadow-[inset_0_3px_8px_rgba(0,0,0,0.45)]',
  },
  {
    level: 'HSK2',
    title: 'HSK 2 · Hang Đá Pha Lê',
    image: dungeonCardHsk2,
    footerGradient: 'linear-gradient(180deg, #2D2354 0%, #1B1536 100%)',
    ctaLabel: 'Khám phá ngay →',
    ctaClass: 'bg-gradient-to-b from-[#6552CA] to-[#4A38A8] text-white shadow-[0_3px_0_#2B1F70]',
    wallGradient: 'linear-gradient(180deg, #1E1B3A 0%, #272348 50%, #111022 100%)',
    hiddenTile: 'bg-[#2A2842] border-t-[#4A466E] border-b-[#131221] border-x-[#1D1B30] hover:brightness-110',
    litTile: 'bg-[#1F2437] border-[#121521] shadow-[inset_0_3px_8px_rgba(0,0,0,0.55)]',
  },
  {
    level: 'HSK3',
    title: 'HSK 3 · Lặn Bãi Biển San Hô',
    image: dungeonCardHsk3,
    footerGradient: 'linear-gradient(180deg, #11586E 0%, #0A3C4E 100%)',
    ctaLabel: 'Khám phá ngay →',
    ctaClass: 'bg-gradient-to-b from-[#2B8FB0] to-[#1A6D8B] text-white shadow-[0_3px_0_#0D4458]',
    wallGradient: 'linear-gradient(180deg, #0D3342 0%, #0E4B61 50%, #07202C 100%)',
    hiddenTile: 'bg-[#134254] border-t-[#2C728C] border-b-[#08222C] border-x-[#0D303D] hover:brightness-110',
    litTile: 'bg-[#103344] border-[#071D28] shadow-[inset_0_3px_8px_rgba(0,0,0,0.5)]',
  },
]

const currentTheme = computed(() => {
  const lvl = (session.value?.hskLevel || selectedHsk.value) as DungeonHskLevel
  return HSK_CARDS.find((c) => c.level === lvl) || HSK_CARDS[0]!
})

const mePlayer = computed(() => {
  if (!session.value) return null
  return session.value.myRole === 'HOST' ? session.value.host : session.value.guest
})

const assembledReorderText = computed(() => {
  if (!bossChallenge.value?.reorderTokens) return ''
  return selectedTokenIndices.value.map((idx) => bossChallenge.value!.reorderTokens![idx]).join('')
})

const challengeProgressPct = computed(() => {
  if (challengeTotalTime.value <= 0) return 0
  return Math.max(0, Math.min(100, (challengeTimeLeft.value / challengeTotalTime.value) * 100))
})

function showToast(msg: string, type: 'success' | 'error' = 'success') {
  toastMessage.value = msg
  toastType.value = type
  window.setTimeout(() => {
    if (toastMessage.value === msg) toastMessage.value = null
  }, 3400)
}

function triggerPoofs(prev: DungeonSessionState | null, next: DungeonSessionState) {
  if (!prev || prev.id !== next.id) return
  const revealed = new Set<string>()
  for (let r = 0; r < next.grid.length; r++) {
    const rowArr = next.grid[r]
    if (!rowArr) continue
    for (let c = 0; c < rowArr.length; c++) {
      const cell = rowArr[c]
      const oldCell = prev.grid[r]?.[c]
      if (cell && oldCell && cell.revealed && !oldCell.revealed) {
        revealed.add(`${r}-${c}`)
      }
    }
  }
  if (revealed.size > 0) {
    poofKeys.value = revealed
    window.setTimeout(() => {
      poofKeys.value = new Set()
    }, 480)
  }
}

function clearCombatTimers() {
  if (countdownTimer !== null) {
    window.clearInterval(countdownTimer)
    countdownTimer = null
  }
  if (blindAdvanceTimer !== null) {
    window.clearTimeout(blindAdvanceTimer)
    blindAdvanceTimer = null
  }
  if (writerContainer.value) {
    writerContainer.value.innerHTML = ''
  }
}

function stopPolling() {
  if (pollTimer !== null) {
    window.clearInterval(pollTimer)
    pollTimer = null
  }
}

function startPollingIfNeeded() {
  stopPolling()
  if (!session.value) return
  const needsSync =
    session.value.status === 'WAITING' ||
    (session.value.mode === 'COOP' && session.value.status === 'IN_PROGRESS')
  if (!needsSync) return

  pollTimer = window.setInterval(async () => {
    if (!session.value) {
      stopPolling()
      return
    }
    try {
      const updated = await dungeonApi.getSession(session.value.id)
      triggerPoofs(session.value, updated)
      session.value = updated
      if (updated.status === 'WON' || updated.status === 'LOST' || updated.status === 'ABANDONED') {
        stopPolling()
        void Promise.all([economyStore.loadSummary(), authStore.refreshProfile()])
      }
    } catch {
      // Ignore transient poll errors
    }
  }, 1500)
}

watch(
  () => session.value?.id,
  () => startPollingIfNeeded(),
)

async function loadLobby() {
  try {
    const [lby, fr] = await Promise.all([dungeonApi.getLobby(), socialApi.getFriends()])
    lobby.value = lby
    friends.value = fr.friends
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không tải được dữ liệu.', 'error')
  }
}

onMounted(loadLobby)

onUnmounted(() => {
  stopPolling()
  clearCombatTimers()
})

function openLevelPopup(level: DungeonHskLevel) {
  selectedHsk.value = level
  popupStep.value = 'MODE'
  coopTab.value = 'CREATE'
  modePopupOpen.value = true
  void loadLobby()
}

async function openCoopStep() {
  popupStep.value = 'COOP'
  await loadLobby()
}

async function startSolo() {
  if (actionBusy.value) return
  actionBusy.value = true
  try {
    const res = await dungeonApi.start('SOLO', selectedHsk.value, null)
    modePopupOpen.value = false
    session.value = res
    startPollingIfNeeded()
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không thể bắt đầu.', 'error')
  } finally {
    actionBusy.value = false
  }
}

async function createCoopRoom(invitedFriendId?: number | null) {
  if (actionBusy.value) return
  if (friends.value.length === 0) {
    showToast('Cần kết bạn trước trong mục Bạn bè để chơi Co-op.', 'error')
    return
  }
  actionBusy.value = true
  try {
    const res = await dungeonApi.start('COOP', selectedHsk.value, invitedFriendId ?? null)
    modePopupOpen.value = false
    session.value = res
    startPollingIfNeeded()
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không thể tạo phòng.', 'error')
  } finally {
    actionBusy.value = false
  }
}

async function handleJoinRoom(payload: { sessionId?: number; roomCode?: string }) {
  if (actionBusy.value) return
  actionBusy.value = true
  try {
    const res = await dungeonApi.join(payload)
    modePopupOpen.value = false
    session.value = res
    startPollingIfNeeded()
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không thể vào phòng.', 'error')
  } finally {
    actionBusy.value = false
  }
}

async function leaveAndAbandonDungeon() {
  const currentId = session.value?.id
  stopPolling()
  clearCombatTimers()
  activeBossCombat.value = null
  session.value = null
  if (currentId) {
    try {
      await dungeonApi.abandon(currentId)
    } catch {
      // Ignore already ended session
    }
  }
  void loadLobby()
}

function isAdjacentToMe(cell: DungeonCell): boolean {
  if (!mePlayer.value) return false
  return Math.abs(mePlayer.value.row - cell.row) + Math.abs(mePlayer.value.col - cell.col) === 1
}

function canInteractCell(cell: DungeonCell): boolean {
  if (!session.value || session.value.status !== 'IN_PROGRESS' || !mePlayer.value || activeBossCombat.value) {
    return false
  }
  if (cell.revealed && cell.type === 'ROCK') return false
  if ((cell.type === 'MINIBOSS' || cell.type === 'FINAL_BOSS') && !cell.cleared) {
    return isAdjacentToMe(cell)
  }
  if (isAdjacentToMe(cell)) return true
  if (cell.visited && cell.type !== 'ROCK') return true
  return false
}

async function handleCellClick(cell: DungeonCell) {
  if (!session.value || actionBusy.value || !canInteractCell(cell)) return

  if ((cell.type === 'MINIBOSS' || cell.type === 'FINAL_BOSS') && cell.revealed && !cell.cleared) {
    await triggerBossCombat(cell)
    return
  }

  actionBusy.value = true
  try {
    const prev = session.value
    const updated = await dungeonApi.move(session.value.id, cell.row, cell.col)
    triggerPoofs(prev, updated)
    session.value = updated
    if (updated.coinsEarnedThisAction > 0) {
      showToast(`+${updated.coinsEarnedThisAction} Xu`, 'success')
      void Promise.all([economyStore.loadSummary(), authStore.refreshProfile()])
    }
    if (updated.status === 'WON' || updated.status === 'LOST') {
      stopPolling()
      void Promise.all([economyStore.loadSummary(), authStore.refreshProfile()])
    }
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không thể di chuyển tới ô này.', 'error')
  } finally {
    actionBusy.value = false
  }
}

async function triggerBossCombat(cell: DungeonCell) {
  if (!session.value || actionBusy.value) return
  actionBusy.value = true
  clearCombatTimers()
  try {
    const res = await dungeonApi.startBossChallenge(session.value.id, cell.row, cell.col)
    session.value = res.session
    activeBossCombat.value = res
    selectedOption.value = null
    selectedTokenIndices.value = []
    blindChars.value = []
    blindCharIndex.value = 0

    const limit = res.challenge.timeLimitSeconds || 15
    challengeTotalTime.value = limit
    challengeTimeLeft.value = limit

    if (res.challenge.type === 'BLIND_WRITE' && res.challenge.targetChar) {
      blindChars.value = Array.from(res.challenge.targetChar)
      await nextTick()
      if (blindChars.value[0]) {
        mountBlindWriter(blindChars.value[0])
      }
    }

    const startMs = Date.now()
    const totalMs = limit * 1000
    countdownTimer = window.setInterval(() => {
      const elapsed = Date.now() - startMs
      const left = Math.max(0, (totalMs - elapsed) / 1000)
      challengeTimeLeft.value = Number(left.toFixed(1))
      if (left <= 0) {
        void finishBossCombat(false)
      }
    }, 100)
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không thể khiêu chiến Boss.', 'error')
  } finally {
    actionBusy.value = false
  }
}

function mountBlindWriter(char: string) {
  if (writerContainer.value) {
    writerContainer.value.innerHTML = ''
  }
  if (!writerContainer.value) return
  const writer = HanziWriter.create(writerContainer.value, char, {
    width: 210,
    height: 210,
    padding: 12,
    showOutline: false,
    showCharacter: false,
    showHintAfterMisses: 2,
    highlightOnComplete: true,
    strokeColor: '#1E1612',
    drawingColor: '#C8431D',
    highlightColor: '#D99B07',
    outlineColor: '#EADFD0',
  })
  writer.quiz({
    onComplete: () => {
      if (!activeBossCombat.value) return
      if (blindCharIndex.value + 1 < blindChars.value.length) {
        blindCharIndex.value += 1
        const nextChar = blindChars.value[blindCharIndex.value]
        blindAdvanceTimer = window.setTimeout(() => {
          blindAdvanceTimer = null
          if (activeBossCombat.value && nextChar) {
            mountBlindWriter(nextChar)
          }
        }, 420)
      } else {
        void finishBossCombat(true)
      }
    },
  })
}

function handleOptionPick(option: string) {
  if (!bossChallenge.value || selectedOption.value) return
  selectedOption.value = option
  const ok = option.trim() === bossChallenge.value.correctAnswer.trim()
  window.setTimeout(() => {
    void finishBossCombat(ok)
  }, 420)
}

function toggleReorderToken(idx: number) {
  if (!bossChallenge.value?.reorderTokens) return
  const pos = selectedTokenIndices.value.indexOf(idx)
  if (pos >= 0) {
    selectedTokenIndices.value.splice(pos, 1)
  } else {
    selectedTokenIndices.value.push(idx)
  }
}

function submitReorderAnswer() {
  if (!bossChallenge.value) return
  const norm = (s: string) => s.replace(/[\s。？！，,.!?]/g, '')
  const ok = norm(assembledReorderText.value) === norm(bossChallenge.value.correctAnswer)
  void finishBossCombat(ok)
}

async function finishBossCombat(success: boolean) {
  if (!session.value || !activeBossCombat.value) return
  const currentChallengeId = activeBossCombat.value.challenge.challengeId
  clearCombatTimers()
  activeBossCombat.value = null
  actionBusy.value = true
  try {
    const prev = session.value
    const updated = await dungeonApi.resolveBossChallenge(
      session.value.id,
      currentChallengeId,
      success,
    )
    triggerPoofs(prev, updated)
    session.value = updated
    if (updated.lastEventMessage) {
      showToast(updated.lastEventMessage, success ? 'success' : 'error')
    }
    if (updated.coinsEarnedThisAction > 0) {
      void economyStore.loadSummary()
    }
    if (updated.status === 'WON' || updated.status === 'LOST') {
      stopPolling()
    }
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Lỗi đánh Boss.', 'error')
  } finally {
    actionBusy.value = false
  }
}

function copyRoomCode(code: string) {
  navigator.clipboard?.writeText(code)
  showToast(`Đã sao chép mã phòng ${code}`, 'success')
}

function isHostHere(r: number, c: number): boolean {
  return Boolean(session.value && session.value.host.row === r && session.value.host.col === c)
}

function isGuestHere(r: number, c: number): boolean {
  return Boolean(
    session.value?.guest && session.value.guest.row === r && session.value.guest.col === c,
  )
}

watch(
  () => route.query.inviteFriendId,
  (val) => {
    if (val && !session.value) {
      selectedHsk.value = 'HSK1'
      popupStep.value = 'COOP'
      modePopupOpen.value = true
    }
  },
  { immediate: true },
)
</script>

<template>
  <div class="mx-auto max-w-6xl px-3 py-5 sm:px-6 space-y-5">
    <!-- Toast -->
    <Transition name="holyy-fade">
      <div
        v-if="toastMessage"
        class="fixed bottom-5 right-5 z-50 rounded-2xl px-4 py-3 text-xs font-extrabold text-white shadow-xl max-w-xs"
        :class="toastType === 'success' ? 'bg-emerald-600' : 'bg-rose-600'"
      >
        {{ toastMessage }}
      </div>
    </Transition>

    <!-- ILLUSTRATED LEVEL SELECTOR (Zero extra tags, clean storybook cards) -->
    <template v-if="!session">
      <div class="holyy-card p-5 sm:p-8 space-y-6">
        <div class="flex items-center gap-3.5">
          <div class="flex h-12 w-12 items-center justify-center rounded-2xl bg-gradient-to-br from-[#2E9E68] to-[#147451] text-2xl text-white shadow-md">
            🧭
          </div>
          <h1 class="text-xl sm:text-2xl font-black text-[#1E1612] dark:text-[#FFF8EC]">
            Thám hiểm cùng Holyy
          </h1>
        </div>

        <div class="grid grid-cols-1 md:grid-cols-3 gap-5">
          <button
            v-for="card in HSK_CARDS"
            :key="card.level"
            type="button"
            @click="openLevelPopup(card.level)"
            class="group overflow-hidden rounded-[26px] border-2 border-[#E6CDA6] dark:border-stone-700 text-left shadow-xl hover:-translate-y-1.5 hover:border-amber-400 transition-all duration-300 cursor-pointer flex flex-col"
            :style="{ background: card.footerGradient }"
          >
            <div class="relative aspect-[4/3] w-full overflow-hidden bg-stone-900">
              <img
                :src="card.image"
                :alt="card.title"
                class="h-full w-full object-cover transition-transform duration-500 group-hover:scale-105 select-none"
              />
              <div
                class="pointer-events-none absolute inset-x-0 bottom-0 h-8"
                style="background: linear-gradient(180deg, transparent 0%, rgba(0, 0, 0, 0.25) 100%)"
              />
            </div>

            <div class="flex-1 w-full p-4 sm:p-5 flex flex-col justify-between gap-3.5">
              <div class="text-base sm:text-lg font-black tracking-tight text-white drop-shadow-xs">
                {{ card.title }}
              </div>
              <div
                class="w-full rounded-xl py-2.5 px-4 text-center text-sm font-black tracking-wide transition-transform group-hover:brightness-110"
                :class="card.ctaClass"
              >
                {{ card.ctaLabel }}
              </div>
            </div>
          </button>
        </div>
      </div>

      <!-- POPUP: Chơi đơn / Chơi với bạn (Tạo phòng / Tìm phòng) -->
      <Teleport to="body">
        <div
          v-if="modePopupOpen"
          class="fixed inset-0 z-50 flex items-center justify-center bg-[#1C140E]/55 backdrop-blur-sm p-4"
          @click.self="modePopupOpen = false"
        >
          <div class="w-full max-w-md rounded-3xl border-2 border-[#E6CDA6] bg-[#FFFDF8] dark:bg-stone-900 dark:border-stone-700 p-5 sm:p-6 shadow-2xl space-y-5">
            <div class="flex items-center justify-between">
              <div class="text-base font-black text-[#1E1612] dark:text-stone-100">
                {{ currentTheme.title }}
              </div>
              <button
                type="button"
                @click="modePopupOpen = false"
                class="rounded-full bg-[#EFE4D4] dark:bg-stone-800 p-1.5 text-stone-600 dark:text-stone-300 hover:brightness-95 cursor-pointer"
              >
                <X class="h-4 w-4" />
              </button>
            </div>

            <!-- STEP 1: Chơi đơn / Chơi với bạn -->
            <div v-if="popupStep === 'MODE'" class="grid grid-cols-1 gap-3">
              <button
                type="button"
                :disabled="actionBusy"
                @click="startSolo"
                class="flex items-center justify-center gap-2.5 rounded-2xl bg-gradient-to-r from-[#2E9E68] to-[#147451] py-4 px-5 text-base font-black text-white shadow-lg hover:brightness-105 transition cursor-pointer"
              >
                <UserIcon class="h-5 w-5" /> Chơi đơn
              </button>

              <button
                type="button"
                @click="openCoopStep"
                class="flex items-center justify-center gap-2.5 rounded-2xl bg-gradient-to-r from-[#F59E0B] to-[#EA580C] py-4 px-5 text-base font-black text-white shadow-lg hover:brightness-105 transition cursor-pointer"
              >
                <Users class="h-5 w-5" /> Chơi với bạn
              </button>
            </div>

            <!-- STEP 2: Tạo phòng / Tìm phòng -->
            <div v-else class="space-y-4">
              <div class="grid grid-cols-2 gap-2 rounded-2xl bg-[#F3E7D4] dark:bg-stone-800 p-1">
                <button
                  type="button"
                  @click="coopTab = 'CREATE'"
                  class="flex items-center justify-center gap-1.5 rounded-xl py-2 text-xs font-black transition cursor-pointer"
                  :class="coopTab === 'CREATE' ? 'bg-white dark:bg-stone-900 text-[#1E1612] dark:text-white shadow-xs' : 'text-stone-500'"
                >
                  <PlusCircle class="h-3.5 w-3.5" /> Tạo phòng
                </button>
                <button
                  type="button"
                  @click="coopTab = 'FIND'"
                  class="flex items-center justify-center gap-1.5 rounded-xl py-2 text-xs font-black transition cursor-pointer"
                  :class="coopTab === 'FIND' ? 'bg-white dark:bg-stone-900 text-[#1E1612] dark:text-white shadow-xs' : 'text-stone-500'"
                >
                  <Search class="h-3.5 w-3.5" /> Tìm phòng
                </button>
              </div>

              <!-- CREATE ROOM TAB: Room Pass + Invite Friend -->
              <div v-if="coopTab === 'CREATE'" class="space-y-3">
                <button
                  type="button"
                  :disabled="actionBusy"
                  @click="createCoopRoom(null)"
                  class="holyy-btn holyy-btn-primary w-full justify-center py-3 text-sm"
                >
                  🔑 Tạo phòng lấy mã
                </button>

                <div v-if="friends.length > 0" class="space-y-2 max-h-52 overflow-y-auto pr-1">
                  <div
                    v-for="fr in friends"
                    :key="fr.userId"
                    class="flex items-center justify-between gap-2 rounded-2xl border border-[#E6D6BE] dark:border-stone-700 bg-white dark:bg-stone-800/70 px-3 py-2"
                  >
                    <div class="flex items-center gap-2.5 min-w-0">
                      <UserAvatar
                        :display-name="fr.displayName"
                        :avatar-url="fr.avatarUrl"
                        :skin-image-url="fr.equippedSkinImageUrl"
                        :skin-rarity="fr.equippedSkinRarity"
                        size="xs"
                      />
                      <span class="truncate text-xs font-extrabold text-stone-800 dark:text-stone-100">
                        {{ fr.displayName }}
                      </span>
                    </div>
                    <button
                      type="button"
                      :disabled="actionBusy"
                      @click="createCoopRoom(fr.userId)"
                      class="rounded-xl bg-[#2E9E68] px-3 py-1.5 text-[11px] font-black text-white hover:brightness-110 cursor-pointer shrink-0"
                    >
                      Mời
                    </button>
                  </div>
                </div>
                <div v-else class="text-center text-xs font-bold text-stone-500 py-2">
                  Chưa có bạn bè. Kết bạn ở mục Bạn bè để mời!
                </div>
              </div>

              <!-- FIND ROOM TAB: Invites + Enter Pass -->
              <div v-else class="space-y-3">
                <form
                  class="flex gap-2"
                  @submit.prevent="handleJoinRoom({ roomCode: joinRoomCode })"
                >
                  <input
                    v-model="joinRoomCode"
                    type="text"
                    maxlength="10"
                    placeholder="Nhập mã phòng (pass)..."
                    class="flex-1 rounded-xl border border-[#DECBB3] dark:border-stone-700 bg-white dark:bg-stone-800 px-3 py-2.5 text-xs font-black uppercase outline-none focus:border-amber-500"
                  />
                  <button
                    type="submit"
                    :disabled="!joinRoomCode.trim() || actionBusy"
                    class="rounded-xl bg-amber-500 px-4 py-2 text-xs font-black text-white hover:bg-amber-600 disabled:opacity-40 cursor-pointer"
                  >
                    <DoorOpen class="inline h-3.5 w-3.5 -mt-0.5 mr-1" /> Vào
                  </button>
                </form>

                <div
                  v-if="lobby && lobby.incomingCoopRooms.length > 0"
                  class="space-y-2 max-h-48 overflow-y-auto pr-1"
                >
                  <div
                    v-for="room in lobby.incomingCoopRooms"
                    :key="room.id"
                    class="flex items-center justify-between gap-2 rounded-2xl border border-amber-300/70 bg-amber-50/70 dark:bg-stone-800 px-3 py-2.5"
                  >
                    <div class="min-w-0">
                      <div class="truncate text-xs font-black text-stone-900 dark:text-stone-100">
                        {{ room.hostName }} · {{ room.hskLevel }}
                      </div>
                      <div class="text-[11px] font-bold text-amber-800 dark:text-amber-300">
                        Mã: {{ room.roomCode }}
                      </div>
                    </div>
                    <button
                      type="button"
                      :disabled="actionBusy"
                      @click="handleJoinRoom({ sessionId: room.id })"
                      class="rounded-xl bg-[#2E9E68] px-3 py-1.5 text-xs font-black text-white hover:brightness-110 cursor-pointer shrink-0"
                    >
                      Vào
                    </button>
                  </div>
                </div>
                <div v-else class="text-center text-xs text-stone-400 py-2">
                  Chưa có lời mời phòng nào
                </div>
              </div>

              <button
                type="button"
                @click="popupStep = 'MODE'"
                class="text-xs font-bold text-stone-500 hover:text-stone-800 dark:hover:text-stone-200 cursor-pointer"
              >
                ← Chọn lại chế độ
              </button>
            </div>
          </div>
        </div>
      </Teleport>
    </template>

    <!-- RPG DUNGEON GAMEPLAY -->
    <template v-else>
      <!-- Waiting Overlay for Co-op Host -->
      <div
        v-if="session.status === 'WAITING'"
        class="holyy-card p-8 text-center space-y-4 max-w-md mx-auto"
      >
        <div class="text-4xl">🔑</div>
        <div class="text-lg font-black text-stone-900 dark:text-stone-100">
          Mã phòng: <span class="text-amber-600 tracking-widest">{{ session.roomCode }}</span>
        </div>
        <div class="flex justify-center gap-2">
          <button
            type="button"
            @click="copyRoomCode(session.roomCode)"
            class="holyy-btn holyy-btn-gold text-xs py-2 px-4"
          >
            <Copy class="h-3.5 w-3.5" /> Sao chép mã
          </button>
          <button
            type="button"
            @click="leaveAndAbandonDungeon"
            class="holyy-btn holyy-btn-ghost text-xs py-2 px-4"
          >
            <LogOut class="h-3.5 w-3.5" /> Thoát
          </button>
        </div>
      </div>

      <!-- Portrait Dungelot: Shattered Lands Castle Courtyard -->
      <div v-else class="mx-auto space-y-4" :class="session.mode === 'COOP' ? 'max-w-[540px]' : 'max-w-[440px]'">
        <div
          class="relative overflow-hidden rounded-[30px] border-[5px] border-[#0E1117] bg-[#1C212C] shadow-[0_26px_70px_rgba(0,0,0,0.62)]"
        >
          <!-- Top Carved Dark Stone HUD Bar (Dungelot style) -->
          <div class="relative z-20 flex items-center justify-between bg-gradient-to-b from-[#363E4D] via-[#272D38] to-[#1D222B] border-b-[4px] border-[#0B0E14] px-3.5 py-2.5 text-white">
            <div class="flex items-center gap-2 min-w-0">
              <span class="inline-flex items-center gap-1 rounded-full bg-black/40 border border-amber-400/35 px-2.5 py-1 text-xs font-black text-amber-300 shadow-inner">
                🪙 {{ economyStore.coins.toLocaleString('vi-VN') }}
              </span>
              <button
                v-if="session.mode === 'COOP'"
                type="button"
                @click="copyRoomCode(session.roomCode)"
                class="inline-flex items-center gap-1 rounded-full bg-white/10 hover:bg-white/20 px-2 py-1 text-[10px] font-black text-slate-200 cursor-pointer"
                title="Sao chép mã phòng"
              >
                {{ session.roomCode }} <Copy class="h-3 w-3" />
              </button>
            </div>

            <!-- Overlapping Circular Holyy Medallion -->
            <div class="pointer-events-none absolute left-1/2 -bottom-4 -translate-x-1/2 z-30 flex h-12 w-12 items-center justify-center rounded-full border-[3px] border-[#D99B26] bg-gradient-to-b from-[#453224] to-[#231912] shadow-[0_4px_12px_rgba(0,0,0,0.75)]">
              <FoxLogo :size="30" />
            </div>

            <div class="flex items-center gap-2">
              <span class="text-xs font-black tracking-wider text-slate-200 uppercase">
                {{ session.hskLevel }}
              </span>
              <button
                type="button"
                @click="leaveAndAbandonDungeon"
                class="rounded-xl bg-rose-600/85 hover:bg-rose-600 px-2.5 py-1 text-[11px] font-black text-white shadow cursor-pointer"
                title="Thoát trận"
              >
                <LogOut class="h-3.5 w-3.5" />
              </button>
            </div>
          </div>

          <!-- Top Cobblestone Castle Brick Wall -->
          <div class="relative pt-5 pb-3 px-2.5 sm:px-3.5" :style="{ background: currentTheme.wallGradient }">
            <!-- Decorative Stone Wall Bricks Top & Side Sconces -->
            <div
              class="pointer-events-none absolute inset-x-0 top-0 h-5 opacity-45"
              style="background-image: repeating-linear-gradient(90deg, rgba(10,14,22,0.55) 0 2px, transparent 2px 36px), repeating-linear-gradient(180deg, rgba(255,255,255,0.08) 0 1px, transparent 1px 10px)"
            />
            <span class="pointer-events-none absolute top-2.5 left-2.5 text-sm drop-shadow-[0_0_8px_rgba(251,146,60,0.9)] animate-pulse">🔥</span>
            <span class="pointer-events-none absolute top-2.5 right-2.5 text-sm drop-shadow-[0_0_8px_rgba(251,146,60,0.9)] animate-pulse">🔥</span>

            <!-- Sunken Carved Stone Courtyard Grid (Portrait 6x12 or 8x16) -->
            <div class="rounded-2xl border-[4px] border-[#0E1117] bg-[#0B0E14]/90 p-1.5 sm:p-2 shadow-[inset_0_8px_24px_rgba(0,0,0,0.85)]">
              <div
                class="grid gap-1 sm:gap-1.5 w-full"
                :style="{ gridTemplateColumns: `repeat(${session.colsCount}, minmax(0, 1fr))` }"
              >
                <template v-for="(rowArr, rIdx) in session.grid" :key="`row-${rIdx}`">
                  <button
                    v-for="cell in rowArr"
                    :key="`c-${cell.row}-${cell.col}`"
                    type="button"
                    :disabled="!canInteractCell(cell) || actionBusy"
                    @click="handleCellClick(cell)"
                    class="relative aspect-square rounded-[9px] sm:rounded-[11px] border-2 flex items-center justify-center transition-all duration-150 select-none overflow-hidden"
                    :class="[
                      !cell.revealed
                        ? `${currentTheme.hiddenTile} border-t-[3px] border-b-[5px] shadow-[0_3px_6px_rgba(0,0,0,0.5)]`
                        : cell.type === 'ROCK'
                          ? `${currentTheme.litTile} cursor-not-allowed`
                          : currentTheme.litTile,
                      canInteractCell(cell)
                        ? 'ring-2 ring-[#FACC15] shadow-[0_0_12px_rgba(250,204,21,0.5)] hover:scale-[1.05] z-10 cursor-pointer'
                        : 'cursor-default',
                    ]"
                  >
                    <!-- Subtle Stone Crack SVG Texture on Unrevealed Tiles -->
                    <svg
                      v-if="!cell.revealed"
                      viewBox="0 0 40 40"
                      class="pointer-events-none absolute inset-0 h-full w-full opacity-25"
                      fill="none"
                    >
                      <path d="M5 10 L14 14 L18 22 M30 7 L24 15 L29 24 M9 32 L17 28" stroke="#090D16" stroke-width="1.3" stroke-linecap="round" />
                    </svg>

                    <!-- Reveal Smoke Puff -->
                    <span
                      v-if="poofKeys.has(`${cell.row}-${cell.col}`)"
                      class="pointer-events-none absolute inset-0 z-30 flex items-center justify-center text-lg sm:text-xl animate-ping opacity-85"
                    >
                      ☁️
                    </span>

                    <!-- Hero Avatar Token -->
                    <div
                      v-if="isHostHere(cell.row, cell.col) || isGuestHere(cell.row, cell.col)"
                      class="relative z-20 flex items-center justify-center rounded-lg bg-amber-400/25 p-0.5 ring-1 ring-amber-300/60"
                    >
                      <UserAvatar
                        v-if="isHostHere(cell.row, cell.col)"
                        :display-name="session.host.displayName"
                        :avatar-url="session.host.avatarUrl"
                        :skin-image-url="session.host.equippedSkinImageUrl"
                        :skin-rarity="session.host.equippedSkinRarity"
                        size="xs"
                      />
                      <UserAvatar
                        v-if="isGuestHere(cell.row, cell.col) && session.guest"
                        :display-name="session.guest.displayName"
                        :avatar-url="session.guest.avatarUrl"
                        :skin-image-url="session.guest.equippedSkinImageUrl"
                        :skin-rarity="session.guest.equippedSkinRarity"
                        size="xs"
                      />
                    </div>

                    <!-- Unrevealed Fog Pulse Dot -->
                    <template v-else-if="!cell.revealed">
                      <span
                        v-if="canInteractCell(cell)"
                        class="h-2 w-2 rounded-full bg-amber-300/80 animate-pulse shadow-[0_0_6px_#FDE047]"
                      />
                    </template>

                    <!-- Revealed RPG Tile Sprite -->
                    <DungeonTileSprite
                      v-else
                      :type="cell.type"
                      :hsk-level="session.hskLevel"
                      :cleared="cell.cleared"
                      :boss-hp="cell.bossHp"
                      :boss-max-hp="cell.bossMaxHp"
                    />
                  </button>
                </template>
              </div>
            </div>
          </div>

          <!-- Dungelot Bottom Carved Parapet / Hero Alcove -->
          <div class="relative border-t-[4px] border-[#0B0E14] bg-gradient-to-b from-[#2A303D] via-[#1C2029] to-[#13161D] px-4 pt-3 pb-3.5 text-white">
            <div class="flex items-end justify-between gap-2">
              <!-- Left: Illustrated Leather Adventurer Backpack -->
              <RouterLink
                to="/bag"
                class="group flex flex-col items-center gap-0.5 rounded-2xl bg-black/30 border border-white/10 p-2 hover:border-amber-400/60 transition"
                title="Mở Túi đồ"
              >
                <svg viewBox="0 0 44 44" class="h-10 w-10 drop-shadow-[0_3px_4px_rgba(0,0,0,0.7)] group-hover:scale-105 transition-transform">
                  <rect x="8" y="12" width="28" height="24" rx="6" fill="#9A5424" stroke="#0F172A" stroke-width="2.4" />
                  <path d="M8 17 C8 10 36 10 36 17 L34 24 H10 Z" fill="#B86B32" stroke="#0F172A" stroke-width="2.2" />
                  <rect x="19" y="21" width="6" height="7" rx="1.5" fill="#FACC15" stroke="#0F172A" stroke-width="1.6" />
                  <rect x="14" y="29" width="16" height="5" rx="2" fill="#7C3F18" stroke="#0F172A" stroke-width="1.6" />
                </svg>
              </RouterLink>

              <!-- Center: Hero Pedestal + Hearts & Mana Stat Strip -->
              <div class="flex flex-col items-center gap-1.5 flex-1 min-w-0">
                <div class="relative -mt-7 rounded-full border-[3px] border-[#0F172A] bg-[#1E2430] p-1 shadow-[0_6px_16px_rgba(0,0,0,0.8)]">
                  <UserAvatar
                    v-if="mePlayer"
                    :display-name="mePlayer.displayName"
                    :avatar-url="mePlayer.avatarUrl"
                    :skin-image-url="mePlayer.equippedSkinImageUrl"
                    :skin-rarity="mePlayer.equippedSkinRarity"
                    size="md"
                  />
                </div>

                <!-- Dungelot Gold Frame Progress / Hearts Strip -->
                <div class="flex flex-wrap items-center justify-center gap-2 rounded-full border border-[#5B452D] bg-[#10141B] px-3 py-1 shadow-inner">
                  <div class="inline-flex items-center gap-0.5">
                    <Heart
                      v-for="h in session.maxHearts"
                      :key="h"
                      class="h-4 w-4"
                      :class="h <= session.hearts ? 'fill-rose-500 text-rose-400 drop-shadow-[0_0_4px_rgba(244,63,94,0.7)]' : 'text-stone-700'"
                    />
                  </div>
                  <template v-if="session.mode === 'COOP'">
                    <span class="text-[11px] font-black text-amber-300 flex items-center gap-0.5">
                      <Zap class="h-3 w-3 fill-amber-400" /> {{ mePlayer?.energy ?? 0 }}
                    </span>
                  </template>
                </div>
              </div>

              <!-- Right: Illustrated Red Spellbook Tome (toggles Event Log) -->
              <button
                type="button"
                @click="showEventBook = !showEventBook"
                class="group flex flex-col items-center gap-0.5 rounded-2xl bg-black/30 border p-2 transition cursor-pointer"
                :class="showEventBook ? 'border-amber-400 bg-amber-950/40' : 'border-white/10 hover:border-amber-400/60'"
                title="Nhật ký thám hiểm"
              >
                <svg viewBox="0 0 44 44" class="h-10 w-10 drop-shadow-[0_3px_4px_rgba(0,0,0,0.7)] group-hover:scale-105 transition-transform">
                  <path d="M10 10 L32 6 L37 32 L15 37 Z" fill="#B91C1C" stroke="#0F172A" stroke-width="2.4" stroke-linejoin="round" />
                  <path d="M10 10 L15 37 L12 39 L7 12 Z" fill="#7F1D1D" stroke="#0F172A" stroke-width="2" />
                  <polygon points="23,14 25,19 30,20 26,23 27,28 23,25 19,28 20,23 16,20 21,19" fill="#FACC15" stroke="#78350F" stroke-width="1" />
                </svg>
              </button>
            </div>
          </div>
        </div>

        <!-- Co-op Partner Status Strip (when Co-op) -->
        <div
          v-if="session.mode === 'COOP'"
          class="flex flex-wrap items-center justify-between gap-2 rounded-2xl border border-stone-200 dark:border-stone-700 bg-white/85 dark:bg-stone-900/80 px-4 py-2 text-xs font-black"
        >
          <span class="text-amber-700 dark:text-amber-300">⚡ {{ session.host.displayName }}: {{ session.host.energy }}</span>
          <span v-if="session.guest" class="text-cyan-700 dark:text-cyan-300">⚡ {{ session.guest.displayName }}: {{ session.guest.energy }}</span>
        </div>

        <!-- WON / LOST Banner -->
        <div
          v-if="session.status === 'WON'"
          class="rounded-3xl border-2 border-amber-400 bg-gradient-to-br from-amber-50 to-orange-100 dark:from-amber-950/60 dark:to-stone-900 p-5 shadow-xl space-y-3"
        >
          <div class="flex items-center gap-2 text-lg font-black text-amber-900 dark:text-amber-200">
            <Sparkles class="h-5 w-5 text-amber-500" /> Mở Rương Kho Báu Thành Công!
          </div>
          <div class="flex flex-wrap gap-2 text-xs font-black">
            <span class="rounded-full bg-violet-600 px-3 py-1 text-white">
              🔑 +{{ session.myFinalReward?.keysEarned ?? 1 }} Chìa
            </span>
            <span class="rounded-full bg-amber-500 px-3 py-1 text-white">
              🪙 +{{ session.myFinalReward?.coinsEarned ?? 0 }} Xu
            </span>
            <span
              v-if="(session.myFinalReward?.premiumBaitEarned ?? 0) > 0"
              class="rounded-full bg-rose-600 px-3 py-1 text-white animate-pulse"
            >
              🌟 +1 Mồi Câu Xịn!
            </span>
          </div>
          <div class="flex flex-wrap gap-2 pt-1">
            <RouterLink
              to="/arcade"
              class="rounded-xl bg-amber-600 px-4 py-2 text-xs font-black text-white hover:bg-amber-700"
            >
              🔑 Quay Skin ngay!
            </RouterLink>
            <button
              type="button"
              @click="leaveAndAbandonDungeon"
              class="rounded-xl bg-stone-800 px-4 py-2 text-xs font-black text-white cursor-pointer"
            >
              Chơi màn khác
            </button>
          </div>
        </div>

        <div
          v-else-if="session.status === 'LOST'"
          class="rounded-3xl border-2 border-rose-400 bg-rose-50 dark:bg-rose-950/40 p-5 shadow-xl space-y-3"
        >
          <div class="text-lg font-black text-rose-800 dark:text-rose-200">
            💔 Hết 3 trái tim rồi!
          </div>
          <button
            type="button"
            @click="leaveAndAbandonDungeon"
            class="rounded-xl bg-rose-600 px-4 py-2 text-xs font-black text-white hover:bg-rose-700 cursor-pointer"
          >
            Quay lại chọn cấp độ
          </button>
        </div>

        <!-- Expandable Chronicle Event Log when Spellbook is tapped -->
        <Transition name="holyy-fade">
          <div v-if="showEventBook" class="holyy-card p-4 space-y-2">
            <div class="flex items-center justify-between text-xs font-black uppercase tracking-wider text-stone-500">
              <span class="flex items-center gap-1.5">
                <Swords class="h-3.5 w-3.5 text-amber-600" /> Nhật ký thám hiểm
              </span>
              <button type="button" @click="showEventBook = false" class="text-stone-400 hover:text-stone-700 cursor-pointer">
                <X class="h-3.5 w-3.5" />
              </button>
            </div>
            <ul class="space-y-1 text-xs text-stone-700 dark:text-stone-300 max-h-32 overflow-y-auto">
              <li v-for="(log, idx) in session.eventLog" :key="idx" class="border-b border-stone-100 dark:border-stone-800 pb-1">
                {{ log }}
              </li>
            </ul>
          </div>
        </Transition>
      </div>

      <!-- BOSS COMBAT CHALLENGE MODAL -->
      <Teleport to="body">
        <div
          v-if="activeBossCombat && bossChallenge"
          class="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/80 backdrop-blur-md p-4"
        >
          <div class="w-full max-w-lg rounded-3xl border-2 border-amber-400/70 bg-[#FFFDF8] dark:bg-stone-900 p-5 sm:p-6 shadow-2xl space-y-4">
            <div class="flex items-center justify-between gap-2">
              <div class="text-sm font-black text-stone-900 dark:text-stone-100">
                {{ activeBossCombat.isFinalBoss ? '👑 BOSS CUỐI CANH RƯƠNG' : '⚔️ MINIBOSS' }}
                <span class="ml-2 text-xs font-black text-rose-600 dark:text-rose-300">
                  (HP {{ activeBossCombat.bossHp }}/{{ activeBossCombat.bossMaxHp }})
                </span>
              </div>

              <span class="rounded-full bg-amber-100 dark:bg-amber-950/60 px-3 py-1 text-xs font-black text-amber-800 dark:text-amber-200">
                ⏱️ {{ challengeTimeLeft }}s
              </span>
            </div>

            <div class="h-2 w-full overflow-hidden rounded-full bg-stone-200 dark:bg-stone-800">
              <div
                class="h-full bg-gradient-to-r from-rose-500 via-amber-500 to-emerald-500 transition-all duration-100"
                :style="{ width: `${challengeProgressPct}%` }"
              />
            </div>

            <div class="rounded-2xl bg-amber-50/70 dark:bg-stone-800/80 border border-amber-200/70 dark:border-stone-700 p-4 space-y-2">
              <p class="text-xs font-extrabold text-stone-600 dark:text-stone-300">
                {{ bossChallenge.promptVi }}
              </p>
              <div v-if="bossChallenge.promptZh" class="flex items-center justify-between gap-2">
                <div class="text-2xl sm:text-3xl font-black text-stone-900 dark:text-white tracking-wide">
                  {{ bossChallenge.promptZh }}
                </div>
                <button
                  type="button"
                  @click="playFresh('dungeon-boss', bossChallenge.promptZh || '')"
                  class="rounded-xl bg-amber-500/20 p-2 text-amber-700 dark:text-amber-300 hover:bg-amber-500/30 cursor-pointer"
                >
                  <Volume2 class="h-4 w-4" />
                </button>
              </div>
              <p v-if="bossChallenge.hintPinyin" class="text-xs font-bold text-amber-700 dark:text-amber-300">
                Pinyin: {{ bossChallenge.hintPinyin }}
              </p>
            </div>

            <div
              v-if="bossChallenge.options && bossChallenge.options.length > 0"
              class="grid grid-cols-1 sm:grid-cols-2 gap-2.5"
            >
              <button
                v-for="opt in bossChallenge.options"
                :key="opt"
                type="button"
                :disabled="selectedOption !== null"
                @click="handleOptionPick(opt)"
                class="rounded-2xl border-2 px-4 py-3 text-sm font-black text-left transition cursor-pointer"
                :class="
                  selectedOption === opt
                    ? opt.trim() === bossChallenge.correctAnswer.trim()
                      ? 'border-emerald-500 bg-emerald-100 text-emerald-900'
                      : 'border-rose-500 bg-rose-100 text-rose-900'
                    : 'border-stone-200 dark:border-stone-700 hover:border-amber-400 bg-white dark:bg-stone-800'
                "
              >
                {{ opt }}
              </button>
            </div>

            <div v-else-if="bossChallenge.type === 'REORDER' && bossChallenge.reorderTokens" class="space-y-3">
              <div class="min-h-12 rounded-2xl border-2 border-dashed border-amber-300 dark:border-amber-700 bg-white dark:bg-stone-800 px-3 py-2 text-base font-black flex items-center justify-center">
                {{ assembledReorderText || 'Chọn các mảnh từ theo đúng thứ tự...' }}
              </div>
              <div class="flex flex-wrap gap-2 justify-center">
                <button
                  v-for="(tok, tIdx) in bossChallenge.reorderTokens"
                  :key="`${tok}-${tIdx}`"
                  type="button"
                  @click="toggleReorderToken(tIdx)"
                  class="rounded-xl border px-3 py-1.5 text-sm font-black cursor-pointer transition"
                  :class="
                    selectedTokenIndices.includes(tIdx)
                      ? 'border-amber-500 bg-amber-500 text-white'
                      : 'border-stone-300 dark:border-stone-700 bg-white dark:bg-stone-800'
                  "
                >
                  {{ tok }}
                </button>
              </div>
              <button
                type="button"
                @click="submitReorderAnswer"
                class="w-full rounded-2xl bg-gradient-to-r from-emerald-600 to-teal-600 py-2.5 text-sm font-black text-white shadow cursor-pointer"
              >
                ⚔️ Tấn công Boss!
              </button>
            </div>

            <div v-else-if="bossChallenge.type === 'BLIND_WRITE'" class="flex flex-col items-center gap-2">
              <div
                v-if="blindChars.length > 1"
                class="text-xs font-extrabold text-amber-700 dark:text-amber-300"
              >
                Chữ {{ blindCharIndex + 1 }} / {{ blindChars.length }}
              </div>
              <div
                ref="writerContainer"
                class="rounded-2xl border-2 border-amber-300 bg-[#FFFDF7] shadow-inner"
              />
              <button
                type="button"
                @click="finishBossCombat(false)"
                class="text-xs font-bold text-stone-400 hover:text-rose-500 cursor-pointer"
              >
                Bỏ qua (-1 ❤️)
              </button>
            </div>
          </div>
        </div>
      </Teleport>
    </template>
  </div>
</template>
