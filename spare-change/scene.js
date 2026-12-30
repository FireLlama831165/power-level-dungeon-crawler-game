// Draws the street scene: your workplace by day, your home by night. Everything is plain SVG shapes.
// Light comes from the right, so right edges are lit and left sides carry shade. Ground line is y=214.
const G = 214;
const R = (x, y, w, h, f, r = 0) => `<rect x="${x}" y="${y}" width="${w}" height="${h}" fill="${f}"${r ? ` rx="${r}"` : ''}/>`;
const P = (d, f, s = '') => `<path d="${d}" fill="${f}" ${s}/>`;
const C = (x, y, r, f) => `<circle cx="${x}" cy="${y}" r="${r}" fill="${f}"/>`;
const L = (d, c, w = 3) => `<path d="${d}" fill="none" stroke="${c}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round"/>`;
const times = (n, f) => Array.from({ length:n }, (_, i) => f(i)).join('');
const LIT = '#ffe08a', GLASS = '#bfe3e6';
let win = GLASS;
const wins = (x, y, cols, rows, w = 10, h = 12, gx = 18, gy = 22) => times(rows, r => times(cols, c => R(x + c * gx, y + r * gy, w, h, (r * 7 + c * 5) % 4 || win === GLASS ? win : '#5b6b66', 1)));
const block = (x, y, w, f) => R(x, y, w, G - y, f) + R(x, y, w * .28, G - y, '#0002') + R(x + w - 3, y, 3, G - y, '#fff4');
const tree = (x, s = 1) => R(x - 2 * s, G - 26 * s, 4 * s, 26 * s, '#6b4a33') + C(x, G - 36 * s, 16 * s, '#3f7d4e') + C(x + 6 * s, G - 42 * s, 10 * s, '#5c9c5c');
const sign = (x, y, w, txt, bg, fg = '#fff') => R(x, y, w, 16, bg, 2) + `<text x="${x + w / 2}" y="${y + 12}" text-anchor="middle" font-size="10.5" font-weight="700" fill="${fg}">${txt}</text>`;
const awning = (x, y, w, c) => times(Math.round(w / 14), i => P(`M${x + i * 14} ${y}h14v10a7 7 0 0 1-14 0z`, i % 2 ? '#fff' : c));
const door = (x, h = 34, c = '#5a3b2c') => R(x, G - h, 20, h, c, 1) + C(x + 16, G - h / 2, 1.5, '#f0cf6a');
const columns = (x, y, w, n, h) => times(n, i => { const cx = x + i * (w - 10) / (n - 1); return R(cx, y, 10, h, '#f1e9d8') + R(cx, y, 3, h, '#0002'); });
const pediment = (x, y, w) => P(`M${x - 8} ${y}l${w / 2 + 8}-30 ${w / 2 + 8} 30z`, '#e6dac2') + P(`M${x + 14} ${y - 4}l${w / 2 - 14}-19 ${w / 2 - 14} 19z`, '#cbbb9c');

