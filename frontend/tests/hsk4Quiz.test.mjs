// Run with Node 22.6+ using node --experimental-strip-types --test tests/hsk4Quiz.test.mjs
import assert from 'node:assert/strict'
import { test } from 'node:test'
import { checkpoints } from '../src/data/hsk4Grammar.ts'
import { createBank, drawQuiz, normalize, steps } from '../src/data/hsk4Quiz.ts'

test('HSK 4 has 25 checkpoints and five exercise formats', () => {
  assert.equal(checkpoints.length, 25)
  assert.equal(steps.length, 5)
})

for (const { title, topics } of checkpoints) {
  test(title, () => {
    const bank = createBank(topics)
    const questions = bank.flat(2)
    assert.equal(questions.length, 50)
    assert.equal(new Set(questions.map(q => normalize(q.sentence))).size, 50)
    for (const step of steps) {
      assert.equal(questions.filter(q => q.kind === step.kind).length, 10)
    }
    for (const q of questions) {
      assert.ok(q.translation && q.explanation && q.pattern && q.answer)
      assert.doesNotMatch([q.prompt, q.translation, q.sentence, ...q.choices].join(''), /[@*]|undefined/)
      assert.match(q.sentence, /^[\p{Script=Han}，。、？！]+$/u)
      if (q.kind !== 'order') assert.equal(new Set(q.choices).size, q.choices.length)
      if (q.kind === 'order') {
        assert.equal(q.choices.join(''), q.sentence)
        assert.ok(q.choices.length >= 3)
      } else if (q.kind === 'repair') {
        assert.notEqual(normalize(q.prompt), normalize(q.answer))
        assert.equal(q.prompt.replace(q.mistake, q.target), q.answer)
      } else {
        assert.ok(q.choices.includes(q.answer))
        if (q.kind !== 'sentence') assert.equal(q.prompt.replace('____', q.answer), q.sentence)
      }
    }
    for (let i = 0; i < 30; i++) {
      const quiz = drawQuiz(bank)
      assert.equal(quiz.length, 25)
      const seen = new Set(quiz.map(q => q.sentence))
      assert.equal(seen.size, 25)
      quiz.forEach((q, index) => {
        assert.equal(q.kind, steps[Math.floor(index / 5)].kind)
        assert.ok(!seen.has(q.example.sentence))
        assert.equal(q.example.pattern, q.pattern)
        assert.ok(q.example.translation)
        if (q.kind === 'order') assert.notEqual(q.choices.join(''), q.answer)
      })
    }
  })
}
