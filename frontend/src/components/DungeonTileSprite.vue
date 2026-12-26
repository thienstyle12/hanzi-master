<script setup lang="ts">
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

    <!-- DUNGELOT-STYLE TIED LEATHER LOOT SACK -->
    <svg v-else-if="type === 'SMALL_CHEST'" viewBox="0 0 64 64" class="h-[82%] w-[82%] drop-shadow-[0_4px_4px_rgba(0,0,0,0.65)]">
      <ellipse cx="32" cy="52" rx="19" ry="5.5" fill="#090D16" opacity="0.65" />
      <g v-if="cleared" opacity="0.58">
        <path d="M16 44 C15 33 22 29 32 31 C42 29 49 33 48 44 C47 51 17 51 16 44 Z" fill="#78350F" stroke="#0F172A" stroke-width="2.4" />
        <ellipse cx="32" cy="32" rx="10" ry="4" fill="#1C1008" stroke="#0F172A" stroke-width="1.8" />
      </g>
      <g v-else>
        <!-- Tied top pouch folds -->
        <path d="M23 15 L28 24 L36 24 L41 15 L35 12 L32 16 L29 12 Z" fill="#9A5B25" stroke="#0F172A" stroke-width="2.4" stroke-linejoin="round" />
        <!-- Plump stitched leather bag body -->
        <path d="M15 43 C14 28 23 23 32 23 C41 23 50 28 49 43 C48 52 16 52 15 43 Z" fill="#8B4D1C" stroke="#0F172A" stroke-width="2.8" />
        <path d="M19 42 C18 32 24 27 31 27 C27 32 26 42 27 48 C21 48 19 46 19 42 Z" fill="#B46A2C" />
        <!-- Rope cinch & stitch marks -->
        <rect x="25" y="21" width="14" height="4.5" rx="2" fill="#D97706" stroke="#0F172A" stroke-width="1.8" />
        <path d="M35 32 L39 30 M36 37 L41 36 M36 42 L40 42" stroke="#451A03" stroke-width="1.8" stroke-linecap="round" />
        <!-- Golden glint -->
        <circle cx="24" cy="34" r="2.2" fill="#FDE047" />
      </g>
    </svg>

    <template v-else-if="(type === 'MINIBOSS' || type === 'FINAL_BOSS') && !cleared">
      <BossArt :kind="bossKind(hskLevel, type === 'FINAL_BOSS', finalBoss)" />
      <span class="absolute right-0 bottom-0 rounded bg-[#300d21] px-1 text-[10px] font-black text-rose-100">♥ {{ bossHp }}</span>
    </template>

    <!-- DUNGELOT LOCKED SKULL STONE DOOR / TREASURE VAULT -->
    <svg v-else-if="type === 'FINAL_CHEST'" viewBox="0 0 64 64" class="h-[88%] w-[88%] drop-shadow-[0_0_12px_rgba(250,204,21,0.75)]">
      <ellipse cx="32" cy="54" rx="21" ry="5" fill="#090D16" opacity="0.7" />
      <!-- Vault archway -->
      <path d="M12 52 L12 28 C12 14 20 8 32 8 C44 8 52 14 52 28 L52 52 Z" fill="#475569" stroke="#0F172A" stroke-width="2.8" stroke-linejoin="round" />
      <path d="M18 52 L18 30 C18 20 24 16 32 16 C40 16 46 20 46 30 L46 52 Z" fill="#312E81" stroke="#0F172A" stroke-width="2.2" />
      <!-- Golden glow keyhole -->
      <path d="M27 32 H37 V43 L32 47 L27 43 Z" fill="#FACC15" stroke="#0F172A" stroke-width="1.8" />
      <circle cx="32" cy="36" r="2.2" fill="#0F172A" />
      <rect x="30.8" y="37" width="2.4" height="4.5" rx="1" fill="#0F172A" />
      <!-- Top cute skull emblem -->
      <circle cx="32" cy="18" r="7.5" fill="#E2E8F0" stroke="#0F172A" stroke-width="2" />
      <circle cx="29.5" cy="17.5" r="1.7" fill="#0F172A" />
      <circle cx="34.5" cy="17.5" r="1.7" fill="#0F172A" />
    </svg>

    <!-- CLEARED BOSS / OPENED TRAIL -->
    <span v-else class="text-[11px] font-black text-amber-500/55">
      ✕
    </span>
  </div>
</template>