const WORK = {
  street:(c) => block(196, 70, 190, '#a5573f') + times(9, r => times(7, k => R(203 + k * 24 + (r % 2) * 10, 78 + r * 9, 14, 4, '#8f4735'))) + R(222, 162, 60, 52, '#33404a') + awning(214, 152, 84, c) + R(312, 168, 52, 46, '#4b372e') + R(318, 174, 40, 30, win),
  food:(c) => block(200, 104, 180, '#f3d9b0') + sign(238, 82, 100, 'DINER', c) + R(284, 98, 6, 8, '#555') + R(212, 138, 92, 46, win) + R(212, 172, 92, 4, '#a2653f') + awning(208, 126, 98, c) + door(330, 50) + C(230, 200, 7, c) + C(262, 200, 7, c) + R(227, 200, 6, 14, '#888') + R(259, 200, 6, 14, '#888'),
  retail:(c) => block(190, 92, 196, '#eee6d8') + sign(228, 102, 120, 'MARKET', c) + R(202, 142, 78, 62, win) + R(212, 172, 14, 32, c) + R(232, 164, 14, 40, '#3f86b5') + R(252, 178, 14, 26, '#6f9a3c') + awning(198, 130, 182, c) + door(300, 58) + R(332, 142, 40, 62, win),
  farm:(c) => P(`M0 ${G}Q110 168 240 186T400 172V${G}z`, '#8fb555') + times(6, i => L(`M${20 + i * 34} ${G}Q${60 + i * 28} 196 ${120 + i * 16} 186`, '#6f9a3c', 4)) + P(`M262 ${G}v-62l20-26h44l20 26v62z`, '#b8402f') + P(`M262 ${G}v-62l20-26h12v88z`, '#0002') + R(288, 176, 32, 38, '#7d2a20') + L('M288 176l32 38M320 176l-32 38', '#f4e9d6', 2.5) + R(356, 128, 24, 86, '#c9ced0') + P('M356 128a12 14 0 0 1 24 0z', '#9aa3a6') + R(356, 128, 7, 86, '#0002'),
  build:(c) => times(4, r => R(206, 90 + r * 32, 120, 5, '#c0552f') + times(4, k => R(206 + k * 38, 90 + r * 32, 5, 34, '#a34524'))) + R(211, 159, 33, 24, '#b9b2a6') + R(249, 191, 33, 24, '#b9b2a6') + R(352, 34, 7, 180, c) + L('M270 42h124M355 26l-70 16M355 26l34 16', c, 4) + L('M284 42v34', '#444', 1.5) + R(272, 76, 26, 10, '#8a7f76') + R(382, 42, 14, 14, '#6c6259'),
  factory:(c) => R(214, 74, 18, 90, '#8b4b3b') + R(246, 60, 18, 100, '#8b4b3b') + C(226, 60, 11, '#fff9') + C(240, 48, 14, '#fff7') + C(260, 40, 10, '#fff9') + P(`M196 ${G}v-70l36-24v24l36-24v24l36-24v24l36-24v24l36-24v94z`, c) + R(196, 160, 40, 54, '#0002') + times(5, i => R(208 + i * 34, 164, 20, 16, win)) + R(300, 186, 44, 28, '#4c463f'),
  transport:(c) => block(208, 96, 176, '#d5d9d6') + sign(246, 104, 100, 'FREIGHT', c) + times(3, i => R(220 + i * 54, 142, 40, 72, '#8d9794') + times(5, k => R(220 + i * 54, 150 + k * 12, 40, 2, '#727c79'))) + R(236, 162, 92, 40, c, 3) + R(236, 162, 92, 9, '#fff3', 3) + P('M328 172h22l12 14v16h-34z', '#f2efe6') + P('M333 176h14l8 10h-22z', win) + C(256, 206, 9, '#222') + C(256, 206, 4, '#aaa') + C(342, 206, 9, '#222') + C(342, 206, 4, '#aaa'),
  media:(c) => block(196, 84, 186, '#6a2f49') + R(180, 100, 218, 34, '#f8efdc', 3) + times(14, i => C(188 + i * 15.6, 100, 2.6, LIT) + C(188 + i * 15.6, 134, 2.6, LIT)) + `<text x="289" y="123" text-anchor="middle" font-size="16" font-weight="800" fill="${c}">OPENING NIGHT</text>` + R(272, 40, 34, 60, c, 3) + P('M289 48l4 9 10 1-7 7 2 10-9-5-9 5 2-10-7-7 10-1z', LIT) + door(250, 56, '#f0cf6a') + door(290, 56, '#f0cf6a') + R(206, 146, 30, 46, '#f8efdc') + R(344, 146, 30, 46, '#f8efdc'),
  sport:(c) => P(`M176 ${G}v-58q112-54 224 0v58z`, '#e9e4d8') + P('M176 156q112-54 224 0v16q-112-50-224 0z', c) + times(9, i => R(190 + i * 23, 178, 13, 36, '#b9b3a4', 5)) + R(204, 74, 4, 66, '#666') + R(192, 64, 28, 16, LIT, 2) + R(362, 74, 4, 66, '#666') + R(350, 64, 28, 16, LIT, 2),
  health:(c) => block(204, 66, 122, '#f4f4ee') + block(318, 118, 72, '#e2e8e4') + wins(222, 100, 5, 3) + wins(330, 134, 3, 2) + R(248, 70, 34, 24, c, 3) + P('M262 74h6v5h5v6h-5v5h-6v-5h-5v-6h5z', '#fff') + R(236, 172, 60, 6, c) + R(246, 178, 40, 36, win) + R(265, 178, 2, 36, '#789'),
  office:(c) => block(196, 120, 188, '#c4684b') + P('M262 120l28-26 28 26z', '#8a3f2c') + R(272, 76, 36, 50, '#c4684b') + P('M266 78l24-22 24 22z', '#8a3f2c') + C(290, 98, 11, '#fff') + L('M290 98v-7M290 98l5 3', '#222', 2) + wins(210, 138, 2, 2, 16, 18, 24, 30) + wins(328, 138, 2, 2, 16, 18, 24, 30) + door(280, 46, c),
  public:(c) => P('M250 112a42 46 0 0 1 84 0z', '#8fb5ae') + P('M250 112a42 46 0 0 1 20-38v38z', '#0002') + L('M292 66V44', '#777', 2.5) + P('M293 44h20l-5 6 5 6h-20z', c) + R(196, 112, 192, 12, '#efe6d2') + R(204, 124, 176, 84, '#d6c9ad') + columns(208, 124, 168, 8, 80) + R(192, 204, 200, 10, '#efe6d2') + door(282, 48, c),
  estate:(c) => ['#e8c9a0', '#9cc3bd', '#e5a58d'].map((f, i) => { const x = 190 + i * 66; return R(x, 146, 58, 68, f) + R(x, 146, 16, 68, '#0002') + P(`M${x - 6} 148l35-36 35 36z`, ['#7c4030', '#40605e', '#6e3b46'][i]) + R(x + 8, 158, 14, 16, win) + R(x + 36, 158, 14, 16, win) + door(x + 19, 30, c); }).join('') + R(176, 168, 4, 46, '#fff') + sign(150, 172, 46, 'SOLD', '#d93a22'),
  tech:(c) => block(208, 54, 100, c) + times(7, r => R(214, 62 + r * 21, 88, 14, r % 3 === 1 && win !== GLASS ? LIT : '#a8d4ee')) + block(300, 112, 88, '#e8edf0') + wins(312, 126, 4, 3, 12, 14, 19, 24) + P('M222 200L296 62h6v24l-62 114z', '#fff2') + L('M258 54V34', '#456', 2.5) + C(258, 32, 4, '#ff5a3c') + tree(392, .7),
  energy:(c) => P(`M150 ${G}Q270 162 400 184v30z`, '#7fae6a') + [[236, 86, 1], [312, 66, 1.2], [372, 100, .8]].map(([x, y, s]) => P(`M${x - 3 * s} ${G}l${2 * s}-${G - y}h${2 * s}l${2 * s} ${G - y}z`, '#f3f3ee') + `<g class="spin" style="transform-origin:${x}px ${y}px">` + [0, 120, 240].map(a => `<path transform="rotate(${a} ${x} ${y})" d="M${x} ${y}q${6 * s}-${16 * s} 0-${40 * s}q-${3 * s} ${20 * s} 0 ${40 * s}z" fill="#fff"/>`).join('') + '</g>' + C(x, y, 3.5 * s, c)).join('') + times(4, i => P(`M${176 + i * 30} 210l8-18h22l-8 18z`, '#28506e') + L(`M${183 + i * 30} 201h20`, '#8fc3dd', 1)),
  finance:(c) => block(316, 40, 66, '#7fa7a1') + wins(326, 54, 3, 7) + pediment(196, 112, 136) + R(188, 112, 152, 14, '#e6dac2') + `<text x="264" y="123" text-anchor="middle" font-size="10.5" font-weight="700" fill="#3b3428">EXCHANGE</text>` + R(200, 126, 128, 78, '#c9bb9e') + columns(200, 126, 128, 6, 78) + R(190, 204, 148, 10, '#e6dac2') + door(254, 46, c),
  law:(c) => pediment(200, 100, 176) + R(192, 100, 192, 12, '#e6dac2') + R(204, 112, 168, 88, '#cabda2') + columns(206, 112, 164, 6, 88) + R(196, 200, 184, 7, '#efe6d2') + R(188, 207, 200, 7, '#ddd0b4') + L('M288 78v16M276 82h24M276 82l-5 8h10zM300 82l-5 8h10z', c, 1.6) + door(278, 54, c),
  science:(c) => P('M206 190a40 40 0 0 1 80 0v24h-80z', '#e8ecef') + P('M206 190a40 40 0 0 1 24-36v60h-24z', '#0002') + P('M244 150l10-2 14 30-10 5z', '#445') + R(362, 60, 8, 154, '#b0482f') + times(6, i => L(`M340 ${84 + i * 22}h24`, '#b0482f', 2.5)) + P(`M314 204V104q0-36 15-52 15 16 15 52v100z`, '#fff') + P('M314 204V104q0-36 15-52v152z', '#0001') + P('M314 178l-12 28h12zM344 178l12 28h-12z', c) + C(329, 108, 6, GLASS) + R(314, 136, 30, 6, c) + R(300, 206, 60, 8, '#777')
};
const hq = c => block(150, 22, 46, c) + times(9, r => R(156, 32 + r * 20, 34, 11, win === GLASS ? '#ffffff55' : r % 3 ? LIT : '#0003')) + L('M173 22V6', '#777', 2.5);

