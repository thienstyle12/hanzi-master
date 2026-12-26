<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref } from 'vue'

defineProps<{ label: string }>()
const emit = defineEmits<{ close: [] }>()
const dialog = ref<HTMLDialogElement>()
onMounted(() => dialog.value?.showModal())
onBeforeUnmount(() => dialog.value?.close())
</script>

<template>
  <Teleport to="body">
    <dialog ref="dialog" class="fishing-dialog no-snow-cap" :aria-label="label"
      @cancel.prevent="emit('close')" @click.self="emit('close')">
      <slot />
    </dialog>
  </Teleport>
</template>

<style scoped>
:global(html:has(.fishing-dialog[open])) { overflow: hidden; }
.fishing-dialog {
  width: 100%;
  height: 100%;
  max-width: none;
  max-height: none;
  background: transparent;
  color: inherit;
  border: 0;
  padding: 14px;
  overscroll-behavior: contain;
}
.fishing-dialog[open] { display: flex; align-items: center; justify-content: center; }
.fishing-dialog::backdrop { background: #121018aa; backdrop-filter: blur(4px); }
@media (prefers-reduced-motion: no-preference) {
  .fishing-dialog[open] { animation: arrive .18s ease-out; }
  @keyframes arrive { from { opacity: 0; transform: translateY(10px); } }
}
</style>
