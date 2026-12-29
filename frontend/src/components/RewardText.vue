<script setup lang="ts">
import { computed } from 'vue'
import RewardIcon from './RewardIcon.vue'

// Tokenize only game notices. Keep server text escaped and lesson content untouched.
const props = defineProps<{ text: string }>()
const parts = computed(() => props.text.split(/(\bXu\b|mồi(?: câu)?(?: xịn| thường)?|vé thám hiểm|chìa quay skin)/iu))

function rewardKind(text: string) {
  switch (text.toLowerCase()) {
    case 'xu': return 'coin'
    case 'vé thám hiểm': return 'ticket'
    case 'chìa quay skin': return 'key'
    default: return /xịn/i.test(text) ? 'premium' : 'bait'
  }
}
</script>

<template>
  <template v-for="(part, i) in parts" :key="i">
    <RewardIcon v-if="i % 2" :kind="rewardKind(part)" />
    <template v-else>{{ part }}</template>
  </template>
</template>
