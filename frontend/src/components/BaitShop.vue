<script setup lang="ts">
import { computed, nextTick, ref, watch } from 'vue'
import { Zap, ArrowLeft, ArrowRight, ChevronsLeft, ChevronsRight, Minus, Plus, Coins, Fish, ShoppingBasket, ShoppingCart, TriangleAlert, X } from 'lucide-vue-next'
import { baitDescriptions, type FishItem, type FishRarity } from '../api/economy'
import BaitMerchant from './BaitMerchant.vue'
import FishArtwork from './FishArtwork.vue'

const props = defineProps<{
  coins: number
  bait: number
  premiumBait: number
  premiumPrice?: number
  price: number
  busy: boolean
  notice: string | null
  kind: 'info' | 'success' | 'warn'
  entries: { key: string; item: FishItem; isShiny: boolean; qty: number; unitPrice: number }[]
}>()
const emit = defineEmits<{ close: []; buy: [quantity: number, premium: boolean]; inspect: [key: string]; quickSell: [rarities: FishRarity[], includeShiny: boolean] }>()
const selling = ref(false)
const choice = ref<'standard' | 'premium' | null>(null)
const quantity = ref(1)
const stock = computed(() => [
  { id: 'standard', name: 'Mồi câu thường', cost: props.price },
  { id: 'premium', name: 'Mồi câu xịn', cost: props.premiumPrice },
] as const)
const selected = computed(() => stock.value.find(item => item.id === choice.value))
const total = computed(() => (selected.value?.cost ?? 0) * quantity.value)
const quick = ref(false)
const includeShiny = ref(false)
const chosen = ref<FishRarity[]>([])
const labels: Record<FishRarity, string> = {
  JUNK: 'Cùi bắp', COMMON: 'Thường', RARE: 'Hiếm', SUPER_RARE: 'Siêu hiếm', MYTHIC: 'Bí ẩn',
}
const groups = computed(() => (Object.keys(labels) as FishRarity[]).map(rarity => {
  const items = props.entries.filter(e => e.item.rarity === rarity && (!e.isShiny || includeShiny.value))
  const count = items.reduce((n, e) => n + e.qty, 0)
  const value = items.reduce((n, e) => n + e.qty * e.unitPrice, 0)
  return { rarity, count, value }
}))
const selectedGroups = computed(() => groups.value.filter(g => g.count && chosen.value.includes(g.rarity)))
const saleValue = computed(() => selectedGroups.value.reduce((n, g) => n + g.value, 0))
const saleCount = computed(() => selectedGroups.value.reduce((n, g) => n + g.count, 0))

function switchTab(sell: boolean, bulk = false) {
  selling.value = sell
  choice.value = null
  quick.value = bulk
  chosen.value = []
  includeShiny.value = false
}

const countInput = ref<HTMLInputElement>()
const productRow = ref<HTMLElement>()

async function choose(value: typeof choice.value) {
  const last = choice.value
  choice.value = value
  quantity.value = 1
  await nextTick()
  if (value) countInput.value?.focus({ preventScroll: true })
  else productRow.value?.querySelector<HTMLButtonElement>(`[data-item="${last}"]`)?.focus()
}

watch(() => props.busy, (busy, previous) => {
  if (!previous || busy || props.kind !== 'success') return
  if (choice.value) void choose(null)
  if (quick.value) switchTab(true)
})
</script>

