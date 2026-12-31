// Pixel sprites built from a champion's own results: race sets the body, strength its bulk, durability its armour,
// speed its boots, power and mastery its aura, and the weapon is whatever the wheel gave.
const SW = 64, SH = 60, FOOT = 56, CX = 30;
const rgb = c => { const n = parseInt(c.slice(1), 16); return [n >> 16, n >> 8 & 255, n & 255]; };
const mixc = (a, b, k) => { const x = rgb(a), y = rgb(b); return '#' + x.map((v, i) => Math.round(v + (y[i] - v) * k).toString(16).padStart(2, '0')).join(''); };
const seeded = s => () => { s = s + 0x6D2B79F5 | 0; let t = Math.imul(s ^ s >>> 15, 1 | s); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; };
const LOOK = {
  human: { size: 'm', skin: 0, hair: 'short' }, goblin: { size: 's', skin: '#74b84c', ears: 'long', eye: '#ffe04a', nose: 1 },
  kobold: { size: 's', skin: '#d07a44', snout: 1, horns: 'nub', tail: 1, eye: '#ffe04a' }, halfling: { size: 's', skin: 0, hair: 'curly', bare: 1 },
  skeleton: { size: 'm', skin: '#efe9d6', skull: 1, eye: '#ff6a4a' }, elf: { size: 'm', skin: 0, hair: 'long', ears: 'elf' },
  dwarf: { size: 's', wide: 4, skin: 0, hair: 'short', beard: 1 }, orc: { size: 'l', skin: '#5f9450', tusks: 1, hair: 'mohawk', eye: '#ffb03a', ears: 'elf' },
  wolfkin: { size: 'm', skin: '#8b8f9c', snout: 1, ears: 'wolf', tail: 2, eye: '#ffd24a' }, vampire: { size: 'm', skin: '#e9dfee', hair: 'slick', eye: '#e0203a', cape: '#7c1630', fangs: 1 },
  giant: { size: 'xl', skin: '#d6a27a', hair: 'short', beard: 1 }, djinn: { size: 'l', skin: '#4a9be0', smoke: 1, hair: 'top', beard: 2, eye: '#fff2a0' },
  naga: { size: 'm', skin: '#3fae9a', serpent: 1, hair: 'long', eye: '#ffe04a' }, demon: { size: 'l', skin: '#c8382f', horns: 'big', wings: 'bat', tail: 3, eye: '#ffe04a', fangs: 1 },
  angel: { size: 'm', skin: 0, hair: 'long', wings: 'feather', halo: 1, eye: '#3f8fe0' }, dragonborn: { size: 'l', skin: '#3f8f7a', snout: 1, horns: 'back', tail: 1, eye: '#ffd24a', belly: '#d8d49a' },
  titan: { size: 'xl', skin: '#a8876a', cracks: '#ffb83a', beard: 1, hair: 'short', eye: '#ffd86a' }, seraph: { size: 'm', skin: '#f6e2cf', hair: 'long', wings: 'six', halo: 2, eye: '#ffb800' },
  dragon: { size: 'xl', skin: '#b02c3c', snout: 1, horns: 'back', wings: 'dragon', tail: 1, eye: '#ffe04a', belly: '#f0c25a' }, god: { size: 'l', skin: '#f3c98a', hair: 'long', hairc: '#fffaf0', beard: 1, halo: 3, eye: '#ffffff', cape: '#ffffff', glow: 1 },
  gnome: { size: 's', skin: 0, beard: 1, hat: '#c83a3a' }, zombie: { size: 'm', skin: '#8fae86', hair: 'short', eye: '#fff2a0', suit: '#6a6258' }, ratfolk: { size: 's', skin: '#8f8078', snout: 1, ears: 'round', tail: 1, eye: '#ff5a6a' },
  myconid: { size: 's', skin: '#f0e2c8', cap: '#d0453a', suit: '#d8c4a0' }, slime: { size: 's', skin: '#58cc86', slime: 1, suit: '#58cc86', eye: '#ffffff' }, ewok: { size: 's', skin: '#7a4e2c', ears: 'round', hood: '#d08a4a', snout: 1, suit: '#7a4e2c' },
  murloc: { size: 's', skin: '#4a9ab8', ears: 'fin', fin: '#e0a03a', hair: 'mohawk', hairc: '#e0a03a', eye: '#ffe04a', tusks: 1, bare: 1 }, catfolk: { size: 'm', skin: '#e0a04c', ears: 'wolf', tail: 1, eye: '#7ae06a', whisk: 1 },
  lizardfolk: { size: 'm', skin: '#6f9f48', snout: 1, tail: 1, belly: '#e0dca0', hair: 'mohawk', hairc: '#c8502a', eye: '#ffb03a' }, satyr: { size: 'm', skin: 0, horns: 'back', beard: 2, hair: 'curly', legs: '#7a4e2c' },
  merfolk: { size: 'm', skin: '#7accd0', serpent: 1, hair: 'long', hairc: '#e0607a', ears: 'fin', fin: '#3a8ac0' }, darkelf: { size: 'm', skin: '#6a5a94', hair: 'long', hairc: '#f4f2fa', ears: 'elf', eye: '#ff6a9a' },
  fairy: { size: 's', skin: 0, wings: 'fairy', hair: 'long', ears: 'elf', suit: '#6ac05a' }, vulcan: { size: 'm', skin: 0, hair: 'slick', ears: 'elf', suit: '#2f6ac0', badge: '#ffd45a' }, klingon: { size: 'l', skin: '#a06e4a', ridge: 1, hair: 'long', hairc: '#2a2024', beard: 2, suit: '#5a5460' },
  minotaur: { size: 'xl', skin: '#7a4a34', horns: 'big', hornc: '#efe2bc', snout: 1, tail: 1, eye: '#ff5a3a' }, cyclops: { size: 'xl', skin: '#d0a07c', one: 1, horns: 'nub' }, wookiee: { size: 'xl', skin: '#8a5a30', hair: 'long', hairc: '#6f4522', snout: 1, suit: '#8a5a30', legs: '#8a5a30', sash: 1, eye: '#5fb0e0', bare: 1 },
  gorgon: { size: 'm', skin: '#a8c488', snakes: 1, serpent: 1, eye: '#ffe04a', fangs: 1 }, cyborg: { size: 'm', skin: 0, hair: 'short', suit: '#5a6478', chrome: 1, badge: '#5fe0ff', legs: '#8a94a6' }, ent: { size: 'xl', skin: '#7a5636', leaf: 1, beard: 1, hairc: '#4f9a3a', eye: '#ffe04a', suit: '#7a5636', legs: '#6a4a2e', bare: 1 },
  lich: { size: 'l', skin: '#dfe6cc', skull: 1, eye: '#4aff9a', cape: '#4a2a80', crown: 1 }, oni: { size: 'l', skin: '#4a6fd6', horns: 'nub', tusks: 1, hair: 'spiky', hairc: '#f4f2fa', eye: '#ffe04a', suit: '#e0a03a' },
  yautja: { size: 'l', skin: '#b8a060', hair: 'long', hairc: '#2a2228', mask: '#9aa4b4', visor: '#ff4a3a', suit: '#5a5a4a' }, xenomorph: { size: 'l', skin: '#3a4458', dome: 1, tail: 3, tailc: '#3a4458', suit: '#2c3444', legs: '#3a4458', bare: 1, noeyes: 1 },
  namekian: { size: 'l', skin: '#62b24c', antenna: 1, ears: 'elf', cape: '#ffffff', suit: '#6a3aa0' }, saiyan: { size: 'l', skin: '#f6cfa8', hair: 'spiky', hairc: '#ffe04a', suit: '#f07a24', tail: 1, tailc: '#7a4e2c', eye: '#2fb0a0' },
  asgardian: { size: 'l', skin: '#f6cfa8', hair: 'long', hairc: '#e8bc50', beard: 1, cape: '#c02a34', helm: '#cfd6e6', suit: '#3a4a6a' }, cybertronian: { size: 'xl', skin: '#aab4c2', helm: '#2f5fd0', visor: '#5fe0ff', suit: '#d03434', legs: '#2f5fd0', badge: '#ffd45a' },
  kryptonian: { size: 'l', skin: '#f6cfa8', hair: 'slick', cape: '#d02a34', suit: '#2a5ad0', legs: '#2a5ad0', badge: '#ffd45a', eye: '#4aa0ff' }, oldone: { size: 'xl', skin: '#4f9270', tent: 1, wings: 'bat', wingc: '#2f6a58', eye: '#ff4a3a', suit: '#4f9270', legs: '#3f7a5c', bare: 1 },
  oneabove: { size: 'xl', skin: '#fff3d0', hair: 'long', hairc: '#ffffff', beard: 1, halo: 3, wings: 'six', cape: '#ffd45a', suit: '#ffffff', legs: '#f4ecff', eye: '#ffffff', glow: 1, badge: '#ffd45a' },
  primordial: { size: 'xl', skin: '#3a2f80', cracks: '#9fe8ff', halo: 3, eye: '#ffffff', glow: 1, stars: 1 }
};
const SIZE = { s: [7, 9, 11, 7], m: [10, 11, 12, 7], l: [11, 13, 16, 7], xl: [12, 16, 19, 7.5] };
const METAL = ['#8a6a4a', '#8a6a4a', '#9a7a50', '#aab4c2', '#c3ccd8', '#8fe0f0', '#ffd45a', '#fff6e0', '#e6d4ff'];

