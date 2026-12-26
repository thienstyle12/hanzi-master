import {writeFileSync} from 'node:fs'

// Run node --experimental-strip-types foxSkins.ts to regenerate the static artwork.
const ink = '#180f11', cream = '#ffe9cf', red = '#ed4038', gold = '#ffbd47'
const brown = '#753927', leaf = '#509c57', orange = '#ff8346', snow = '#fffcf4'
const path = (d:string, fill='none', w=3) => `<path d="${d}" fill="${fill}" stroke-width="${w}"/>`
const dot = (x:number,y:number,r:number,fill:string,w=3) => `<circle cx="${x}" cy="${y}" r="${r}" fill="${fill}" stroke-width="${w}"/>`
const group = (transform:string,body:string) => `<g transform="${transform}">${body}</g>`
function save(file:string, box:string, art:string) {
  writeFileSync(new URL('./public/'+file+'.svg', import.meta.url),
    `<svg xmlns="http://www.w3.org/2000/svg" viewBox="${box}" stroke="${ink}" stroke-linecap="round" stroke-linejoin="round">
${art.replaceAll('><','>\n<')}
</svg>\n`)
}

const outline = 'M165 599Q92 481 93 314Q94 182 127 154Q150 132 386 298Q495 227 596 301Q690 178 807 132Q871 109 881 326L860 455L796 573Q871 575 900 590Q878 633 845 663Q876 674 897 713L770 757L789 789Q736 786 668 807Q628 822 556 823Q502 822 488 868Q474 822 421 822Q330 820 279 804Q235 791 183 800L209 765L76 736Q93 704 130 687Q90 660 68 625Q102 608 165 599Z'
const logoHead =
  path(outline,orange,18) +
  path('M106 425Q94 235 134 162Q175 149 335 266L321 308L249 288L225 364L157 395L126 376Z M646 252Q780 126 828 141Q865 174 873 349L853 327L792 382L744 272L674 300Z',brown,0) +
  path('M166 474Q129 364 193 274L321 441Q278 492 218 528L170 483Z M710 431Q795 200 820 237Q862 304 838 447L790 538Z',cream,0) +
  path('M171 596Q192 552 215 524Q184 510 170 482Q190 453 233 444L215 396Q257 386 314 424M320 438Q254 335 191 271M712 427Q754 308 801 239M713 423Q748 380 792 380L786 425Q843 442 822 483L791 540L766 511L797 574', 'none',14) +
  path('M118 746Q137 711 200 696L177 671Q202 647 287 673L408 667Q500 628 592 666L708 656Q780 627 809 651L786 675Q834 680 863 721L765 756L790 790Q736 786 668 807Q628 822 556 823Q502 822 488 868Q474 822 421 822Q330 820 279 804Q235 791 183 800L209 765Z',cream,0) + path(outline,'none',18) +
  path('M245 594L442 618C430 715 252 735 245 594M548 613L737 575C731 708 561 709 548 613','#fff9ec',0) +
  path('M355 609C348 699 425 686 427 618ZM607 601C607 685 686 677 681 589Z','#302926',0) +
  path('M439 618L246 594Q259 711 367 694M549 613L737 575Q732 716 589 676M387 567L441 588M549 553Q641 401 679 491','none',14) +
  path('M465 657Q485 636 520 653Q505 702 465 657Z',ink,2) +
  path('M436 726Q458 756 594 700Q580 787 548 720','none',14) +
  path('M787 550L900 384L923 399L800 570Z',gold,13) +
  [[960,287],[933,342],[895,401],[856,462]].map(([x,y])=>dot(x,y,43,red,14)).join('') +
  path('M406 278C353 219 509 176 485 255Z',red,15) +
  path('M326 425C315 265 533 195 609 324Z','#3e3835',17) +
  path('M415 382Q400 306 436 268M471 261Q517 275 543 341','none',11) +
  path('M325 415Q449 359 607 321L620 355L331 458Z',cream,15)