<template>
  <section class="stall">
    <header>
      <div class="balances">
        <span :aria-label="bait + ' mồi'" role="img"><i class="worm" aria-hidden="true">🪱</i>{{ bait }}</span>
        <span :aria-label="premiumBait + ' mồi xịn'" role="img"><i class="worm gold" aria-hidden="true">🪱</i>{{ premiumBait }}</span>
        <span :aria-label="coins + ' Xu'" role="img"><i class="coin" />{{ coins }}</span>
      </div>
      <button type="button" class="close" aria-label="Đóng" @click="emit('close')"><X /></button>
    </header>
    <div class="merchant">
      <BaitMerchant />
      <div v-if="notice && kind === 'warn'" class="notice" role="alert">
        <TriangleAlert aria-hidden="true" />
        <span>{{ notice }}</span>
      </div>
    </div>
    <section v-if="selected" class="stock detail" aria-label="Chi tiết vật phẩm">
      <div class="product">
        <button type="button" class="step" aria-label="Quay lại quầy mồi" @click="choose(null)"><ArrowLeft /></button>
        <h3>{{ selected.name }}</h3>
        <span class="unit"><i class="coin" />{{ selected.cost }} Xu/mồi</span>
      </div>
      <p>{{ baitDescriptions[selected.id] }}</p>
      <label for="bait-count">Số lượng <strong>{{ quantity }} / 99</strong></label>
      <div class="stepper">
        <button type="button" class="step" aria-label="Chọn 1 mồi" :disabled="quantity === 1" @click="quantity = 1"><ChevronsLeft /></button>
        <button type="button" class="step" aria-label="Giảm 1 mồi" :disabled="quantity === 1" @click="quantity--"><Minus /></button>
        <input id="bait-count" ref="countInput" v-model.number="quantity" type="range" min="1" max="99" step="1" aria-label="Số lượng mồi" />
        <button type="button" class="step" aria-label="Tăng 1 mồi" :disabled="quantity === 99" @click="quantity++"><Plus /></button>
        <button type="button" class="step" aria-label="Chọn 99 mồi" :disabled="quantity === 99" @click="quantity = 99"><ChevronsRight /></button>
      </div>
      <div class="checkout">
        <output for="bait-count">Tổng <i class="coin" />{{ total.toLocaleString('vi-VN') }} Xu</output>
        <button type="button" class="purchase" :disabled="busy || !selected.cost || total > coins"
          @click="emit('buy', quantity, selected.id === 'premium')">
          {{ busy ? 'Đang mua…' : total > coins ? 'Thiếu ' + (total - coins).toLocaleString('vi-VN') + ' Xu' : 'Mua ' + quantity + ' mồi' }}
        </button>
      </div>
    </section>
    <div v-else-if="!selling" ref="productRow" class="stock products">
      <button v-for="item in stock" :key="item.id" type="button" class="item bait-pack"
        :data-item="item.id" :disabled="busy || !item.cost" :aria-label="item.name" @click="choose(item.id)">
        <span class="goods">
          <span class="bait-art" :class="{ gold: item.id === 'premium' }" aria-hidden="true">🪱</span>
        </span>
        <span class="price"><i class="coin" />{{ item.cost ?? '—' }}</span>
      </button>
    </div>
    <section v-else-if="quick" class="stock bulk" aria-label="Bán nhanh theo độ hiếm">
      <div class="bulk-head">
        <button type="button" class="step" aria-label="Quay lại quầy bán" @click="switchTab(true)"><ArrowLeft /></button>
        <h3>Bán nhanh</h3>
        <label v-if="entries.some(e => e.isShiny)">
          <input v-model="includeShiny" type="checkbox" :disabled="busy" />
          Cả Shiny ✨
        </label>
      </div>
      <label v-for="g in groups" :key="g.rarity" :data-rarity="g.rarity" class="group-row" :class="{ emptyGroup: !g.count }">
        <input v-model="chosen" type="checkbox" :value="g.rarity" :disabled="busy || !g.count" :aria-label="labels[g.rarity]" />
        <span class="gem"></span>
        {{ labels[g.rarity] }}
        <span class="amount">×{{ g.count }}</span>
        <strong><i class="coin" />{{ g.value.toLocaleString('vi-VN') }}</strong>
      </label>
      <button class="purchase" type="button" :disabled="busy || !saleCount"
        @click="emit('quickSell', selectedGroups.map(g => g.rarity), includeShiny)">
        {{ busy ? 'Đang bán…' : saleCount ? `Bán ×${saleCount}  ·  +${saleValue.toLocaleString('vi-VN')} Xu` : 'Chọn độ hiếm để bán' }}
      </button>
    </section>
    <div v-else class="stock sell">
      <button type="button" class="quick-action" :disabled="busy || !entries.length" @click="switchTab(true, true)">
        <Zap :size="16" fill="currentColor" /> Bán nhanh
      </button>
      <div class="fish-grid">
        <div v-if="!entries.length" class="empty" role="status" aria-label="Giỏ cá trống">
          <ShoppingBasket :size="52" /> ×0
        </div>
        <button v-for="entry in entries" :key="entry.key" type="button" class="item"
          :title="entry.item.rarityLabel" :aria-label="`Bán ${entry.item.nameVi}${entry.isShiny ? ' Shiny' : ''}, ${entry.unitPrice} Xu mỗi con`"
          :disabled="busy" @click="emit('inspect', entry.key)">
          <span class="goods" :data-rarity="entry.item.rarity" :class="{ shiny: entry.isShiny }">
            <FishArtwork :code="entry.item.code" :shiny="entry.isShiny" :size="80" />
            <b>×{{ entry.qty }}</b>
          </span>
          <span class="price"><i class="coin" />{{ entry.unitPrice }}</span>
        </button>
      </div>
    </div>
    <footer>
      <button type="button" aria-label="Mua mồi" title="Mua mồi" :aria-pressed="!selling" @click="switchTab(false)" :disabled="busy">
        <ShoppingCart /><ArrowRight :size="16" /><i class="worm" aria-hidden="true">🪱</i>
      </button>
      <button type="button" aria-label="Bán cá" title="Bán cá" :aria-pressed="selling" @click="switchTab(true)" :disabled="busy">
        <Fish /><ArrowRight :size="16" /><Coins />
      </button>
    </footer>
  </section>
