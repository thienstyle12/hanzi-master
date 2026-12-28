<script setup lang="ts">
import AdventureChest from './AdventureChest.vue'
import { useId } from 'vue'
defineProps<{ level: string; banner?: boolean; backgroundOnly?: boolean }>()
const id = useId()
</script>

<template>
  <svg :viewBox="banner ? '0 70 420 154' : '0 0 420 300'" preserveAspectRatio="xMidYMid slice"
    class="adventure-scene" stroke="#301b21" stroke-linecap="round" stroke-linejoin="round" stroke-width="5" aria-hidden="true">
    <defs>
      <g :id="id+'-gem'">
        <path fill="#8848cb" d="M-18 0L-24 -53L0 -92L23 -56L15 0Z"/>
        <path fill="#d49bff" d="M-22 -53L0 -92L7 -50Z" stroke-width="3"/>
        <path fill="#ad71fa" d="M-22 -53L7 -50L4 0H-18Z" stroke-width="3"/>
        <path d="M-14 -42L-11 -20" stroke="#f6d6ff" />
      </g>
      <g :id="id+'-coral'" stroke-width="19" fill="none">
        <path d="M0 0L-5 -72M-3 -23L-31 -44L-32 -62M-4 -42L21 -61L25 -87M23 -69L41 -74" />
        <path d="M0 0L-5 -72M-3 -23L-31 -44L-32 -62M-4 -42L21 -61L25 -87M23 -69L41 -74" stroke="#ff705d" stroke-width="11"/>
      </g>
      <g :id="id+'-flower'" stroke-width="3">
        <path fill="#fff4cd" d="M0 -9C12 -31 23 -5 10 0C28 17 5 21 0 10C-5 27 -23 12 -10 0C-25 -8 -7 -26 0 -9Z"/>
        <circle r="6" fill="#ffb73f"/>
      </g>
    </defs>
    <g v-if="level==='HSK1'">
      <rect width="420" height="300" fill="#8be5eb" stroke="none"/>
      <circle cx="288" cy="80" r="54" fill="#fff391" stroke="none"/>
      <path d="M-9 78H35Q39 52 72 58C76 12 147 12 159 52Q185 51 194 73H233M276 114H308Q310 94 327 93Q351 48 394 92H432V212H-9" fill="#fff8d8" stroke="none"/>
      <path d="M-10 140L55 89L90 133L149 71L248 164L316 108L440 171V295H-10Z" fill="#75c2a0" stroke="#467874" stroke-width="4"/>
      <path d="M-10 172Q83 97 217 160T435 147V319H-10Z" fill="#85c64e" stroke="#3a663f"/>
      <path d="M241 186V106Q241 68 266 52L298 35L337 42L367 66V103L353 121V181H318V112Q326 77 301 76Q276 74 276 108V186Z" fill="#efa867"/>
      <path d="M242 127H275M247 97L277 105M258 61L282 86M298 39L301 75M338 45L320 82M364 91L325 99M320 129H352" fill="none" stroke-width="4"/>
      <path d="M235 93L242 58L273 33L314 26L346 38L372 63L370 104L357 120L347 73L317 63L277 60L261 74L255 104Z" fill="#81b83b"/>
      <path d="M-10 191Q75 160 161 191Q291 136 432 191V312H-10Z" fill="#badf60" stroke="#4c7435"/>
      <path d="M290 158C177 195 303 251 106 310H269Q316 271 283 217Q249 179 303 158Z" fill="#ffe29a" stroke="none"/>
      <path d="M-8 272L2 234L28 252L24 211L56 246L75 226L88 266L148 303H-8ZM330 305L386 253L411 259L430 200V311Z" fill="#4fa044"/>
      <use :href="'#'+id+'-flower'" transform="translate(51 269)"/>
      <use :href="'#'+id+'-flower'" transform="translate(233 198) scale(.65)"/>
      <use :href="'#'+id+'-flower'" transform="translate(393 264) scale(.8)"/>
      <path d="M17 171L10 156M24 169L29 154M371 158L380 148M347 286L357 277M119 282L116 272" stroke="#4a8339"/>
    </g>
    <g v-else-if="level==='HSK2'">
      <rect width="420" height="300" fill="#3a295c"/>
      <path d="M-10 136L52 2L145 49L223 90L270 52L345 35L440 101V228H-10Z" fill="#695393"/>
      <path d="M150 185L175 110L277 74L341 94L381 207Z" fill="#332743"/>
      <path d="M190 189L224 125L272 102L317 120L344 197Z" fill="#150f2a"/>
      <path d="M-5 225L114 159L299 170L425 151V310H-5Z" fill="#996158"/>
      <path d="M48 205L60 33L92 45L77 223ZM321 14L366 12L379 196H349Z" fill="#985129"/>
      <path d="M31 70L26 32L373 -7L391 31Z" fill="#c37439"/>
      <path d="M40 47L172 32M310 12L369 6M71 82L65 165M346 49L350 108" stroke="#f0ad62"/>
      <path d="M242 175L176 306M290 175L357 306" stroke="#352032" stroke-width="16"/>
      <path d="M242 175L176 306M290 175L357 306" stroke="#bfadbd" stroke-width="6"/>
      <path d="M220 201L311 200M201 233H327M172 280H362" stroke="#4e2534" stroke-width="12"/>
      <circle cx="241" cy="93" r="59" fill="#ffad3a" opacity=".19" stroke="none"/>
      <path d="M241 46V77"/>
      <rect x="225" y="75" width="32" height="44" rx="5" fill="#ffdc64"/>
      <path d="M221 76H261L252 63H230ZM222 111H260V121H222Z" fill="#a35730"/>
      <path d="M238 85V98" stroke="#fff8c6"/>
      <use :href="'#'+id+'-gem'" transform="translate(26 202) rotate(-7) scale(1.25)"/>
      <use :href="'#'+id+'-gem'" transform="translate(389 187) rotate(7) scale(1.4)"/>
      <use :href="'#'+id+'-gem'" transform="translate(369 181) rotate(-23) scale(.65)"/>
      <use :href="'#'+id+'-gem'" transform="translate(398 307) rotate(-18) scale(.85)"/>
      <use :href="'#'+id+'-gem'" transform="translate(35 312) rotate(-10)"/>
      <use :href="'#'+id+'-gem'" transform="translate(56 308) rotate(19) scale(.7)"/>
    </g>
    <g v-else-if="level==='HSK4'">
      <rect width="420" height="300" fill="#ff9865" stroke="none"/>
      <circle cx="262" cy="96" r="67" fill="#ffe587" stroke="#ffbb5c"/>
      <path fill="#d76a55" stroke="none" d="M0 85L77 56L191 164L320 92L390 125L420 113V300H0Z"/>
      <path fill="#bd6350" d="M-5 125H46V47H30L74 16L122 47H105V155H278V70H262L327 24L392 70H374V155H428V230H-5Z"/>
      <path fill="#633144" d="M25 48L74 12L125 48ZM251 71L326 19L402 71ZM300 207V143A26 26 0 0 1 352 143V207Z"/>
      <path stroke="#ffe6a1" stroke-width="13" d="M68 74V99M309 86V97M343 86V97"/>
      <path fill="#ffbf67" d="M-5 189Q71 163 213 202T425 184V305H-5Z"/>
      <path fill="#e38748" stroke="none" d="M0 279L420 240V300H0Z"/>
      <path stroke="#fff3bd" d="M149 51L162 56L175 49M177 34L191 40L204 34"/>
    </g>
    <g v-else>
      <rect width="420" height="300" fill="#41cddd" stroke="none"/>
      <path d="M79 0L15 225H86L115 0ZM222 0L148 223H166L237 0ZM337 0L273 219H373L365 0Z" fill="#95fff2" stroke="none" opacity=".48"/>
      <path d="M-10 11Q55 33 100 14T214 13T319 15T431 0V-15H-10" fill="#b6ffed" stroke="#24b8cc"/>
      <path d="M-10 174L44 128L128 200L288 157L338 179L428 105V275H-10Z" fill="#158cb2" stroke="#197da3"/>
      <path d="M-6 210Q145 152 241 199Q322 162 431 201V310H-6Z" fill="#ffe29a"/>
      <path d="M0 254Q69 220 166 245T420 240V305H-6Z" fill="#f8b267" stroke="none"/>
      <use :href="'#'+id+'-coral'" transform="translate(42 213) rotate(-5)"/>
      <use :href="'#'+id+'-coral'" transform="translate(371 200) scale(.8)"/>
      <use :href="'#'+id+'-coral'" transform="translate(400 316) rotate(-17) scale(.9)"/>
      <path d="M0 289Q-7 246 37 228L30 276L74 239Q75 269 52 289L96 282L96 307H-10Z" fill="#1ab48d"/>
      <g transform="translate(307 88) rotate(-12)">
        <path d="M-31 0Q-13 -32 20 -6L40 -21V18L19 5Q-10 29 -31 0Z" fill="#ff914c"/>
        <path d="M-4 -13L-2 12" stroke="#fff1d5" stroke-width="9"/>
        <circle cx="-16" cy="-1" r="3"/>
      </g>
      <g stroke="#cafff4" fill="#ffffff33" stroke-width="3">
        <circle cx="60" cy="78" r="13"/><circle cx="40" cy="51" r="7"/><circle cx="240" cy="128" r="9"/><circle cx="254" cy="97" r="5"/>
      </g>
      <path d="M205 233L219 252L243 248L228 268L233 289L211 279L188 290L193 266L175 252L199 252Z" fill="#f46b48"/>
    </g>
    <g v-if="!backgroundOnly" :transform="banner ? 'translate(79 56) scale(.64)' : undefined">
    <ellipse cx="143" cy="252" rx="80" ry="13" fill="#4c201d" stroke="none" opacity=".28"/>
    <image v-if="level==='HSK1' || level==='HSK4'" href="/skins/nha-tham-hiem.svg" x="39" y="39" width="214" height="225"/>
    <g v-else :transform="level==='HSK3' ? 'rotate(-12 136 160) translate(0 -16)' : ''">
      <path d="M155 210Q187 202 185 170Q195 126 236 146Q222 162 230 184Q239 234 160 234Z" fill="#ff8642"/>
      <path d="M186 167Q200 128 235 146Q220 156 228 182L215 173L207 186L201 165Z" fill="#ffebcb" stroke-width="3"/>
      <path d="M91 199H161L179 249H145L132 230H122L111 249H77Z" fill="#a64b2a"/>
      <path d="M102 148L67 190Q51 208 76 213L98 199V223Q128 230 159 223V198L181 210Q200 209 192 192L160 148Z" :fill="level==='HSK2' ? '#e16732' : '#1473a7'"/>
      <path d="M106 153L111 190H149L154 153M110 191V224M149 191V224" stroke="#422337" stroke-width="9" fill="none"/>
      <path d="M76 120Q47 78 61 52Q89 54 107 82H157Q182 51 204 52Q216 87 191 124L211 137L194 143L205 156L158 166L129 176L100 166L52 156L65 144L46 137Z" fill="#ff8140"/>
      <path d="M71 71L95 95L74 108ZM193 71L170 95L191 108ZM60 149Q84 132 105 143Q129 127 155 143Q182 133 199 151L132 173Z" fill="#ffe6c3" stroke="none"/>
      <g v-if="level==='HSK3'">
        <path d="M184 133Q221 130 217 73L229 60" fill="none" stroke-width="16"/>
        <path d="M184 133Q221 130 217 73L229 60" fill="none" stroke-width="8" stroke="#ffe042"/>
        <rect x="66" y="89" width="127" height="54" rx="22" fill="#ffe05a"/>
        <rect x="75" y="97" width="109" height="38" rx="15" fill="#a7e8fb" stroke-width="3"/>
        <path d="M88 113L98 104M162 127L175 114" stroke="white"/>
        <path d="M113 243L110 256L60 265L76 243ZM151 242L154 256L198 262L182 242Z" fill="#ffd73c"/>
      </g>
      <g v-else>
        <path d="M65 72L49 22L101 54M199 75L214 23L163 55" fill="#ff8240" />
        <path d="M62 39L72 66L87 55ZM202 40L192 65L181 55Z" fill="#ffebcb" stroke="none" />
        <path d="M72 88Q82 31 131 31Q179 31 188 88Z" fill="#ffad22"/>
        <rect x="64" y="76" width="131" height="18" rx="8" fill="#ffdd57"/>
        <circle cx="132" cy="68" r="24" fill="#694c3c"/><circle cx="132" cy="68" r="15" fill="#fff8ae"/>
        <path d="M100 239L44 166" stroke-width="15"/><path d="M100 239L44 166" stroke="#cf8138" stroke-width="7"/>
        <path d="M12 191Q39 134 90 139L52 165Z" fill="#acbad2"/>
      </g>
      <g fill="#251719" stroke="none">
        <ellipse cx="101" cy="118" rx="8" ry="11"/><ellipse cx="156" cy="118" rx="8" ry="11"/>
        <path d="M122 144Q129 140 137 144Q130 156 122 144Z"/>
      </g>
      <path d="M118 152Q123 158 129 151Q135 158 141 152" fill="none" stroke-width="3"/>
      <path d="M100 114H101M155 114H156" stroke="#fff" stroke-width="4"/>
    </g>
    <AdventureChest x="268" y="172" width="109" height="93"/>
    <path class="glint" d="M288 111Q288 146 313 147Q288 147 288 177Q286 147 262 147Q286 146 288 111ZM378 140Q378 157 394 158Q378 159 378 176Q377 159 361 158Q377 157 378 140" stroke="none" fill="#fff8ad"/>
    </g>
  </svg>
</template>

<style scoped>
.adventure-scene { display: block; width: 100%; }
@media (prefers-reduced-motion: no-preference) {
  .glint { animation: glimmer 1.8s ease-in-out infinite alternate; }
  @keyframes glimmer { to { opacity: .3; } }
}
</style>