const logoBody = path('M605 1197Q677 758 935 831Q1004 849 1027 886Q954 929 976 1024C1026 1260 730 1372 605 1197Z',orange,20) +
  path('M691 954Q825 731 1014 884Q944 921 967 1034L960 1141L936 1064L905 1085L884 1000L783 1045Q767 1000 791 918Z',cream,0) +
  path('M319 1090L610 1115Q681 1189 644 1264Q743 1383 548 1352L506 1249L423 1249L369 1355Q164 1384 284 1262Z',orange,20) +
  path('M249 1341Q259 1240 377 1321L363 1347L261 1353ZM548 1327Q625 1245 669 1328L672 1346L563 1348Z',brown,0) +
  path('M303 1313L291 1353M622 1316L634 1356','none',11) +
  dot(270,1080,53,brown,18)+dot(655,1080,53,brown,18)+
  path('M366 820H568L718 1020L623 1090L586 946L642 1145Q478 1197 305 1146L364 942L315 1080L218 1012Z','#64ac74',20)+
  path('M355 817L366 861Q468 842 465 901L453 1135L319 1118L315 1152Q479 1192 635 1149L623 1108Q599 1135 483 1132L494 902Q499 847 587 860L601 817Z M218 1012L251 979L325 1035L311 1071Q253 1052 218 1012Z M611 1044L691 990L718 1020L624 1080Z',cream,11)+
  [912,987,1063].map(y=>path(`M436 ${y}h84`,'none',32)+path(`M436 ${y}h84`,red,16)+dot(436,y,18,red,9)+dot(520,y,18,red,9)).join('')+
  path('M329 1038L389 1071L306 1233Q268 1244 233 1199Z',gold,15)+
  path('M329 1037Q404 1043 387 1073Q350 1086 329 1037ZM320 1082L253 1197M355 1096L287 1224','none',9)+
  path('M298 1080Q333 1119 368 1110Q379 1171 289 1106Z M350 1138L367 1234Q341 1249 318 1231Z',red,10)
save('holyy-fox','38 94 1018 1306',logoBody+logoHead)
save('holyy-head','38 94 995 796',logoHead)

const star = (x:number,y:number,s=1) => group(`translate(${x} ${y}) scale(${s})`,path('M0 -15L4 -5L15 -3L7 5L9 15L0 9L-10 14L-7 4L-15 -4L-5 -5Z',gold))
const flower = (x:number,y:number,color='#ffadbf') =>
  [0,72,144,216,288].map(a=>group(`rotate(${a} ${x} ${y})`,dot(x,y-7,5,color,1.5))).join('')+dot(x,y,4,gold,1)
const tail = `<style>@media(prefers-reduced-motion:no-preference){#tail{transform-origin:139px 184px;animation:wag 1.7s ease-in-out infinite alternate}@keyframes wag{to{transform:rotate(6deg)}}}</style>
<g id="tail">`+path('M113 183Q145 183 155 143Q164 100 216 117C191 131 224 201 161 202Q125 203 113 183Z',orange,4)+
  path('M155 151Q166 106 211 117Q198 127 202 157L187 142L175 156L171 138Z',cream,0)+'</g>'
const ear = path('M38 90Q7 65 19 9Q34 4 77 46Z',brown,4)+path('M31 78L21 42L31 48L38 28L62 54Z',orange,0)+
  path('M37 70Q23 50 29 25L58 59L48 54L51 67Z',cream,2)