const house = (x, w, y, wall, roof, n) => R(x, y, w, G - y, wall) + R(x, y, w * .25, G - y, '#0002') + P(`M${x - 10} ${y + 2}l${w * .3 + 10}-34h${w * .4}l${w * .3 + 10} 34z`, roof) + wins(x + 12, y + 12, n, 2, 14, 16, (w - 26) / n + 2, 32) + door(x + w / 2 - 10, 36, '#a13a28');
const HOME = [
  () => block(180, 60, 206, '#6d4a44') + R(236, 142, 74, 72, '#2a2430') + R(244, 150, 58, 64, '#4b3b38') + P('M196 214v-20h34v20z', '#b98a57') + P('M196 194l-6-8h34l6 8z', '#d3a56d') + P('M244 214q22-16 58-8v8z', '#5d7f86'),
  () => R(150, 60, 250, 24, '#8c9490') + R(150, 84, 250, 6, '#6c7470') + R(170, 90, 22, 124, '#79817d') + R(366, 90, 22, 124, '#79817d') + P('M224 214l52-76 58 76z', '#e2662f') + P('M224 214l52-76 4 76z', '#b94c1f') + P('M268 214l8-50 16 50z', LIT),
  () => block(196, 96, 188, '#8296a0') + sign(236, 104, 108, 'NIGHT SHELTER', '#d93a22') + wins(212, 134, 7, 1, 14, 18, 23) + door(278, 48, '#2f4a56') + R(270, 160, 36, 4, LIT),
  () => tree(380) + tree(210, .8) + P('M226 204v-42q0-10 10-10h92q8 0 14 12l12 18q6 4 6 12v10z', '#4f9aa0') + P('M226 182h134v22H226z', '#f0ead8') + R(238, 160, 26, 18, LIT, 2) + R(270, 160, 26, 18, LIT, 2) + P('M320 160h10l12 18h-22z', win) + C(254, 206, 11, '#222') + C(332, 206, 11, '#222') + C(254, 206, 4, '#bbb') + C(332, 206, 4, '#bbb'),
  () => house(214, 150, 118, '#b9a184', '#5f4a45', 4),
  () => block(224, 70, 118, '#a8604a') + wins(240, 84, 5, 5) + door(272, 28) + R(336, 84, 4, 120, '#444') + times(4, i => R(326, 104 + i * 24, 26, 3, '#444')),
  () => block(200, 52, 104, '#c98f63') + wins(214, 66, 5, 6) + block(300, 86, 84, '#8f6a58') + wins(312, 100, 4, 4) + door(242, 26) + tree(386, .8),
  () => ['#b5533d', '#d8b98a', '#7f9a98'].map((f, i) => { const x = 198 + i * 62; return R(x, 92, 60, 122, f) + R(x, 92, 14, 122, '#0002') + R(x - 2, 86, 64, 8, '#f0e6d2') + wins(x + 12, 106, 2, 2, 13, 20, 22, 34) + door(x + 20, 34, ['#214d49', '#a13a28', '#2b3550'][i]); }).join(''),
  () => tree(196, 1.3) + house(222, 126, 128, '#f0e2c6', '#9b4a36', 3) + R(340, 156, 54, 58, '#e4d3b3') + P('M334 158l33-20 33 20z', '#9b4a36') + R(348, 174, 38, 40, '#fff') + times(3, i => R(348, 184 + i * 10, 38, 1.5, '#bbb')),
  () => block(200, 76, 184, '#9c4d3a') + times(3, r => times(4, k => R(212 + k * 42, 88 + r * 38, 32, 28, win, 2) + L(`M${228 + k * 42} ${88 + r * 38}v28M${212 + k * 42} ${102 + r * 38}h32`, '#33302d', 1.5))) + R(330, 50, 26, 26, '#6d4a36') + P('M326 52l17-14 17 14z', '#4c3326') + door(282, 14),
  () => tree(184, 1.2) + tree(392, 1.2) + R(210, 122, 164, 92, '#f7efdf') + R(210, 122, 40, 92, '#0001') + R(202, 112, 180, 12, '#c4583c') + wins(222, 136, 3, 2, 18, 24, 26, 38) + wins(312, 136, 2, 2, 18, 24, 28, 38) + door(296, 40, '#5a3b2c') + times(12, i => R(170 + i * 19, 196, 3, 18, '#27312e')) + R(168, 196, 226, 2.5, '#27312e'),
  () => block(212, 20, 74, '#5f8f95') + wins(222, 74, 3, 6, 14, 12, 19) + R(206, 34, 86, 30, LIT) + R(206, 30, 86, 5, '#eee') + L('M228 35v29M250 35v29M271 35v29', '#8a7440', 1.5) + tree(222, .01) + block(300, 92, 78, '#7d7471') + wins(310, 106, 4, 5) + C(278, 24, 6, '#3f7d4e') + C(268, 25, 5, '#5c9c5c'),
  () => P(`M120 ${G}Q250 130 400 172v42z`, '#5c8a5c') + R(214, 116, 170, 60, '#fbf5e8') + R(214, 116, 170, 6, '#fff') + times(5, i => R(222 + i * 33, 128, 26, 30, win, 1)) + R(244, 90, 96, 28, '#efe6d2') + times(3, i => R(252 + i * 29, 97, 22, 16, win)) + P('M206 176h186l8 10H196z', '#d8ccb2') + R(226, 188, 74, 8, '#59c2cf', 4) + tree(196, 1.4),
  () => P(`M120 ${G}Q270 140 400 166v48z`, '#6f9a52') + times(5, r => L(`M${150 + r * 8} ${210 - r * 6}Q270 ${184 - r * 9} 396 ${200 - r * 8}`, '#4e7a3c', 3.5)) + R(262, 96, 104, 62, '#e8cfa2') + P('M254 98l60-30 60 30z', '#b0553a') + R(346, 66, 26, 92, '#dcbf8e') + P('M342 68l17-20 17 20z', '#b0553a') + wins(272, 108, 4, 2, 11, 14, 19, 24),
  () => R(0, 176, 400, 40, '#3aa5b0') + R(0, 176, 400, 3, '#c6eef0') + P('M190 206q100-52 210-14v22H190z', '#f1dca6') + R(280, 142, 72, 42, '#fff7e6') + P('M270 144l46-24 46 24z', '#a5673f') + wins(288, 152, 3, 1, 14, 16, 22) + [[236, 130], [372, 112]].map(([x, y]) => L(`M${x} 196Q${x - 8} 160 ${x + 4} ${y}`, '#8a6242', 5) + [[-26, 6], [-18, -12], [24, 8], [18, -12], [0, 20]].map(([a, b]) => L(`M${x + 4} ${y}q${a / 2} ${b - 12} ${a} ${b}`, '#3f8a52', 5)).join('')).join(''),
  () => R(0, 170, 400, 60, '#2c7f94') + times(5, i => L(`M${20 + i * 84} ${186 + i % 2 * 14}q12-6 24 0`, '#8fd3dc', 2)) + P('M160 176h232q-6 30-30 34H196q-24-6-36-34z', '#fbfaf5') + P('M196 210q-24-6-36-34h20q8 24 30 34z', '#0002') + P('M204 176l14-26h138l12 26z', '#efece2') + P('M232 150l14-22h84l12 22z', '#fbfaf5') + R(258, 112, 50, 16, '#efece2') + L('M284 112V92', '#777', 2.5) + times(7, i => R(222 + i * 18, 157, 12, 9, win, 1)) + times(5, i => R(250 + i * 16, 134, 11, 8, win, 1)) + times(8, i => C(216 + i * 20, 188, 3, win)),
  () => P('M60 214Q230 150 400 176v40H60z', '#3f8aa8') + P('M130 200q40-20 90-14l-20 22zM290 190q40-10 80 2l-30 16z', '#6fae7a') + `<g class="float">` + `<ellipse cx="280" cy="92" rx="84" ry="26" fill="none" stroke="#e7ebec" stroke-width="13"/><ellipse cx="280" cy="92" rx="84" ry="26" fill="none" stroke="#ffe08a" stroke-width="3" stroke-dasharray="6 9"/>` + R(264, 58, 32, 68, '#f7f7f2', 8) + R(264, 58, 10, 68, '#0002', 5) + wins(278, 68, 1, 3, 10, 8, 0, 16) + R(172, 82, 22, 20, '#28506e') + R(366, 82, 22, 20, '#28506e') + '</g>'
];

