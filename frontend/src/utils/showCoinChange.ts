import coin from '../assets/minigames/fox-coin.svg'

// Native dialogs live above the page. A manual popover keeps the amount visible
// even when the selling dialog closes after the last fish is sold.
export function showCoinChange(delta: number) {
  if (!delta) return
  const amount = document.createElement('div')
  const canFloat = typeof amount.showPopover === 'function'
  if (canFloat) amount.popover = 'manual'
  amount.className = 'coin-change'
  amount.setAttribute('role', 'status')
  amount.textContent = (delta > 0 ? '+' : '−') + Math.abs(delta).toLocaleString('vi-VN')
  const icon = new Image()
  icon.src = coin
  icon.alt = 'Xu'
  icon.style.cssText = 'display:inline-block;vertical-align:-.18em;width:1.1em;height:1.1em;margin-left:.2em'
  amount.append(icon)
  amount.style.cssText = `
    position:fixed; inset:50% auto auto 50%; margin:0; z-index:99999; pointer-events:none;
    background:#351e14ed; color:${delta > 0 ? '#9dffbc' : '#ffaf91'};
    border:2px solid #ffc563; border-radius:999px; padding:.24em .66em;
    box-shadow:0 5px 18px #30120c40; font-weight:950; line-height:1.25;
    font-size:clamp(24px,5vw,38px); white-space:nowrap; transform:translate(-50%,-50%)`
  const host = canFloat ? document.body : document.querySelector('dialog[open]:last-of-type') ?? document.body
  host.append(amount)
  if (canFloat) amount.showPopover()
  const reduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches
  const motion = reduced ? [{ opacity: 1 }, { opacity: 0 }] : [
    { transform: 'translate(-50%,-50%) scale(.6)', opacity: 0 },
    { transform: 'translate(-50%,calc(-50% - 3vh)) scale(1.14)', opacity: 1, offset: .14 },
    { transform: 'translate(-50%,calc(-50% - 11vh)) scale(1)', opacity: 1, offset: .53 },
    { transform: 'translate(-50%,calc(-50% - 32vh)) scale(.92)', opacity: 0 },
  ]
  const animation = amount.animate(motion, { duration: 1450, easing: 'ease-out', fill: 'forwards' })
  animation.onfinish = animation.oncancel = () => amount.remove()
}
