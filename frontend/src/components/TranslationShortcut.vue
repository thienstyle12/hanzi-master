<script setup lang="ts">
import { ref } from 'vue'
import { RouterLink } from 'vue-router'
import { ArrowRight, Camera, Languages, Mic, Type, X } from 'lucide-vue-next'
import { useCurriculumStore } from '../stores/curriculum'

const store = useCurriculumStore()
const card = ref<HTMLElement>()
const icon = ref<HTMLElement>()
const closing = ref(false)

async function dismiss() {
  if (closing.value || !card.value || !icon.value) return
  closing.value = true
  // Only one of the mobile and desktop menus is visible. When folded, aim at the handle.
  const menu = Array.from(document.querySelectorAll<HTMLElement>('[data-menu-trigger]'))
    .find(el => el.offsetWidth && !el.closest('[inert]'))
    ?? document.querySelector<HTMLElement>('.header-handle')

  if (menu && card.value.animate && !matchMedia('(prefers-reduced-motion: reduce)').matches) {
    const from = card.value.getBoundingClientRect()
    const to = menu.getBoundingClientRect()
    const x = from.left + from.width / 2
    const y = from.top + from.height / 2
    const dx = to.left + to.width / 2 - x
    const dy = to.top + to.height / 2 - y
    Object.assign(icon.value.style, { left: x + 'px', top: y + 'px' })
    card.value.animate([
      { transform: 'scale(1)', opacity: 1 },
      { transform: 'scale(.14)', opacity: 0 },
    ], { duration: 260, easing: 'ease-in', fill: 'forwards' })
    const flight = icon.value.animate([
      { opacity: 0, transform: 'scale(.65)' },
      { opacity: 1, transform: 'scale(1.1)', offset: .2 },
      { opacity: 1, transform: `translate(${dx * .38}px, ${dy * .68}px) rotate(-12deg)`, offset: .6 },
      { opacity: 0, transform: `translate(${dx}px, ${dy}px) scale(.2)` },
    ], { delay: 165, duration: 480, easing: 'ease-in-out' })
    if (matchMedia('(max-width: 1023px)').matches) {
      card.value.animate([{ height: from.height + 'px' }, { height: '0px', marginBottom: '-1rem' }],
        { delay: 260, duration: 380, easing: 'ease-in-out', fill: 'forwards' })
    }
    await flight.finished.catch(() => {})
    if (!card.value) return
    menu.animate([{ scale: 1 }, { scale: 1.14 }, { scale: 1 }], { duration: 230 })
  }
  store.setTranslationHidden(true)
  menu?.focus({ preventScroll: true })
}
</script>

<template>
  <div ref="card" class="relative lg:col-span-3">
    <button type="button" class="holyy-btn-icon absolute right-4 top-4 z-20 size-10"
      title="Cất thẻ Dịch vào menu" aria-label="Cất thẻ Dịch vào menu" @click="dismiss">
      <X :size="20" />
    </button>
    <RouterLink
      to="/translate"
      :inert="closing"
      class="holyy-card group relative h-full flex flex-col justify-between overflow-hidden p-5 sm:p-6 transition-transform duration-150 hover:-translate-x-0.5 hover:-translate-y-0.5 min-h-[235px]"
    >
      <div
        class="pointer-events-none absolute -right-3 -bottom-6 font-brush text-[120px] leading-none text-[#EA580C]/[0.08] select-none"
        aria-hidden="true"
      >
        译
      </div>

      <div class="relative z-10 flex items-center justify-between gap-2">
        <div class="flex h-12 w-12 items-center justify-center border-2 border-[#14110F] bg-[#EA580C] text-white shadow-[3px_3px_0_#14110F]">
          <Languages class="h-6 w-6" />
        </div>
      </div>

      <div class="relative z-10 my-3 space-y-2">
        <h2 class="text-xl font-black uppercase tracking-tight text-[#14110F] dark:text-white group-hover:text-[#EA580C] transition-colors">
          Dịch Trung ↔ Việt
        </h2>
        <p class="text-xs leading-relaxed text-stone-600 dark:text-stone-300">
          Dịch nhanh kèm Pinyin &amp; giải thích ngữ pháp chi tiết.
        </p>
        <div class="holyy-translation-options flex flex-wrap gap-1.5 pt-1 text-[11px] font-extrabold text-[#9A3412]">
          <span class="inline-flex items-center gap-1 border-2 border-[#14110F] bg-white px-2 py-1">
            <Type class="h-3 w-3 text-[#EA580C]" />
            Văn bản
          </span>
          <span class="inline-flex items-center gap-1 border-2 border-[#14110F] bg-white px-2 py-1">
            <Camera class="h-3 w-3 text-[#EA580C]" />
            Hình ảnh
          </span>
          <span class="inline-flex items-center gap-1 border-2 border-[#14110F] bg-white px-2 py-1">
            <Mic class="h-3 w-3 text-[#EA580C]" />
            Giọng nói
          </span>
        </div>
      </div>

      <span class="holyy-btn holyy-btn-primary relative z-10 w-full justify-center py-2.5 text-xs uppercase">
        Mở trình dịch
        <ArrowRight class="h-4 w-4 transition-transform group-hover:translate-x-0.5" />
      </span>
    </RouterLink>
    <Teleport to="body">
      <div ref="icon" aria-hidden="true"
        class="pointer-events-none fixed z-50 -mt-6 -ml-6 grid size-12 place-items-center border-2 border-black bg-[#EA580C] text-white opacity-0 shadow-[3px_3px_0_#14110F]">
        <Languages :size="24" />
      </div>
    </Teleport>
  </div>
</template>
