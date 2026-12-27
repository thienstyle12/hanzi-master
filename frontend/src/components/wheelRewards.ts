import board from '../assets/minigames/wheel-chalkboard.svg'
import coin from '../assets/minigames/fox-coin.svg'
import bait from '../assets/minigames/wheel-bait.svg'
import potion from '../assets/minigames/wheel-potion.svg'

export const wheelRewards: Record<string, { name: string; icon: string }> = {
  CHALKBOARD: { name: 'Bảng phấn', icon: board },
  COIN: { name: 'Đồng vàng', icon: coin },
  BAIT: { name: 'Mồi câu', icon: bait },
  LUCK_POTION: { name: 'Thuốc may mắn', icon: potion },
}