type Mood = 'smile'|'joy'|'silly'|'dazed'|'cry'|'full'|'grumpy'
function face(mood:Mood, ears=true) {
  const eye = mood==='dazed'||mood==='silly'
    ? dot(62,80,16,snow)+dot(62,80,6,ink,0)+ dot(61,78,1.5,snow,0)
    : mood==='grumpy'||mood==='full'
    ? path('M42 73L78 79Q53 107 42 73Z',snow)+dot(60,82,6,ink,0)+path('M57 64L75 70','none',4)
    : path('M54 80C54 62 71 62 71 80C71 97 54 97 54 80Z',ink,2)+dot(60,74,3,snow,0)+
      path(mood==='cry'?'M52 61L68 54':'M55 59Q61 55 66 58','none',4).replace('stroke-width','stroke="#fff3ce" stroke-width')
  const side = eye+path('M36 94Q45 88 57 94Q48 104 36 94Z','#ffaf91',0)
  const mouth = mood==='silly'||mood==='joy'||mood==='grumpy'
    ? path('M75 99Q89 110 106 99Q91 133 75 99Z','#fe8391')+path('M70 100Q81 106 90 96Q98 107 111 100')
    : mood==='dazed'||mood==='cry'?path('M82 107Q90 100 99 107M90 96V103')
    : path('M75 101Q84 107 90 96Q97 107 105 101')
  return (ears?ear+group('translate(180 0) scale(-1 1)',ear):'')+
    path('M26 78Q35 39 68 34L63 25L86 33L80 22L106 32Q146 36 154 77L172 88L160 99L169 107L147 110L151 118Q116 118 90 130Q70 120 29 118L34 111L12 108L21 98L8 89Z',orange,4)+
    path('M20 107L34 98L25 92Q50 83 67 94Q91 78 113 94Q133 83 153 92L145 98L160 106L140 109L144 116Q113 116 90 127Q70 117 35 116L42 108Z',cream,0)+
    side+group('translate(180 0) scale(-1 1)',side)+mouth+path('M84 92Q90 87 97 92Q91 103 84 92Z',ink,2)
}
const feet = path('M65 177H146L156 222Q146 231 123 226L112 204H99L87 226Q61 230 56 223Z',orange,4)+
  path('M58 223Q65 200 88 221L85 225H62ZM124 222Q142 202 153 222L146 225H126Z',brown,0)
const paw = (x:number,y:number) => dot(x,y,11,brown,4)
const wave = (color:string) => path('M79 130L52 165Q34 163 18 135L36 124L49 139L62 126Z',color,4)+
  paw(26,127)+dot(17,120,4,brown,2)+dot(25,115,4,brown,2)+dot(34,119,4,brown,2)+dot(26,129,5,'#ffb892',1)
const belt = (color=brown) => path('M63 160Q105 170 148 160L150 174Q102 183 61 174Z',color)+dot(105,171,7,gold,2)
const robe = (color:string,trim:string) => path('M74 112L135 112L178 161L155 178L141 151L156 201Q108 215 54 201L68 150L50 177L31 160Z',color,4)+
  path('M75 119L105 154L135 119L146 127L113 166L115 197L153 192L155 202L56 202L58 192L103 197L103 166L66 128Z M31 160L40 149L56 164L49 176Z M156 176L149 165L169 149L178 161Z',trim,2)
type Look={color:string;trim:string;mood?:Mood;hat?:string;front?:string;back?:string;action?:string;legs?:string;outfit?:string;noEar?:boolean}
const head = (mood:Mood='smile',ears=true)=>group('translate(23 12) scale(.91 .87)',face(mood,ears))
function suit(name:string, s:Look) {
  save('skins/'+name,'0 0 220 240',tail+(s.back??'')+(s.legs??feet)+
    (s.outfit??(paw(41,168)+paw(164,168)+robe(s.color,s.trim)))+
    (s.action??'')+head(s.mood,!s.noEar)+(s.hat??'')+(s.front??''))
}
const scarf=(color:string) => path('M62 115Q103 131 149 115L148 130Q100 151 62 129Z M137 125Q158 118 173 125T204 123L195 135L205 144Q184 149 172 142L138 136Z',color)
const hat=(color:string,trim:string)=>path('M48 58Q50 17 104 17Q152 14 160 58Z',color,4)+path('M51 43Q104 35 156 44L162 58H47Z',trim)+
  path('M22 66Q18 49 101 49Q174 45 187 63L178 73Q90 48 29 74Z',color,4)
const glasses=(y:number,fill:string) => path(`M95 ${y}q9 -9 20 0M54 ${y}l-20 -6M154 ${y}l22 -6`)+dot(77,y,19,fill,4)+dot(132,y,19,fill,4)+
  path(`M66 ${y-4}l7 -7M121 ${y-4}l7 -7`,'none',3).replace('stroke-width','stroke="#fff" stroke-width')
