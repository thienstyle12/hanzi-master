import type { GrammarTopic } from './hsk4Grammar'

export const steps = [
  { kind: 'choose', title: 'Chọn đáp án đúng', instruction: 'Chọn từ hoặc cấu trúc phù hợp nhất để hoàn thành câu.' },
  { kind: 'fill', title: 'Điền từ thích hợp', instruction: 'Gõ hoặc chạm vào một từ trong khung để điền vào chỗ trống.' },
  { kind: 'order', title: 'Sắp xếp lại câu', instruction: 'Chạm vào các cụm từ theo thứ tự. Chạm lại vào cụm đã chọn để gỡ.' },
  { kind: 'repair', title: 'Sửa lỗi sai trong câu', instruction: 'Thay từ dùng sai trong câu. Giữ nguyên những phần còn lại.' },
  { kind: 'sentence', title: 'Chọn câu đúng', instruction: 'Chọn câu đúng ngữ pháp và phù hợp với nghĩa tiếng Việt.' },
] as const
export const perKind = 5
type Kind = typeof steps[number]['kind']

export function normalize(value: string) {
  return value.normalize('NFKC').replace(/[\s,，。.!！?？、;；]/gu, '')
}

function shuffled<T>(values: T[]): T[] {
  const result = [...values]
  for (let i = result.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1))
    ;[result[i], result[j]] = [result[j]!, result[i]!]
  }
  return result
}

function buildQuestion(topic: GrammarTopic, kind: Kind, frameIndex: number, termIndex: number) {
  const [zh, vi] = topic.frames[frameIndex]!
  const [word, meaning] = topic.terms[termIndex]!
  const [target, mistake] = topic.options
  const source = zh.replace('@', word)
  const complete = (part: string) => source.replace('*', part).replace(/ /g, '')
  const sentence = complete(target)
  const translation = vi.replace('@', meaning).replace(/^./u, c => c.toUpperCase())
  const gap = kind === 'choose' || kind === 'fill'
  let choices: string[] = []
  if (kind === 'order') {
    choices = source.replace('*', target).split(' ')
  } else if (kind === 'sentence') {
    choices = topic.options.map(complete)
  } else if (gap) {
    choices = topic.options.slice(0, kind === 'fill' ? 3 : 4)
  }
  return {
    kind, sentence, translation, choices, target, mistake,
    prompt: gap ? complete('____') : kind === 'repair' ? complete(mistake) : '',
    answer: gap ? target : sentence,
    explanation: topic.rule,
    pattern: topic.pattern,
  }
}

// Each topic contributes two different sentences per kind. Rotate the terms so the
// two versions of a question also use different vocabulary.
export function createBank(topics: GrammarTopic[]) {
  return steps.map(({ kind }, i) => topics.map(topic => [
    buildQuestion(topic, kind, 0, i),
    buildQuestion(topic, kind, 1, (i + 2) % perKind),
  ] as const))
}

export function drawQuiz(bank: ReturnType<typeof createBank>) {
  return bank.flatMap(pairs => shuffled(pairs).map(pair => {
    const [question, example] = Math.random() < 0.5 ? pair : [pair[1], pair[0]] as const
    const choices = shuffled(question.choices)
    if (question.kind === 'order' && choices.join('') === question.answer) choices.reverse()
    return { ...question, choices, example }
  }))
}
