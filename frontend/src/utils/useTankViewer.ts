import { nextTick, onBeforeUnmount, onMounted, ref } from 'vue'

export function useTankViewer(dismissPicker: () => boolean) {
  const phone = matchMedia('(max-width: 767px), (pointer: coarse) and (max-height: 600px)')
  const portrait = matchMedia('(orientation: portrait)')
  const mobile = ref(phone.matches)
  const viewing = ref(false)
  const viewer = ref<HTMLElement>()
  const scene = ref<HTMLElement>()
  const launch = ref<HTMLButtonElement>()
  const close = ref<HTMLButtonElement>()
  let session = 0
  let locked = false
  let previousOverflow = ''

  function syncMobile() { mobile.value = phone.matches }

  async function openViewer() {
    if (viewing.value) return
    const id = ++session
    previousOverflow = document.body.style.overflow
    document.body.style.overflow = 'hidden'
    viewing.value = true
    await nextTick()
    const el = viewer.value
    if (!el || session !== id) return
    close.value?.focus({ preventScroll: true })
    try {
      await el.requestFullscreen?.()
    } catch {
      // Keep the fixed viewport on browsers without element fullscreen.
    }
    if (session !== id) {
      if (document.fullscreenElement === el && !viewing.value) void document.exitFullscreen()
      return
    }
    const orientation = screen.orientation as ScreenOrientation & {
      lock?: (direction: 'landscape') => Promise<void>
    }
    if (!orientation?.lock) return
    try {
      await orientation.lock('landscape')
      if (session === id) locked = true
      else if (!viewing.value) orientation.unlock()
    } catch {
      // Portrait viewports use the rotated scene instead.
    }
  }

  function closeViewer() {
    if (!viewing.value) return
    session++
    dismissPicker()
    viewing.value = false
    document.body.style.overflow = previousOverflow
    if (locked) {
      locked = false
      screen.orientation.unlock()
    }
    if (document.fullscreenElement === viewer.value) void document.exitFullscreen().catch(() => {})
    nextTick(() => launch.value?.focus({ preventScroll: true }))
  }

  function fullscreenChanged(event: Event) {
    if (event.target === viewer.value && !document.fullscreenElement) closeViewer()
  }

  function handleEscape(event: KeyboardEvent) {
    if (!viewing.value || event.key !== 'Escape') return
    event.stopImmediatePropagation()
    if (!dismissPicker()) closeViewer()
  }

  // Undo the CSS quarter turn for both water taps and decoration dragging.
  function tankPoint(e: MouseEvent, rect: DOMRect) {
    const x = (e.clientX - rect.left) / rect.width
    const y = (e.clientY - rect.top) / rect.height
    return viewing.value && portrait.matches ? { x: y, y: 1 - x } : { x, y }
  }

  onMounted(() => {
    phone.addEventListener('change', syncMobile)
    document.addEventListener('fullscreenchange', fullscreenChanged)
    window.addEventListener('keydown', handleEscape, true)
  })
  onBeforeUnmount(() => {
    phone.removeEventListener('change', syncMobile)
    document.removeEventListener('fullscreenchange', fullscreenChanged)
    window.removeEventListener('keydown', handleEscape, true)
    closeViewer()
  })
  return { mobile, viewing, viewer, scene, launch, close, openViewer, closeViewer, tankPoint }
}
