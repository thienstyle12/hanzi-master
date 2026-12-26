<script setup lang="ts">
import { fallbackSkin, skinImage } from '../data/skinImages'
import { onMounted, onUnmounted, ref } from 'vue'
defineProps<{ src: string }>()
const fox = ref<HTMLImageElement>()
const size = 40
let frame = 0
let reduced: MediaQueryList
let perch: HTMLElement | undefined
let target: HTMLElement | undefined
let departure = 0
let nextJump = 0
let lastCheck = 0
let facing = 1

function position(el: HTMLElement) {
  const r = el.getBoundingClientRect()
  return { x: r.left + Math.min(r.width * .5, 28) - size / 2, y: r.top - size + 3 }
}
function visible(el: HTMLElement) {
  if (!el.isConnected) return false
  const r = el.getBoundingClientRect()
  const { x, y } = position(el)
  return r.width >= size && r.height >= 32 && y > 72 && x > 0 && x + size < innerWidth
    && r.top < innerHeight - 12 && el.contains(document.elementFromPoint(x + size/2,r.top + 12))
}
function findTarget() {
  const elements = document.querySelectorAll<HTMLElement>('main :is(button:not(:disabled),a,article,.holyy-card)')
  const choices = Array.from(elements).filter(el => el !== perch &&
    !el.closest('.dungeon-stone,dialog,[role="dialog"],[aria-hidden=true]') && visible(el))
  if (perch) {
    const from = position(perch)
    const distance = (el: HTMLElement) => Math.hypot(position(el).x-from.x,position(el).y-from.y)
    return choices.filter(el => distance(el)>48).sort((a,b)=>distance(a)-distance(b)).slice(0,5)
  }
  return choices
}
function tick(now: number) {
  frame = requestAnimationFrame(tick)
  const image = fox.value
  if (!image || (!target && now-lastCheck < 60)) return
  lastCheck = now
  if (document.querySelector('dialog[open],[aria-modal="true"],.dungeon-stone')) {
    image.hidden = true
    target = perch = undefined
    return
  }
  if (perch && !visible(perch)) { perch = target = undefined; nextJump = now }
  if (!target && now >= nextJump) {
    const choices = findTarget()
    const choice = choices[Math.floor(Math.random()*choices.length)]
    if (!perch) perch = choice
    else target = choice
    departure = now
    nextJump = now + (perch ? 3000+Math.random()*3200 : 650)
  }
  image.hidden = !perch
  if (!perch) return
  let {x,y} = position(perch)
  let angle = Math.sin(now*.004)*3
  let stretch = 1 + .022*Math.cos(now*.005)
  if (target && visible(target)) {
    const to = position(target)
    const dx = to.x-x, dy = to.y-y
    const climb = dy < -65 && Math.abs(dx)<95
    const duration = Math.min(1350, 460 + Math.hypot(dx,dy)*1.1)
    const t = Math.min(1,(now-departure)/duration)
    facing = dx < 0 ? -1 : 1
    if (climb) {
      const step = t*6
      x += dx*t + Math.sin(step*Math.PI)*5
      y += dy*(Math.floor(step)+(1-Math.cos(step%1*Math.PI))/2)/6
      angle = 12*Math.sin(step*Math.PI)
    } else {
      x += dx*t
      y += dy*t - Math.min(110,48+Math.abs(dx)*.12)*4*t*(1-t)
      angle = facing*20*Math.sin(2*Math.PI*t)
      stretch = 1+.09*Math.sin(Math.PI*t)-.13*Math.sin(Math.PI*Math.max(0,t-.8)*5)
    }
    if (t===1) { perch=target; target=undefined }
  } else target = undefined
  image.style.transform = `translate3d(${x}px,${y}px,0) rotate(${angle}deg) scale(${facing/stretch},${stretch})`
}
function start() {
  cancelAnimationFrame(frame)
  if (fox.value) fox.value.hidden = true
  if (!reduced.matches) frame = requestAnimationFrame(tick)
}
onMounted(() => {
  reduced = matchMedia('(prefers-reduced-motion: reduce)')
  reduced.addEventListener('change',start)
  start()
})
onUnmounted(() => {
  cancelAnimationFrame(frame)
  reduced.removeEventListener('change',start)
})
</script>

<template>
  <Teleport to="body"><img ref="fox" hidden :src="skinImage(src)" @error="fallbackSkin" class="companion" alt="" aria-hidden="true" /></Teleport>
</template>

<style scoped>
.companion {position:fixed;top:0;left:0;width:40px;height:40px;object-fit:contain;pointer-events:none;
  z-index:24;user-select:none;transform-origin:50% 100%;filter:drop-shadow(0 2px 1px #310e1933)}
.companion[hidden] {display:none}
</style>
