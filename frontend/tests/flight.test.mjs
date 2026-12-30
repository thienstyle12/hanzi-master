// node --experimental-strip-types --test tests/flight.test.mjs
import assert from 'node:assert/strict'
import { test } from 'node:test'
import { courseTime, Flight, gateTicks, lanes, period, tickRate } from '../src/components/flight/physics.ts'

const questions = [1, 0, 2, 1].map(correct => ({ correct, choices: ['云', '风', '雨'], prompt: '' }))

test('speed increases gradually up to 120% and all gates stay aligned', () => {
  let ticks = 0
  const f = new Flight()
  for (let i = 0; i < 52; i++) {
    assert.ok(Math.abs(600 / gateTicks(i) - (1 + Math.min(40, i) * .005)) < .002)
    ticks += gateTicks(i)
    assert.ok(Math.abs(courseTime(ticks / tickRate) - (i+1)*period) < 1e-8)
    steer(f, questions[i % 4].correct, ticks / tickRate, 60)
    assert.equal(f.loss, '')
    assert.equal(f.score, i+1)
  }
})

function steer(flight, lane, end, hz) {
  while (flight.tick < Math.round(end * tickRate) && !flight.loss) {
    if (flight.y >= lanes[lane] + .035 && flight.speed >= 0) flight.flap()
    flight.advance(Math.min(end, flight.elapsed + 1 / hz), questions)
  }
}

test('only the right lane reveals its reading, on entry and before scoring', () => {
  const f = new Flight()
  steer(f, 1, 4.16, 60)
  assert.equal(f.enteredGate, -1)
  steer(f, 1, 4.2, 60)
  assert.equal(f.enteredGate, 0)
  assert.equal(f.score, 0)
  steer(f, 1, 5, 60)
  assert.equal(f.score, 1)
  steer(f, 0, 8, 60)
  assert.equal(f.enteredGate, 0)
  steer(f, 0, 9.3, 60)
  assert.equal(f.enteredGate, 1)
})

test('each press gives a single impulse, gravity takes over and a long frame cannot bypass a loss', () => {
  const f = new Flight()
  f.advance(1, questions)
  assert.equal(f.y, .5)
  f.flap()
  f.advance(1.25, questions)
  assert.ok(f.y < .45)
  f.advance(7, questions)
  assert.ok(f.loss)
  assert.equal(f.score, 0)
})

for (const hz of [30, 60, 120]) {
  test('all three lanes reachable including top to bottom at ' + hz + ' Hz', () => {
    const f = new Flight()
    for (const [i, q] of questions.entries()) {
      steer(f, q.correct, (i+1)*period, hz)
      assert.equal(f.loss, '')
      assert.equal(f.score, i + 1)
    }
  })
}

for (const lane of [0, 2]) {
  test('wrong lane ' + lane + ' ends the game', () => {
    const f = new Flight()
    steer(f, lane, period, 60)
    assert.match(f.loss, /Nhầm/)
    assert.equal(f.enteredGate, -1)
    assert.equal(f.score, 0)
  })
}

test('hitting the post eliminates the pilot', () => {
  const f = new Flight()
  f.elapsed = 4.2
  f.y = .395
  f.advance(4.3, questions)
  assert.match(f.loss, /cột/)
})
