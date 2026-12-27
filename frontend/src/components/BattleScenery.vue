<script setup lang="ts">
import AdventureScene from './AdventureScene.vue'
import type { DungeonHskLevel } from '../api/dungeon'
defineProps<{ level: DungeonHskLevel }>()
</script>

<template>
  <div class="battle-background" aria-hidden="true">
    <AdventureScene :level="level" background-only />
  </div>
</template>

<style scoped>
.battle-background {position:fixed;inset:0;z-index:-1;pointer-events:none;overflow:hidden}
.battle-background svg {height:100%}
.battle-background::after {content:'';position:absolute;inset:0;background:radial-gradient(ellipse,#2d142520,#2d14257a);}
</style>
