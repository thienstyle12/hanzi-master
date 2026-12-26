import bank from '../data/studyExamples.json'

interface StudyTerm {
  hanzi: string
  pinyin: string
  meaningVi: string
  exampleSentenceZh: string | null
  exampleSentencePinyin: string | null
  exampleSentenceVi: string | null
}

// Keep separate senses apart when the same character has multiple readings.
const senseExamples: Record<string, string[]> = {
  '过:guò': ['过马路时要小心。', '我们过了桥就到了。'],
  '过:guo': ['你去过北京吗？', '你吃过正宗的北京烤鸭吗？'],
  '得:děi': ['我得回家了。', '你得多休息。'],
  '得:dé': ['他得了第一名。', '他得了一百分。'],
  '得:de': ['她跑得很快。', '他写得很好。'],
  '花:verb': ['我花了十块钱。', '买这件衣服花了多少钱？'],
  '花:noun': ['这朵花真漂亮！', '阳台上开着红花和黄花，真好看！'],
}

export function studyExamples(item: StudyTerm) {
  const words = item.hanzi.split('……').filter(Boolean)
  if (!words.length) return []
  const sense = item.hanzi === '花' ? (/tiêu|tốn/.test(item.meaningVi) ? 'verb' : 'noun') : item.pinyin
  const preferred = senseExamples[item.hanzi + ':' + sense]
  const candidates = bank.filter(({ zh }) => words.every(w => zh.includes(w)))
  if (preferred) candidates.sort((a, b) => Number(preferred.includes(b.zh)) - Number(preferred.includes(a.zh)))
  else candidates.sort((a, b) => Math.abs(a.zh.length - 9) - Math.abs(b.zh.length - 9))
  if (item.exampleSentenceZh && words.every(w => item.exampleSentenceZh!.includes(w))) {
    candidates.unshift({ zh: item.exampleSentenceZh, pinyin: item.exampleSentencePinyin ?? '', vi: item.exampleSentenceVi ?? '' })
  }
  const seen = new Set<string>()
  return candidates.filter(({ zh }) => {
    const key = zh.replace(/[^\p{Script=Han}0-9]/gu, '')
    if (seen.has(key)) return false
    seen.add(key)
    return true
  }).slice(0, 2).map(example => ({
    ...example,
    // Split into plain text nodes so lesson content never becomes HTML.
    parts: words.reduce((parts, word) => parts.flatMap(part =>
      part === word ? [part] : part.split(word).flatMap((text, i) => i ? [word, text] : [text])
    ), [example.zh]).filter(Boolean).map(text => ({ text, bold: words.includes(text) })),
  }))
}