const magic=path('M168 187L177 121L183 124L174 188Z',brown)+star(180,121,1.2)
const lantern=(x:number,y:number)=>group(`translate(${x} ${y})`,path('M-7 -21H7V20H-7ZM0 20V31',gold)+dot(0,0,16,red)+star(0,0,.66))
const leaves = path('M81 50Q47 53 49 26Q69 22 88 34L96 9Q116 14 106 34Q130 14 155 35Q148 48 121 44L139 61L104 51L85 59Z',leaf)
const redCap=path('M56 51Q105 -3 159 32Q181 45 181 84L147 45Z',red,4)+dot(180,82,13,snow)+
  path('M52 46Q57 35 67 38Q81 26 93 33Q106 25 121 33Q133 29 143 39Q167 39 161 61Q145 57 137 59Q119 53 109 55Q97 50 82 56Q70 53 57 60Q45 63 52 46Z',snow)
const boots = path('M66 200H93V226H53Q49 211 66 207ZM118 200H146L148 207Q166 214 158 226H118Z',brown,4)
const bag = path('M61 202L67 149H147L154 202Q102 215 61 202Z','#80523d')+path('M76 154L66 120H78L91 154ZM121 154L132 120H144L135 154Z',brown)+path('M75 172H104V196Q76 197 75 172','#b68151')
const thermos = path('M117 166H149L145 200H121Z M114 160H152V167H114Z',snow)+path('M119 175H148L146 187H120Z','#bf8a56')+paw(154,178)
suit('cung-thu',{color:'#ac4934',trim:gold,
  back:[0,1,2].map(i=>group(`translate(${i*8} 0)`,path('M136 155L167 95L168 82L173 87L179 85L176 97L167 98',cream,2))).join(''),
  hat:path('M37 58Q86 31 170 58L169 71Q109 49 37 70Z M168 57L199 50L186 61L207 72L184 76L168 67Z','#b2392e'),
  front:path('M70 122L134 191L142 185L80 120Z',brown)+belt()+path('M20 103L45 153L20 202')+path('M20 103Q-10 151 20 202Q5 153 20 103Z','#a96939')+path('M8 153H74L65 149V157L74 153',gold,2)+paw(39,159)})
suit('mot-sach',{color:'#db963f',trim:cream,action:wave('#db963f')+bag+scarf('#b63832'),hat:glasses(82,'#ffecc744'),front:thermos})
suit('nha-tham-hiem',{color:'#ca9b5a',trim:cream,legs:feet+boots,
  action:belt()+scarf(red)+path('M73 143H99V159H73ZM114 143H137V159H114Z','#debe7e'),
  hat:hat('#dbb273','#865437')+dot(105,41,11,gold)+path('M98 47L111 35L106 45Z',snow,1),
  front:group('rotate(-16 147 177)',path('M129 154H164V183H129Z','#57606a')+dot(136,181,11,'#9dbcca')+dot(158,181,11,'#9dbcca'))})
suit('du-hanh-thoi-gian',{color:'#829baa',trim:'#89fbf1',legs:feet+boots,
  action:path('M69 145L80 126L104 137L128 126L140 145L108 169Z','#e8eff2')+belt('#637280')+scarf('#65ddd9')+
    path('M62 130L51 145L32 138L53 118ZM145 130L159 145L179 138L155 118Z','#cad9e3')+dot(106,146,7,'#44dce3'),
  hat:path('M36 54L55 45L98 47L109 49L158 46L174 57L160 71L115 69L105 61L94 68L47 68Z','#bbd3da',4)+path('M50 51L91 52L84 62H50ZM119 54L155 51L158 62L127 63Z','#66dded',2)})