</template>

<style scoped>
.stall {
  width: min(100%, 640px, max(300px, 96dvh));
  max-height: 94dvh;
  display: flex;
  flex-direction: column;
  color: #fff2c6;
  font-weight: 900;
  background: #472419;
  border: 3px solid #422115;
  border-radius: 18px;
  box-shadow: 0 0 0 2px #e7ad5b, 0 14px 40px #190b0780;
  overflow: hidden;
  container-type: inline-size;
}
header, footer {
  display: flex;
  align-items: center;
  flex: none;
  gap: 10px;
  padding: 6px 10px;
  background: repeating-linear-gradient(3deg, transparent 0 5px, #3d1c111c 6px, transparent 8px 14px),
    linear-gradient(#995329, #74381e 54%, #582915);
}
header { justify-content: space-between; border-bottom: 2px solid #e7ad5b; }
.balances, .balances span, .price, footer button, .empty, .notice { display: flex; align-items: center; justify-content: center; gap: 7px; }
.balances span {
  background: #351d15;
  height: 32px;
  padding: 0 12px 0 5px;
  border: 1px solid #cb8c49;
  border-radius: 18px;
  box-shadow: inset 0 2px 3px #1b0e05;
  font-size: clamp(13px, 3.4cqw, 17px);
}
.coin {
  display: grid;
  place-items: center;
  flex: none;
  width: 1.18em;
  aspect-ratio: 1;
  border-radius: 50%;
  background: linear-gradient(140deg, #ffed82, #f59b14);
  border: 2px solid #ffdf69;
  box-shadow: inset 0 0 0 1px #d07513, 0 2px #90430d;
}
.coin::after { content: ""; width: 32%; height: 32%; background: #ae5916; }
.worm, .bait-art { font-style: normal; line-height: 1; }
.worm { font-size: 22px; }
button { cursor: pointer; color: inherit; }
button:focus-visible { outline: 3px solid #00bcda; outline-offset: 2px; }
.close, footer button, .quick-action {
  border: 2px solid #381c12;
  border-radius: 10px;
  background: linear-gradient(#96552d, #522717);
  box-shadow: inset 0 0 0 1px #e6a857, 0 2px #32180d;
}
.close { width: 42px; height: 42px; display: grid; place-items: center; }
.merchant {
  position: relative;
  display: grid;
  place-items: center;
  flex: none;
  height: min(30dvh, clamp(141px, 39cqw, 248px));
  background: #fbe4b6;
  border-bottom: 5px ridge #b46d39;
}
.merchant > svg { position: absolute; inset: 0; width: 100%; height: 100%; }
.notice {
  position: absolute;
  bottom: 8px;
  border: 2px solid #ffdd87;
  border-radius: 16px;
  padding: 4px 12px;
  background: #88330a;
  color: white;
  font-size: .8rem;
  max-width: 94%;
}
.stock {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 3cqw;
  padding: 4cqw 5cqw;
  overflow-y: auto;
  overscroll-behavior: contain;
  background: repeating-linear-gradient(92deg, #b17f4410 0 1px, transparent 1px 5px),
    radial-gradient(ellipse, #fff0ce, #f6dba4 80%, #c48c51);
  box-shadow: inset 0 0 0 3px #d99c54, inset 0 0 0 5px #8e4a21;
}
.item { position: relative; min-width: 0; width: 100%; align-self: center; }
.goods {
  position: relative;
  display: grid;
  place-items: center;
  aspect-ratio: 1.12;
  margin-inline: 4%;
  border: 2px solid #603421;
  border-radius: 10px 10px 4px 4px;
  background: radial-gradient(ellipse at bottom, #c0e699, #347969);
  box-shadow: inset 0 0 0 2px #f2c47f, inset 0 0 12px #64320888;
  overflow: hidden;
}
.bait-pack:nth-child(2) .goods { background: radial-gradient(ellipse at bottom, #ffe2ac, #d28027); }
[data-rarity="JUNK"] { --light: #eee2d1; --deep: #827268; }
[data-rarity="COMMON"] { --light: #baf7d3; --deep: #197867; }
[data-rarity="RARE"] { --light: #d0dfff; --deep: #4f51b4; }
[data-rarity="SUPER_RARE"] { --light: #fff3a6; --deep: #db791b; }
[data-rarity="MYTHIC"] { --light: #ffbec2; --deep: #932477; }
.sell .goods, .gem { background: radial-gradient(ellipse at bottom, var(--light), var(--deep)); }
.goods.shiny::after {
  content: '✦';
  position: absolute;
  z-index: 1;
  top: 3%;
  left: 8%;
  font-size: clamp(22px, 5cqw, 36px);
  color: #fffab9;
  text-shadow: 0 1px 3px #8c3d00, 0 0 7px #ffbd18;
}
.bait-art { font-size: clamp(32px, 13cqw, 84px); filter: drop-shadow(0 3px 2px #52231844); }
.goods :deep(img), .goods :deep(svg) { max-width: 100%; max-height: 100%; object-fit: contain; }
.sell .goods > :deep(:first-child) { position: absolute; width: 80% !important; height: 80% !important; }
.goods b {
  position: absolute;
  bottom: 2px;
  right: 3px;
  padding: 2px 5px;
  border-radius: 6px 0 0 0;
  background: #2e140bc9;
  color: white;
  font-size: clamp(13px, 3.3cqw, 19px);
}
.price {
  position: relative;
  min-height: 34px;
  margin-top: -2px;
  border: 2px solid #4a2312;
  border-radius: 5px;
  background: linear-gradient(#8a4b26, #4c2514);
  box-shadow: inset 0 0 0 1px #d69956, 0 2px #743c24;
  font-size: clamp(13px, 3.5cqw, 18px);
}
.item:disabled { cursor: default; filter: saturate(.3); }
.item:disabled .price { color: #ffbcaf; }
.empty { grid-column: 1 / -1; min-height: 24cqw; color: #875326; }
footer { justify-content: center; border-top: 2px solid #46200d; padding: 10px; }
footer button { width: 36%; max-width: 150px; min-height: 46px; gap: 5px; }
footer [aria-pressed="true"] { color: #502409; background: linear-gradient(#fff0ac, #ffb24e); }
.products { grid-template-columns: repeat(2, minmax(0, 27cqw)); justify-content: center; gap: 8cqw; }
.products .item { width: 100%; }
.gold { filter: hue-rotate(63deg) saturate(2) brightness(1.38) drop-shadow(0 2px 2px #60340a80); }
.stall:has(.detail) .merchant { height: min(25dvh, 35cqw); }
.detail {
  display: flex;
  flex-direction: column;
  gap: 10px;
  font-size: clamp(14px, 3cqw, 17px);
  color: #482613;
  font-weight: 650;
  padding: 18px clamp(14px, 5cqw, 30px);
}
.product, .unit, .checkout, output, .stepper { display: flex; align-items: center; gap: 8px; }
.product, .checkout { flex-wrap: wrap; }
.product h3 { font-size: 1.12em; font-weight: 900; }
.unit { margin-left: auto; font-size: .88em; }
.detail p { font-weight: 500; }
.stock.sell {
  display: flex;
  flex-direction: column;
  gap: 6px;
  padding: 14px 3cqw 8px;
  overflow: hidden;
}
.quick-action {
  display: inline-flex;
  align-items: center;
  align-self: flex-end;
  flex: none;
  gap: 5px;
  min-height: 38px;
  margin-right: 5px;
  padding-inline: 13px;
  font-size: clamp(13px, 2.6cqw, 15px);
}
.quick-action svg { color: #ffce61; }
.quick-action:disabled { opacity: .55; cursor: default; }
.fish-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(max(59px, 17%), 1fr));
  gap: 12px 2cqw;
  padding: 7px 5px 10px;
  overflow-y: auto;
  overscroll-behavior: contain;
  scrollbar-width: thin;
  scrollbar-color: #a06437 transparent;
}
.sell .price { min-height: 28px; gap: 4px; font-size: clamp(12px, 2.5cqw, 15px); }
.sell .goods b { padding: 1px 4px; font-size: clamp(11px, 2.3cqw, 14px); }
.sell .goods.shiny::after { font-size: clamp(16px, 4.2cqw, 25px); }
.stall:has(.bulk) .merchant { height: min(19dvh, 32cqw); }
.bulk {
  grid-template-columns: 1fr;
  gap: 6px;
  padding-block: 14px;
  color: #482613;
  font-size: clamp(13px, 3.6cqw, 17px);
}
.bulk-head, .bulk-head label, .group-row, .group-row strong { display: flex; align-items: center; gap: 7px; }
.bulk-head { margin-bottom: 4px; }
.bulk-head label { margin-left: auto; cursor: pointer; font-size: .88em; }
.bulk input { width: 17px; height: 17px; accent-color: #914204; cursor: pointer; }
.group-row {
  padding: 7px 10px;
  min-height: 40px;
  border-radius: 7px;
  border: 1px solid var(--deep);
  background: linear-gradient(100deg, var(--light), #fff3d7 80%);
  cursor: pointer;
}
.group-row:not(.emptyGroup):has(:checked) { box-shadow: inset 0 0 0 2px var(--deep); }
.group-row.emptyGroup { opacity: .54; cursor: default; }
.gem { width: 13px; height: 13px; transform: rotate(45deg); border-radius: 3px; border: 1px solid var(--deep); }
.amount { font-size: .86em; font-weight: 700; }
.group-row strong { margin-left: auto; font-variant-numeric: tabular-nums; }
.bulk .purchase { max-width: none; margin-top: 4px; }
.detail label { text-align: center; font-size: .93em; }
.stepper { gap: clamp(3px, 1.25cqw, 9px); }
.step {
  display: grid;
  place-items: center;
  flex: 0 0 clamp(34px, 9cqw, 44px);
  min-height: 40px;
  border: 1px solid #975622;
  box-shadow: inset 0 1px #fff0ac, 0 2px #904c25;
  background: linear-gradient(#ffdc8c, #e8a14f);
  border-radius: 6px;
}
.step svg { width: 20px; }
.step:disabled { opacity: .45; cursor: default; }
.stepper input {
  appearance: none;
  min-width: 0;
  flex: 1;
  height: 40px;
  background: linear-gradient(#321809, #58351e) center / 100% 11px no-repeat;
  cursor: pointer;
  --handle: linear-gradient(90deg, #ffecb9, #efad59);
}
.stepper input::-webkit-slider-thumb {
  appearance: none;
  width: 16px;
  height: 30px;
  border-radius: 3px;
  border: 2px solid #87471c;
  background: var(--handle);
}
.stepper input::-moz-range-thumb {
  box-sizing: border-box;
  width: 16px;
  height: 30px;
  border-radius: 3px;
  border: 2px solid #87471c;
  background: var(--handle);
}
.stepper input:focus-visible { outline: 2px solid #95511e; outline-offset: 2px; border-radius: 6px; }
.checkout { justify-content: space-between; margin-top: 4px; font-weight: 900; }
.purchase {
  flex: 1 0 auto;
  min-height: 44px;
  max-width: 240px;
  padding-inline: 8px;
  color: #fff4c6;
  border: 2px solid #603623;
  border-radius: 8px;
  background: linear-gradient(#ab561c, #743414);
  box-shadow: inset 0 0 0 1px #ffd589, 0 2px #532811;
}
.purchase:disabled { background: #765d4d; cursor: default; }
@media (max-width: 420px) {
  .products { grid-template-columns: repeat(2, minmax(0, 36cqw)); }
  .balances { gap: 4px; }
  .balances span { padding: 0 6px; gap: 3px; }
  .worm { font-size: 18px; }
  .unit { margin-left: 0; }
  .product { gap: 5px; }
  .product h3 { font-size: 1.03em; }
  .unit { font-size: .82em; }
}
@media (max-height: 600px) {
  .stall:has(.detail, .bulk) .merchant { height: 0; border: 0; }
  .stall:has(.detail, .bulk) .notice { top: 4px; bottom: auto; z-index: 1; pointer-events: none; }
}
@media (max-height: 460px) {
  .stall { width: min(100%, max(284px, 88dvh)); }
  header, footer { padding-block: 3px; }
  .merchant { height: 34cqw; }
  .stall:has(.sell) .merchant { height: 0; border: 0; }
  .stall:has(.sell) .notice { top: 4px; bottom: auto; z-index: 1; pointer-events: none; }
  .fish-grid { grid-template-columns: repeat(auto-fill, minmax(65px, 1fr)); }
  .stock { padding-block: 10px; }
  .item { max-width: 96px; margin-inline: auto; }
  .price { min-height: 28px; }
}
@media (max-height: 360px) {
  .merchant { height: 31cqw; }
  .stock { padding-block: 7px; }
  .item { max-width: 69px; }
  .goods b { padding-block: 0; }
}
@media (max-height: 460px) and (min-width: 560px) {
  .stall:has(.detail) { width: min(100%, 660px); }
  .detail {
    display: grid;
    grid-template-columns: 1.1fr 1fr;
    grid-auto-flow: column;
    grid-template-rows: auto auto auto;
    gap: 6px 18px;
    padding: 12px 16px;
    font-size: 14px;
    align-items: center;
  }
  .detail p { grid-row: span 2; }
  .detail .step { flex-basis: 34px; }
  .stall:has(.bulk, .sell) { width: min(100%, 660px); }
  .bulk { grid-template-columns: repeat(2, 1fr); padding: 8px 16px; font-size: 14px; gap: 4px; }
  .bulk-head { grid-column: span 2; margin: 0; }
  .bulk .purchase { margin: 0; }
  .stepper { gap: 4px; }
  .checkout { margin-top: 0; }
}
@media (prefers-reduced-motion: no-preference) {
  button { transition: transform .16s; }
  @media (hover: hover) and (pointer: fine) {
    .item:enabled:hover { transform: translateY(-4px); }
    .quick-action:enabled:hover, footer button:hover, .close:hover { filter: brightness(1.18); }
  }
  button:enabled:active { transform: scale(.95); }
}
</style>
