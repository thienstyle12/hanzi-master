// node --experimental-strip-types --test tests/studyExamples.test.mjs
import { test } from 'node:test'
import assert from 'node:assert/strict'
import bank from '../src/data/studyExamples.json' with { type: 'json' }
import usage from '../src/data/studyUsage.json' with { type: 'json' }
import { meaningLines, studyExamples, usageNote } from '../src/utils/studyExamples.ts'

test('Each sense has a usage note and two distinct translated examples', () => {
  const pairs = new Map()
  for (const { terms, zh, vi, pinyin } of bank) {
    for (const term of terms ?? []) {
      assert.ok(vi.trim() && pinyin.trim(), zh)
      const [word] = term.split(':')
      for (const part of word.split('……').filter(Boolean)) assert.ok(zh.includes(part), term)
      if (!pairs.has(term)) pairs.set(term, new Set())
      pairs.get(term).add(zh.replace(/[^\p{Script=Han}0-9]/gu, ''))
    }
  }
  const keys = usage.flatMap(({ terms, note }) => {
    assert.ok(note.trim())
    return terms
  })
  assert.equal(new Set(keys).size, keys.length)
  assert.deepEqual(new Set(keys), new Set(pairs.keys()))
  for (const [key, sentences] of pairs) assert.equal(sentences.size, 2, key)
})

test('Group meanings without breaking word classes or units', () => {
  assert.deepEqual(meaningLines('(Động từ) Ấn, bấm, đè; kìm nén; (Giới từ) Theo, dựa theo'), [
    '(Động\u00a0từ) Ấn, bấm, đè\u00a0|', 'kìm nén\u00a0|', '(Giới\u00a0từ) Theo, dựa theo',
  ])
  assert.deepEqual(meaningLines('hào (= 1/10 tệ) / góc'), ['hào (=\u00a01/10\u00a0tệ)\u00a0|', 'góc'])
})

test('Match the intended reading and meaning, even if an unrelated example exists', () => {
  for (const [hanzi, pinyin, meaningVi, pattern] of [
    ['按', 'àn', 'Ấn, theo', /按红色|按规定/],
    ['种', 'zhòng', 'trồng', /种菜|种树/],
    ['只', 'zhī', 'con', /只.*[狗猫]/],
    ['生', 'shēng', 'Sống, chưa chín', /生的|生鱼/],
    ['花', 'huā', 'tiêu, tốn', /花.*钱/],
    ['省', 'shěng', 'tỉnh', /哪个省|云南省/],
  ]) {
    const item = { hanzi, pinyin, meaningVi, exampleSentenceZh: hanzi + '。' }
    assert.ok(usageNote(item))
    const examples = studyExamples(item)
    assert.equal(examples.length, 2)
    for (const ex of examples) {
      assert.match(ex.zh, pattern)
      assert.ok(ex.parts.some(p => p.text === hanzi && p.bold))
      assert.equal(ex.parts.map(p => p.text).join(''), ex.zh)
    }
  }
})

test('Highlight both parts of a paired conjunction', () => {
  for (const ex of studyExamples({ hanzi: '因为……所以……' })) {
    assert.deepEqual(ex.parts.filter(p => p.bold).map(p => p.text), ['因为', '所以'])
  }
})