function person(tier, ind, resting) {
  const k = tier < 1 ? 0 : tier < 4 ? 1 : tier < 7 ? 2 : 3, col = IND[ind].color;
  const top = ['#77705a', col, '#f6f3ea', '#22343a'][k], leg = ['#5a5148', '#3b5266', '#4a4a55', '#22343a'][k], skin = '#c98d66', shade = '#a86f4c';
  const hat = [P('M-13 -83a13 13 0 0 1 26 0z', '#b0412f') + R(-14, -85, 28, 6, '#8e3021', 3), ['build', 'factory', 'energy'].includes(ind) ? P('M-14 -83a14 13 0 0 1 28 0z', '#ffd23f') + R(-17, -85, 34, 4, '#e6b51f', 2) : P('M-13 -82a13 13 0 0 1 26 0z', col) + R(4, -84, 17, 4, col, 2),
    P('M-13 -80q-2-17 13-17t13 15q-8-6-14-5t-12 7z', '#3a2a22'), P('M-13 -80q-2-17 13-17t13 15q-8-6-14-5t-12 7z', '#3a2a22')][k];
  const front = [L('M0 -62v32', '#5d5746', 2) + R(-10, -34, 9, 8, '#a34b3b'), R(-9, -52, 18, 26, '#fff3', 2), P('M-3 -62h6l2 24-5 6-5-6z', col), P('M-9 -62L0 -40 9 -62z', '#fff') + P('M-3 -62h6l2 16-5 6-5-6z', '#d93a22') + R(8, -54, 6, 4, LIT)][k];
  const seat = tier < 1 && !resting;
  const held = resting ? '' : k === 0 ? P('M14 -56h52v32H14z', '#c89a62') + P('M14 -56h52v5H14z', '#dcb27c') + `<text x="40" y="-41" text-anchor="middle" font-size="9.5" font-weight="700" fill="#3a2a1c">SPARE</text><text x="40" y="-30" text-anchor="middle" font-size="9.5" font-weight="700" fill="#3a2a1c">CHANGE</text>` : k === 1 ? R(14, -40, 18, 15, '#8d6b45', 2) + R(14, -40, 18, 4, '#b08a5d', 2) : R(16, -30, 25, 18, k === 2 ? '#7b4b30' : '#1c1c20', 2) + L('M24 -30v-5h9v5', '#1c1c20', 2.5);
  return `<ellipse cx="0" cy="1" rx="26" ry="5" fill="#0004"/><g class="${resting ? '' : 'bob'}">` + R(-10, -30, 9, 28, leg, 2) + R(1, -30, 9, 28, leg, 2) + R(-12, -4, 12, 5, '#2a211d', 2) + R(1, -4, 13, 5, '#2a211d', 2)
    + R(-14, -64, 28, 38, top, 7) + P('M-14 -57q0-7 7-7v38h-7z', '#0002') + front + L('M-12 -58q-8 12-6 24', top, 7) + C(-18, -32, 4, skin) + L(k === 0 ? 'M12 -58q4 8 6 18' : 'M12 -58q9 9 10 22', top, 7) + C(k === 0 ? 18 : 22, k === 0 ? -38 : -33, 4, skin)
    + R(-4, -70, 8, 8, shade) + C(0, -79, 12, skin) + P('M-12 -79a12 12 0 0 1 8-11q-5 14 3 23a12 12 0 0 1-11-12z', shade) + C(3, -80, 1.6, '#2a1c14') + C(9, -80, 1.6, '#2a1c14') + L('M3 -74q3 2 6 0', '#7a4028', 1.6) + hat + held + '</g>' + (seat ? R(30, -9, 12, 10, '#d9e2df', 1) + C(36, -9, 4, '#e6b51f') : '');
}

