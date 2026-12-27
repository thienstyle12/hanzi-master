import { computed, watch } from 'vue'
import HanziWriter from 'hanzi-writer'
import { useEconomyStore } from '../stores/economy'
import './writingTheme.css'

const ink = { strokeColor: '#201a16', drawingColor: '#201a16', outlineColor: '#e8dccb', highlightColor: '#ce8a14' }
const chalk = { strokeColor: '#fffef5', drawingColor: '#ffffff', outlineColor: '#598579', highlightColor: '#ffe38a' }

export function useWritingTheme() {
  const economy = useEconomyStore()
  const chalkboard = computed(() => !!economy.summary?.chalkboardActive)
  const palette = computed(() => chalkboard.value ? chalk : ink)
  let current: HanziWriter | undefined

  // A direct visit may start a quiz before the account settings arrive.
  watch(palette, colors => {
    for (const key of Object.keys(colors) as (keyof typeof colors)[]) {
      current?.updateColor(key, colors[key], { duration: 0 })
    }
  })

  function createWriter(target: HTMLElement, char: string,
    options: NonNullable<Parameters<typeof HanziWriter.create>[2]> & { width: number; height: number; padding: number }) {
    // Hanzi Writer draws in a 1024-unit square, including the live user path.
    const innerSize = Math.min(options.width, options.height) - 2 * options.padding
    current = HanziWriter.create(target, char, {
      ...options, ...palette.value, drawingWidth: 10 * 1024 / innerSize,
    })
    return current
  }
  return { createWriter, chalkboard, palette }
}
