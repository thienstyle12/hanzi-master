export interface Question {
  prompt: string
  choices: string[]
  correct: number
  pinyin: string
}

export const lanes = [.25, .54, .83]
export const gap = .23
export const gateWidth = .15
export const contactDistance = gateWidth / 2 + .03
export const pilotX = .22
export const period = 5
export const tickRate = 120
// Increase horizontal speed by half a percent per gate, capped at +20%.
// Rounding once per gate keeps the course in sync with FlightRun on the server.
export const gateTicks = (gate: number) => Math.round(period * tickRate * 200 / (200 + Math.min(gate, 40)))
const starts = [0]
for (let i = 0; i < 40; i++) starts.push(starts[i] + gateTicks(i))

export function courseTime(seconds: number) {
  const tick = seconds * tickRate
  if (tick >= starts[40]) return period * (40 + (tick - starts[40]) / gateTicks(40))
  const gate = starts.findIndex(t => t > tick) - 1
  return period * (gate + (tick - starts[gate]) / gateTicks(gate))
}
export const gates = lanes.map((y, i) => ({
  top: i ? lanes[i - 1] + gap / 2 : 0,
  bottom: 1 - y + gap / 2,
})).concat({ top: lanes[2] + gap / 2, bottom: 0 })

// Start rendering just off the wider mobile view, without changing the time
// the gate reaches the pilot (the server uses this same trajectory).
export const columnIndex = (seconds: number) => Math.floor((seconds - .65) / period)
export const columnX = (seconds: number) => 1.14 - (seconds - columnIndex(seconds) * period - 1.15) * .27

// Positions are fractions of the playfield, so phone and desktop see the same course.
export class Flight {
  tick = 0
  get elapsed() { return this.tick / tickRate }
  set elapsed(seconds: number) { this.tick = Math.round(seconds * tickRate) }
  y = .5
  speed = 0
  score = 0
  enteredGate = -1
  loss = ''
  private flying = false

  flap() {
    if (this.loss) return
    this.flying = true
    this.speed = -.5
  }

  advance(time: number, questions: Question[]) {
    // Match FlightRun's fixed steps so taps replay identically on the server.
    const target = Math.round(time * tickRate)
    const dt = 1 / tickRate
    while (!this.loss && this.tick < target) {
      this.tick++
      if (!this.flying && this.tick < 150) continue
      this.flying = true
      this.y += this.speed * dt + .825 * dt * dt
      this.speed = Math.min(.85, this.speed + 1.65 * dt)
      if (this.y < .035 || this.y > .965) {
        this.loss = 'Bay ra ngoài màn hình!'
        return
      }
      const distance = courseTime(this.elapsed)
      const offset = columnX(distance) - pilotX
      // Count the fuselage, leaving a little room for the wings and propeller.
      const index = columnIndex(distance)
      if (index < 0 || offset > contactDistance) continue
      if (offset < -contactDistance) {
        this.score = index + 1
        continue
      }
      const lane = lanes.findIndex(center => Math.abs(center - this.y) <= gap / 2 - .028)
      if (lane < 0) this.loss = 'Va vào cột!'
      else if (lane !== questions[index % questions.length].correct) this.loss = 'Nhầm cửa rồi!'
      else this.enteredGate = index
    }
  }
}
