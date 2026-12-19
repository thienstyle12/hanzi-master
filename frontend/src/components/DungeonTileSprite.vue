<script setup lang="ts">
import type { DungeonCellType, DungeonHskLevel } from '../api/dungeon'

defineProps<{
  type: DungeonCellType
  hskLevel: DungeonHskLevel | string
  cleared: boolean
  bossHp: number
  bossMaxHp: number
}>()
</script>

<template>
  <div class="relative flex h-full w-full items-center justify-center select-none pointer-events-none">
    <!-- DUNGELOT-STYLE CHUNKY ROCK / OBSTACLE PILE -->
    <svg v-if="type === 'ROCK'" viewBox="0 0 64 64" class="h-[84%] w-[84%] drop-shadow-[0_4px_4px_rgba(0,0,0,0.65)]">
      <ellipse cx="32" cy="52" rx="22" ry="6" fill="#090D16" opacity="0.65" />
      <template v-if="hskLevel === 'HSK2'">
        <polygon points="10,49 18,24 34,15 51,25 55,49 33,54" fill="#475569" stroke="#0F172A" stroke-width="2.8" stroke-linejoin="round" />
        <polygon points="18,24 34,15 35,36 18,43" fill="#64748B" stroke="#0F172A" stroke-width="1.6" stroke-linejoin="round" />
        <polygon points="27,20 34,6 42,19 36,30" fill="#A855F7" stroke="#0F172A" stroke-width="2.2" stroke-linejoin="round" />
        <polygon points="41,28 49,17 53,29 45,36" fill="#38BDF8" stroke="#0F172A" stroke-width="1.8" stroke-linejoin="round" />
      </template>
      <template v-else-if="hskLevel === 'HSK3'">
        <polygon points="10,49 16,25 34,17 51,26 55,49 32,54" fill="#334155" stroke="#0F172A" stroke-width="2.8" stroke-linejoin="round" />
        <path d="M19 29 C15 14 24 10 27 22 C30 10 38 13 36 27 Z" fill="#F43F5E" stroke="#0F172A" stroke-width="2" stroke-linejoin="round" />
        <path d="M39 33 C41 19 50 20 47 34 Z" fill="#FB923C" stroke="#0F172A" stroke-width="1.8" />
      </template>
      <template v-else>
        <polygon points="9,49 17,24 33,15 49,23 55,49 32,54" fill="#525E70" stroke="#0F172A" stroke-width="2.8" stroke-linejoin="round" />
        <polygon points="17,24 33,15 35,35 19,42" fill="#707F94" stroke="#0F172A" stroke-width="1.5" stroke-linejoin="round" />
        <polygon points="35,28 47,23 54,48 33,53" fill="#3B4554" stroke="#0F172A" stroke-width="1.5" stroke-linejoin="round" />
        <path d="M18 24 Q27 16 38 20 Q41 26 30 27 Q20 27 18 24 Z" fill="#4ADE80" stroke="#0F172A" stroke-width="1.8" />
      </template>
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

    <!-- DUNGELOT MINIBOSS WITH CORNER SWORD + RED HEART HP -->
    <template v-else-if="type === 'MINIBOSS' && !cleared">
      <svg viewBox="0 0 64 64" class="h-[88%] w-[88%] drop-shadow-[0_4px_5px_rgba(0,0,0,0.75)]">
        <ellipse cx="32" cy="52" rx="20" ry="6" fill="#090D16" opacity="0.7" />
        <template v-if="hskLevel === 'HSK2'">
          <!-- Spectral Cave Ghost inside frost aura (inspired by Dungelot screenshot!) -->
          <circle cx="32" cy="31" r="21" fill="#38BDF8" opacity="0.18" stroke="#7DD3FC" stroke-width="1.6" />
          <path d="M15 44 C14 23 22 14 33 14 C44 14 50 24 48 39 L53 45 L43 44 L38 50 L32 45 L24 50 L20 44 Z" fill="#C4B5FD" stroke="#0F172A" stroke-width="2.6" stroke-linejoin="round" />
          <path d="M20 26 L11 33 L18 35 M46 27 L55 32 L48 35" stroke="#0F172A" stroke-width="2.4" fill="#DDD6FE" stroke-linecap="round" />
          <circle cx="27" cy="26" r="4" fill="#FFFFFF" stroke="#0F172A" stroke-width="1.6" />
          <circle cx="38" cy="26" r="4" fill="#FFFFFF" stroke="#0F172A" stroke-width="1.6" />
          <circle cx="27.5" cy="26.5" r="1.4" fill="#0F172A" />
          <circle cx="38.5" cy="26.5" r="1.4" fill="#0F172A" />
        </template>
        <template v-else-if="hskLevel === 'HSK3'">
          <!-- Armored Abyssal Skeleton / Crab Brute -->
          <ellipse cx="32" cy="36" rx="17" ry="13" fill="#E11D48" stroke="#0F172A" stroke-width="2.8" />
          <path d="M11 26 C6 15 19 13 21 25 Z" fill="#FB923C" stroke="#0F172A" stroke-width="2.2" />
          <path d="M53 26 C58 15 45 13 43 25 Z" fill="#FB923C" stroke="#0F172A" stroke-width="2.2" />
          <circle cx="25" cy="32" r="3.6" fill="#FEF08A" stroke="#0F172A" stroke-width="1.4" />
          <circle cx="39" cy="32" r="3.6" fill="#FEF08A" stroke="#0F172A" stroke-width="1.4" />
          <path d="M24 41 L28 38 L32 41 L36 38 L40 41" stroke="#FFF1F2" stroke-width="2.2" fill="none" stroke-linecap="round" />
        </template>
        <template v-else>
          <!-- Comic Grinning Meadow Scarecrow (inspired by Dungelot!) -->
          <line x1="32" y1="38" x2="32" y2="52" stroke="#78350F" stroke-width="4.5" stroke-linecap="round" />
          <line x1="13" y1="31" x2="51" y2="31" stroke="#78350F" stroke-width="4" stroke-linecap="round" />
          <path d="M22 25 L42 25 L44 43 C38 46 26 46 20 43 Z" fill="#D97706" stroke="#0F172A" stroke-width="2.4" stroke-linejoin="round" />
          <circle cx="32" cy="34" r="6.5" fill="#FDE68A" stroke="#DC2626" stroke-width="2.2" />
          <circle cx="32" cy="34" r="2.5" fill="#DC2626" />
          <ellipse cx="32" cy="17" rx="9" ry="8.5" fill="#F3D9B1" stroke="#0F172A" stroke-width="2.4" />
          <circle cx="28.5" cy="16" r="1.8" fill="#0F172A" />
          <circle cx="35.5" cy="16" r="1.8" fill="#0F172A" />
          <path d="M27 21 Q32 23 37 21" stroke="#0F172A" stroke-width="1.8" fill="none" stroke-linecap="round" />
        </template>
      </svg>
      <!-- Bottom-left tiny sword icon + bottom-right crimson heart HP shield (Dungelot HUD style) -->
      <span class="absolute bottom-0.5 left-0.5 text-[10px] font-black text-slate-200 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
        ⚔
      </span>
      <span class="absolute bottom-0.5 right-0.5 flex items-center gap-0.5 text-[11px] font-black text-white drop-shadow-[0_2px_2px_rgba(0,0,0,0.95)]">
        <span class="text-rose-500">❤</span>{{ bossHp }}
      </span>
    </template>

    <!-- DUNGELOT FINAL BOSS OVERLORD -->
    <template v-else-if="type === 'FINAL_BOSS' && !cleared">
      <svg viewBox="0 0 64 64" class="h-[92%] w-[92%] drop-shadow-[0_5px_7px_rgba(0,0,0,0.85)]">
        <ellipse cx="32" cy="53" rx="22" ry="6.5" fill="#090D16" opacity="0.75" />
        <path d="M12 24 C4 12 13 5 22 17" fill="#FACC15" stroke="#0F172A" stroke-width="2.2" />
        <path d="M52 24 C60 12 51 5 42 17" fill="#FACC15" stroke="#0F172A" stroke-width="2.2" />
        <path d="M14 47 C13 22 22 13 32 13 C42 13 51 22 50 47 C47 55 17 55 14 47 Z" fill="#991B1B" stroke="#0F172A" stroke-width="2.8" />
        <polygon points="21,15 26,6 32,12 38,6 43,15" fill="#FACC15" stroke="#0F172A" stroke-width="2" />
        <polygon points="20,28 29,32 21,34" fill="#FEF08A" />
        <polygon points="44,28 35,32 43,34" fill="#FEF08A" />
        <rect x="21" y="39" width="22" height="8.5" rx="3" fill="#450A0A" stroke="#0F172A" stroke-width="1.6" />
        <polygon points="24,39 26.5,45 29,39" fill="#FFFFFF" />
        <polygon points="35,39 37.5,45 40,39" fill="#FFFFFF" />
      </svg>
      <span class="absolute bottom-0.5 left-0.5 text-[10px] font-black text-amber-300 drop-shadow-[0_1px_2px_rgba(0,0,0,0.95)]">
        ⚔
      </span>
      <span class="absolute bottom-0.5 right-0.5 flex items-center gap-0.5 text-[11px] font-black text-amber-200 drop-shadow-[0_2px_2px_rgba(0,0,0,0.95)]">
        <span class="text-rose-500">❤</span>{{ bossHp }}
      </span>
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
