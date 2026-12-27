<script setup lang="ts">
import AdventureChest from './AdventureChest.vue'
import BossArt from './BossArt.vue'
import { bossKind } from '../data/dungeonBoss'
import type { DungeonSessionState, DungeonCellType, DungeonHskLevel } from '../api/dungeon'

defineProps<{
  type: DungeonCellType
  hskLevel: DungeonHskLevel | string
  finalBoss?: DungeonSessionState['finalBoss']
  cleared: boolean
  bossHp: number
  bossMaxHp: number
}>()
</script>

<template>
  <div class="relative flex h-full w-full items-center justify-center select-none pointer-events-none">
    <svg v-if="type === 'ROCK'" viewBox="0 0 80 80" class="h-full w-full" stroke="#1a1524" stroke-width="3" stroke-linejoin="round">
      <ellipse cx="41" cy="65" rx="35" ry="9" opacity=".55"/>
      <path fill="#595267" d="M5 58L9 35L23 30L26 17L41 8L61 18L69 46L55 64L23 69Z"/>
      <path fill="#928799" d="M9 36L23 31L42 36L53 23L61 18L41 8L26 17L23 31Z"/>
      <path fill="#b6a8aa" stroke="none" d="M28 18L41 10L57 18L41 14L26 25Z"/>
      <path fill="#393649" d="M23 32L38 45L42 36L49 40L57 29L52 49L25 63Z"/>
      <path fill="#685f76" d="M33 64L38 44L58 36L73 47L76 61L57 71Z"/>
      <path fill="#afa0a0" d="M38 44L58 36L72 47L57 52Z"/>
      <path fill="#92879a" d="M7 64L16 51L31 54L37 66L20 71Z"/>
      <path fill="none" d="M42 10L37 23L46 26L42 36M57 52L60 59L53 66"/>
      <path v-if="hskLevel==='HSK1'" fill="#85a754" d="M20 31L12 15L23 20L29 9L33 23L28 32L21 43Z"/>
      <path v-else-if="hskLevel==='HSK2'" fill="#b480ff" d="M21 42L6 23L8 14L21 22L24 6L34 16L29 39Z"/>
      <path v-else d="M20 40L24 23L20 10M24 24L33 15M21 34L11 27L11 19" stroke="#fc856d" stroke-linecap="round" stroke-width="6" fill="none"/>
    </svg>

    <AdventureChest v-else-if="type === 'SMALL_CHEST' && !cleared" class="w-[80%]"/>

    <template v-else-if="(type === 'MINIBOSS' || type === 'FINAL_BOSS') && !cleared">
      <BossArt :kind="bossKind(hskLevel, type === 'FINAL_BOSS', finalBoss)" />
      <span class="absolute right-0 bottom-0 rounded bg-[#300d21] px-1 text-[10px] font-black text-rose-100">♥ {{ bossHp }}</span>
    </template>

    <div v-else-if="type === 'FINAL_CHEST'" class="relative w-[92%]">
      <AdventureChest class="w-full" />
      <svg viewBox="0 0 50 25" class="absolute -top-1 w-2/3 left-1/6" stroke="#321825" stroke-width="3">
        <path fill="#ffce39" d="M7 22L3 4L17 12L25 2L34 12L47 4L43 22Z" />
      </svg>
    </div>
    <svg v-else viewBox="0 0 64 64" class="w-full h-full" fill="none" stroke="currentColor" stroke-linecap="round">
      <path v-if="hskLevel==='HSK1'" d="M10 43L15 48M16 46L17 38M19 48L24 44M42 21L48 25L51 18" stroke-width="3.5"/>
      <path v-else-if="hskLevel==='HSK2'" d="M7 44L18 39L24 48ZM44 18L49 12L54 22Z" stroke-width="3"/>
      <path v-else d="M8 39Q13 34 18 39T28 39M40 24Q45 19 50 24T58 24" stroke-width="3.5"/>
      <path v-if="cleared" d="M22 29L30 36L43 22" stroke-width="6"/>
    </svg>
  </div>
</template>
