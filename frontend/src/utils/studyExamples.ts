import bank from '../data/studyExamples.json' with { type: 'json' }
import usage from '../data/studyUsage.json' with { type: 'json' }

interface Term {
  hanzi: string
  pinyin: string
  meaningVi: string
}

interface StudyTerm extends Term {
  exampleSentenceZh?: string | null
  exampleSentencePinyin?: string | null
  exampleSentenceVi?: string | null
}

interface Example {
  zh: string
  vi: string
  pinyin: string
}

// A shared character alone doesn't tell us whether 花 means a flower or spending money.
const readings = new Set('过得空重种干为着地只还长啊')
export function studyKey({ hanzi, pinyin, meaningVi }: Term) {
  const senses: Record<string, string> = {
    '回': /lần|lượt/i.test(meaningVi) ? 'times' : 'go',
    '头': /gia súc/i.test(meaningVi) ? 'unit' : 'body',
    '花': /tiêu|tốn/i.test(meaningVi) ? 'verb' : 'noun',
    '等': /chờ|đợi/i.test(meaningVi) ? 'wait' : 'list',
    '生': /chưa chín/i.test(meaningVi) ? 'raw' : 'verb',
    '家': /hậu tố|lượng từ/i.test(meaningVi) ? 'unit' : 'home',
    '分': /chia/i.test(meaningVi) ? 'divide' : 'time',
    '会': /cuộc họp/i.test(meaningVi) ? 'meeting' : 'can',
    '站': /trạm/i.test(meaningVi) ? 'stop' : 'stand',
    '两': /lạng/i.test(meaningVi) ? 'weight' : 'two',
  }
  if (senses[hanzi]) return hanzi + ':' + senses[hanzi]
  return readings.has(hanzi) ? hanzi + ':' + pinyin.trim().toLowerCase() : hanzi
}

const notes = new Map<string, string>()
const examplesByTerm = new Map<string, Example[]>()
for (const { terms, note } of usage) {
  for (const term of terms) notes.set(term, note)
}
for (const example of bank) {
  for (const term of example.terms ?? []) {
    const group = examplesByTerm.get(term) ?? []
    group.push(example)
    examplesByTerm.set(term, group)
  }
}

export function usageNote(item: Term) {
  return notes.get(studyKey(item)) ?? ''
}

// Semicolons separate senses. Keep synonyms, units (1/10) and parenthetical notes intact.
export function meaningLines(meaning: string) {
  const lines = meaning.replace(/\([^()]{1,16}\)/g, note => note.replace(/\s+/g, '\u00a0'))
    .split(/\s*[;；|]\s*|\s+\/\s+/)
    .map(line => line.trim())
    .filter(Boolean)
  return lines.map((line, index) => index < lines.length - 1 ? line + '\u00a0|' : line)
}

// Keep older cards outside the curriculum usable without overriding curated pairs.
function legacyExamples(item: StudyTerm, words: string[]) {
  const matches = (zh: string) => words.every(word => zh.includes(word))
  const examples: Example[] = []
  if (item.exampleSentenceZh && matches(item.exampleSentenceZh)) {
    examples.push({ zh: item.exampleSentenceZh, vi: item.exampleSentenceVi ?? '', pinyin: item.exampleSentencePinyin ?? '' })
  }
  for (const entry of bank) {
    if (matches(entry.zh) && !examples.some(e => e.zh === entry.zh)) examples.push(entry)
    if (examples.length === 2) break
  }
  return examples
}

export function studyExamples(item: StudyTerm) {
  const words = item.hanzi.split('……').filter(Boolean)
  if (!words.length) return []
  const examples = examplesByTerm.get(studyKey(item)) ?? legacyExamples(item, words)
  return examples.map(example => ({
    ...example,
    // Keep all highlighted segments as text, including both parts of 因为……所以…….
    parts: words.reduce((parts, word) => parts.flatMap(part =>
      part === word ? [part] : part.split(word).flatMap((text, i) => i ? [word, text] : [text])
    ), [example.zh]).filter(Boolean).map(text => ({ text, bold: words.includes(text) })),
  }))
}
