<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { Check, Clock3, Mail, MailOpen, X } from 'lucide-vue-next'
import { economyApi, type GiftMail } from '../api/economy'
import { useEconomyStore } from '../stores/economy'
import { useAuthStore } from '../stores/auth'
import RewardIcon from './RewardIcon.vue'
import CitrusSpin from './CitrusSpin.vue'
import FishingDialog from './FishingDialog.vue'
import FoxLogo from './FoxLogo.vue'

const emit = defineEmits<{ open: [] }>()
const wallet = useEconomyStore()
const auth = useAuthStore()
const open = ref(false)
const now = ref(Date.now())
const claiming = ref<number | null>(null)
const error = ref('')
const itemIcons = {
  fishingBait: 'bait', premiumBait: 'premium', luckPotions: 'potion',
  dungeonTickets: 'ticket', skinKeys: 'key',
} as const
const messages = computed(() => (wallet.summary?.inbox ?? [])
  .filter(m => m.claimedAt || Date.parse(m.expiresAt) > now.value))
const pending = computed(() => messages.value.filter(m => !m.claimedAt).length)
const deadline = new Intl.DateTimeFormat('vi-VN', {
  timeZone: 'Asia/Ho_Chi_Minh', day: '2-digit', month: '2-digit', year: 'numeric',
  hour: '2-digit', minute: '2-digit', hourCycle: 'h23',
})

function refreshTime() {
  now.value = Date.now()
}

// Recheck on wake as mobile browsers suspend timers on background tabs.
watch(() => wallet.summary?.inbox, (inbox, _, cleanup) => {
  refreshTime()
  const timers = (inbox ?? []).filter(m => !m.claimedAt).map(m =>
    window.setTimeout(refreshTime, Math.max(0, Date.parse(m.expiresAt) - now.value)))
  cleanup(() => timers.forEach(timer => window.clearTimeout(timer)))
}, { immediate: true })
onMounted(() => document.addEventListener('visibilitychange', refreshTime))
onBeforeUnmount(() => document.removeEventListener('visibilitychange', refreshTime))

function show() {
  refreshTime()
  error.value = ''
  open.value = true
  emit('open')
  if (!pending.value && !wallet.loading) void wallet.loadSummary()
}

async function claim(mail: GiftMail) {
  if (claiming.value !== null || mail.claimedAt) return
  const owner = auth.user?.id
  claiming.value = mail.id
  error.value = ''
  try {
    const next = await economyApi.claimMail(mail.id)
    if (auth.user?.id === owner) wallet.applySummary(next)
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Chưa nhận được quà. Bạn thử lại nhé.'
    if (auth.user?.id === owner) await wallet.loadSummary()
  } finally {
    claiming.value = null
    refreshTime()
  }
}
</script>

<template>
  <button type="button" class="holyy-nav-pill holyy-nav-pill--parchment mail-trigger"
    title="Hòm thư" aria-haspopup="dialog" :aria-expanded="open"
    :aria-label="pending ? 'Hòm thư, ' + pending + ' quà chưa nhận' : 'Hòm thư'" @click="show">
    <Mail class="h-4 w-4" aria-hidden="true" />
    <span v-if="pending" class="badge">{{ pending }}</span>
  </button>
  <FishingDialog v-if="open" label="Hòm thư" @close="open = false">
    <section class="inbox">
      <div class="heading">
        <MailOpen aria-hidden="true" />
        <h2>Hòm thư</h2>
        <button class="close" aria-label="Đóng hòm thư" @click="open = false"><X :size="18" /></button>
      </div>
      <div class="letters">
        <CitrusSpin v-if="wallet.loading && !wallet.summary" page />
        <div v-else-if="!wallet.summary || wallet.summary.inbox === undefined" class="notice">
          <p>Chưa tải được hòm thư.</p>
          <button class="holyy-btn holyy-btn-primary" @click="wallet.loadSummary()">Thử lại</button>
        </div>
        <div v-else-if="!messages.length" class="notice">
          <MailOpen :size="38" aria-hidden="true" />
          <p>Hòm thư trống</p>
        </div>
        <article v-for="mail in messages" :key="mail.id">
          <div class="sender">
            <FoxLogo :size="40" />
            <div>
              <h3>{{ mail.title }}</h3>
              <small>Holyy · {{ mail.sentDate.split('-').reverse().join('/') }}</small>
            </div>
          </div>
          <p>{{ mail.body }}</p>
          <div class="gift">
            <div class="rewards">
              <strong><RewardIcon />{{ mail.rewardCoins.toLocaleString('vi-VN') }}</strong>
              <template v-for="(kind, key) in itemIcons" :key="key">
                <strong v-if="mail.items?.[key]"><RewardIcon :kind="kind" />{{ mail.items[key] }}</strong>
              </template>
            </div>
            <span v-if="mail.claimedAt" class="claimed" role="status"><Check :size="17" /> Đã nhận</span>
            <button v-else type="button" class="holyy-btn holyy-btn-primary receive"
              :disabled="claiming !== null" :aria-busy="claiming === mail.id"
              :aria-label="'Nhận quà ' + mail.title" @click="claim(mail)">
              <span :class="{ invisible: claiming === mail.id }">Nhận quà</span>
              <CitrusSpin v-if="claiming === mail.id" compact aria-hidden="true" />
            </button>
          </div>
          <small v-if="!mail.claimedAt" class="expiry">
            <Clock3 :size="15" class="shrink-0" aria-hidden="true" />
            <span>Nhận trước {{ deadline.format(new Date(mail.expiresAt)) }} <span class="whitespace-nowrap">(giờ Việt Nam)</span></span>
          </small>
        </article>
        <p v-if="error" role="alert">{{ error }}</p>
      </div>
    </section>
  </FishingDialog>
