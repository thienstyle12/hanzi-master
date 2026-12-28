<script setup lang="ts">
import { computed } from 'vue'
import RewardIcon from './RewardIcon.vue'

// Tokenize only game notices. Keep server text escaped and lesson content untouched.
const props = defineProps<{ text: string }>()
const parts = computed(() => props.text.split(/(\bXu\b|[Mm]ồi(?: [Cc]âu)?(?: [Xx]ịn| thường)?)/u))
</script>

<template>
  <template v-for="(part, i) in parts" :key="i">
    <RewardIcon v-if="i % 2" :kind="part === 'Xu' ? 'coin' : /[Xx]ịn/.test(part) ? 'premium' : 'bait'" />
    <template v-else>{{ part }}</template>
  </template>
</template>
