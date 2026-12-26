<script setup lang="ts">
import { fallbackSkin, skinImage } from '../data/skinImages'
import { computed } from 'vue'
import type { SkinRarity } from '../api/social'

const props = withDefaults(
  defineProps<{
    displayName?: string | null
    avatarUrl?: string | null
    skinImageUrl?: string | null
    skinRarity?: SkinRarity | string | null
    size?: 'xs' | 'sm' | 'md' | 'lg' | 'xl'
  }>(),
  {
    displayName: 'H',
    avatarUrl: null,
    skinImageUrl: null,
    skinRarity: null,
    size: 'sm',
  },
)

const sizeClass = computed(() => {
  switch (props.size) {
    case 'xs':
      return 'h-6 w-6 text-[11px]'
    case 'sm':
      return 'h-8 w-8 text-xs'
    case 'md':
      return 'h-12 w-12 text-base'
    case 'lg':
      return 'h-20 w-20 text-2xl'
    case 'xl':
      return 'h-24 w-24 text-3xl'
    default:
      return 'h-8 w-8 text-xs'
  }
})

const ringStyle = computed(() => {
  if (!props.skinImageUrl) return {}
  switch (props.skinRarity) {
    case 'S':
      return {
        borderColor: '#EF4444',
        boxShadow: '0 0 14px rgba(239, 68, 68, 0.55)',
      }
    case 'A':
      return {
        borderColor: '#A855F7',
        boxShadow: '0 0 12px rgba(168, 85, 247, 0.45)',
      }
    case 'B':
      return {
        borderColor: '#3B82F6',
        boxShadow: '0 0 8px rgba(59, 130, 246, 0.35)',
      }
    case 'C':
      return {
        borderColor: '#22C55E',
      }
    case 'D':
      return {
        borderColor: '#F8FAFC',
      }
    default:
      return {
        borderColor: '#FB923C',
      }
  }
})

const initial = computed(() => (props.displayName || 'H').trim().slice(0, 1).toUpperCase())
const imageSrc = computed(() => props.skinImageUrl ? skinImage(props.skinImageUrl) : props.avatarUrl || '')
</script>

<template>
  <span
    class="relative inline-flex shrink-0 items-center justify-center rounded-full overflow-hidden border-2 bg-violet-600 font-extrabold text-white select-none"
    :class="[sizeClass, skinImageUrl ? 'bg-stone-900' : 'border-white/70']"
    :style="ringStyle"
  >
    <img
      v-if="imageSrc"
      :src="imageSrc"
      :alt="displayName || 'Avatar'"
      referrerpolicy="no-referrer"
      class="h-full w-full"
      :class="skinImageUrl ? 'object-contain' : 'object-cover'"
      @error="skinImageUrl && fallbackSkin($event)"
    />
    <span v-else>{{ initial }}</span>
    <span
      v-if="skinImageUrl && skinRarity"
      class="absolute bottom-0 inset-x-0 h-[3px]"
      :style="{ backgroundColor: ringStyle.borderColor || '#F8FAFC' }"
    />
  </span>
</template>
