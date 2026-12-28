import type { DungeonSessionState } from '../api/dungeon'

export type BattlePhase = 'intro' | 'question' | 'resolving' | 'counter' | 'hit' | 'defeat'

export const bosses = {
  skeleton: ['Bộ Xương Khô', 'Nghe tiếng xương va vào nhau chứ? Ta ở ngay sau ngươi!'],
  reaper: ['Thần Chết', 'Một nhát lưỡi hái, linh hồn ngươi sẽ thuộc về ta!'],
  wolf: ['Sói Ác', 'Nghe tiếng tru chưa? Ngươi đã bị bao vây!'],
  lion: ['Sư Tử Bạo Chúa', 'Quỳ xuống trước vua thảo nguyên!'],
  tiger: ['Hổ Nanh Kiếm', 'Một cú vồ là đủ hạ ngươi!'],
  leopard: ['Báo Đốm', 'Thử chạy nhanh hơn móng vuốt của ta xem!'],
  bat: ['Ác Dơi', 'Trong bóng tối, ta nghe rõ cả nhịp tim ngươi!'],
  spider: ['Ác Nhện', 'Càng giãy giụa, tơ của ta càng siết chặt!'],
  crab: ['Cua Điên', 'Đôi càng này nghiền đá còn dễ như chơi!'],
  shark: ['Cá Mập Sáu Múi', 'Đáy biển sẽ là nơi ngươi dừng chân!'],
}

export function bossKind(level: string, final: boolean, guardian?: DungeonSessionState['finalBoss']) {
  if (level === 'HSK4') return final ? 'reaper' : 'skeleton'
  if (final) return guardian ?? (level === 'HSK2' ? 'spider' : level === 'HSK3' ? 'shark' : 'tiger')
  return level === 'HSK2' ? 'bat' : level === 'HSK3' ? 'crab' : 'wolf'
}
