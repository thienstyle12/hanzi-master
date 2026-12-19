<script setup lang="ts">
import { onMounted, ref } from 'vue'
import {
  Check,
  Search,
  UserCheck,
  UserCircle2,
  UserMinus,
  UserPlus,
  Users,
  X,
} from 'lucide-vue-next'
import UserAvatar from '../components/UserAvatar.vue'
import {
  socialApi,
  type FriendsOverviewResponse,
  type UserSearchResult,
} from '../api/social'
import { useProfileModalStore } from '../stores/profileModal'

const profileModal = useProfileModalStore()

const friendsOverview = ref<FriendsOverviewResponse | null>(null)
const loading = ref(true)
const searchQuery = ref('')
const searchResults = ref<UserSearchResult[]>([])
const searching = ref(false)
const toastMessage = ref<string | null>(null)
const toastType = ref<'success' | 'error'>('success')

function showToast(msg: string, type: 'success' | 'error' = 'success') {
  toastMessage.value = msg
  toastType.value = type
  window.setTimeout(() => {
    if (toastMessage.value === msg) toastMessage.value = null
  }, 3500)
}

async function loadFriends() {
  loading.value = true
  try {
    friendsOverview.value = await socialApi.getFriends()
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không tải được danh sách bạn bè.', 'error')
  } finally {
    loading.value = false
  }
}

onMounted(loadFriends)

async function handleSearchUsers() {
  const q = searchQuery.value.trim()
  if (q.length < 2) {
    searchResults.value = []
    return
  }
  searching.value = true
  try {
    searchResults.value = await socialApi.searchUsers(q)
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Lỗi tìm kiếm người dùng.', 'error')
  } finally {
    searching.value = false
  }
}

async function handleSendFriendRequest(targetUserId: number) {
  try {
    friendsOverview.value = await socialApi.sendFriendRequest(targetUserId)
    await handleSearchUsers()
    showToast('Đã gửi lời mời kết bạn!', 'success')
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không thể gửi lời mời.', 'error')
  }
}

async function handleAcceptFriend(friendshipId: number) {
  try {
    friendsOverview.value = await socialApi.acceptFriendRequest(friendshipId)
    showToast('Hai bạn đã trở thành bạn bè!', 'success')
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không thể chấp nhận lời mời.', 'error')
  }
}

async function handleDeclineOrRemove(friendshipId: number) {
  try {
    friendsOverview.value = await socialApi.removeFriend(friendshipId)
    showToast('Đã cập nhật danh sách bạn bè.', 'success')
  } catch (err: unknown) {
    showToast(err instanceof Error ? err.message : 'Không thể cập nhật.', 'error')
  }
}

function viewFriendProfile(userId: number) {
  profileModal.openPublicProfile(userId)
}
</script>

