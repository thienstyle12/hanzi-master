<script setup lang="ts">
import { ref, watch } from 'vue'
import { Check, Copy, Plane, Shuffle, X } from 'lucide-vue-next'
import RewardIcon from '../components/RewardIcon.vue'
import HolyyPlane from '../components/flight/HolyyPlane.vue'
import FlightSky from '../components/flight/FlightSky.vue'
import { columnIndex, columnX, contactDistance, gates, gateWidth, lanes, period, pilotX } from '../components/flight/physics'
import { useFlight } from '../components/flight/useFlight'

const { level, capacity, invite, error, busy, room, flight, countdown, seconds, active,
  others, finished, question, column, missed, reset, enter, flap,
  replayLobby, readyRequested, readyUp, lastMiss } = useFlight()
const waiting = ref<HTMLElement>()
watch(replayLobby, visible => {
  if (visible) waiting.value?.scrollIntoView({ block: 'nearest' })
}, { flush: 'post' })
const maps = ['Thung lũng ngọc', 'Đồi hoa đào', 'Núi hoàng hôn', 'Đỉnh trăng xanh']
const copied = ref('')
async function copyRoom() {
  if (!room.value) return
  const code = room.value.code
  try {
    await navigator.clipboard.writeText(code)
    copied.value = code
  } catch {
    window.prompt('Sao chép mã phòng', code)
  }
}
</script>