suit('le-hoi-trung-thu',{color:'#e68a2b',trim:'#3f8580',mood:'joy',
  hat:path('M71 40C30 -6 88 -6 87 40M122 40C118 -6 172 -5 138 45Z',cream)+path('M67 11L79 35M143 11L130 35','none',5).replace('stroke-width','stroke="#ef9a8a" stroke-width')+dot(105,38,11,gold),
  front:path('M44 179L27 113','none',5)+star(27,108,1.69)+dot(27,108,8,cream,2)+dot(132,165,15,'#c17a2a')+star(132,165,.65)})
suit('mua-he',{color:'#43bcbc',trim:snow,mood:'joy',action:path('M89 121L83 183H127L119 121Z M60 179H151L154 205H115L104 193L96 205H57Z','#ff8a6b')+flower(63,152,gold)+flower(146,147)+flower(103,138,snow),
  hat:hat('#eab868','#bf8651')+glasses(50,'#583737')+flower(152,39),
  front:path('M10 148L30 115L60 154Q35 172 10 148Z',leaf)+path('M15 144L30 115L55 150Q32 161 15 144Z',red,2)+path('M26 138V139M34 144V145M36 134V135')})
suit('phi-hanh-gia',{color:'#f5ebe0',trim:'#e28856',back:path('M118 111L180 119L174 189L112 187Z','#aeb6c2'),legs:boots,
  action:wave(snow)+belt('#ab7261')+star(128,146,.8),
  hat:dot(105,74,73,'#bae5fd25',5)+dot(37,85,11,snow)+dot(174,85,11,snow)+
    path('M51 43Q57 28 79 19','none',7).replace('stroke-width','stroke="white" stroke-width')})

suit('thu-am-ap',{color:'#9a5733',trim:'#dda44a',legs:boots,hat:hat('#d9a760','#9a4c22')+flower(145,42,'#e56921'),
  action:bag+scarf('#c65727'),front:[0,1,2,3,4].map(i=>dot(44+i*17,165-(i%2)*15,13,i%2?gold:'#e76c28')).join('')+
    path('M27 164Q70 173 124 164L113 199Q68 203 40 196Z','#c1834c')+path('M37 180H118M51 170L58 197M73 171V199M96 169L91 197','none',2)+paw(127,179)})
suit('chiem-tinh-phap-su',{color:'#2e3976',trim:'#edb750',action:belt('#344179')+star(81,147,.6)+star(130,187,.8),
  hat:path('M65 43L69 14L103 7L142 17L141 48L102 44Z','#23376d',4)+star(102,28,1.1)+
    path('M69 26L35 47L24 90M141 29L176 48L184 86','none',2)+dot(24,92,6,gold)+dot(185,88,6,gold),
  front:lantern(24,121)+path('M124 182L139 135L143 136L131 184Z',gold)+star(142,132,.76)})
suit('em-be-lan',{color:'#cf3827',trim:gold,
  back:path('M124 121Q185 165 207 180L179 194L152 179Z',red,4),
  hat:path('M40 68Q31 28 84 20L102 9L125 18Q175 21 172 65Q101 38 40 68Z',red,4)+
    dot(74,40,24,gold)+dot(136,40,24,gold)+dot(74,40,18,snow)+dot(136,40,18,snow)+dot(80,43,10,ink)+dot(130,43,10,ink)+
    path('M40 69Q53 49 83 58Q104 39 126 58Q158 49 171 69Q130 61 105 68Q70 61 40 69Z',gold)+dot(105,46,8,red),
  front:lantern(29,192)+star(105,147,.8)})
suit('giang-sinh-an-lanh',{color:'#c7312a',trim:snow,legs:boots,mood:'joy',hat:redCap,
  back:path('M155 135Q149 103 163 97L188 119L190 87Q216 89 193 131Z',red)+path('M153 129Q202 109 204 168Q189 183 155 169Z','#c48d4e'),
  action:wave(red)+scarf('#42834e')+belt(),front:path('M116 159H160V196H116Z',leaf)+path('M112 154H164V165H112ZM133 153H145V197H133Z',gold)})
