<script setup lang="ts">
withDefaults(
  defineProps<{
    size?: number
    badge?: boolean
    headOnly?: boolean
  }>(),
  {
    size: 40,
    badge: false,
  },
)
</script>

<template>
  <span class="shrink-0 items-center justify-center"
    :class="[headOnly ? 'hidden sm:inline-flex' : 'inline-flex', { 'ring-2 ring-amber-300': badge }]" :style="{ width: size + 'px', height: size + 'px' }">
    <img :src="headOnly ? '/holyy-head.svg' : '/holyy-fox.svg'" alt="Holyy" class="h-full w-full object-contain" />
  </span>
</template>