<template>
  <div class="mx-auto max-w-4xl px-4 py-6 sm:px-6 space-y-5">
    <Transition name="holyy-fade">
      <div
        v-if="toastMessage"
        class="fixed bottom-5 right-5 z-50 rounded-2xl px-4 py-3 text-xs font-extrabold text-white shadow-xl"
        :class="toastType === 'success' ? 'bg-emerald-600' : 'bg-rose-600'"
      >
        {{ toastMessage }}
      </div>
    </Transition>

    <div class="holyy-card p-5 sm:p-6 flex items-center gap-3.5">
      <div class="flex h-12 w-12 items-center justify-center rounded-2xl bg-gradient-to-br from-cyan-500 to-blue-600 text-white shadow-md">
        <Users class="h-6 w-6" />
      </div>
      <div>
        <h1 class="text-xl sm:text-2xl font-black text-stone-900 dark:text-stone-100">
          Bạn bè Holyy
        </h1>
        <p class="text-xs text-stone-500">
          Tìm kiếm bạn học, gửi lời mời kết bạn và ghé thăm hồ sơ của nhau.
        </p>
      </div>
    </div>

    <!-- Search Friends -->
    <div class="holyy-card p-5 space-y-3">
      <h2 class="text-sm font-black text-stone-900 dark:text-stone-100 flex items-center gap-2">
        <UserPlus class="h-4 w-4 text-emerald-600" /> Tìm &amp; Kết bạn cùng học HSK
      </h2>
      <form class="flex gap-2" @submit.prevent="handleSearchUsers">
        <input
          v-model="searchQuery"
          type="text"
          placeholder="Nhập tên hiển thị hoặc email (ít nhất 2 ký tự)..."
          class="flex-1 rounded-xl border border-stone-300 dark:border-stone-700 bg-white dark:bg-stone-900 px-3.5 py-2 text-xs sm:text-sm outline-none focus:border-amber-500"
        />
        <button
          type="submit"
          :disabled="searching"
          class="inline-flex items-center gap-1.5 rounded-xl bg-amber-600 px-4 py-2 text-xs font-black text-white hover:bg-amber-700 cursor-pointer"
        >
          <Search class="h-4 w-4" /> Tìm kiếm
        </button>
      </form>

      <div v-if="searchResults.length > 0" class="grid grid-cols-1 sm:grid-cols-2 gap-2.5 pt-2">
        <div
          v-for="u in searchResults"
          :key="u.userId"
          class="flex items-center justify-between gap-2 rounded-2xl border border-stone-200 dark:border-stone-700 bg-stone-50/80 dark:bg-stone-800/60 p-3"
        >
          <div class="flex items-center gap-2.5 min-w-0">
            <UserAvatar
              :display-name="u.displayName"
              :avatar-url="u.avatarUrl"
              :skin-image-url="u.equippedSkinImageUrl"
              :skin-rarity="u.equippedSkinRarity"
              size="sm"
            />
            <div class="min-w-0">
              <div class="truncate text-xs font-black text-stone-900 dark:text-stone-100">{{ u.displayName }}</div>
              <div class="truncate text-[11px] text-stone-500">{{ u.email }}</div>
            </div>
          </div>

          <button
            v-if="u.relationshipStatus === 'NONE'"
            type="button"
            @click="handleSendFriendRequest(u.userId)"
            class="rounded-xl bg-emerald-600 px-3 py-1.5 text-[11px] font-black text-white hover:bg-emerald-700 cursor-pointer shrink-0"
          >
            + Kết bạn
          </button>
          <span
            v-else-if="u.relationshipStatus === 'FRIEND'"
            class="inline-flex items-center gap-1 text-[11px] font-bold text-emerald-700 dark:text-emerald-300 shrink-0"
          >
            <UserCheck class="h-3.5 w-3.5" /> Bạn bè
          </span>
          <span
            v-else-if="u.relationshipStatus === 'PENDING_OUT'"
            class="text-[11px] font-bold text-amber-600 shrink-0"
          >
            Đã gửi lời mời
          </span>
          <button
            v-else-if="u.relationshipStatus === 'PENDING_IN' && u.friendshipId"
            type="button"
            @click="handleAcceptFriend(u.friendshipId)"
            class="rounded-xl bg-cyan-600 px-3 py-1.5 text-[11px] font-black text-white cursor-pointer shrink-0"
          >
            Chấp nhận
          </button>
        </div>
      </div>
    </div>

    <!-- Incoming Friend Requests -->
    <div
      v-if="friendsOverview && friendsOverview.incomingRequests.length > 0"
      class="holyy-card p-5 space-y-3"
    >
      <h3 class="text-sm font-black text-rose-700 dark:text-rose-300">
        📩 Lời mời kết bạn đang chờ ({{ friendsOverview.incomingRequests.length }})
      </h3>
      <div class="grid grid-cols-1 sm:grid-cols-2 gap-3">
        <div
          v-for="req in friendsOverview.incomingRequests"
          :key="req.friendshipId"
          class="flex items-center justify-between gap-2 rounded-2xl border border-rose-200 dark:border-rose-800/50 bg-rose-50/60 dark:bg-rose-950/25 p-3"
        >
          <div class="flex items-center gap-2.5 min-w-0">
            <UserAvatar
              :display-name="req.displayName"
              :avatar-url="req.avatarUrl"
              :skin-image-url="req.equippedSkinImageUrl"
              :skin-rarity="req.equippedSkinRarity"
              size="sm"
            />
            <div class="min-w-0">
              <div class="truncate text-xs font-black">{{ req.displayName }}</div>
              <div class="truncate text-[11px] text-stone-500">{{ req.email }}</div>
            </div>
          </div>
          <div class="flex items-center gap-1.5 shrink-0">
            <button
              type="button"
              @click="handleAcceptFriend(req.friendshipId)"
              class="rounded-xl bg-emerald-600 p-2 text-white hover:bg-emerald-700 cursor-pointer"
              title="Chấp nhận"
            >
              <Check class="h-3.5 w-3.5" />
            </button>
            <button
              type="button"
              @click="handleDeclineOrRemove(req.friendshipId)"
              class="rounded-xl bg-stone-200 dark:bg-stone-700 p-2 text-stone-700 dark:text-stone-200 cursor-pointer"
              title="Từ chối"
            >
              <X class="h-3.5 w-3.5" />
            </button>
          </div>
        </div>
      </div>
    </div>

    <!-- Accepted Friends List -->
    <div class="holyy-card p-5 space-y-3">
      <h3 class="text-sm font-black text-stone-900 dark:text-stone-100">
        👥 Danh sách bạn bè ({{ friendsOverview?.friends.length ?? 0 }})
      </h3>

      <div v-if="loading" class="py-6 text-center text-xs text-stone-400">
        Đang tải danh sách bạn bè...
      </div>

      <div
        v-else-if="!friendsOverview || friendsOverview.friends.length === 0"
        class="rounded-2xl bg-stone-50 dark:bg-stone-800/60 p-6 text-center text-xs text-stone-500"
      >
        Bạn chưa có người bạn nào. Hãy tìm bạn ở ô phía trên để kết bạn nhé!
      </div>

      <div v-else class="grid grid-cols-1 md:grid-cols-2 gap-3">
        <div
          v-for="fr in friendsOverview.friends"
          :key="fr.friendshipId"
          class="flex items-center justify-between gap-3 rounded-2xl border border-stone-200 dark:border-stone-700 bg-white/80 dark:bg-stone-800/60 p-3.5"
        >
          <button
            type="button"
            @click="viewFriendProfile(fr.userId)"
            class="flex items-center gap-3 min-w-0 text-left cursor-pointer group"
          >
            <UserAvatar
              :display-name="fr.displayName"
              :avatar-url="fr.avatarUrl"
              :skin-image-url="fr.equippedSkinImageUrl"
              :skin-rarity="fr.equippedSkinRarity"
              size="md"
            />
            <div class="min-w-0">
              <div class="truncate text-sm font-black text-stone-900 dark:text-stone-100 group-hover:text-cyan-700 dark:group-hover:text-cyan-300 transition">
                {{ fr.displayName }}
              </div>
              <div class="text-[11px] text-stone-500">
                🔥 {{ fr.streakDays }} ngày
              </div>
            </div>
          </button>

          <div class="flex items-center gap-1.5 shrink-0">
            <button
              type="button"
              @click="viewFriendProfile(fr.userId)"
              class="rounded-xl bg-cyan-600/15 text-cyan-700 dark:text-cyan-300 hover:bg-cyan-600/25 p-2 transition cursor-pointer"
              title="Xem hồ sơ bạn bè"
            >
              <UserCircle2 class="h-4 w-4" />
            </button>
            <button
              type="button"
              @click="handleDeclineOrRemove(fr.friendshipId)"
              class="rounded-xl bg-rose-500/10 text-rose-600 hover:bg-rose-500/20 p-2 transition cursor-pointer"
              title="Hủy kết bạn"
            >
              <UserMinus class="h-4 w-4" />
            </button>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
