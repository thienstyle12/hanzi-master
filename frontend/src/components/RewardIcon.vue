<script setup lang="ts">
import coin from '../assets/minigames/fox-coin.svg'
import bait from '../assets/minigames/wheel-bait.svg'

withDefaults(defineProps<{ kind?: 'coin' | 'bait' | 'premium' }>(), { kind: 'coin' })
const labels = { coin: 'Xu', bait: 'Mồi câu thường', premium: 'Mồi câu xịn' }
</script>

<template>
  <img class="reward-icon" :class="{ golden: kind === 'premium' }" :src="kind === 'coin' ? coin : bait"
    :alt="labels[kind]" :title="labels[kind]" draggable="false" />
</template>

<style scoped>
.reward-icon {
  display: inline-block;
  flex: none;
  width: 1.3em;
  height: 1.3em;
  vertical-align: -.28em;
  object-fit: contain;
}
.golden { filter: hue-rotate(58deg) saturate(2.3) brightness(1.32); }
</style>