suit('halloween',{color:'#443369',trim:'#ae74db',mood:'joy',
  hat:path('M30 59L59 40L91 5L159 19L171 31L133 26L146 50L186 65Q113 53 30 59Z','#433152',4)+path('M60 41L146 45L151 55L55 52Z',orange)+star(141,45,.9)+star(171,33,.6),
  front:magic+path('M14 185Q24 137 58 182')+dot(35,191,23,'#f57a20')+path('M19 184L29 188H21ZM49 183L48 189H39ZM26 199L32 196L40 200L46 197',ink,2)})
suit('holyy-choi-tet',{color:'#da3928',trim:gold,
  hat:path('M40 61Q97 24 167 56L163 68Q102 40 42 75Z','#bf2a28')+flower(152,55,gold)+flower(136,44,gold),
  front:path('M66 185L16 106M46 158L16 145M39 143L38 116','none',4)+flower(18,105,gold)+flower(38,116,gold)+flower(15,144,gold)+flower(126,153,gold)+flower(85,181,gold)+
    group('rotate(-12 32 173)',path('M17 156H47V195H17Z',red)+star(32,174,.65))})
suit('le-hoi-anh-dao',{color:'#f5acbc',trim:cream,
  back:path('M103 35Q178 -24 218 75Q158 36 103 35Z','#ffa7b2')+path('M122 23L176 47L198 28M177 46L168 14M176 46L213 56','none',2),
  action:belt(cream)+flower(78,149)+flower(128,187)+flower(152,154),
  hat:flower(132,40)+flower(153,48)+flower(140,59,snow),
  front:path('M145 180L182 44M42 179L23 114','none',4)+dot(29,139,9,leaf)+dot(25,122,9,snow)+dot(21,105,9,'#ffa9bb')})
suit('ngoc-hoang-dai-de',{color:'#dd922f',trim:'#c73c27',
  hat:path('M75 43L80 9L127 10L136 44Z',gold,4)+path('M63 8H142L156 19H70Z','#efa82b')+star(105,28,.8)+
    [72,81,90,116,125,134,144].map(x=>path(`M${x} 18V46`,'none',1.6)+dot(x,47,3,gold,1)).join(''),
  action:belt('#b24b25')+star(105,178,.9),
  front:path('M43 170Q70 138 101 149Q139 137 164 170L147 198L111 167L99 167L64 198Z',gold,4)+path('M60 186L82 151M150 186L128 151','none',3)+paw(97,152)+paw(111,153)})

// Fruit suits use a smaller face opening, without the usual tunic or ears.
const fruitFace=(mood:Mood)=>group('translate(46 54) scale(.65 .58)',face(mood,false))
const arms=path('M62 138Q43 132 28 159Q31 174 46 165L60 158M153 139Q175 133 188 161Q185 175 169 165L151 159Z',orange,4)
const berry='M106 41Q178 35 181 111Q178 165 123 207Q103 220 84 206Q14 159 32 92Q43 42 106 41Z'
const berrySeeds=[[47,85],[65,68],[78,181],[145,171],[95,158],[132,149],[48,131],[158,90],[160,114],[121,186],[100,194],[66,148]]
save('skins/dau-ngao-ngo','0 0 220 240',tail+
  path('M67 160L38 179L22 164Q5 168 11 184L49 202L87 189ZM118 181L141 209L132 224Q110 230 106 219L98 196Z',orange,4)+
  path('M62 147Q22 142 12 111L23 105L54 123M147 128L198 114L206 127Q187 149 145 145',orange,4)+paw(18,109)+paw(202,118)+dot(12,100,4,brown,2)+dot(21,98,4,brown,2)+dot(194,109,4,brown,2)+dot(204,107,4,brown,2)+
  path(berry,red,4)+berrySeeds.map(([x,y])=>path(`M${x} ${y}q-6 -12 2 -9q5 3 -2 9`,gold,1.4)).join('')+
  path('M44 120L76 124L67 147L98 133L110 146L122 130L147 138L142 119Z',leaf)+
  fruitFace('silly')+leaves+path('M97 32Q114 -5 131 14L116 23L106 37Z',leaf))
