import { acceptHMRUpdate, defineStore } from 'pinia'
import { ref } from 'vue'

export const useProfileModalStore = defineStore('profileModal', () => {
  const isOpen = ref(false)
  const targetUserId = ref<number | null>(null)
  const activeTab = ref<'aquarium' | 'skins'>('aquarium')

  function openOwnProfile(tab: 'aquarium' | 'skins' = 'aquarium') {
    targetUserId.value = null
    activeTab.value = tab
    isOpen.value = true
  }

  function openPublicProfile(userId: number) {
    targetUserId.value = userId
    activeTab.value = 'aquarium'
    isOpen.value = true
  }

  function close() {
    isOpen.value = false
  }

  return {
    isOpen,
    targetUserId,
    activeTab,
    openOwnProfile,
    openPublicProfile,
    close,
  }
})

if (import.meta.hot) {
  import.meta.hot.accept(acceptHMRUpdate(useProfileModalStore, import.meta.hot))
}