<template>
  <div class="flight-home">
    <section class="poster">
      <div class="art">
        <FlightSky :level="level" />
        <div class="headline">
          <span>HSK {{ level }} &nbsp; ✦ &nbsp; {{ maps[level-1] }}</span>
          <h1>Phi công Holyy</h1>
        </div>
        <HolyyPlane class="cover-plane" />
      </div>
      <div v-if="!room" class="ticket">
        <h2><Plane /> Chọn chuyến bay</h2>
        <div class="fare">
          <strong>Bay đơn miễn phí</strong>
          <span>Đấu nhóm · 50 <RewardIcon /> / người</span>
        </div>
        <div class="options" aria-label="Cấp độ">
          <button v-for="n in 4" :key="n" :aria-pressed="level === n" :disabled="busy" @click="level=n">HSK {{ n }}</button>
        </div>
        <div class="options" aria-label="Số người chơi">
          <button v-for="(mode,i) in ['Chơi đơn','Chơi đôi','Ba người']" :key="i" :aria-pressed="capacity === i+1"
            :disabled="busy" @click="capacity=i+1">{{ mode }}</button>
        </div>
        <button class="primary" :disabled="busy" @click="enter()">
          {{ busy ? 'Đang chuẩn bị…' : capacity === 1 ? 'Cất cánh' : 'Tạo phòng ' + capacity + ' người' }}
        </button>
        <button class="random" :disabled="busy" @click="enter(true)"><Shuffle :size="18"/> Ghép ngẫu nhiên · 3 người</button>
        <form @submit.prevent="enter(false, invite.trim())">
          <input v-model="invite" maxlength="6" placeholder="Mã phòng" aria-label="Mã phòng" autocomplete="off" :disabled="busy" />
          <button :disabled="busy || invite.trim().length !== 6">Vào phòng</button>
        </form>
        <p v-if="error" role="alert">{{ error }}</p>
        <p class="tip">Chạm, nhấp chuột hoặc nhấn phím cách để bay qua chữ Hán đúng. Bay đơn chỉ tính điểm. Đấu nhóm, ai trụ lâu nhất sẽ thắng. Hòa thì hoàn phí. Rời trận đang bay tính là bỏ cuộc.</p>
      </div>
      <div v-else ref="waiting" class="ticket waiting" aria-live="polite">
        <h2 v-if="replayLobby && room.result">{{ room.result === 'WIN' ? 'Bạn thắng!' :
          room.result === 'DRAW' ? 'Hòa!' : room.result === 'CANCELLED' ? 'Ván đã hủy' : 'Bạn đã thua' }}</h2>
        <h2 v-else>{{ room.matchmaking ? 'Đang ghép trận…' : 'Phòng của bạn' }}</h2>
        <div v-if="room.credit" class="fare">
          <strong>{{ room.result === 'WIN' ? 'Tiền thưởng' : 'Hoàn phí' }} +{{ room.credit }} <RewardIcon /></strong>
        </div>
        <p v-if="room.result === 'CANCELLED'" role="alert">Có người mất kết nối hoặc thiếu xu. Chưa trừ phí.</p>
        <div v-if="replayLobby && lastMiss" class="solution"><strong lang="zh">{{ lastMiss.choices[lastMiss.correct] }}</strong>{{ lastMiss.prompt }}</div>
        <button v-if="!room.matchmaking" class="room-code" @click="copyRoom">
          {{ room.code }} <Check v-if="copied === room.code" /><Copy v-else />
        </button>
        <div class="seats">
          <div v-for="n in room.capacity" :key="n">
            <HolyyPlane :class="{ empty: n > room.players.length, standby: replayLobby && !room.ready.includes(n) }" />
            {{ room.players[n-1]?.self ? 'Bạn' : room.players[n-1]?.name ?? 'Đang chờ' }}
            <template v-if="replayLobby && room.players[n-1]">
              <div v-if="room.result && room.result !== 'CANCELLED'">★ {{ room.players[n-1].score }}</div>
              <span v-if="room.ready.includes(n)" class="ready">✓ Sẵn sàng</span>
              <span v-else class="pending">Chưa sẵn sàng</span>
            </template>
          </div>
        </div>
        <template v-if="replayLobby">
          <p class="tip">{{ room.players.length < room.capacity ? 'Mời thêm bạn bằng mã phòng bên trên.' :
            'Khi tất cả sẵn sàng, ván mới sẽ bắt đầu sau 3 giây.' }}</p>
          <button class="primary" :disabled="readyRequested" @click="readyUp">
            <template v-if="readyRequested">Đang chờ · {{ room.ready.length }}/{{ room.capacity }} sẵn sàng</template>
            <template v-else>Sẵn sàng · 50 <RewardIcon /></template>
          </button>
        </template>
        <template v-else-if="!active">
          <p>50 <RewardIcon /> / người</p>
          <p>{{ room.matchmaking ? 'Tìm phi công cùng cấp HSK.' : 'Gửi mã phòng cho bạn bè.' }}
            Đủ {{ room.capacity }} người sẽ tự động cất cánh.</p>
        </template>
        <p v-if="error" role="alert">{{ error }}</p>
        <button @click="reset">Rời phòng</button>
      </div>
    </section>

    <Teleport to="body">
      <div v-if="active && room && question" class="airspace" @pointerdown.prevent="flap" @contextmenu.prevent>
        <FlightSky :level="level" />
        <div class="course" :class="{ spectating: flight.loss && !finished }" :style="{ '--pilot-x': pilotX * 100 + '%' }">
          <div v-if="column && !countdown" :key="'gate-' + columnIndex(seconds)" class="column"
            :style="{ '--offset': columnX(seconds) - pilotX, '--gate-width': gateWidth, '--contact': contactDistance }">
            <div v-for="(gate,i) in gates" :key="i" class="post"
              :style="{top: gate.top*100+'%', bottom: gate.bottom*100+'%'}">
              <i>◆</i>
            </div>
            <div v-for="(choice,i) in column.choices" :key="i" class="choice"
              :class="{ flipped: column.pinyin && i === column.correct && flight.enteredGate === columnIndex(seconds) }"
              :style="{top: lanes[i]*100+'%', fontSize: 'min(5.3cqh,' + Math.min(6.1, 19/choice.length) + 'cqw)'}">
              <span class="hanzi" lang="zh">{{ choice }}</span>
              <span v-if="i === column.correct && flight.enteredGate === columnIndex(seconds)" class="reading" lang="zh-Latn">{{ column.pinyin }}</span>
            </div>
          </div>

          <template v-for="(p, i) in others" :key="p.number">
            <div v-if="!p.out" class="craft ghost" :class="'pilot-'+p.number"
              :style="{top:p.y*100+'%', '--trail': p.number * 1.5 + '%'}">
              <HolyyPlane :style="{ transform: 'rotate(' + p.angle + 'deg)' }" />
              <span class="callsign" :class="{ below: i === 1 }">{{ p.name }}</span>
            </div>
          </template>
          <div v-if="!flight.loss" class="craft mine" :style="{top:flight.y*100+'%'}">
            <div v-if="room.capacity > 1" class="pointer"></div>
            <HolyyPlane :style="{ transform: 'rotate('+Math.min(36,flight.speed*44)+'deg)' }" />
          </div>

          <div v-if="!countdown && !finished" :key="Math.floor(seconds/period)" class="prompt">
            {{ question.prompt }}
          </div>
          <div class="scores">
            <b>★ {{ flight.score }}</b>
            <span v-for="p in others" :key="p.number" :class="{ out:p.out }"><span class="pilot-name">{{ p.name }}</span> · {{ p.score }} {{ p.out ? '×' : '' }}</span>
          </div>
          <button class="exit" :aria-label="flight.loss ? 'Rời phòng' : 'Thoát chuyến bay'" @pointerdown.stop @click="reset">
            <X :size="18" /><span v-if="flight.loss && !finished">Rời phòng</span>
          </button>
          <div v-if="countdown" class="count-in">
            <strong>{{ countdown }}</strong>
            {{ room.capacity === 1 ? 'Chuẩn bị cất cánh' : 'Máy bay có dấu ▼ là của bạn' }}
          </div>
          <div v-else-if="!flight.loss && seconds < 1.8" class="hint">Chạm để bay lên</div>
          <div v-else-if="flight.loss && !finished" class="hint">{{ flight.loss }} {{ missed.prompt }} → {{ missed.choices[missed.correct] }} · Đang xem</div>
          <div v-if="error" class="connection">{{ error }}</div>
        </div>

        <div v-if="finished" class="veil" @pointerdown.stop>
          <section class="ticket results" role="dialog" aria-label="Kết quả">
            <h2>{{ room.result === 'WIN' ? 'Bạn thắng!' : room.result === 'DRAW' ? 'Hòa!' : flight.loss || 'Bạn đã bị loại' }}</h2>
            <div v-if="room.credit" class="fare">
              <strong>{{ room.result === 'WIN' ? 'Tiền thưởng' : 'Hoàn phí' }} +{{ room.credit }} <RewardIcon /></strong>
            </div>
            <div v-if="flight.loss" class="solution"><strong lang="zh">{{ missed.choices[missed.correct] }}</strong>{{ missed.prompt }}</div>
            <div class="totals">
              <b>★ Bạn · {{ flight.score }}</b>
              <span v-for="p in others" :key="p.number">{{ p.name }} · {{ p.score }}</span>
            </div>
            <button v-if="room.capacity === 1 || room.matchmaking" class="primary" @click="enter(room.matchmaking)">
              <template v-if="room.matchmaking">Ghép trận mới · 50 <RewardIcon /></template>
              <template v-else>Bay lại miễn phí</template>
            </button>
            <button @click="reset">Về sảnh</button>
          </section>
        </div>
      </div>
    </Teleport>
  </div>
</template>

<style scoped src="../components/flight/flight.css"></style>
