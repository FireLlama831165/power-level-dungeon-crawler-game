{
const $ = i => document.getElementById(i), cv = $('view'), X = cv.getContext('2d'), calm = matchMedia('(prefers-reduced-motion: reduce)').matches;
const SUF = ['', 'K', 'M', 'B', 'T', 'Qa', 'Qi', 'Sx', 'Sp', 'Oc', 'No', 'Dc'];
const fmt = n => { n = Math.floor(n); if (n < 1e4) return n.toLocaleString('en-US'); const k = Math.floor(Math.log10(n) / 3 + 1e-9); const u = SUF[k] ?? String.fromCharCode(65 + Math.floor((k - SUF.length) / 26), 65 + (k - SUF.length) % 26), v = n / 1000 ** k, d = v < 10 ? 2 : v < 100 ? 1 : 0; return (Math.floor(v * 10 ** d + 1e-6) / 10 ** d).toFixed(d) + u; }; // after Dc the suffixes run AA, AB, AC...

const HERO = {
  mage: { name: 'Ysolde', job: 'mage', about: 'Attunement: every weapon and armor she finds multiplies by an extra 0.25.' },
  rogue: { name: 'Kage', job: 'ninja', about: 'Keen eyes: he sees every hidden room from the start, and gets 5 rewinds instead of 3.' },
  orc: { name: 'Grukk', job: 'barbarian', about: 'Devour: he absorbs 125% of the power of every monster he fells.' }
};
// what the lich steals in the opening, and the place he finds each hero
const LOOT = {
  mage: { name: 'First Grimoire', item: 'tome', sky: ['#1d3a63', '#e0785a'], where: 'Ysolde guarded the First Grimoire, and no mage alive was stronger.', theft: 'Mordrath tears the Grimoire from her hands and drinks the magic out of her.', vow: 'She has almost nothing left. She follows him down anyway.' },
  rogue: { name: 'Shadowblade', item: 'shadowblade', sky: ['#1a1f3f', '#a8465e'], where: 'Kage carried the Shadowblade of his clan, and no one had ever touched him.', theft: 'Mordrath rips the Shadowblade away and cuts the strength from his very shadow.', vow: 'He has almost nothing left. He follows without a sound.' },
  orc: { name: 'Ancestor Totem', item: 'totem', sky: ['#4a1526', '#f08a3a'], where: 'Grukk kept the Ancestor Totem, and the might of a hundred chieftains with it.', theft: 'Mordrath seizes the Totem and drags a hundred ancestors out of his chest.', vow: 'He has almost nothing left. He roars, and charges in after him.' }
};
const GEAR = {
  mage: { weapon: ['Ember Staff', 'Tidecaller', 'Staff of the Fallen Star'], armor: ['Warded Mantle', 'Moonsilk Robe', 'Archmage Regalia'] },
  rogue: { weapon: ['Twin Fangs', 'Mistblades', 'Edges of the Eclipse'], armor: ['Shadow Wraps', 'Oni Plate', 'Raiment of the Unseen'] },
  orc: { weapon: ['Skullsplitter', 'Frostbite Axe', 'Worldcleaver'], armor: ['Boar Pauldrons', 'Mammoth Plate', 'Titanhide Harness'] }
};
// one entry per floor: place, boss, monsters [kind, tint], colours: floor, floor edge, wall top, wall face, void, light
const FLOORS = [
  ['The Labyrinth', 'minotaur', 'Minotaur', [['slime', '#46c46b'], ['bat', '#8a5a9c'], ['skeleton']], '#b08a66', '#8f6c4e', '#5d3b34', '#84574a', '#1c0c10', '#ffb35a'],
  ['Garden of Stone', 'medusa', 'Medusa', [['spider', '#5a4060'], ['slime', '#e0b03a'], ['goblin', '#8fae3a'], ['golem', '#a39f90']], '#9aa08a', '#7b816c', '#3f4a44', '#64746a', '#0f1613', '#ffe08a'],
  ['The Drowned Vault', 'kraken', 'Kraken', [['slime', '#3f9fe0'], ['ghost', '#bfe6e6'], ['gazer', '#2f9a9a'], ['skeleton']], '#6fa0a0', '#558484', '#1f4550', '#38707a', '#06161c', '#8ff0e0'],
  ['Gates of Hades', 'cerberus', 'Cerberus', [['imp', '#e0472e'], ['skeleton'], ['bat', '#a8323a'], ['ghost', '#e8d8ec']], '#8e6468', '#724c52', '#3d1c26', '#6d2e38', '#16060b', '#ff7a3a'],
  ['The Ember Aerie', 'phoenix', 'Phoenix', [['imp', '#f08a2a'], ['gazer', '#d8602a'], ['golem', '#8a6a5a'], ['mimic']], '#c08a5a', '#9d6b42', '#6a2a1c', '#a14a2a', '#200a06', '#ffd05a'],
  ['Lernaean Mire', 'hydra', 'Hydra', [['goblin', '#7a9a4a'], ['spider', '#3f5a3a'], ['slime', '#a4c43a'], ['mimic']], '#8a8a5e', '#6d6e46', '#33401f', '#566a34', '#0d1208', '#d8f07a'],
  ['Hall of Judgement', 'anubis', 'Anubis', [['skeleton'], ['spider', '#a86a2a'], ['ghost', '#f0dca0'], ['golem', '#c9a86a']], '#d2b078', '#b08f58', '#234a63', '#2f7690', '#0a1720', '#ffe08a'],
  ['Roots of the World', 'jormungandr', 'Jörmungandr', [['golem', '#6a7f8a'], ['goblin', '#5a9a8a'], ['gazer', '#8a5ac0'], ['bat', '#3f6f9a']], '#7c8ba0', '#617086', '#2c3350', '#4a5a80', '#0b0d1a', '#a8e0ff'],
  ['The Rimehold', 'frost', 'Rime Dragon', [['golem', '#8fc4dc'], ['ghost', '#e8f8ff'], ['slime', '#9fe0f0'], ['spider', '#4a6a9a']], '#b8d0dc', '#93b0c0', '#41688c', '#6f9cc0', '#0c1c2c', '#d8f8ff'],
  ["The Dragon's Hoard", 'dragon', 'Elder Dragon', [['mimic'], ['imp', '#c22f5a'], ['gazer', '#c2455c'], ['golem', '#6a4a50']], '#9a6a4c', '#7c5038', '#2e1016', '#5e1f28', '#120407', '#ffc04a']
];
// how each of the first ten floors, and the lich's, is dressed: ground props, wall dressing, drift, arrival line
const DRESS = {
  minotaur: [[['bones'], ['coins', '#ffcf4a'], ['roots', '#6a4a34']], ['banner', '#8f1f2e'], 'dust', 'Every corridor looks the same. Something with hooves is pacing them.'],
  medusa: [[['statue', '#a8aca0'], ['flowers', '#ffe0a0'], ['statue', '#a8aca0']], ['vines', '#5a8a5a'], 'leaf', 'The garden is full of statues, and all of them look afraid.'],
  kraken: [[['shell', '#f0b8a0'], ['puddle', '#3f8a90'], ['coins', '#ffcf4a']], ['weed', '#3f9a78'], 'bubble', 'Seawater drips through the ceiling. The treasure down here was never lost.'],
  cerberus: [[['bones'], ['lava', '#ff6a2a'], ['bones']], ['chain'], 'ember', 'Three heads, one gate, and nobody leaves.'],
  phoenix: [[['nest', '#ffb04a'], ['feathers', '#ff7a24'], ['lava', '#ff9a2a']], ['banner', '#d8602a'], 'ember', 'The ashes underfoot are still warm.'],
  hydra: [[['reeds', '#7a9a4a'], ['puddle', '#5a7a3a'], ['shroom', '#a07ac0']], ['vines', '#6a8a3a'], 'spore', 'Five pairs of eyes blink in the swamp mist.'],
  anubis: [[['urn', '#d08a4a'], ['sand', '#ecd8a0'], ['coins', '#ffcf4a']], ['glyph', '#ffe08a'], 'dust', 'The scales are waiting, and so is the judge.'],
  jormungandr: [[['roots', '#5a4a5a'], ['rune', '#8fe0ff'], ['puddle', '#3f6a8a']], ['vines', '#5a8a8a'], 'spark', 'The serpent that circles the world has to rest its head somewhere.'],
  frost: [[['snow'], ['crystal', '#a8e8ff'], ['snow']], ['ice'], 'snow', 'Your breath freezes. So did the last hero.'],
  dragon: [[['coins', '#ffcf4a'], ['coins', '#ffe08a'], ['bones']], ['banner', '#c22f2a'], 'ember', 'A mountain of gold, and it is breathing.'],
  lich: [[['bones'], ['rune', '#7dffb0'], ['crystal', '#7dffb0']], ['chain'], 'spark', '“You followed me all this way? Good. I was getting hungry.”']
};
const tone_ = (c, k) => '#' + [1, 3, 5].map(i => Math.round(parseInt(c.slice(i, i + 2), 16) * k).toString(16).padStart(2, '0')).join('');
for (const [place, boss, bname, mons, fl, wt, wf, li, ...dress] of BEAST_FLOORS) { DRESS[boss] = dress; FLOORS.push([place, boss, bname, mons, fl, tone_(fl, .8), wt, wf, tone_(wt, .28), li]); }
FLOORS.push(["The Lich's Sanctum", 'lich', 'Mordrath the Lich', [['skeleton'], ['ghost', '#b8f0cc'], ['gazer', '#6a4a9a'], ['bat', '#5a3a7a']], '#8f8498', '#70667c', '#2a1b38', '#4d3560', '#0c0613', '#7dffb0']);
const TH = f => { const [place, boss, bname, mons, fl, fe, wt, wf, vo, li] = FLOORS[(f - 1) % FLOORS.length], [props, hang, drift, lore] = DRESS[boss]; return { place, boss, bname, mons, fl, fe, wt, wf, vo, li, props, hang, drift, lore }; };

// ---------- save ----------
const KEY = 'depths-of-might-1'; let mem = null;
const load = () => { try { return JSON.parse(localStorage.getItem(KEY)) || mem; } catch { return mem; } };
const store = o => { mem = o; try { localStorage.setItem(KEY, JSON.stringify(o)); } catch { } };
const save = () => S && store(S.next ? { ...S.next, snd } : { hero: S.hero, f: S.f, p0: S.p0, seed: S.seed, p: S.p, mask: S.mask, x: S.x, y: S.y, w: S.w, a: S.a, seen: [...S.seen], open: [...S.open], hist: S.hist, rew: S.rew, ora: S.ora, best: S.best, snd });

// ---------- sound ----------
let ac, snd = load()?.snd !== false;
const limit = a => { const c = a.createDynamicsCompressor(); c.threshold.value = -10; c.ratio.value = 12; c.attack.value = .002; c.release.value = .12; const v = a.createGain(); v.gain.value = .72; c.connect(v).connect(a.destination); a.bus = c; }; // overlapping blows stay loud without crackling
const wake = () => { try { if (!ac) { ac = new (window.AudioContext || webkitAudioContext)(); limit(ac); } if (ac.state === 'suspended') ac.resume().catch(() => { }); } catch { } };
const tone = (f, t = 0, d = .12, type = 'triangle', v = .16, to = f) => { if (!snd || !ac) return; const o = ac.createOscillator(), a = ac.createGain(), s = ac.currentTime + t; o.type = type; o.frequency.setValueAtTime(f, s); o.frequency.exponentialRampToValueAtTime(Math.max(20, to), s + d); a.gain.setValueAtTime(v, s); a.gain.exponentialRampToValueAtTime(.0008, s + d); o.connect(a).connect(ac.bus); o.start(s); o.stop(s + d); };
const thud = (v = .3, d = .16, c = 700) => { if (!snd || !ac) return; const n = ac.sampleRate * d | 0, b = ac.createBuffer(1, n, ac.sampleRate), a = b.getChannelData(0); for (let i = 0; i < n; i++) a[i] = (Math.random() * 2 - 1) * (1 - i / n) ** 2; const s = ac.createBufferSource(), q = ac.createBiquadFilter(), w = ac.createGain(); q.type = 'lowpass'; q.frequency.value = c; w.gain.value = v; s.buffer = b; s.connect(q).connect(w).connect(ac.bus); s.start(); };
const SFX = {
  step: () => thud(.06, .05, 400), hit: () => { thud(.5, .15, 1800); tone(150, 0, .15, 'square', .1, 60); }, absorb: () => [523, 659, 784, 1046].forEach((f, i) => tone(f, i * .05, .14)),
  gear: () => [392, 523, 659, 784, 1046, 1318].forEach((f, i) => tone(f, i * .07, .3, 'triangle', .15)), key: () => { tone(1200, 0, .1, 'sine'); tone(1600, .08, .2, 'sine'); }, wall: () => { thud(.7, .5, 420); [330, 440, 550].forEach((f, i) => tone(f, .25 + i * .09, .3)); },
  no: () => tone(180, 0, .16, 'square', .07, 120), lose: () => [330, 277, 220, 140].forEach((f, i) => tone(f, i * .16, .35, 'sawtooth', .08)), roar: () => { tone(110, 0, .9, 'sawtooth', .2, 45); thud(.5, .8, 300); }, win: () => [392, 523, 659, 784, 659, 784, 1046].forEach((f, i) => tone(f, i * .12, .35, 'triangle', .17)), rew: () => tone(300, 0, .3, 'sine', .14, 800)
};

// ---------- state ----------
let S = null, L = null, th = TH(1), tile = [], stat = null, busy = false, path = [], goal = null, warned = null, mapMode = false, hintE = null, tweens = [], parts = [], pops = [], shake = 0, shown = 0, fogA = null, now = 0, fight = null;
const cam = { x: 0, y: 0, z: 50, tz: 50, px: 0, py: 0, free: false }, H = { ox: 0, oy: 0, a: 1, rot: 0, face: 1, walk: 0, sw: 0, up: 0, tilt: 0, sq: 0, z: 0, v: 1, atk: 0, num: 1, spin: 0 };
let VW = 0, VH = 0, DPR = 1, SP = 160;
const wait = (ms, fn) => new Promise(r => tweens.push({ t: 0, ms, fn, r }));
const bit = e => 1 << e.i, taken = e => S.mask & bit(e), openTo = e => (S.mask & e.req) === e.req;
const mult = e => gearMult(S.hero, e.m), tier = m => m < 2 ? 1 : m < 3 ? 2 : 3;
const T_ = (x, y) => y < 0 || x < 0 || y >= L.H || x >= L.W ? 0 : tile[y * L.W + x];

function carve() {
  tile = new Uint8Array(L.W * L.H); const put = (x, y, v = 1) => tile[y * L.W + x] = v;
  for (const r of L.rooms) {
    for (let y = -r.hh; y <= r.hh; y++) for (let x = -r.hw; x <= r.hw; x++) put(r.x + x, r.y + y);
    if (r.par) for (let x = r.x, y = r.y; x !== r.par.x || y !== r.par.y; x += Math.sign(r.par.x - x), y += Math.sign(r.par.y - y)) put(x, y);
  }
  for (let y = L.gate.y; y >= 7; y--) put(L.gate.x, y);
  for (let y = 1; y <= 6; y++) for (let x = -4; x <= 4; x++) put(L.boss.x + x, y);
  for (const s of L.secrets) if (!S.open.has(s.room)) put(s.x, s.y, 2);
}
const mix = (c, k) => { const n = parseInt(c.slice(1), 16), f = v => Math.max(0, Math.min(255, k > 0 ? v + (255 - v) * k : v * (1 + k))) | 0; return `rgb(${f(n >> 16)},${f(n >> 8 & 255)},${f(n & 255)})`; };

// the still part of the floor, painted once
function paint() {
  const Q = 80, c = stat = document.createElement('canvas'), R = rng(S.seed + 5); c.width = L.W * Q; c.height = L.H * Q; const k = c.getContext('2d'); k.scale(Q, Q);
  k.fillStyle = th.vo; k.fillRect(0, 0, L.W, L.H); L.torch = [];
  const fl = (x, y) => T_(x, y) === 1;
  for (let y = 0; y < L.H; y++) for (let x = 0; x < L.W; x++) {
    if (fl(x, y)) {
      k.fillStyle = th.fe; k.fillRect(x, y, 1, 1); const s = R(), slab = (a, b, w, h) => { k.fillStyle = mix(th.fl, (R() - .5) * .16); k.beginPath(); k.roundRect(x + a + .02, y + b + .02, w - .04, h - .04, .06); k.fill(); k.fillStyle = 'rgba(255,245,215,.13)'; k.fillRect(x + a + .05, y + b + .03, w - .1, .03); };
      if (s < .5) slab(0, 0, 1, 1); else if (s < .7) { slab(0, 0, .5, 1); slab(.5, 0, .5, 1); } else if (s < .88) { slab(0, 0, 1, .5); slab(0, .5, 1, .5); } else { slab(0, 0, .5, .5); slab(.5, 0, .5, .5); slab(0, .5, 1, .5); }
      if (R() < .1) { k.strokeStyle = th.fe; k.lineWidth = .035; k.beginPath(); k.moveTo(x + .2, y + R()); k.lineTo(x + .5, y + .5); k.lineTo(x + .8, y + R()); k.stroke(); }
      if (R() < .05) { k.fillStyle = '#efe6d0'; k.save(); k.translate(x + .5, y + .6); k.rotate(R() * 6); k.fillRect(-.16, -.025, .32, .05); for (const [a, b] of [[-.16, -.03], [-.16, .03], [.16, -.03], [.16, .03]]) { k.beginPath(); k.arc(a, b, .042, 0, 7); k.fill(); } k.restore(); }
      if (!fl(x, y - 1)) { k.fillStyle = 'rgba(20,4,16,.34)'; k.fillRect(x, y, 1, .24); } if (!fl(x - 1, y)) { k.fillStyle = 'rgba(20,4,16,.22)'; k.fillRect(x, y, .14, 1); }
    } else {
      let near = 0; for (let a = -1; a < 2; a++) for (let b = -1; b < 2; b++) near |= fl(x + a, y + b); if (!near) continue;
      const face = fl(x, y + 1), bricks = (y0, h) => { k.fillStyle = mix(th.wf, -.35); k.fillRect(x, y0, 1, h); for (let j = 0; j < 3; j++) for (let i = -1; i < 3; i++) { const bx = Math.max(x, x + i * .5 + (j % 2) * .25), bw = Math.min(x + 1, x + i * .5 + (j % 2) * .25 + .5) - bx; if (bw <= .05) continue; k.fillStyle = mix(th.wf, (R() - .5) * .18); k.fillRect(bx + .015, y0 + j * h / 3 + .015, bw - .03, h / 3 - .03); k.fillStyle = 'rgba(255,245,215,.16)'; k.fillRect(bx + .015, y0 + j * h / 3 + .015, bw - .03, .025); } };
      k.fillStyle = th.wt; k.fillRect(x, y, 1, 1); k.fillStyle = mix(th.wt, .1); k.fillRect(x + .06, y + .06, .88, .5); k.fillStyle = 'rgba(255,245,215,.1)'; k.fillRect(x, y, 1, .05);
      if (face) { bricks(y + .34, .66); k.fillStyle = mix(th.wt, .28); k.fillRect(x, y + .3, 1, .06); if (T_(x, y) !== 2 && R() < .22 && !L.torch.some(t => Math.abs(t.x - x) < 3 && t.y === y)) L.torch.push({ x, y }); }
      if (T_(x, y) === 2) { // cracked wall
        if (!face) { k.fillStyle = mix(th.wt, .1); k.fillRect(x, y, 1, 1); } const l = (c, w, o) => { k.strokeStyle = c; k.lineWidth = w; k.lineJoin = 'round'; k.beginPath(); k.moveTo(x + .5 + o, y + .1); k.lineTo(x + .4 + o, y + .34); k.lineTo(x + .6 + o, y + .52); k.lineTo(x + .42 + o, y + .74); k.lineTo(x + .52 + o, y + .96); k.moveTo(x + .6 + o, y + .52); k.lineTo(x + .84 + o, y + .44); k.moveTo(x + .4 + o, y + .34); k.lineTo(x + .16 + o, y + .44); k.stroke(); }; l(INK, .07, 0); l('rgba(255,245,215,.3)', .025, .04);
      }
    }
  }
  // themed props along the room edges, dressing on the wall faces
  const old = g; g = k; const deco = (f, x, y, z) => { k.save(); k.translate(x, y); k.scale(z / 100, z / 100); f(); k.restore(); };
  for (let y = 1; y < L.H; y++) for (let x = 1; x < L.W - 1; x++) {
    const v = R(), [kind, col] = th.props[Math.floor(R() * th.props.length)];
    if (fl(x, y)) { const w = !fl(x - 1, y), e = !fl(x + 1, y), n = !fl(x, y - 1), s = !fl(x, y + 1); if (v < .4 && (w || e || n || s) && !(w && e) && !(n && s) && !L.ents.some(o => o.x === x && o.y === y) && !(y < 7 && Math.abs(x - L.boss.x) < 3 && y < 5) && !(y < 7 && Math.abs(x - L.boss.x) === 4 && y < 6)) { k.fillStyle = 'rgba(20,4,16,.22)'; k.beginPath(); k.ellipse(x + .5, y + .8, .32, .09, 0, 0, 7); k.fill(); deco(() => PROP[kind](col), x + .12, y + .12, .76); } }
    else if (fl(x, y + 1) && T_(x, y) !== 2 && v < .45 && !L.torch.some(t => t.x === x && t.y === y)) deco(() => HANG[th.hang[0]](th.hang[1]), x + .17, y + .35, .66);
  }
  g = old;
  const gx = L.gate.x + .5, bx = L.boss.x; // boss carpet and portal
  k.fillStyle = mix(th.wt, .18); k.fillRect(gx - .34, 5.7, .68, 2.9); k.fillStyle = th.li; k.fillRect(gx - .34, 5.7, .06, 2.9); k.fillRect(gx + .28, 5.7, .06, 2.9);
  const gl = k.createRadialGradient(bx, 3.4, .2, bx, 3.4, 3.4); gl.addColorStop(0, th.li + '66'); gl.addColorStop(1, th.li + '00'); k.fillStyle = gl; k.fillRect(bx - 4, 1, 9, 6);
  k.strokeStyle = th.li + '88'; k.lineWidth = .07; k.beginPath(); k.ellipse(bx + .5, 4.6, 2.1, .95, 0, 0, 7); k.stroke();
  for (const sx of [-4, 4]) for (const sy of [2, 5]) { const x = bx + sx, y = sy; k.fillStyle = 'rgba(20,4,16,.35)'; k.beginPath(); k.ellipse(x + .55, y + .92, .42, .13, 0, 0, 7); k.fill(); k.fillStyle = mix(th.wf, .1); k.fillRect(x + .24, y - .5, .52, 1.35); k.fillStyle = 'rgba(20,4,16,.3)'; k.fillRect(x + .56, y - .5, .2, 1.35); k.fillStyle = mix(th.wt, .35); k.fillRect(x + .14, y - .66, .72, .2); k.fillRect(x + .14, y + .74, .72, .2); }
}

function reveal(quiet) { // a room lights up as soon as the way into it is clear (rooms are listed parents first)
  for (const r of L.rooms) {
    if (S.seen.has(r.id) || r.par && (!S.seen.has(r.par.id) || (r.edge === 'secret' ? !S.open.has(r.id) : entAt(r.dx, r.dy)))) continue;
    S.seen.add(r.id); if (r === L.gate) S.seen.add('boss');
    if (!quiet && L.secrets.some(s => !S.open.has(s.room) && L.rooms[s.room].par === r)) say(S.hero === 'rogue' ? 'Kage spots a cracked wall. Tap it to break through.' : 'You feel a draft. One of these walls is cracked.');
  }
}
function lit(x, y) {
  if (S.seen.has('boss') && y <= 7 && Math.abs(x - L.boss.x) <= 5) return 1;
  for (const r of L.rooms) if (S.seen.has(r.id) && Math.abs(x - r.x) <= 3 && Math.abs(y - r.y) <= 3) return 1; return 0;
}
const fogC = document.createElement('canvas');
function fog(dt) {
  const n = L.W * L.H; if (!fogA || fogA.length !== n) { fogA = new Float32Array(n).fill(1); fogC.width = L.W; fogC.height = L.H; }
  const k = fogC.getContext('2d'), im = k.createImageData(L.W, L.H), v = parseInt(th.vo.slice(1), 16);
  for (let i = 0; i < n; i++) { const t = lit(i % L.W, i / L.W | 0) ? 0 : .97; fogA[i] += (t - fogA[i]) * Math.min(1, dt / 160); im.data.set([v >> 16, v >> 8 & 255, v & 255, fogA[i] * 255], i * 4); } k.putImageData(im, 0, 0);
}

// ---------- starting ----------
function start(o) {
  for (const k in cache) if (k[0] !== 'h') delete cache[k]; // last floor's sprites are done with
  S = { ...o, seen: new Set(o.seen), open: new Set(o.open) }; L = generate(S.f, S.p0, S.seed, S.hero); th = TH(S.f);
  const R = rng(S.seed + 9); L.ents.filter(e => e.kind === 'mon').forEach(e => e.art = th.mons[Math.floor(R() * th.mons.length)]);
  if (S.x == null) { S.x = L.rooms[0].x; S.y = L.rooms[0].y; }
  if (S.hero === 'rogue') L.secrets.forEach(s => S.seen.add(s.room));
  carve(); fogA = null; reveal(true); paint(); path = []; goal = warned = hintE = fight = null; busy = false; tweens = []; parts = []; pops = []; shown = S.p; FX.length = 0; reset(); Object.assign(H, REST, { a: 1, rot: 0 }); setMap(false); cam.free = false; follow(1); if (!S.mask) say(th.lore, 4500);
  $('title').hidden = true; $('hud').hidden = false; $('sheet').hidden = true;
  const f = $('face').getContext('2d'); f.clearRect(0, 0, 156, 156); f.drawImage(bossSprite(th.boss, 126), 0, 0, 156, 156); hud(); save();
}
const newFloor = (hero, f, p0, w, a, best) => start({ hero, f, p0, p: p0, seed: Math.random() * 1e9 | 0, mask: 0, x: null, y: null, w, a, seen: [], open: [], hist: [], rew: hero === 'rogue' ? 5 : 3, ora: 1, best });
const retry = () => { const h = S.hist[0]; start({ ...S, p: S.p0, mask: 0, x: null, y: null, w: h ? h.w : S.w, a: h ? h.a : S.a, hist: [], rew: S.hero === 'rogue' ? 5 : 3, ora: 1 }); say('The floor resets. You remember the map.'); };
function hud() {
  $('fl').innerHTML = `Floor ${S.f}<small>${th.place}</small>`; $('boss').innerHTML = `${th.bname.split(',')[0]}<b>${fmt(L.boss.n)}</b>`;
  const r = Math.min(1, S.p / L.boss.n); $('bar').firstChild.style.transform = `scaleX(${r})`; const k = keysIn(L, S.mask);
  $('bar').lastChild.textContent = (S.p > L.boss.n ? 'You can beat the boss' : `Your power is ${r < .01 ? 'under 1' : Math.floor(r * 100)}% of the boss`) + (k ? `, ${k} key held` : '');
  $('bRew').lastChild.textContent = `Rewind ${S.rew}`; $('bRew').disabled = !S.rew || !S.hist.length; $('bOra').lastChild.textContent = `Oracle ${S.ora}`; $('bOra').disabled = !S.ora;
}
let tt; const say = (s, ms = 3000) => { const t = $('toast'); t.textContent = s; t.classList.add('on'); clearTimeout(tt); tt = setTimeout(() => t.classList.remove('on'), ms); };

// ---------- moving and acting ----------
const bossAt = (x, y) => !S.won && Math.abs(x - L.boss.x) <= 1 && y >= 2 && y <= 4;
const entAt = (x, y) => L.ents.find(e => !taken(e) && e.x === x && e.y === y);
const secAt = (x, y) => L.secrets.find(s => s.x === x && s.y === y && !S.open.has(s.room));
const pillar = (x, y) => y < 7 && Math.abs(x - L.boss.x) === 4 && (y === 2 || y === 5);
const free = (x, y) => T_(x, y) === 1 && !entAt(x, y) && !bossAt(x, y) && !pillar(x, y);
function route(tx, ty, next) { // shortest walk to a tile, or to a tile beside it
  const W = L.W, from = new Int32Array(W * L.H).fill(-1), q = [S.y * W + S.x]; from[q[0]] = q[0];
  const done = (x, y) => next ? next(x, y) : x === tx && y === ty;
  for (let h = 0; h < q.length; h++) { const x = q[h] % W, y = q[h] / W | 0; if (done(x, y)) { const o = []; for (let c = q[h]; c !== q[0]; c = from[c]) o.unshift([c % W, c / W | 0]); return o; } for (const [a, b] of [[0, -1], [1, 0], [-1, 0], [0, 1]]) { const c = (y + b) * W + x + a; if (free(x + a, y + b) && from[c] < 0) { from[c] = q[h]; q.push(c); } } }
  return null;
}
const beside = (e) => (x, y) => Math.abs(x - e.x) + Math.abs(y - e.y) === 1;
function tap(x, y) {
  if (busy) return; const seen = lit(x, y);
  let e = seen && (entAt(x, y) || (bossAt(x, y) || (bossAt(x, y + 1)) ? L.boss : null) || secAt(x, y));
  if (seen && !e) { const b = entAt(x, y + 1); if (b && !free(x, y)) e = b; }
  if (!seen) { SFX.no(); return say('You have not explored that part yet.', 1600); }
  const p = e ? e === L.boss ? route(0, 0, (a, b) => [[1, 0], [-1, 0], [0, 1], [0, -1]].some(([i, j]) => bossAt(a + i, b + j))) : route(0, 0, beside(e)) : route(x, y);
  if (!p) { if (e || T_(x, y) === 1) { SFX.no(); say('Something stands in the way.', 1500); } return; }
  hintE = null; path = p; goal = e || null; cam.free = false; if (e !== warned) warned = null; walk();
}
async function walk() {
  if (busy) return; busy = true;
  while (path.length) { const [x, y] = path.shift(), dx = S.x - x, dy = S.y - y; if (dx) H.face = -Math.sign(dx); S.x = x; S.y = y; SFX.step(); await wait(105, t => { H.ox = dx * (1 - t); H.oy = dy * (1 - t); }); }
  H.ox = H.oy = 0; const e = goal; goal = null; if (e) { await act(e); reveal(); } busy = false; save(); if (S && !S.won && $('sheet').hidden) stuck();
}
const snap = () => S.hist.push({ p: S.p, mask: S.mask, x: S.x, y: S.y, w: S.w, a: S.a });
const burst = (x, y, c, n = 16, v = 4) => { for (let i = 0; i < n; i++) { const a = Math.random() * 7, s = Math.random() * v; parts.push({ x, y, vx: Math.cos(a) * s, vy: Math.sin(a) * s - 1.5, l: 1, c, r: .05 + Math.random() * .09, g: 7 }); } };
const orbs = (x, y, c, n = 12) => { for (let i = 0; i < n; i++) parts.push({ x: x + Math.random() - .5, y: y + Math.random() - .7, l: 1, c, r: .09, home: 1, d: i * 28 }); };
const pop = (s, x, y, c, z = 1) => pops.push({ s, x, y, c, l: 1, z });
async function act(e) {
  const dx = Math.sign(e.x - S.x), dy = Math.sign(e.y - S.y); if (dx) H.face = dx;
  const lunge = (k = .5) => wait(90, t => { H.ox = dx * k * t; H.oy = dy * k * t; }), back = () => wait(110, t => { H.ox *= 1 - t; H.oy *= 1 - t; });
  if (e === L.boss) return boss();
  if (e.room != null) { await strike(e.x + .5, e.y + .5); SFX.wall(); burst(e.x + .5, e.y + .5, th.wf, 34, 5); S.open.add(e.room); S.seen.add(e.room); carve(); paint(); await recover(); return say('A hidden room! Treasure lies inside.'); }
  if (e.kind === 'mon') {
    if (S.p <= e.n && warned !== e) { warned = e; SFX.no(); return say(S.p === e.n ? 'An even match still loses. Tap again to fight anyway.' : 'It is stronger than you. Tap again to fight anyway.'); }
    warned = null; snap(); await strike(e.x + .5, e.y + .45);
    if (S.p > e.n) { const add = absorb(S.hero, e.n); e.die = 0; const rest = recover(); await wait(170, t => e.die = t); S.mask |= bit(e); delete e.die; burst(e.x + .5, e.y + .5, e.art[1] || '#efe6d0', 20); orbs(e.x + .5, e.y + .5, '#46d6bd'); SFX.absorb(); S.p += add; pop('+' + fmt(add), S.x + .5, S.y - .5, '#7ff0da'); await wait(240); await rest; hud(); return; }
    await recover(); return fall(e.n, e.kind === 'mon' ? 'The monster was stronger.' : '');
  }
  if (e.kind === 'lock' && keysIn(L, S.mask) < 1) { SFX.no(); return say('Locked. Find a key on this floor.'); }
  snap();
  if (e.kind === 'lock') { await lunge(.3); S.mask |= bit(e); SFX.key(); shake = 4; burst(e.x + .5, e.y + .5, '#8a5a35', 18); await back(); hud(); if (L.ents.some(o => o.kind === 'lock' && !taken(o))) say('The key breaks in the lock.'); return; }
  await lunge(.5); S.mask |= bit(e);
  if (e.kind === 'key') { SFX.key(); orbs(e.x + .5, e.y + .5, '#ffcf4a', 8); await back(); hud(); return say(L.ents.filter(o => o.kind === 'lock').length > 1 ? 'One key, two locked doors. Choose well.' : 'A key. It opens the locked door on this floor.'); }
  const m = mult(e), t = tier(e.m); S.p = Math.floor(S.p * m); S[e.slot === 'weapon' ? 'w' : 'a'] = Math.max(t, S[e.slot === 'weapon' ? 'w' : 'a']);
  SFX.gear(); orbs(e.x + .5, e.y + .5, TIER[t], 18); pop('×' + m, S.x + .5, S.y - .6, '#ffcf4a', 1.6); burst(S.x + .5, S.y + .3, '#ffcf4a', 16); await back(); hud(); say(`${GEAR[S.hero][e.slot][t - 1]}: your power is multiplied by ${m}.`); await wait(200);
}
function stuck() {
  if (S.p > L.boss.n && openTo({ req: L.bossReq })) return; const k = keysIn(L, S.mask);
  if (!L.ents.some(e => !taken(e) && openTo(e) && gain(S.hero, e, S.p, k) >= 0) && !L.secrets.some(s => !S.open.has(s.room) && openTo({ req: L.rooms[s.room].par.req }))) say('Nothing left here that you can beat. Rewind, or restart the floor from the menu.', 6000);
}
async function fall(n, why) {
  SFX.lose(); shake = 14; burst(S.x + .5, S.y + .4, '#e2453c', 26); await wait(620, t => { H.rot = t * 1.5; H.a = 1 - t * .5; });
  sheet(`<h2>You fell</h2><p>${why} It had <b class="n">${fmt(n)}</b> against your <b class="n">${fmt(S.p)}</b></p><p>Same floor, same monsters. A different route changes everything.</p>`, [[`Rewind that fight (${S.rew} left)`, 'go', () => { close(); rewind(); }, !S.rew], ['Restart the floor', 'alt', retry]]);
}
async function boss() {
  if (S.p <= L.boss.n && warned !== L.boss) { warned = L.boss; SFX.no(); return say(`${th.bname} is stronger than you. Tap again to fight anyway.`); }
  warned = null; snap(); const b = L.boss; fight = { t: 0, by: 0, flash: 0, a: 1 }; cry(); shake = 16; await wait(850, t => fight.t = t);
  if (b.x !== S.x) H.face = Math.sign(b.x - S.x);
  for (let i = 0; i < 3; i++) { await strike(b.x + .5, 3, 1, i); fight.flash = 1; const rest = recover(220); await wait(210, t => { fight.flash = 1 - t; }); await rest; fight.flash = 0; if (i === 0) await rage(); }
  if (S.p <= b.n) { await rage(1); await fall(b.n, `${th.bname} was stronger.`); fight = null; return; }
  fight.a = .999; await die(); // the boss's number goes out as it falls
  S.won = true; const add = absorb(S.hero, b.n); orbs(b.x + .5, 3, '#46d6bd', 36); S.p += add; pop('+' + fmt(add), S.x + .5, S.y - .6, '#7ff0da', 1.6); SFX.win(); hud(); await wait(1300); fight = null;
  const f = S.f, best = Math.max(S.best || 0, f), last = f % FLOORS.length === 0, p0 = f % 100 ? S.p : 10; // every second time round, start small again so the numbers never overflow
  // save the next floor straight away, so closing the page here loses nothing
  const go = () => start(S.next);
  sheet(`<canvas id="won" width="380" height="380"></canvas><h2>${last ? 'The lich is dust' : th.bname + ' slain'}</h2><p>You absorbed <b class="n">${fmt(add)}</b> and now stand at <b class="n">${fmt(S.p)}</b></p><p>${last ? `${HERO[S.hero].name} takes back the ${LOOT[S.hero].name}. But the stairs keep going, and every guardian is stirring again${f % 100 ? ', far stronger.' : '. The dark drinks your power back down to 10.'}` : `Next floor: ${TH(f + 1).place}. Its guardian: ${TH(f + 1).bname}.${f + 1 < FLOORS.length ? f % 5 === 1 ? ' Mordrath has fled deeper still.' : '' : f + 1 === FLOORS.length ? ' He has nowhere left to run.' : ''}`}</p>`, [[`Descend to floor ${f + 1}`, 'go', go]]);
  const k = $('won').getContext('2d'); k.drawImage(heroSprite(S.hero, S.w, S.a, 307), 0, 0, 380, 380);
  S.next = { hero: S.hero, f: f + 1, p0, p: p0, seed: Math.random() * 1e9 | 0, mask: 0, x: null, y: null, w: S.w, a: S.a, seen: [], open: [], hist: [], rew: S.hero === 'rogue' ? 5 : 3, ora: 1, best, snd };
}
function rewind() {
  if (!S.rew || !S.hist.length || (busy && $('sheet').hidden && H.rot === 0)) return; const h = S.hist.pop(); Object.assign(S, h); S.rew--; FX.length = 0; reset(); Object.assign(H, REST, { rot: 0, a: 1 }); path = []; goal = warned = hintE = fight = null; SFX.rew(); burst(S.x + .5, S.y + .4, '#46d6bd', 24); hud(); save(); say('Time turns back one step.', 1500);
}
function oracle() {
  if (busy || !S.ora) return; const r = solve(L, S.hero, S.mask, S.p); S.ora--; hud(); save();
  if (r.top <= L.boss.n) return say(`This path cannot beat the boss. Rewind, or restart the floor.`, 6000);
  const e = L.ents.find(e => e.i === r.route[0]); hintE = e || L.boss; const s = L.secrets.find(s => !S.open.has(s.room) && L.rooms[s.room].req === e?.req && Math.abs(L.rooms[s.room].x - e.x) < 3 && Math.abs(L.rooms[s.room].y - e.y) < 3); if (s) hintE = s;
  setMap(true); say(e ? s ? 'The boss can still fall. Break the marked wall next.' : 'The boss can still fall. The marked one comes next.' : 'You are ready. Face the boss.', 5000);
}

// ---------- sheets ----------
function sheet(html, btns) { const c = $('card'); c.innerHTML = html + btns.map((b, i) => `<button class="${b[1]}" id="sb${i}" ${b[3] ? 'disabled' : ''}>${b[0]}</button>`).join(''); $('sheet').hidden = false; btns.forEach((b, i) => $('sb' + i).onclick = () => { wake(); b[2](); }); c.querySelector('button:not(:disabled)').focus({ preventScroll: true }); }
const close = () => $('sheet').hidden = true;
const help = (then) => sheet(`<h2>How to survive</h2><ul><li>Tap a tile to walk. Tap a creature to fight it. Drag to look around.</li><li>The higher number wins and absorbs the loser. A tie loses. <b style="color:var(--teal)">Teal</b> numbers you can beat, <b style="color:#ff8d7c">red</b> ones you cannot.</li><li>Weapons and armor <b style="color:var(--gold)">multiply</b> your number once, when you pick them up. The bigger you are first, the more they give.</li><li>Look for cracked walls. The best gear is hidden behind them.</li><li>Only some routes leave you strong enough for the boss, and one always exists.</li></ul>`, [['Got it', 'go', then || close]]);
function menu() { sheet(`<h2>Floor ${S.f}</h2><p>${HERO[S.hero].name} the ${HERO[S.hero].job}, power <b class="n">${fmt(S.p)}</b></p>`, [['Keep going', 'go', close], ['Restart the floor', 'alt', retry], ['How to play', 'alt', () => help()], [`Sound is ${snd ? 'on' : 'off'}`, 'alt', () => { snd = !snd; save(); menu(); }], ['Back to the title', 'alt', () => { save(); close(); title(); }]]); }

// ---------- opening cutscene ----------
let cut = null;
function cutscene(hero, done) {
  const o = LOOT[hero]; cut = { hero, o, i: -1, t: 0, bits: [], end: 0, done, beats: [[3600, o.where], [3600, 'Then Mordrath came. A lich who lives on the strength of others.'], [4600, o.theft], [3600, '“Come and take it back, if you can survive the way down.”'], [3400, o.vow]] };
  $('title').hidden = true; $('scene').hidden = false; beat();
}
function beat() { if (!cut || cut.end) return; cut.i++; cut.t = 0; cut.zap = 0; if (cut.i >= cut.beats.length) return endCut(); $('line').textContent = cut.beats[cut.i][1]; if (cut.i === 1) { SFX.roar(); shake = 8; } if (cut.i === 2) { tone(700, 0, 2.6, 'sawtooth', .06, 60); shake = 14; } if (cut.i === 3) [300, 260, 300, 240, 200].forEach((f, k) => tone(f, k * .14, .13, 'square', .07, f * .7)); }
function endCut() { if (!cut || cut.end) return; cut.end = 1; const d = cut.done; cut = null; shake = 0; $('scene').hidden = true; d(); }
function drawCut(dt) {
  const c = cut; c.t += dt; if (c.t > c.beats[c.i][0]) { beat(); if (!cut) return; }
  const i = c.i, u = Math.min(1, c.t / c.beats[i][0]), ez = v => { v = Math.max(0, Math.min(1, v)); return v * v * (3 - 2 * v); }, W = VW, gy = VH * .66, z = Math.min(W * .4, VH * .27, 250), m = W / 2, half = Math.min(W / 2, 360);
  const hx0 = m - half * .5, gx = m + half * .56, lx0 = m + half * .3;
  X.setTransform(DPR, 0, 0, DPR, 0, 0); X.fillStyle = '#210811'; X.fillRect(0, 0, W, VH); if (shake > .3 && !calm) X.translate((Math.random() - .5) * shake, (Math.random() - .5) * shake); shake *= .95 ** (dt / 16);
  const dark = i === 0 ? 0 : i === 1 ? ez(u * 3) : 1; let q = X.createLinearGradient(0, 0, 0, gy); q.addColorStop(0, c.o.sky[0]); q.addColorStop(1, c.o.sky[1]); X.fillStyle = q; X.fillRect(-20, -20, W + 40, gy + 40);
  X.fillStyle = '#ffe2a0'; X.beginPath(); X.arc(m - half * .25, gy * .42, z * .42, 0, 7); X.fill();
  const hill = (y, a, col, s) => { X.fillStyle = col; X.beginPath(); X.moveTo(-20, VH); for (let x = -20; x <= W + 20; x += 16) X.lineTo(x, y - Math.abs(Math.sin(x / s + a)) * z * .4); X.lineTo(W + 20, VH); X.fill(); }; hill(gy - 8, 1, c.o.sky[1] + '', 120); q = X.createLinearGradient(0, gy * .4, 0, gy); q.addColorStop(0, 'rgba(40,8,30,0)'); q.addColorStop(1, 'rgba(40,8,30,.6)'); X.fillStyle = q; X.fillRect(-20, gy * .4, W + 40, gy); hill(gy + 6, 2.2, '#4a1c34', 80);
  // the hero's home, in silhouette
  const s = z / 100, hx = hx0 - z * .1; X.fillStyle = '#331024'; X.save(); X.translate(hx, gy + 4); X.scale(s, s); X.beginPath();
  if (c.hero === 'mage') { X.rect(-52, -150, 40, 150); X.moveTo(-62, -150); X.lineTo(-32, -205); X.lineTo(-2, -150); X.rect(-12, -70, 60, 70); X.moveTo(-14, -70); X.lineTo(18, -100); X.lineTo(52, -70); } else if (c.hero === 'rogue') { X.rect(-50, -140, 11, 140); X.rect(34, -140, 11, 140); X.rect(-58, -122, 111, 9); X.moveTo(-74, -160); X.quadraticCurveTo(-2, -140, 70, -160); X.lineTo(62, -140); X.quadraticCurveTo(-2, -130, -66, -140); } else { for (const [x, h] of [[-46, 120], [22, 95]]) { X.moveTo(x - 44, 0); X.lineTo(x, -h); X.lineTo(x + 44, 0); X.rect(x - 3, -h - 16, 5, 20); } } X.fill(); X.fillStyle = '#ffc46b'; if (c.hero === 'mage') { X.fillRect(-37, -130, 9, 16); X.fillRect(10, -52, 10, 14); } X.restore();
  // dungeon mouth
  X.save(); X.translate(gx, gy + 6); X.scale(s, s); X.fillStyle = '#5b4050'; X.beginPath(); X.moveTo(-66, 4); X.lineTo(-58, -110); X.quadraticCurveTo(0, -176, 60, -112); X.lineTo(70, 4); X.fill(); X.fillStyle = '#7a5a68'; for (let k = 0; k < 7; k++) { const a = Math.PI + k * Math.PI / 6; X.save(); X.translate(Math.cos(a) * 46, -76 + Math.sin(a) * 50); X.rotate(a + Math.PI / 2); X.fillRect(-11, -9, 22, 18); X.restore(); } X.fillRect(-55, -70, 18, 74); X.fillRect(37, -70, 18, 74); X.fillStyle = '#0c0613'; X.beginPath(); X.moveTo(-36, 4); X.lineTo(-36, -76); X.arc(0, -76, 36, Math.PI, 0); X.lineTo(36, 4); X.fill(); X.restore();
  if (dark && i > 0) { X.fillStyle = `rgba(16,4,30,${.42 * dark})`; X.fillRect(-20, -20, W + 40, gy + 40); }
  X.fillStyle = '#2a0c18'; X.fillRect(-20, gy, W + 40, VH); X.fillStyle = '#5a2436'; X.fillRect(-20, gy, W + 40, 6);
  const glowAt = (x, y, r, col) => { const g2 = X.createRadialGradient(x, y, 0, x, y, r); g2.addColorStop(0, col); g2.addColorStop(1, 'transparent'); X.fillStyle = g2; X.fillRect(x - r, y - r, r * 2, r * 2); };
  const spr = (im, x, y, w, op = {}) => { X.save(); X.globalAlpha = op.a ?? 1; X.translate(x, y); X.rotate(op.r || 0); X.scale(op.f || 1, 1); if (im.layers) { const k = w * 1.24 / im.w; X.translate(-w * .62, -w * 1.12); X.scale(k, k); drawRig(X, im, calm ? 0 : now / 1000, 1, op); } else X.drawImage(im, -w * .62, -w * 1.12, w * 1.24, w * 1.24); X.restore(); };
  const drain = i < 2 ? 0 : i > 2 ? 1 : ez((u - .18) / .6), hop = calm ? 0 : Math.sin(now / 260) * z * .012;
  // the lich: rises, drains, then slips into the dark
  const flee = i === 3 ? ez((u - .55) / .42) : i > 3 ? 1 : 0, la = i < 1 ? 0 : i === 1 ? ez((u - .15) / .35) : 1 - ez((flee - .55) / .45), lx = lx0 + (gx - lx0) * flee, ly = gy + 14 - z * .1 + hop * 3 - (i === 1 ? (1 - la) * z * .3 : 0), lz = z * 1.32 * (1 - flee * .42);
  // the hero: struck, staggered, then on the chase
  const go = i === 4 ? ez((u - .38) / .5) : 0, hz = z * .84 * (1 - go * .25), hxx = hx0 + (gx - hx0) * go - (i === 2 ? drain * z * .1 : i > 2 ? z * .1 * (1 - go) : 0), hurt = i === 2 ? drain : i === 3 ? 1 : i === 4 ? 1 - ez(u / .3) : 0, hy = gy + 12 - (go > 0 && go < 1 && !calm ? Math.abs(Math.sin(now / 70)) * z * .06 : 0);
  if (la > 0) { glowAt(lx, ly - lz * .5, lz * .9, `rgba(125,255,176,${.3 * la})`); { const rg = bossRig('lich', Math.ceil(z * 1.32 * DPR)), k = lz * 1.24 / rg.w; X.save(); X.globalAlpha = la; X.translate(lx, ly); X.scale(k, k); X.translate(-rg.w / 2, -rg.w * .903); drawRig(X, rg, calm ? 0 : now / 1000, i === 2 ? 2 : 1); X.restore(); } }
  if (i === 2 && drain > 0 && drain < 1) for (let k = 0; k < 3; k++) { X.strokeStyle = ['#7dffb055', '#7dffb0', '#f2fff7'][k]; X.lineWidth = [16, 6, 2][k]; X.lineCap = 'round'; X.beginPath(); for (let j = 0; j <= 10; j++) { const v = j / 10, x = hxx + (lx - lz * .36 - hxx) * v, y = hy - hz * .45 + (ly - lz * .3 - hy + hz * .45) * v + Math.sin(now / 60 + j * 1.6 + k) * 9 * Math.sin(v * Math.PI); j ? X.lineTo(x, y) : X.moveTo(x, y); } X.stroke(); }
  spr(heroRig(c.hero, 0, 0, Math.ceil(z * .84 * DPR)), hxx, hy, hz, { walk: go > 0 && go < 1 && !calm ? 1 : 0, r: -hurt * .3, a: i === 4 ? 1 - ez((u - .8) / .12) : 1 });
  // the stolen treasure
  const iw = z * .36, sx1 = hx0 + z * .42, sy1 = gy - z * .3 + hop * 2, it = i < 2 ? 0 : i === 2 ? ez((u - .3) / .4) : 1; if (la > 0 || i < 2) spr(itemSprite(c.o.item, '', Math.ceil(iw * DPR)), sx1 + (lx - lz * .42 - sx1) * it, sy1 + (ly - lz * .28 - sy1) * it - Math.sin(it * Math.PI) * z * .4 + iw * .5, iw * (1 - flee * .4), { a: i < 2 ? 1 : la, r: it * 6.28 });
  // numbers: his climbs by what the hero loses
  const cz = cam.z; cam.z = 62; const num = (n, x, y, bg, fg, up) => badge(fmt(n), x, y, bg, fg, 1.1, up);
  if (i < 4 || u < .8) num(Math.max(10, 9999 - 9989 * drain), hxx, hy - hz * 1.08, hurt > .1 && i === 2 ? '#c9302c' : '#fff6dc', hurt > .1 && i === 2 ? '#fff' : '#2a0d16'); if (la > .9) num(66600 + 9989 * drain, lx, ly - lz * 1.13, '#c9302c', '#fff', 1); cam.z = cz;
  if (i === 2 && drain > 0 && drain < 1 && !calm) c.bits.push({ v: 0, y: Math.random() - .5 }); c.bits = c.bits.filter(b => (b.v += dt / 700) < 1); for (const b of c.bits) { X.fillStyle = '#fff6dc'; X.beginPath(); X.arc(hxx + (lx - lz * .36 - hxx) * b.v, hy - hz * .45 + (ly - lz * .3 - hy + hz * .45) * b.v + b.y * 50 * (1 - b.v), 4, 0, 7); X.fill(); }
  if (i === 4 && u > .86) { X.fillStyle = `rgba(33,8,17,${(u - .86) / .14})`; X.fillRect(-20, -20, W + 40, VH + 40); }
}
$('scene').onclick = e => { wake(); if (e.target.id === 'bSkip') endCut(); else beat(); };

// ---------- title ----------
let pick = load()?.hero || 'mage';
function title() {
  S = null; $('hud').hidden = true; $('title').hidden = false; const s = load(), ok = s && s.f;
  $('bCont').hidden = !ok; if (ok) $('bCont').textContent = `Continue: ${HERO[s.hero].name}, floor ${s.f}`; $('bNew').textContent = 'Enter the dungeon'; armed = false; heroes(); poster();
}
function heroes() {
  $('heroes').innerHTML = Object.keys(HERO).map(h => `<button role="radio" id="h-${h}" aria-checked="${h === pick}"><canvas width="372" height="372"></canvas><span>${HERO[h].name}</span></button>`).join('');
  for (const h in HERO) { const b = $('h-' + h); b.firstChild.getContext('2d').drawImage(heroSprite(h, 0, 0, 300), 0, 0); b.onclick = () => { wake(); pick = h; SFX.step(); for (const o in HERO) $('h-' + o).setAttribute('aria-checked', o === h); $('about').textContent = HERO[h].about; armed = false; $('bNew').textContent = 'Enter the dungeon'; }; }
  $('about').textContent = HERO[pick].about;
}
let PD = 1; // the home screen scene is redrawn every frame, see title.js
function poster() { const c = $('poster'); PD = Math.min(2, devicePixelRatio || 1); c.width = innerWidth * PD; c.height = innerHeight * PD; posterFrame(); }
function posterFrame() { const w = innerWidth, h = innerHeight, gy = Math.min(h * .72, h - 210); const wide = h < 520 && w > h * 1.4; // a phone on its side: he stands beside the title
  LichScene($('poster').getContext('2d'), w, h, PD, now / 1000, wide ? { m: w * .85, gy: h - 14, z: h * .84, still: calm } : { m: w / 2, gy, z: Math.min(w * 1.12, gy * .82, 620), still: calm }); }
// a hero standing alive in a small canvas: the title choices and the victory card
const pose = (c, rg) => { const k = c.getContext('2d'); k.setTransform(1, 0, 0, 1, 0, 0); k.clearRect(0, 0, c.width, c.height); k.scale(c.width / rg.w, c.width / rg.w); drawRig(k, rg, calm ? 0 : now / 1000); };
let armed = false;
$('bNew').onclick = () => { wake(); const s = load(); if (s?.f > 1 && !armed) { armed = true; $('bNew').textContent = `Tap again to replace your floor ${s.f} run`; return; } const h = pick; cutscene(h, () => { newFloor(h, 1, 10, 0, 0, s?.best); help(() => { close(); say('Tap a creature with a teal number.', 6000); }); }); };
$('bCont').onclick = () => { wake(); start(load()); };
$('bMap').onclick = () => setMap(!mapMode); $('bRew').onclick = () => { if (!busy) rewind(); }; $('bOra').onclick = oracle; $('bMenu').onclick = () => { wake(); if (!busy) menu(); };

// ---------- camera and input ----------
const near = () => Math.max(44, Math.min(74, VW / 7.4, VH / 9));
function setMap(v) { mapMode = v; $('bMap').setAttribute('aria-pressed', v); cam.free = false; cam.tz = v ? Math.min(VW / (L.W + .4), (VH - 215) / L.H) : near(); if (v) { cam.tx = L.W / 2; cam.ty = L.H / 2; } }
function follow(k) {
  cam.z += (cam.tz - cam.z) * k; if (!cam.free) { let x = mapMode ? L.W / 2 : S.x + H.ox + .5, y = mapMode ? L.H / 2 : S.y + H.oy + .3; if (!mapMode && S.y <= 7) y -= 1.7; if (fight) { x = L.boss.x + .5; y = 3.3; } // keep the boss's number clear of the top bar
    if (!mapMode) { const hw = VW / 2 / cam.z; x = L.W > hw * 2 ? Math.max(hw - .3, Math.min(L.W - hw + .3, x)) : L.W / 2; } cam.x += (x - cam.x) * k; cam.y += (y - cam.y) * k; }
}
const midY = () => VH / 2 + 8, sx = x => (x - cam.x) * cam.z + VW / 2, sy = y => (y - cam.y) * cam.z + midY();
let dn = null;
cv.onpointerdown = e => { wake(); if (!S || dn) return; cv.setPointerCapture(e.pointerId); dn = { id: e.pointerId, x: e.clientX, y: e.clientY, cx: cam.x, cy: cam.y, m: 0 }; };
cv.onpointermove = e => { if (!dn || dn.id !== e.pointerId || !S) return; const dx = e.clientX - dn.x, dy = e.clientY - dn.y; if (Math.hypot(dx, dy) > 12) dn.m = 1; if (dn.m && !busy) { cam.free = true; cam.x = Math.max(0, Math.min(L.W, dn.cx - dx / cam.z)); cam.y = Math.max(0, Math.min(L.H, dn.cy - dy / cam.z)); } };
cv.onpointerup = e => { if (!dn || dn.id !== e.pointerId) return; const m = dn.m; dn = null; if (m || !S || !$('sheet').hidden) return; const x = Math.floor((e.clientX - VW / 2) / cam.z + cam.x), y = Math.floor((e.clientY - midY()) / cam.z + cam.y); if (mapMode) { const w = pickNear(x, y); setMap(false); return tap(...w); } tap(x, y); };
const pickNear = (x, y) => { const c = [...L.ents.filter(e => !taken(e)), ...L.secrets.filter(s => !S.open.has(s.room))].filter(e => lit(e.x, e.y) && Math.hypot(e.x - x, e.y - y) < 1.5).sort((a, b) => Math.hypot(a.x - x, a.y - y) - Math.hypot(b.x - x, b.y - y))[0]; return c ? [c.x, c.y] : [x, y]; };
cv.onpointercancel = () => dn = null;
addEventListener('keydown', e => { if (cut) { if (e.key === 'Escape') endCut(); else if (e.key === ' ' || e.key === 'Enter' || e.key === 'ArrowRight') { e.preventDefault(); beat(); } return; } if (!S || !$('sheet').hidden || busy) return; const d = { ArrowUp: [0, -1], w: [0, -1], ArrowDown: [0, 1], s: [0, 1], ArrowLeft: [-1, 0], a: [-1, 0], ArrowRight: [1, 0], d: [1, 0] }[e.key]; if (d) { e.preventDefault(); const x = S.x + d[0], y = S.y + d[1]; if (free(x, y) || entAt(x, y) || bossAt(x, y) || secAt(x, y)) tap(x, y); } else if (e.key === 'm') setMap(!mapMode); });
function size() { VW = innerWidth; VH = innerHeight; DPR = Math.min(2.5, devicePixelRatio || 1); cv.width = VW * DPR; cv.height = VH * DPR; if (S) setMap(mapMode); SP = Math.ceil(near() * DPR * 1.15); if (!$('title').hidden) poster(); }
addEventListener('resize', size);

// ---------- drawing ----------
function badge(s, x, y, bg, fg, z, up) {
  const f = Math.max(12.5, Math.min(24, cam.z * .36)) * z; X.font = `${f}px "Passion One","Arial Black",sans-serif`; const w = X.measureText(s).width + f * .7 + (up ? f * .62 : 0), h = f * 1.12, l = x - w / 2;
  X.fillStyle = INK; X.beginPath(); X.roundRect(l - 2.5, y - h - 2.5, w + 5, h + 5, h / 2); X.fill(); X.fillStyle = bg; X.beginPath(); X.roundRect(l, y - h, w, h, h / 2); X.fill();
  X.fillStyle = fg; X.textAlign = 'left'; X.textBaseline = 'middle'; X.fillText(s, l + f * .35, y - h * .46); if (up) { const a = l + w - f * .55, b = y - h / 2; X.beginPath(); X.moveTo(a, b - f * .28); X.lineTo(a + f * .27, b + f * .2); X.lineTo(a - f * .27, b + f * .2); X.fill(); }
}
function draw(dt) {
  X.setTransform(DPR, 0, 0, DPR, 0, 0); X.fillStyle = th.vo; X.fillRect(0, 0, VW, VH);
  if (shake > .3 && !calm) { X.translate((Math.random() - .5) * shake, (Math.random() - .5) * shake); } shake *= .86 ** (dt / 16);
  const z = cam.z, bob = i => calm ? 0 : Math.sin(now / 330 + i * 1.7) * .035; X.imageSmoothingQuality = 'medium';
  X.drawImage(stat, sx(0), sy(0), L.W * z, L.H * z);
  for (const s of L.secrets) if (!S.open.has(s.room) && lit(s.x, s.y)) { const a = S.hero === 'rogue' ? .55 + .3 * Math.sin(now / 300) : Math.max(0, Math.sin(now / 700 + s.x)) ** 8 * .7; X.fillStyle = `rgba(255,240,180,${a * .5})`; X.beginPath(); X.arc(sx(s.x + .5), sy(s.y + .5), z * .42, 0, 7); X.fill(); }
  const put = (im, x, y, w, sq = 0, o = {}) => { X.save(); X.globalAlpha = o.a ?? 1; X.translate(sx(x), sy(y)); if (!o.nosh) { for (const [k, a] of [[.42, .13], [.34, .16], [.24, .2]]) { X.fillStyle = `rgba(20,4,16,${a})`; X.beginPath(); X.ellipse(0, -z * .02, z * w * k, z * w * k * .3, 0, 0, 7); X.fill(); } } if (o.z) X.translate(0, -z * o.z); if (o.rot) X.rotate(o.rot); X.scale((o.face || 1) * (1 - sq), 1 + sq); if (im.layers) { const k = z * w * 1.24 / im.w; X.translate(-z * w * .62, -z * w * 1.12); X.scale(k, k); drawRig(X, im, calm ? 0 : now / 1000 + (o.ph || 0), o.amp || 1, o); } else X.drawImage(im, -z * w * .62, -z * w * 1.12, z * w * 1.24, z * w * 1.24); X.restore(); };
  const list = [];
  if (S.seen.has('boss') && !S.won && sy(5.5) > 0) list.push([4.5, () => { const f = fight; const w = 3.1, r = bossRig(th.boss, SP * 3 | 0), t = calm ? 0 : now / 1000, br = calm ? 0 : Math.sin(t * 1.75) * .012, k = z * w * 1.24 / r.w * (f ? 1 + Math.sin(f.t * Math.PI) * .12 : 1);
    X.save(); X.globalAlpha = (f ? f.a : 1) * B.a; X.translate(sx(L.boss.x + .5 + B.x + (f?.flash && !calm ? (Math.random() - .5) * .2 : 0)), sy(4.75 + B.y)); const q = X.createRadialGradient(0, 0, 0, 0, 0, z * 1.35); q.addColorStop(0, 'rgba(20,4,16,.6)'); q.addColorStop(1, 'rgba(20,4,16,0)'); X.save(); X.scale(1, .3); X.fillStyle = q; X.fillRect(-z * 1.4, -z * 1.4, z * 2.8, z * 2.8); X.restore();
    X.translate(0, -z * B.z); if (B.r) { X.translate(0, -z * 1.5); X.rotate(B.r); X.translate(0, z * 1.5); } X.scale(k * (1 - br * .5 + B.sx), k * (1 + br + B.sy)); X.translate(-r.w / 2, -r.w * .903); drawRig(X, r, t, f ? 2 : 1, f ? { act: bossAct() } : {}); X.restore(); }]);
  for (const e of L.ents) if (!taken(e) && lit(e.x, e.y)) list.push([e.y, () => {
    const x = e.x + .5, y = e.y + .9;
    if (e.kind === 'mon') { const hov = !calm && ['ghost', 'bat', 'wisp', 'gazer'].includes(e.art[0]) ? .07 + Math.sin(now / 420 + e.i * 1.7) * .05 : 0; put(monRig(e.art[0], e.art[1], SP), x, y - hov, 1.02 * (1 - (e.die || 0) * .5), bob(e.i) * .4, { amp: 1.7, ph: e.i * 1.7, a: 1 - (e.die || 0), rot: (e.die || 0) * .9 }); }
    else if (e.kind === 'lock') put(itemSprite('lock', '', SP), x, y + .08, .98, 0);
    else if (e.kind === 'key') put(itemSprite('key', '', SP), x, y - .08 + bob(e.i) * 2, .7);
    else { put(itemSprite('plinth', '', SP), x, y + .08, .82); put(itemSprite(e.slot === 'armor' ? 'armor' : 'weapon_' + S.hero, TIER[tier(e.m)], SP), x, y - .3 + bob(e.i) * 2, .72, 0, { nosh: 1 }); }
  }]);
  const hx = S.x + .5 + H.ox, hy = S.y + .9 + H.oy, mv = !H.atk && (path.length || H.ox || H.oy); H.walk += ((mv && !calm && !H.sw ? 1 : 0) - H.walk) * Math.min(1, dt / 70); list.push([S.y + H.oy + .01, () => put(heroRig(S.hero, S.w, S.a, SP), hx, hy - (mv && !calm ? Math.abs(Math.sin(now / 55)) * .07 : 0), 1.12, (mv ? 0 : bob(9) * .4) + H.sq, { walk: H.walk, swing: H.sw, up: H.up, tilt: H.tilt, z: H.z, face: H.face, a: H.a * H.v, rot: H.rot + H.spin })]);
  drawFx(dt, 1); list.sort((a, b) => a[0] - b[0]).forEach(o => o[1]()); drawFx(dt, 0);
  for (const t of L.torch) if (lit(t.x, t.y)) { const x = sx(t.x + .5), y = sy(t.y + .52), f = calm ? 1 : 1 + Math.sin(now / 90 + t.x * 3) * .12, r = z * 1.7 * f, q = X.createRadialGradient(x, y, 0, x, y, r); q.addColorStop(0, th.li + '66'); q.addColorStop(1, th.li + '00'); X.fillStyle = q; X.fillRect(x - r, y - r, r * 2, r * 2); X.fillStyle = INK; X.fillRect(x - z * .05, y, z * .1, z * .26); X.fillStyle = th.li; X.beginPath(); X.moveTo(x, y - z * .26 * f); X.quadraticCurveTo(x + z * .16, y, x, y + z * .06); X.quadraticCurveTo(x - z * .16, y, x, y - z * .26 * f); X.fill(); X.fillStyle = '#fffbe0'; X.beginPath(); X.ellipse(x, y - z * .02, z * .04, z * .07, 0, 0, 7); X.fill(); }
  fog(dt); X.drawImage(fogC, sx(0), sy(0), L.W * z, L.H * z);
  if (!mapMode && !cam.free) { const x = sx(hx), y = sy(hy - .4), q = X.createRadialGradient(x, y, z * 2.2, x, y, z * 7); q.addColorStop(0, 'transparent'); q.addColorStop(1, th.vo + 'b0'); X.fillStyle = q; X.fillRect(-20, -20, VW + 40, VH + 40); }
  if (!calm && !mapMode) { const [c, vx, vy, r] = DRIFT[th.drift]; X.fillStyle = c; for (let i = 0; i < 26; i++) { const k = .6 + i % 5 * .2, t = now / 1000, w = (v, m) => ((v % m) + m) % m, x = w(i * 97.3 + t * vx * k + Math.sin(t + i) * 9 - cam.x * cam.z * .6, VW + 20) - 10, y = w(i * 61.7 + t * vy * k - cam.y * cam.z * .6, VH + 20) - 10; X.globalAlpha = .28 + .3 * Math.abs(Math.sin(t * .9 + i * 2)); X.beginPath(); X.ellipse(x, y, r * k, r * k * (th.drift === 'leaf' || th.drift === 'petal' || th.drift === 'feather' ? .45 : 1), t * k + i, 0, 7); X.fill(); } X.globalAlpha = 1; }
  parts = parts.filter(p => { const s = dt / 1000; if (p.home) { if ((p.d -= dt) > 0) return true; p.x += (hx - p.x) * Math.min(1, s * 9); p.y += (hy - .5 - p.y) * Math.min(1, s * 9); p.l -= s * 1.7; } else { p.vy += p.g * s; p.x += p.vx * s; p.y += p.vy * s; p.l -= s * 1.8; } if (p.l <= 0) return false; X.globalAlpha = Math.min(1, p.l * 2); X.fillStyle = p.c; X.beginPath(); X.arc(sx(p.x), sy(p.y), p.r * z, 0, 7); X.fill(); X.globalAlpha = 1; return true; });
  if (hintE) { const big = hintE === L.boss ? 1.8 : .7, r = z * (big + (calm ? 0 : Math.sin(now / 160) * .09)); X.strokeStyle = '#ffcf4a'; X.lineWidth = Math.max(3, z * .08); X.beginPath(); X.arc(sx(hintE.x + .5), sy(hintE.y + .5), r, 0, 7); X.stroke(); }
  // numbers sit above everything
  const bump = shown < S.p ? 1.18 : 1; shown = Math.abs(S.p - shown) < Math.max(1, S.p * .002) ? S.p : shown + (S.p - shown) * Math.min(1, dt / 110);
  for (const e of L.ents) if (!taken(e) && lit(e.x, e.y) && !e.die) { const x = sx(e.x + .5), y = sy(e.y - .1); if (e.kind === 'mon') { const w = S.p > e.n; badge(fmt(e.n), x, y, w ? '#46d6bd' : '#c9302c', w ? '#07251f' : '#fff', 1, !w); } else if (e.kind === 'gear') badge('×' + mult(e), x, y - z * .06, '#ffcf4a', '#3a1c06', 1); }
  if (S.seen.has('boss') && !S.won && (!fight || fight.a === 1)) { const w = S.p > L.boss.n; badge(fmt(L.boss.n), sx(L.boss.x + .5), sy(1.28), w ? '#46d6bd' : '#c9302c', w ? '#07251f' : '#fff', 1.4, !w); }
  H.num += ((H.atk ? 0 : 1) - H.num) * Math.min(1, dt / 60); if (H.a === 1 && H.num > .05) { X.globalAlpha = H.num; badge(fmt(shown), sx(hx), sy(hy - 1.08 - H.z), '#fff6dc', '#2a0d16', 1.12 * bump); X.globalAlpha = 1; } // the hero's number steps aside so it never hides the blow
  pops = pops.filter(p => { p.l -= dt / 1100; if (p.l <= 0) return false; X.globalAlpha = Math.min(1, p.l * 2); X.font = `${Math.max(22, z * .56) * p.z}px "Passion One","Arial Black",sans-serif`; X.textAlign = 'center'; X.lineWidth = 6; X.lineJoin = 'round'; X.strokeStyle = INK; const x = Math.max(70, Math.min(VW - 70, sx(p.x))), y = sy(p.y - (1 - p.l) * 1.3 - .7); X.strokeText(p.s, x, y); X.fillStyle = p.c; X.fillText(p.s, x, y); X.globalAlpha = 1; return true; });
}
const GAME = { X, cam, H, sx, sy, tone, wait, burst, mix, calm, get S() { return S; }, get th() { return th; }, get SP() { return SP; }, get ac() { return ac; }, get snd() { return snd; }, get L() { return L; }, set shake(v) { shake = v; } }, ATK = Attacks(GAME), { FX, REST, drawFx, strike, recover } = ATK, { B, rage, cry, die, act: bossAct, reset } = Wrath(GAME, ATK);
let last = 0;
function loop(t) { const dt = Math.min(50, t - last); last = now = t; if (cut) drawCut(dt); else if (!S) { if (!calm) posterFrame(); for (const h in HERO) if (h === pick) pose($('h-' + h).firstChild, heroRig(h, 0, 0, 300)); } else if (S) { if ($('won') && !$('sheet').hidden) pose($('won'), heroRig(S.hero, S.w, S.a, 307)); const q = tweens; tweens = []; for (const w of q) { w.t += dt; const k = Math.min(1, w.t / w.ms); w.fn?.(k); if (k < 1) tweens.push(w); else w.r(); } if (S) { follow(1 - .86 ** (dt / 16)); draw(dt); } } requestAnimationFrame(loop); }

size(); title(); requestAnimationFrame(loop);
document.fonts?.load('20px "Passion One"');
window.claude?.hot?.snapshot(() => ({ playing: !!S }));
window.claude?.hot?.ready?.(d => { if (d?.playing && load()?.f) start(load()); });
window.game = { get S() { return S; }, get L() { return L; }, tap, get busy() { return busy; }, solve };
}
