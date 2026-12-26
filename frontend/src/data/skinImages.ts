// Profiles cached before the SVG rollout can still contain the old WebP path.
export function skinImage(url?: string | null): string {
  return url?.replace(/^(\/skins\/[\w-]+)\.webp$/, '$1.svg') || '/holyy-fox.svg'
}

export function fallbackSkin(event: Event) {
  const img = event.currentTarget as HTMLImageElement
  const src = img.getAttribute('src')
  if (!src || src === '/holyy-fox.svg') return
  img.src = /^\/skins\/[\w-]+\.svg$/.test(src) ? src.replace(/\.svg$/, '.webp') : '/holyy-fox.svg'
}