const mix = (a, b, t) => '#' + [1, 3, 5].map(i => Math.round(parseInt(a.substr(i, 2), 16) * (1 - t) + parseInt(b.substr(i, 2), 16) * t).toString(16).padStart(2, '0')).join('');
const SKY = [[0, '#f29a72', '#ffe1ad'], [.2, '#6fbfcf', '#dff3e6'], [.7, '#5bb0c6', '#e9f4dc'], [.92, '#d9624a', '#ffc98a'], [1, '#17323f', '#4c6a70']];
const skyline = (f, base, set) => P('M0 ' + G + set.map(([x, w, h]) => `V${base - h}H${x + w}`).join('') + `V${G}z`, f);
let drawn = '';
function drawScene(el) { // rebuilt only when the place, outfit or time of day changes
  const n = S.phase === 'night', j = JOBS[S.job], key = [n, n ? S.home : j.ind, j.t].join(); if (key === drawn) return; drawn = key; win = n ? LIT : GLASS;
  const water = n && S.home >= 14, c = IND[j.ind].color;
  el.innerHTML = `<defs><linearGradient id="sky" x2="0" y2="1"><stop id="sk1"/><stop id="sk2" offset="1"/></linearGradient></defs><rect width="400" height="260" fill="url(#sky)"/>`
    + (n ? times(34, i => C(i * 97 % 400, i * 53 % 130, i % 3 ? .9 : 1.6, '#fff')) + C(74, 48, 17, '#fdf3cf') + C(68, 43, 4, '#e9dcae') + C(80, 54, 3, '#e9dcae') : `<g id="sun">${C(0, 0, 24, '#fff6')}${C(0, 0, 16, '#fff3c4')}</g><g class="drift">${[[50, 46], [250, 30]].map(([x, y]) => P(`M${x} ${y}a9 9 0 0 1 16-6 13 13 0 0 1 24 2 9 9 0 0 1 2 14H${x + 2}a7 7 0 0 1-2-10z`, '#fffb')).join('')}</g>`)
    + skyline(n ? '#3b5a62' : '#a9cfcb', 200, [[0, 34, 70], [34, 26, 104], [60, 40, 62], [100, 24, 128], [124, 38, 84], [162, 34, 112], [196, 50, 66], [246, 30, 120], [276, 44, 80], [320, 26, 134], [346, 54, 74]])
    + skyline(n ? '#28454d' : '#7fb0ac', 208, [[0, 40, 44], [40, 30, 74], [70, 44, 36], [114, 32, 62], [146, 60, 30], [206, 60, 50], [266, 60, 28], [326, 74, 56]])
    + (n ? times(16, i => R(8 + i * 41 % 140, 150 + i * 17 % 46, 3, 4, LIT)) : '')
    + (n ? HOME[S.home]() : (j.t >= 8 ? hq(c) : '') + WORK[j.ind](c))
    + (water ? R(0, 226, 400, 40, '#c8a56e') + R(0, 214, 400, 13, '#b48f5c') : R(0, G, 400, 50, n ? '#3f4c4b' : '#a9aaa0') + R(0, G, 400, 4, n ? '#5b6a68' : '#d6d5c8') + times(9, i => L(`M${i * 52 - 10} 260l22-42`, n ? '#33403f' : '#95968c', 1.4)))
    + `<g transform="translate(88 246) scale(1.32)">${person(j.t, j.ind, n)}</g>` + (n ? `<rect width="400" height="260" fill="#0b2a3a" opacity=".16"/>` : '');
  paintSky(el);
}
function paintSky(el) {
  const t = S.phase === 'night' ? 1 : S.t; let i = 0; while (i < SKY.length - 2 && t > SKY[i + 1][0]) i++;
  const [a, b] = [SKY[i], SKY[i + 1]], m = Math.min(1, Math.max(0, (t - a[0]) / (b[0] - a[0])));
  el.querySelector('#sk1').setAttribute('stop-color', mix(a[1], b[1], m)); el.querySelector('#sk2').setAttribute('stop-color', mix(a[2], b[2], m));
  el.querySelector('#sun')?.setAttribute('transform', `translate(${20 + t * 360} ${170 - Math.sin(t * Math.PI) * 130})`);
}
