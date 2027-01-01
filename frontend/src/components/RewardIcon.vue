<script setup lang="ts">
import coin from '../assets/minigames/fox-coin.svg'
import bait from '../assets/minigames/wheel-bait.svg'
import potion from '../assets/minigames/wheel-potion.svg'
import skinKey from '../assets/minigames/skin-key.svg'

const icons = { coin, bait, premium: bait, potion, ticket: '/adventure-ticket.png', key: skinKey }
withDefaults(defineProps<{ kind?: keyof typeof icons }>(), { kind: 'coin' })
const labels = { coin: 'Xu', bait: 'Mồi câu thường', premium: 'Mồi câu xịn', potion: 'Bình thuốc may mắn', ticket: 'Vé thám hiểm', key: 'Chìa quay skin' }
</script>

<template>
  <img class="reward-icon" :class="{ golden: kind === 'premium', 'reward-ticket': kind === 'ticket', 'skin-key': kind === 'key' }" :src="icons[kind]"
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
.reward-ticket { width: 2.4em; height: 1.6em; vertical-align: -.4em; }
.skin-key { width: 1.5em; height: 1.5em; vertical-align: -.35em; }
.golden { filter: hue-rotate(58deg) saturate(2.3) brightness(1.32); }
</style>
