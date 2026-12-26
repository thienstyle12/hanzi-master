<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref } from 'vue'

const format = new Intl.DateTimeFormat('vi-VN', {
  timeZone: 'Asia/Ho_Chi_Minh',
  hourCycle: 'h23',
  hour: '2-digit',
  minute: '2-digit',
})
const time = ref(format.format(new Date()))
let timer: number | undefined

function syncClock() {
  window.clearTimeout(timer)
  const now = Date.now()
  time.value = format.format(now)
  timer = window.setTimeout(syncClock, 60_000 - now % 60_000)
}

onMounted(() => {
  syncClock()
  document.addEventListener('visibilitychange', syncClock)
})
onBeforeUnmount(() => {
  window.clearTimeout(timer)
  document.removeEventListener('visibilitychange', syncClock)
})
</script>

<template>
  <time :datetime="time" title="Giờ Việt Nam" :aria-label="'Giờ Việt Nam ' + time"
    class="text-base font-black tabular-nums tracking-wide text-stone-700 dark:text-orange-100">{{ time }}</time>
</template>
