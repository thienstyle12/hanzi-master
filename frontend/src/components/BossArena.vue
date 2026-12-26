<script setup lang="ts">
import { fallbackSkin, skinImage } from '../data/skinImages'
import { computed, onMounted, ref } from 'vue'
import type { BossChallengeResponse, DungeonPlayer } from '../api/dungeon'
import { bossKind, bosses, type BattlePhase } from '../data/dungeonBoss'
import BattleScenery from './BattleScenery.vue'
import BossArt from './BossArt.vue'

const props = defineProps<{ fight: BossChallengeResponse; player: DungeonPlayer; phase: BattlePhase }>()
const kind = computed(() => bossKind(props.fight.session.hskLevel, props.fight.isFinalBoss, props.fight.session.finalBoss))
const speech = computed(() => ({
  intro: bosses[kind.value][1],
  question: 'Chặn đòn để phản công!',
  resolving: 'Đang phân thắng bại…',
  counter: 'Phản đòn!',
  hit: 'Trúng đòn!',
  defeat: bosses[kind.value][0] + ' đã bị đánh bại!',
})[props.phase])
const arena = ref<HTMLDialogElement>()
onMounted(() => arena.value?.showModal())
</script>

<template>
  <dialog ref="arena" aria-label="Đấu boss" :class="['arena', phase, fight.session.hskLevel]" @cancel.prevent>
    <BattleScenery :level="fight.session.hskLevel" />
    <div class="stage">
      <h2>{{ bosses[kind][0] }}</h2>
      <div aria-live="polite" class="line">{{ speech }}</div>
      <section class="duel">
        <div class="hero">
          <img :src="skinImage(player.equippedSkinImageUrl)" @error="fallbackSkin" :alt="player.displayName" />
          <strong>♥ {{ player.hearts }} · ⚡ {{ player.energy }}</strong>
        </div>
        <div class="foe">
          <BossArt :kind="kind" />
          <strong>♥ {{ fight.bossHp }} / {{ fight.bossMaxHp }}</strong>
        </div>
        <i v-if="phase==='intro'||phase==='counter'" aria-hidden="true"/>
      </section>
      <slot/>
    </div>
  </dialog>
</template>

<style scoped>
:global(html:has(.arena[open])) {overflow:hidden}
.arena {
  isolation:isolate;--spark:#ffdf84; --haze:#9c9558; --dark:#182524;
  width:100vw;max-width:none;height:100dvh;max-height:none;overflow:auto;border:0;
  background:radial-gradient(ellipse at 50% 31%,var(--haze),var(--dark) 51%,#090914 92%);
  color:inherit;padding:0;overscroll-behavior:contain;
}
.HSK2 {--spark:#d693ff;--haze:#9c579c;--dark:#1c1733}
.HSK3 {--spark:#77e9fc;--haze:#3197a3;--dark:#102139}
.stage {width:min(94%,600px);margin:auto;min-height:100%;padding:1rem 0;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:10px}
h2 {color:#ffd681;letter-spacing:.02em;font-size:clamp(18px,3.5vh,32px);line-height:1.08;font-weight:950;text-shadow:0 3px #301723}
.line {font-size:clamp(14px,2vh,19px);text-align:center;position:relative;color:#3b2018;font-weight:850;padding:8px 18px;background:#ffe8bf;border:3px solid #2e1922;border-radius:16px;box-shadow:0 4px #1c1026}
.intro .line::after {content:"";position:absolute;right:18%;top:100%;border:10px solid transparent;border-top-color:#ffe8bf}
.duel {width:100%;display:flex;align-items:end;justify-content:space-between;position:relative;isolation:isolate;padding:0 6% 26px}
.duel::before {content:"";position:absolute;inset:72% 0 2px;z-index:-1;border-radius:50%;border-bottom:8px solid #17101f;
background:repeating-conic-gradient(from 18deg,#21162850 0 2deg,transparent 2deg 31deg),radial-gradient(ellipse,#bbaa86,#544652 66%,#362c40 67%);box-shadow:0 10px 15px #0005}
.hero,.foe {display:grid;position:relative;place-items:center}
.hero {width:min(31%,20vh)}
.foe {width:min(45%,29vh)}
.question .foe {width:min(39%,18vh)}
.question .hero {width:min(29%,12vh)}
.hero img {width:100%;aspect-ratio:1;object-fit:contain;filter:drop-shadow(0 3px 2px #211328)}
strong {position:absolute;top:100%;font-size:13px;white-space:nowrap;color:#ffb9c8;border-radius:8px;padding:2px 8px;background:#271526;border:1px solid #92645a}
.duel i {position:absolute;width:11%;aspect-ratio:1;border-radius:50%;top:47%;left:64%;opacity:0;
background:#fff1bc;box-shadow:0 0 9px 6px #ffab43,0 0 34px 14px #f33a23;animation:strike .55s .97s ease-in}
.duel i::before {content:"";position:absolute;inset:-40% -130% -40% -20%;background:#ff9740;clip-path:polygon(0 50%,100% 0,58% 44%,94% 70%,14% 80%);z-index:-1}
.counter .duel i {animation:strike .5s reverse;filter:hue-rotate(145deg);transform:rotate(180deg)}
.intro .foe {animation:pounce .7s .65s both}
.counter .hero {animation:pounce .6s reverse;--jump:36%}
.hit .hero,.counter .foe {animation:wound .38s .48s both}
.defeat .foe {animation:vanish 1.35s ease-in forwards}
.defeat .line {color:#5d300d;background:#ffdb71}
@keyframes pounce {30%{transform:scale(.98,.9)}55%{transform:translate(var(--jump,-30%),-7%) rotate(-9deg)}}
@keyframes strike {0%{left:64%;opacity:0}15%,87%{opacity:1}100%{left:20%;opacity:0}}
@keyframes wound {25%,75%{filter:brightness(2) sepia(1);transform:translateX(8%)}50%{transform:translateX(-6%)}}
@keyframes vanish {30%{filter:brightness(2)}to{transform:translateY(12%) scale(.75) rotate(12deg);opacity:0}}
@media(max-height:660px){.question h2,.question .line{display:none}.stage{padding:6px 0}}
@media(prefers-reduced-motion:reduce){.arena *{animation:none!important}.defeat .foe{opacity:.25}}
</style>