function pixels(c) {
  const main = new Array(SW * SH).fill(null), r = seeded(c.seed), k = { ...LOOK[c.race], ...raceFor(c).v?.look }; let buf;
  const put = (x, y, col) => { x = Math.round(x); y = Math.round(y); if (x >= 0 && y >= 0 && x < SW && y < SH) buf[y * SW + x] = col; };
  const R = (x, y, w, h, col) => { for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) put(x + i, y + j, col); };
  const O = (x, y, a, b, col) => { for (let j = Math.floor(y - b); j <= y + b; j++) for (let i = Math.floor(x - a); i <= x + a; i++) if (((i - x) / a) ** 2 + ((j - y) / b) ** 2 <= 1.02) put(i, j, col); };
  const L = (x0, y0, x1, y1, col, w = 1) => { const n = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0), 1); for (let i = 0; i <= n; i++) R(x0 + (x1 - x0) * i / n - (w - 1) / 2, y0 + (y1 - y0) * i / n - (w - 1) / 2, w, w, col); };
  const poly = (pts, col) => { for (let y = 0; y < SH; y++) for (let x = 0; x < SW; x++) { let q = false; for (let i = 0, j = pts.length - 1; i < pts.length; j = i++) { const [a, b] = pts[i], [d, e] = pts[j]; if (b > y !== e > y && x < (d - a) * (y - b) / (e - b) + a) q = !q; } if (q) put(x, y, col); } };
  // one body part: lit from the top left, shaded at the bottom right, then outlined and laid over what is there
  const part = (fn, line = '#2a1a2e') => {
    buf = new Array(SW * SH).fill(null); fn(); const at = (x, y) => x < 0 || y < 0 || x >= SW || y >= SH ? null : buf[y * SW + x];
    for (let y = 0; y < SH; y++) for (let x = 0; x < SW; x++) {
      const p = at(x, y);
      if (p) main[y * SW + x] = !at(x + 1, y) || !at(x, y + 1) ? mixc(p, '#2a1a4a', .3) : !at(x - 1, y) || !at(x, y - 1) ? mixc(p, '#fffbe6', .35) : p;
      else if (line && (at(x - 1, y) || at(x + 1, y) || at(x, y - 1) || at(x, y + 1))) main[y * SW + x] = line;
    }
  };
  const raw = fn => { buf = main; fn(); };
  const both = fn => { fn(1); fn(-1); };

  const T = TRAITS[c.race], own = T.list[c.trt] ? c.trt : 3, grow = T.kind === 'size' ? [-2, -1, -1, 0, 0, 1, 1, 2, 3][own] : 0, grey = T.kind === 'age' && own > 4 && !raceFor(c).v ? (own - 4) * .2 : 0; // height, bulk and years show on the body
  let [leg, th, tw, hr] = SIZE[k.size]; if (T.title === 'Height') { leg += Math.sign(grow) * Math.ceil(Math.abs(grow) / 2); th += Math.trunc(grow / 2); } else tw += grow * 2; tw += (k.wide || 0) + Math.round(c.str / 34); const aw = 3 + (c.str > 52) + (c.str > 84);
  const skin = k.skin || ['#f6cfa8', '#e2ab7c', '#b87a4c', '#8a5634', '#fbdcc0'][r() * 5 | 0], hair0 = k.hairc || ['#3a2a24', '#7a4a26', '#e8bc50', '#c4562a', '#d8d4cc', '#2c3050'][r() * 6 | 0], hair = mixc(hair0, '#f4f0fa', grey);
  const cloth = k.suit || ['#3a6ec0', '#a83a4a', '#3f8a5a', '#7a4aa8', '#c07a2a', '#46505e'][r() * 6 | 0], arm = gradeOf(c.dur), metal = METAL[arm], pw = POWERS[c.pow[0]], mast = gradeOf(c.mas);
  const long = T.title === 'Beard length' ? (own - 3) * 2 : 0;
  const hip = FOOT - leg, top = hip - th, hy = top - hr + 2, lx = CX - tw / 2, hand = { x: CX + tw / 2 + aw - 1, y: top + th - 1 }, off = { x: CX - tw / 2 - aw + 1, y: top + th - 1 };

  // --- behind the body
  if (k.wings === 'feather' || k.wings === 'six') {
    const w = (y, len, rise) => both(s => part(() => { for (let i = 0; i < 5; i++) L(CX + s * 4, y, CX + s * (len - i * 2), y - rise + i * 5, i % 2 ? '#e6ecfa' : '#ffffff', 4); }, '#8a8fb0'));
    if (k.wings === 'six') { w(top + 10, 20, -4); w(top + 4, 27, 16); } w(top + 5, 25, 7);
  }
  if (k.wings === 'fairy') both(s => part(() => { O(CX + s * 13, top - 2, 9, 7, '#c8f4ff'); O(CX + s * 10, top + 10, 6, 5, '#ffd0ee'); }, '#7a9ad0'));
  if (k.wings === 'bat' || k.wings === 'dragon') { const m = k.wingc || k.wings === 'bat' ? k.wingc || '#6a1a2a' : '#e08a3a', b = k.wings === 'dragon' ? 28 : 25; both(s => part(() => { poly([[CX + s * 3, top + 3], [CX + s * 14, top - 11], [CX + s * b, top - 6], [CX + s * (b + 1), top + 12], [CX + s * (b - 6), top + 7], [CX + s * (b - 9), top + 16], [CX + s * (b - 14), top + 9], [CX + s * 5, top + 14]], m); L(CX + s * 4, top + 3, CX + s * 14, top - 10, skin, 2); L(CX + s * 14, top - 10, CX + s * b, top - 5, skin, 2); L(CX + s * 14, top - 9, CX + s * (b - 9), top + 13, skin); })); }
  if (k.cape) part(() => poly([[lx - 1, top + 1], [lx + tw + 1, top + 1], [lx + tw + 6, FOOT - 1], [lx - 6, FOOT - 1]], k.cape));
  if (k.tail) part(() => { const e = k.tail, tl = k.tailc || (e === 3 ? '#a02a2a' : skin); L(CX - 3, hip - 1, CX - 13, hip + 4, tl, e === 2 ? 5 : 3); L(CX - 13, hip + 4, CX - 18, hip - 4, tl, e === 2 ? 5 : 2); if (e === 3) poly([[CX - 23, hip - 4], [CX - 18, hip - 11], [CX - 13, hip - 4]], tl); });
  if (k.hair === 'long') part(() => { R(CX - hr - 1, hy - 2, hr * 2 + 2, hr + 9, hair); });

  // --- legs
  if (k.smoke) part(() => { poly([[lx, hip - 2], [lx + tw, hip - 2], [CX + 5, hip + 6], [CX - 1, FOOT], [CX - 8, FOOT - 1], [CX - 4, hip + 6]], '#8fd0ff'); });
  else if (k.slime) part(() => { O(CX, FOOT - 5, 14, 6, skin); O(CX, hip, 9, 6, skin); });
  else if (k.serpent) part(() => { O(CX, FOOT - 3, 14, 4, skin); O(CX - 1, FOOT - 7, 9, 4, skin); R(CX - 5, hip - 2, 10, 6, skin); L(CX + 12, FOOT - 4, CX + 18, FOOT - 9, skin, 2); for (let i = 0; i < 6; i++) R(CX - 9 + i * 4, FOOT - 2, 2, 1, '#c8e8a8'); });
  else both(s => part(() => { const w = Math.max(4, Math.round(tw * .36)), x = s > 0 ? CX + 1 : CX - 1 - w; R(x, hip - 1, w, leg, k.legs ? k.legs : k.skull ? skin : k.belly || k.cracks ? mixc(skin, '#2a1a2e', .15) : '#4a4458'); if (!k.bare) R(x - (s < 0), FOOT - 3, w + 1, 3, c.spd > 64 ? '#ffd45a' : arm > 2 ? metal : '#6a4630'); else R(x - (s < 0), FOOT - 2, w + 1, 2, skin); }));
  if (c.spd > 64 && !k.smoke && !k.serpent && !k.slime) both(s => raw(() => { const x = CX + s * (tw * .42 + 2); L(x, FOOT - 3, x + s * 4, FOOT - 7, '#ffffff', 1); L(x, FOOT - 2, x + s * 4, FOOT - 5, '#ffffff', 1); L(x, FOOT - 1, x + s * 3, FOOT - 3, '#bfe4ff', 1); }));

  // --- off arm, torso, armour
  part(() => { L(lx - 1, top + 3, off.x, off.y, arm > 3 && !k.skull ? mixc(metal, skin, .3) : skin, aw); });
  part(() => { poly([[lx, top], [lx + tw, top], [lx + tw - 1, hip + 1], [lx + 1, hip + 1]], k.skull && arm < 3 ? '#4a4458' : k.smoke || k.cracks || k.belly ? skin : cloth); });
  if (k.belly) raw(() => { for (let y = top + 3; y < hip; y++) R(CX - 3, y, 6, 1, y % 2 ? k.belly : mixc(k.belly, '#6a4630', .25)); });
  if (k.skull && arm < 3) raw(() => { for (let y = top + 2; y < hip - 2; y += 2) R(CX - 4, y, 9, 1, skin); R(CX, top + 1, 1, th, skin); });
  if (arm > 1) { part(() => { const h = arm > 4 ? th - 2 : th - 5; poly([[lx + 1, top], [lx + tw - 1, top], [lx + tw - 2, top + h], [CX, top + h + 2], [lx + 2, top + h]], metal); }); raw(() => { R(CX, top + 2, 1, th - 6, mixc(metal, '#2a1a4a', .35)); if (arm > 5) R(CX - 1, top + 4, 3, 3, '#e0405a'); }); }
  if (k.cracks) raw(() => { L(CX - 6, top + 2, CX - 3, top + 7, k.cracks); L(CX - 3, top + 7, CX - 6, top + 12, k.cracks); L(CX + 6, top + 9, CX + 4, hip + 5, k.cracks); L(CX - 5, hip + 3, CX - 4, hip + 8, k.cracks); });
  raw(() => { if (!k.smoke) R(lx + 1, hip - 1, tw - 1, 2, '#6a4630'); else R(lx + 1, hip - 2, tw - 1, 2, '#ffd45a'); R(CX - 1, hip - 1, 3, 2, '#ffd45a'); });

  if (k.badge) raw(() => { poly([[CX - 3, top + 3], [CX + 4, top + 3], [CX + 0.5, top + 8]], k.badge); });
  if (k.sash) raw(() => { L(lx + 2, top + 1, lx + tw - 3, hip - 3, '#4a3020', 2); for (let i = 1; i < 5; i++) put(lx + 2 + (tw - 5) * i / 5, top + 1 + (th - 4) * i / 5, '#dfe6f0'); });
  if (k.stars) raw(() => { for (let i = 0; i < 16; i++) put(lx + 2 + r() * (tw - 4), top + 2 + r() * (th + leg - 6), i % 3 ? '#ffffff' : '#ffe07a'); });

  // --- head
  if (k.dome) part(() => { O(CX - 5, hy - 4, 13, 5.5, skin); });
  if (k.snakes) both(s => { for (let i = 0; i < 4; i++) part(() => { const a = -1.5 + i * .62, x = CX + s * Math.cos(a) * 11, y = hy + Math.sin(a) * 11; L(CX + s * Math.cos(a) * 5, hy + Math.sin(a) * 5, x, y, '#4f9a4a', 2); put(x + s, y, '#ff5a5a'); }); });
  if (k.ears === 'round') both(s => part(() => O(CX + s * 6, hy - 5, 3.4, 3.4, skin)));
  if (k.ears === 'fin') both(s => part(() => poly([[CX + s * 5, hy - 3], [CX + s * 13, hy - 7], [CX + s * 10, hy], [CX + s * 12, hy + 4], [CX + s * 5, hy + 3]], k.fin)));
  if (k.antenna) both(s => part(() => { L(CX + s * 3, hy - 6, CX + s * 5, hy - 12, skin); O(CX + s * 5, hy - 12, 1.2, 1.2, skin); }));
  if (k.halo === 3) part(() => { for (let i = 0; i < 12; i++) { const a = i * Math.PI / 6, q = i % 2 ? 11 : 14; L(CX, hy, CX + Math.cos(a) * q, hy + Math.sin(a) * q, '#ffd45a', 2); } O(CX, hy, 9.5, 9.5, '#fff0a8'); }, '#c98a1a');
  if (k.ears === 'long') both(s => part(() => poly([[CX + s * 5, hy - 3], [CX + s * 15, hy - 6], [CX + s * 6, hy + 4]], skin)));
  if (k.ears === 'elf') both(s => part(() => poly([[CX + s * 5, hy - 2], [CX + s * 11, hy - 6], [CX + s * 6, hy + 3]], skin)));
  if (k.horns === 'back') both(s => part(() => { L(CX + s * 4, hy - 4, CX + s * 9, hy - 10, '#efe2bc', 3); L(CX + s * 9, hy - 10, CX + s * 12, hy - 11, '#efe2bc', 2); }));
  part(() => { O(CX, hy, hr, hr - .5, skin); if (k.skull) R(CX - 4, hy + 4, 8, 4, skin); });
  if (k.ears === 'wolf') both(s => part(() => poly([[CX + s * 1, hy - 4], [CX + s * 6, hy - 13], [CX + s * 8, hy - 2]], skin)));
  if (k.horns === 'big') both(s => part(() => { L(CX + s * 4, hy - 5, CX + s * 9, hy - 8, k.hornc || '#3a2a34', 3); L(CX + s * 9, hy - 8, CX + s * 9, hy - 13, k.hornc || '#3a2a34', 2); }));
  if (k.horns === 'nub') both(s => part(() => L(CX + s * 4, hy - 6, CX + s * 5, hy - 9, '#efe2bc', 2)));
  // face, looking a little to the right
  const eyec = k.eye || ['#4a3020', '#2f6a9a', '#3a7a4a'][r() * 3 | 0];
  if (k.snout) part(() => { O(CX + 3.5, hy + 2.5, 5, 3, k.belly || mixc(skin, '#fff2d8', .35)); });
  raw(() => {
    if (k.skull) { R(CX - 4, hy - 1, 3, 4, '#2a1a2e'); R(CX + 2, hy - 1, 3, 4, '#2a1a2e'); put(CX - 3, hy + 1, eyec); put(CX + 3, hy + 1, eyec); for (let i = 0; i < 4; i++) put(CX - 3 + i * 2, hy + 6, '#2a1a2e'); }
    else if (k.one) { R(CX - 2, hy - 2, 6, 5, '#ffffff'); R(CX, hy - 1, 3, 3, '#2a1a2e'); R(CX - 3, hy - 4, 8, 1, mixc(skin, '#2a1a2e', .5)); }
    else if (k.noeyes) { R(CX - 2, hy + 3, 8, 3, '#dfe6f0'); for (let i = 0; i < 4; i++) put(CX - 1 + i * 2, hy + 4, '#2a1a2e'); }
    else if (k.visor && !k.mask) { R(CX - 5, hy - 1, 11, 3, k.visor); R(CX - 4, hy - 1, 3, 1, '#ffffff'); }
    else { for (const x of [CX - 3, CX + 3]) { R(x - 1, hy - 1, 3, 3, k.glow ? '#ffe9a0' : k.eye ? eyec : '#ffffff'); R(x, hy - 1, 2, 3, k.glow ? '#ffffff' : k.eye ? '#2a1a2e' : eyec); if (!k.snout) R(x - 1, hy - 3, 3, 1, mixc(skin, '#2a1a2e', .5)); } }
    if (k.snout) { R(CX + 6, hy + 1, 2, 1, '#2a1a2e'); L(CX, hy + 4, CX + 6, hy + 4, '#5a2a34'); put(CX + 5, hy + 5, '#ffffff'); }
    else if (!k.skull && !k.beard && !k.noeyes && !k.tent && !k.mask) R(CX - 1, hy + 4, 3, 1, '#8a3a3a');
    if (k.nose) R(CX, hy + 1, 3, 3, mixc(skin, '#2a4a1a', .3));
    if (k.tusks) { R(CX - 4, hy + 3, 1, 2, '#ffffff'); R(CX + 4, hy + 3, 1, 2, '#ffffff'); }
    if (k.fangs) { put(CX - 1, hy + 5, '#ffffff'); put(CX + 2, hy + 5, '#ffffff'); }
  });
  if (k.chrome) raw(() => { for (let y = -5; y < 5; y++) for (let x = 1; x < 7; x++) if (main[(hy + y | 0) * SW + CX + x] === skin) put(CX + x, hy + y, '#aab4c2'); R(CX + 2, hy - 1, 3, 3, '#ff3a3a'); });
  if (k.whisk) raw(() => both(s => { R(CX + (s > 0 ? 4 : -7), hy + 2, 4, 1, '#ffffff'); R(CX + (s > 0 ? 4 : -7), hy + 4, 4, 1, '#ffffff'); }));
  if (k.ridge) raw(() => { for (let i = 0; i < 3; i++) R(CX - 3 + i, hy - 6 + i * 1.5, 7 - i * 2, 1, mixc(skin, '#2a1a2e', .45)); });
  if (k.tent) part(() => { for (let i = -2; i <= 2; i++) { L(CX + i * 2.6, hy + 4, CX + i * 3.4, hy + 12 - Math.abs(i), skin, 2); } });
  if (k.beard === 1) part(() => { poly([[CX - hr, hy + 1], [CX - 2, hy + 3], [CX + 3, hy + 3], [CX + hr, hy + 1], [CX + 4, hy + 11 + long], [CX, hy + 14 + long], [CX - 4, hy + 11 + long]], hair); });
  if (k.beard === 2) part(() => poly([[CX - 2, hy + 5], [CX + 3, hy + 5], [CX + 1, hy + 11]], '#22304a'));
  if ((k.hair === 'short' || k.hair === 'long' || k.hair === 'slick') && !k.ridge) part(() => { O(CX, hy - 5, hr - .2, 3.4, k.hair === 'slick' ? '#241c2c' : hair); for (let y = hy - 2; y < hy + 2; y++) { put(CX - hr, y, hair); } if (k.hair === 'slick') poly([[CX - 2, hy - 3], [CX + 3, hy - 3], [CX, hy - 1]], '#241c2c'); });
  if (k.hair === 'curly') part(() => { for (let i = -2; i <= 2; i++) O(CX + i * 3, hy - 6 + Math.abs(i), 2.4, 2.4, hair); });
  if (k.hair === 'mohawk') part(() => R(CX - 1, hy - 10, 3, 6, k.hairc || '#2a2228'));
  if (k.hair === 'spiky') part(() => poly([[CX - 7, hy], [CX - 11, hy - 5], [CX - 7, hy - 6], [CX - 9, hy - 13], [CX - 3, hy - 9], [CX, hy - 17], [CX + 3, hy - 9], [CX + 9, hy - 13], [CX + 7, hy - 6], [CX + 11, hy - 5], [CX + 7, hy], [CX + 4, hy - 4], [CX, hy - 2], [CX - 4, hy - 4]], hair));
  if (k.leaf) part(() => { for (const [x, y, q] of [[-7, -5, 4], [-3, -9, 5], [3, -9, 5], [8, -5, 4]]) O(CX + x, hy + y, q, q - 1, x % 2 ? '#4f9a3a' : '#6ab84c'); }, '#24401e');
  if (k.hat) part(() => { poly([[CX - 8, hy - 3], [CX + 9, hy - 3], [CX + 3, hy - 18]], k.hat); });
  if (k.cap) { part(() => { for (let y = -12; y <= -2; y++) { const q = 13 * Math.sqrt(Math.max(0, 1 - ((y + 2) / 11) ** 2)); R(CX - q, hy + y, q * 2, 1, k.cap); } }); raw(() => { for (const [x, y] of [[-8, -5], [-2, -10], [4, -6], [9, -4]]) R(CX + x, hy + y, 2, 2, '#ffffff'); }); }
  if (k.hood) { part(() => { for (let y = -9; y <= 7; y++) for (let x = -9; x <= 9; x++) { const d = Math.hypot(x, y); if (d <= 9 && Math.hypot(x, y - 1.5) > 5.8) put(CX + x, hy + y, k.hood); } }); }
  if (k.mask) { part(() => poly([[CX - 5, hy - 5], [CX + 6, hy - 5], [CX + 6, hy + 3], [CX + 3, hy + 7], [CX - 2, hy + 7], [CX - 5, hy + 3]], k.mask)); raw(() => { R(CX - 4, hy - 1, 3, 2, '#2a1a2e'); R(CX + 2, hy - 1, 3, 2, '#2a1a2e'); R(CX - 7, hy - 5, 3, 1, k.visor); put(CX - 6, hy - 6, k.visor); }); }
  if (k.helm) { part(() => { for (let y = -9; y <= -3; y++) { const q = 8 * Math.sqrt(Math.max(0, 1 - ((y + 3) / 7) ** 2)); R(CX - q, hy + y, q * 2 + 1, 1, k.helm); } }); both(s => part(() => k.visor ? R(CX + (s > 0 ? 7 : -9), hy - 9, 3, 11, k.helm) : poly([[CX + s * 7, hy - 3], [CX + s * 14, hy - 12], [CX + s * 9, hy - 10], [CX + s * 6, hy - 7]], '#ffffff'))); }
  if (k.hair === 'top') part(() => { O(CX, hy - 8, 2.5, 3, '#22304a'); R(CX - 1, hy - 6, 3, 1, '#ffd45a'); });
  if (k.halo === 1 || k.halo === 2) raw(() => { for (const [q, y] of k.halo === 2 ? [[8, 11], [5, 14]] : [[7, 11]]) for (let i = 0; i < 40; i++) { const a = i * Math.PI / 20; put(CX + Math.cos(a) * q, hy - y + Math.sin(a) * 1.8, Math.sin(a) > 0 ? '#ffc93a' : '#fff0a8'); } });
  if (k.crown || arm > 5 && !k.halo && !k.horns && !k.ears && !k.hat && !k.cap && !k.hood && !k.helm && !k.leaf && !k.snakes && !k.dome && k.hair !== 'spiky' && !k.antenna) part(() => { R(CX - 6, hy - 7, 13, 3, '#ffd45a'); for (const x of [-6, -1, 4]) R(CX + x, hy - 10, 2, 3, '#ffd45a'); });

  // --- weapon, in the right hand, wrapped in the light of its enchantment
  const bare = main.slice();
  const { k: w, a: A } = WEAPONS[c.wpn], hx = Math.min(SW - 10, hand.x + 2), y = hand.y, wood = '#8a5a34', steel = '#dfe6f0', gold = '#ffd45a';
  const blade = (len, wd, col, ln, gd = gold) => { part(() => { L(hx, y - 2, hx, y - len, col, wd); put(hx, y - len - wd / 2, col); }, ln); part(() => { R(hx - 3, y - 3, 7, 2, gd); R(hx, y - 1, 1, 4, wood); }); };
  const pole = (len, col = wood) => part(() => L(hx, y + 7, hx, y - len, col, 2));
  ({
    fist() { part(() => O(hx - 1, y + 1, 2.6, 2.6, '#c9a27a')); }, dagger() { blade(9, 2, '#b98a6a'); }, club() { part(() => { L(hx, y + 2, hx + 1, y - 6, wood, 2); L(hx + 1, y - 6, hx + 2, y - 15, wood, 5); }); }, sword() { blade(15, 2, steel); },
    spear() { pole(22, A[0]); part(() => poly([[hx - 3, y - 21], [hx + 1, y - 31], [hx + 5, y - 21]], A[1] || steel)); },
    bow() { part(() => { for (let i = -13; i <= 13; i++) R(hx + 4 - (i / 13) ** 2 * 6, y - 4 + i, 2, 1, wood); }); raw(() => L(hx - 2, y - 17, hx - 2, y + 9, '#f4ecd8')); },
    axe() { pole(18); part(() => poly([[hx + 1, y - 20], [hx + 9, y - 22], [hx + 9, y - 8], [hx + 1, y - 11]], steel)); }, hammer() { pole(18); part(() => R(hx - 5, y - 24, 12, 8, '#9aa4b4')); },
    katana() { part(() => { const n = A[0] || 24; for (let i = 0; i < n; i++) R(hx + (i / n) ** 2 * 5, y - 2 - i, A[3] ? 3 : 2, 1, A[1] || '#e6f0ff'); }, A[2] || '#3f5a9a'); part(() => { R(hx - 2, y - 2, 5, 1, gold); R(hx, y - 1, 2, 5, '#3a2a4a'); }); },
    great() { blade(25, 5, '#b8c6da'); raw(() => { for (let i = 0; i < 5; i++) put(hx, y - 7 - i * 4, '#4ad0ff'); }); },
    scythe() { pole(25, '#3a2a34'); part(() => poly([[hx + 1, y - 28], [hx + 7, y - 27], [hx + 12, y - 17], [hx + 6, y - 21], [hx + 1, y - 22]], '#cfd6e6')); },
    flame() { blade(21, 4, '#ff7a2a', '#a02a1a'); raw(() => { L(hx, y - 5, hx, y - 20, '#ffe07a'); for (let i = 0; i < 6; i++) put(hx + (i % 2 ? 4 : -4), y - 8 - i * 3, '#ffb03a'); }); },
    trident() { const tc = A[1] || gold; pole(20, A[0] || '#3f6ab0'); part(() => { R(hx - 5, y - 22, 12, 2, tc); for (const d of [-5, 0, 5]) R(hx + d, y - 30 + Math.abs(d) / 3, 2, 9, tc); }); if (!A[0]) raw(() => { L(hx - 7, y - 32, hx - 4, y - 28, '#8fe4ff'); L(hx - 4, y - 28, hx - 8, y - 25, '#8fe4ff'); L(hx + 9, y - 31, hx + 7, y - 27, '#8fe4ff'); }); },
    boneaxe() { pole(20, '#efe2bc'); both(s => part(() => poly([[hx + (s > 0 ? 1 : 0), y - 21], [hx + s * 9, y - 26], [hx + s * 7, y - 17], [hx + s * 9, y - 9], [hx + (s > 0 ? 1 : 0), y - 13]], s > 0 ? '#ff8a5a' : '#f6ecd0'))); },
    blade() { blade(A[0], A[1], A[2], A[3] || undefined, A[4]); }, pan() { pole(2, '#3a2a34'); part(() => O(hx + 1, y - 9, 6, 6, '#4a4f5c')); raw(() => O(hx + 1, y - 9, 3.5, 3.5, '#6a7080')); }, ladle() { pole(12, '#c3ccd8'); part(() => O(hx + 3, y - 14, 3.5, 3, '#dfe6f0')); },
    bottle() { part(() => { R(hx, y - 4, 2, 6, '#3f9a5a'); poly([[hx - 2, y - 4], [hx + 4, y - 4], [hx + 4, y - 13], [hx + 2, y - 9], [hx + 1, y - 14], [hx - 1, y - 9], [hx - 2, y - 12]], '#5fc07a'); }, '#1f4a2e'); }, fish() { part(() => { O(hx + 1, y - 10, 3.5, 8, '#8fb8d0'); poly([[hx + 1, y - 4], [hx - 3, y + 3], [hx + 6, y + 3]], '#6a9ac0'); }); raw(() => { put(hx + 2, y - 15, '#2a1a2e'); L(hx + 2, y - 12, hx + 2, y - 7, '#ffffff'); }); },
    rake() { pole(22); part(() => { R(hx - 5, y - 24, 12, 2, '#9aa4b4'); for (let i = 0; i < 4; i++) R(hx - 5 + i * 3.6, y - 27, 1, 4, '#9aa4b4'); }); }, sling() { part(() => { L(hx, y + 2, hx, y - 5, wood, 2); L(hx, y - 5, hx - 4, y - 12, wood, 2); L(hx, y - 5, hx + 5, y - 12, wood, 2); }); raw(() => L(hx - 4, y - 12, hx + 5, y - 12, '#e0405a')); },
    bat() { part(() => { L(hx, y + 3, hx + 1, y - 7, '#e0b070', 2); L(hx + 1, y - 7, hx + 2, y - 19, '#e8bc7c', 4); }); }, shovel() { pole(14); part(() => poly([[hx - 4, y - 14], [hx + 6, y - 14], [hx + 6, y - 21], [hx + 1, y - 27], [hx - 4, y - 21]], '#9aa4b4')); }, crowbar() { part(() => { L(hx, y + 4, hx, y - 17, '#d03434', 2); L(hx, y - 17, hx + 5, y - 19, '#d03434', 2); L(hx + 5, y - 19, hx + 6, y - 15, '#d03434', 2); }); },
    staff() { pole(25, A[0]); if (A[1]) { part(() => { L(hx, y - 24, hx - 4, y - 30, A[0], 2); L(hx, y - 24, hx + 5, y - 30, A[0], 2); }); part(() => O(hx + 1, y - 29, 3, 3, A[1])); raw(() => put(hx, y - 30, '#ffffff')); } else part(() => O(hx, y - 25, 2.5, 2.5, A[0])); }, wand() { part(() => { L(hx, y + 1, hx + 3, y - 14, '#6a4630', 2); O(hx + 1, y - 5, 1.6, 1.6, '#8a5a34'); }); raw(() => { for (const [a, b] of [[0, 0], [1, 0], [-1, 0], [0, 1], [0, -1], [0, 2], [0, -2], [2, 0], [-2, 0], [4, -4], [-5, -3], [5, 4]]) put(hx + 4 + a, y - 18 + b, a || b ? '#a8ffe0' : '#ffffff'); }); },
    whip() { part(() => { L(hx, y + 2, hx, y - 5, '#4a2a1a', 2); for (let i = 0; i < 40; i++) { const a = i / 40; put(hx + 1 + Math.sin(a * 7) * 6 * (1 - a * .4), y - 5 - a * 22, wood); put(hx + 2 + Math.sin(a * 7) * 6 * (1 - a * .4), y - 5 - a * 22, wood); } }); }, nunchaku() { part(() => { R(hx, y - 10, 2, 12, wood); R(hx + 6, y - 11, 2, 12, wood); }); raw(() => L(hx + 1, y - 11, hx + 7, y - 12, '#dfe6f0')); },
    star() { for (const [a, b] of [[1, -4], [5, -16]]) { part(() => { poly([[hx + a, y + b - 5], [hx + a + 2, y + b], [hx + a, y + b + 6], [hx + a - 2, y + b]], steel); poly([[hx + a - 5, y + b], [hx + a, y + b - 2], [hx + a + 6, y + b], [hx + a, y + b + 2]], steel); }); raw(() => put(hx + a, y + b, '#2a1a2e')); } }, xbow() { part(() => R(hx - 1, y - 11, 3, 13, wood)); part(() => { L(hx, y - 12, hx - 7, y - 8, '#9aa4b4', 2); L(hx + 1, y - 12, hx + 8, y - 8, '#9aa4b4', 2); }); raw(() => { L(hx - 7, y - 7, hx + 8, y - 7, '#f4ecd8'); L(hx, y - 6, hx, y - 17, '#dfe6f0'); }); },
    mace() { pole(12); part(() => { O(hx + 1, y - 17, 5, 5, '#8a94a6'); for (const [a, b] of [[0, -7], [7, 0], [-6, 0], [5, -5], [-4, -5]]) R(hx + 1 + a, y - 17 + b, 1, 1, '#8a94a6'); }); }, gun() { part(() => { L(hx, y + 1, hx, y - 3, A[0], 3); R(hx - 1, y - 5, A[2] > 10 ? 5 : 4, 3, A[0]); R(hx, y - 4 - A[2], A[2] > 10 ? 4 : 2, A[2], A[2] > 10 ? A[0] : A[1]); }); if (A[2] > 10) raw(() => { R(hx + 1, y - A[2] - 2, 1, A[2] - 2, A[1]); R(hx, y - A[2] - 6, 3, 2, A[1]); }); },
    chainsaw() { part(() => R(hx - 3, y - 6, 8, 7, '#f07a24')); part(() => R(hx - 1, y - 22, 5, 16, '#c3ccd8')); raw(() => { for (let i = 0; i < 8; i++) { put(hx - 2, y - 21 + i * 2, '#2a1a2e'); put(hx + 4, y - 20 + i * 2, '#2a1a2e'); } }); }, buster() { part(() => { poly([[hx - 4, y - 5], [hx + 6, y - 5], [hx + 6, y - 36], [hx - 4, y - 30]], '#c3ccd8'); }); part(() => { R(hx - 4, y - 6, 10, 2, '#6a7080'); R(hx, y - 4, 2, 9, '#a83a4a'); }); raw(() => { R(hx + 3, y - 32, 1, 26, '#8a94a6'); R(hx - 2, y - 9, 2, 2, '#4ad0ff'); }); },
    saber() { part(() => R(hx, y - 4, 2, 8, '#8a94a6')); part(() => R(hx - 1, y - 29, 4, 25, '#4aff7a'), '#c8ffd8'); raw(() => R(hx, y - 28, 2, 24, '#ffffff')); }, chaos() { for (const d of [0, 7]) part(() => poly([[hx + d - 1, y - 2 - d], [hx + d + 2, y - 2 - d], [hx + d + 5, y - 12 - d], [hx + d + 1, y - 21 - d], [hx + d - 2, y - 13 - d], [hx + d + 1, y - 9 - d]], d ? '#ff6a2a' : '#ffa03a'), '#7a1a1a'); raw(() => { for (let i = 0; i < 6; i++) put(hx - 1 + i % 2, y + 2 + i, '#dfe6f0'); }); },
    mjolnir() { pole(9); part(() => { R(hx - 7, y - 20, 16, 10, '#aab4c2'); }); raw(() => { R(hx - 5, y - 18, 1, 6, '#6a7080'); R(hx + 6, y - 18, 1, 6, '#6a7080'); R(hx, y - 17, 3, 3, '#5fe0ff'); L(hx - 8, y - 24, hx - 4, y - 21, '#fff27a'); L(hx + 5, y - 22, hx + 9, y - 27, '#fff27a'); L(hx + 1, y - 28, hx - 1, y - 23, '#8fe4ff'); }); },
    gauntlet() { part(() => { R(hx - 4, y - 5, 8, 7, gold); R(hx - 3, y - 10, 2, 5, gold); R(hx, y - 11, 2, 6, gold); R(hx + 3, y - 9, 2, 5, gold); O(hx - 1, y + 3, 4, 3, gold); }, '#8f5e0c'); },
    ultima() { part(() => poly([[hx - 4, y - 5], [hx - 6, y - 18], [hx + 1, y - 40], [hx + 8, y - 18], [hx + 6, y - 5]], '#8ad8ff'), '#5a2ad0'); raw(() => { L(hx + 1, y - 7, hx + 1, y - 35, '#ffffff'); L(hx - 3, y - 10, hx - 1, y - 26, '#d0a8ff'); L(hx + 4, y - 10, hx + 3, y - 26, '#ffb8f0'); }); part(() => { poly([[hx - 8, y - 9], [hx + 1, y - 2], [hx + 10, y - 9], [hx + 6, y], [hx - 4, y]], gold); R(hx, y - 1, 2, 6, '#5a2ad0'); }); },
    lance() { pole(12, gold); part(() => poly([[hx - 3, y - 11], [hx + 1, y - 38], [hx + 5, y - 11]], '#fff6d0'), '#c98a1a'); part(() => R(hx - 4, y - 11, 10, 3, gold)); },
    godslayer() { blade(29, 5, '#2c2440', '#ff4a7a'); raw(() => { L(hx, y - 6, hx, y - 27, '#ff7aa8'); }); part(() => { poly([[hx - 7, y - 7], [hx, y - 3], [hx + 8, y - 7], [hx + 5, y - 1], [hx - 4, y - 1]], gold); }); }
  })[w]();
  if (c.enc || c.enc2) { const E = ENCHANTS[c.enc || c.enc2], E2 = c.enc && c.enc2 ? ENCHANTS[c.enc2] : E, at = []; for (let i = 0; i < main.length; i++) if (!main[i] && [1, -1, SW, -SW].some(d => main[i + d] && main[i + d] !== bare[i + d])) at.push(i); at.forEach((i, n) => { const e = n % 4 > 1 ? E2 : E; if (e.g > 4 || n % 2) main[i] = e.g > 6 && n % 4 === 0 ? '#ffffff' : e.c; }); }
  part(() => { L(lx + tw, top + 3, hand.x, hand.y, arm > 3 && !k.skull ? mixc(metal, skin, .3) : skin, aw); O(hand.x, hand.y + 1, 2, 2, skin); });
  if (w === 'gauntlet') raw(() => ['#a03ae0', '#2f7cf0', '#e0303a', '#ff8a2a', '#3fd05a'].forEach((q, i) => R(hx - 3 + i % 3 * 3, y - 4 + (i / 3 | 0) * 3, 2, 2, q)));
  if (arm > 2) both(s => part(() => O(CX + s * (tw / 2 + 1), top + 2, 3 + (arm > 5), 2.6, metal)));

  // --- the power, burning in the off hand
  part(() => O(off.x - 1, off.y - 3, 2 + mast * .35, 2 + mast * .35, pw.c), mixc(pw.c, '#2a1a4a', .35));
  raw(() => { put(off.x - 1, off.y - 4, '#ffffff'); put(off.x - 2, off.y - 4, '#ffffff'); for (let i = 0; i < mast; i++) { const a = r() * 7, q = 5 + r() * 5; put(off.x - 1 + Math.cos(a) * q, off.y - 3 + Math.sin(a) * q, POWERS[c.pow[i % c.pow.length]].c); } });
  // --- an abyss force circles its bearer, wider awake the stronger it is
  if (c.abs) { const f = FORCES[c.frc].c, n = 10 + c.abs * 7; for (let i = 0; i < n; i++) { const a = i / n * Math.PI * 2 + c.seed, x = Math.round(CX + 1 + Math.cos(a) * 27), y = Math.round(top + 6 + Math.sin(a) * (17 + c.abs)), o = y * SW + x; if (x >= 0 && x < SW && y >= 0 && y < SH && !main[o]) main[o] = i % 3 ? f : '#ffffff'; if (i % 5 === 0 && x > 0 && x < SW - 1 && y > 0 && y < SH - 1) for (const d of [1, -1, SW, -SW]) if (!main[o + d]) main[o + d] = f; } }
  return main;
}
const cache = new Map();
// Returns a <canvas> with the champion on it; CSS decides how big it looks
function sprite(c, cls = '') {
  const key = [c.race, c.var, c.trt, c.seed, c.str, c.spd, c.dur, c.mas, c.wpn, c.enc, c.enc2, c.pow, c.abs, c.frc].join(); let px = cache.get(key); if (!px) cache.set(key, px = pixels(c));
  const cv = document.createElement('canvas'), x = cv.getContext('2d'); cv.width = SW; cv.height = SH; cv.className = 'sprite ' + cls; cv.setAttribute('role', 'img'); cv.setAttribute('aria-label', `${c.name}, ${raceFor(c).name}`);
  px.forEach((p, i) => { if (p) { x.fillStyle = p; x.fillRect(i % SW, i / SW | 0, 1, 1); } }); return cv;
}