const pineapple='M50 86Q62 54 100 56Q150 51 162 93L170 165Q170 210 105 212Q38 211 40 165Z'
save('skins/mat-phuong-huong','0 0 220 240',tail+feet+arms+
  path('M85 84L46 41L77 48L64 16L91 36L105 4L118 36L142 14L132 49L167 32L121 88Z',leaf,4)+
  path('M82 76L77 48L103 68L115 35L120 69L141 55L133 80Z','#95bc41')+
  path(pineapple,gold,4)+
  '<clipPath id="fruit"><path d="'+pineapple+'"/></clipPath><g clip-path="url(#fruit)" stroke="#b96a1e">'+
  Array.from({length:14},(_,i)=>path(`M${i*30-210} 48l200 190M${i*30} 48l-200 190`,'none',2)).join('')+'</g>'+
  fruitFace('dazed'))
const melon='M36 132C22 21 169 9 178 115Q190 218 106 212Q44 212 36 132Z'
save('skins/mot-bung-dua-hau','0 0 220 240',tail+feet+arms+path('M97 51Q96 2 128 22Q147 35 127 37Q119 37 122 28','none',4)+
  path(melon,'#84bd4b',4)+path('M86 48Q34 141 83 207M104 45Q87 148 111 210M125 47Q164 127 140 202M59 65Q20 131 58 186M152 65Q185 122 164 178','none',10).replace('stroke-width','stroke="#327944" stroke-width')+
  path('M33 108Q65 44 152 72Q195 94 161 131C131 160 55 155 33 108Z','#fb655c')+fruitFace('full')+
  path('M42 102L47 107M63 130L68 134M91 139L94 141M135 135L138 132M160 118L164 114M74 74L77 77M119 69L116 73')+path('M86 112Q79 124 88 126M125 110Q132 119 125 124','none',2))
const spikes='M38 93L27 80L39 77L33 63L48 65L47 49L61 54L63 38L74 43L83 25L93 34L107 21L117 35L132 25L136 45L151 39L154 54L169 51L166 68L182 69L175 82L186 91L168 100L48 103Z'
save('skins/phong-thu-tuyet-doi','0 0 220 240',tail+feet+arms+
  path('M47 109L87 76L147 98L173 129L159 131L177 151L163 154L176 172L159 172L165 192L151 189L152 208L134 201L121 218L107 209L91 217L81 202L62 207L58 189L39 190L45 177L28 167L43 151L27 140L39 129L31 118Z','#ad9f34',4)+
  [0,1,2,3].map(i=>[0,1,2,3].map(j=>path(`M${53+26*j+8*(i%2)} ${139+17*i}l4 -12l10 13`,'#e0c549',1.8)).join('')).join('')+
  fruitFace('grumpy')+path('M93 40L106 12L119 7L125 16L111 38Z',brown)+
  group('translate(0 -13)',path(spikes,'#c6ae39',4)+path('M48 84L62 70L67 76L83 56L87 65L105 46L115 64L126 53L144 74L155 70L165 90Z','#edd157')))
const tears=path('M88 108Q23 88 5 196L16 197Q41 102 87 116ZM119 108Q204 89 214 196L202 197Q178 103 120 116Z','#69c8fe',2)+
  path('M11 193L6 185M16 201L28 195M203 201L192 194M216 185L209 195','none',4).replace('stroke-width','stroke="#65c5e8" stroke-width')
save('skins/buon-cua-anh','0 0 220 240',group('translate(188 27) scale(-.8 .86)',tail)+feet+
  path('M73 141L44 170L49 180L77 159M134 143L170 168L161 180L132 162',orange)+paw(46,174)+paw(166,174)+
  path('M95 51L106 14L119 10L125 17L115 57Z',brown,4)+
  path('M97 40Q124 20 129 49Q159 111 141 188Q139 210 104 210Q43 210 58 117Q64 59 97 40Z','#ffda43',4)+
  path('M99 49Q50 166 98 194','none',6).replace('stroke-width','stroke="#fff092" stroke-width')+
  group('translate(51 59) scale(.58 .57)',face('cry'))+tears)
