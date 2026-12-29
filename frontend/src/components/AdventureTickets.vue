<script setup lang="ts">
import RewardText from './RewardText.vue'
import RewardIcon from './RewardIcon.vue'
import { computed, ref } from 'vue'
import { Minus, Plus, X } from 'lucide-vue-next'
import { dungeonApi, type TicketBalance } from '../api/dungeon'
import { useEconomyStore } from '../stores/economy'
import FishingDialog from './FishingDialog.vue'

const props = defineProps<{ balance?: TicketBalance }>()
const emit = defineEmits<{ bought: [balance: TicketBalance, count: number] }>()
const wallet = useEconomyStore()
const open = ref(false)
const busy = ref(false)
const quantity = ref(1)
const error = ref('')
const coins = computed(() => props.balance?.coins ?? wallet.coins)
const price = computed(() => props.balance?.ticketPrice ?? 150)
const limit = computed(() => Math.min(99, Math.floor(coins.value / price.value)))
function show() {
  quantity.value = 1
  error.value = ''
  open.value = true
}
defineExpose({ show })
async function buy() {
  if (busy.value || quantity.value > limit.value) return
  busy.value = true
  try {
    const balance = await dungeonApi.buyTickets(quantity.value)
    wallet.updateWallet(balance.coins)
    emit('bought', balance, quantity.value)
    open.value = false
  } catch (e) {
    error.value = e instanceof Error ? e.message : 'Mua vé chưa thành công.'
  } finally { busy.value = false }
}
</script>

<template>
  <button type="button" class="ticket" aria-label="Mua vé thám hiểm" @click="show">
    <img src="/adventure-ticket.png" alt="Vé" />{{ balance?.tickets ?? '…' }}<Plus :size="22" :stroke-width="3"/>
  </button>
  <FishingDialog v-if="open" label="Mua vé thám hiểm" @close="!busy && (open = false)">
    <section class="counter">
      <header><strong>1 <RewardIcon kind="ticket" /> · {{ price }} <RewardIcon /></strong><button aria-label="Đóng" :disabled="busy" @click="open=false"><X/></button></header>
      <img class="pass" src="/adventure-ticket.png" alt=""/>
      <p>1 <RewardIcon kind="ticket" /> / người / trận</p>
      <div class="amount">
        <button aria-label="Giảm" :disabled="quantity <= 1 || busy" @click="quantity--"><Minus/></button>
        <input v-model.number="quantity" type="range" aria-label="Số vé" min="1" :max="Math.max(1,limit)" :disabled="limit < 2 || busy" />
        <button aria-label="Tăng" :disabled="quantity >= limit || busy" @click="quantity++"><Plus/></button>
      </div>
      <p v-if="error || !limit" role="alert"><RewardText :text="error || 'Số dư không đủ.'" /></p>
      <footer><b><RewardIcon /> {{ coins }}</b><button class="buy" :disabled="!limit || busy" @click="buy">Mua {{ quantity }} <RewardIcon kind="ticket" /> · <RewardIcon /> {{ quantity * price }}</button></footer>
    </section>
  </FishingDialog>
</template>

<style scoped>
button {cursor:pointer}
button:disabled{opacity:.5;cursor:default}
.ticket,.counter header,.counter footer,.amount{display:flex;align-items:center;justify-content:space-between;gap:10px}
.ticket{flex-shrink:0;margin-left:auto;background:linear-gradient(#573325,#321c18);border:2px solid #da9340;border-radius:30px;font-weight:900;color:#fff2cb;padding:4px 5px 4px 0;box-shadow:0 3px #5d311e;min-width:112px}
.ticket img{width:57px;margin:-6px 0 -5px -9px;transform:rotate(-10deg)}
.ticket svg,.amount button,.buy{color:#51250c;background:linear-gradient(#ffea9d,#ffae37);border-radius:50%;box-shadow:0 2px #af5923}
.ticket:hover img {transform:rotate(5deg)}
.counter {max-height:100%;overflow:auto;width:min(400px,100%);padding:18px;border:3px solid #663521;box-shadow:inset 0 0 0 3px #ffcd75,0 7px #492015;border-radius:24px;text-align:center;background:radial-gradient(#fff7da,#f9deb6);color:#482413}
.counter header{font-size:20px}
.counter p{font-size:13px;margin:8px auto}
.pass{width:52%;margin:12px auto;filter:drop-shadow(0 5px 4px #6c331333)}
.amount{margin:20px 0}
.amount button{padding:5px}
input{accent-color:#be4d17;min-width:0;flex:1}
.counter footer{padding-top:15px;border-top:1px solid #c98450;flex-wrap:wrap;font-size:14px}
.buy{padding:10px 12px;border-radius:12px;font-weight:900}
</style>