</template>

<style scoped>
.mail-trigger { position: relative; margin-left: auto; flex: none; overflow: visible; padding-inline: .65rem; }
.badge {
  position: absolute; top: -.56rem; right: -.45rem; display: grid; place-items: center;
  min-width: 1.25rem; height: 1.25rem; padding: 0 .2rem; border-radius: 1rem;
  background: #ce3310; border: 2px solid #fff4dc; color: white; font-size: .7rem; font-weight: 900;
}
.inbox {
  --line: #281b17; --paper: #fffaf1; --text: #34211a; --muted: #765641;
  --gold: #ffedc7; --edge: #e6b571; --ok: #146544; --warn: #a1330c;
  width: min(27rem, 100%); color: var(--text); border: 3px solid var(--line); background: var(--paper);
  box-shadow: 6px 6px #ef731b; max-height: 88dvh; display: flex; flex-direction: column;
}
:is(html.dark) .inbox {
  --line: #1b1519; --paper: #343037; --text: #fff4e5; --muted: #e0cdbb;
  --gold: #49392e; --edge: #a1724a; --ok: #86ebbb; --warn: #ffb98a;
}
.heading, .sender, .gift, .expiry, .claimed { display: flex; align-items: center; gap: .6rem; }
.heading {
  padding: .8rem 1rem; border-bottom: 2px solid var(--line);
  background: linear-gradient(105deg,#ff9a38,#ffcc80); color: #321b0e;
}
h2 { font-size: 1.18rem; font-weight: 900; }
.close {
  display: grid; place-items: center; margin-left:auto; width: 2.15rem; height: 2.15rem; cursor: pointer;
  background: #fff9ef; border: 2px solid var(--line); box-shadow: 2px 2px var(--line);
}
.letters { overflow: auto; overscroll-behavior: contain; padding: clamp(.85rem,4vw,1.25rem); }
article + article { margin-top: 1rem; padding-top: 1rem; border-top: 1px dashed var(--edge); }
h3, .notice, .claimed { font-weight: 800; }
small { font-size: .76rem; font-weight: 600; color: var(--muted); }
p { margin: .85rem 0; font-size: .93rem; line-height: 1.6; }
.gift { background: var(--gold); padding: .65rem; border: 1px solid var(--edge); flex-wrap: wrap; }
.rewards { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); width: 100%; gap: .4rem; }
.rewards strong {
  display: flex; justify-content: center; align-items: center; gap: .25rem;
  min-height: 2.8rem; background: var(--paper); border: 1px solid var(--edge);
  font-size: clamp(.87rem, 4.2vw, 1.1rem); font-weight: 900;
}
.rewards strong:only-child { grid-column: 1 / -1; }
.rewards :deep(.reward-icon) { height: 1.7em; width: 1.7em; }
.rewards :deep(.reward-ticket) { width: 2.5em; }
.receive { width: 100%; }
.receive, .claimed { margin-left: auto; }
.claimed { color: var(--ok); gap: .22rem; font-size: .85rem; }
.expiry, [role="alert"] { margin-top: .8rem; color: var(--warn); }
.notice { display: grid; place-items: center; padding: 1.75rem 0; color: var(--muted); }
@media (max-width:380px) {
  .gift { gap: .35rem; padding: .45rem; }
  .receive { padding-inline: .8rem; }
}
</style>
