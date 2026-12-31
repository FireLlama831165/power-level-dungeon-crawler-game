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
  dragon: { size: 'xl', skin: '#b02c3c', snout: 1, horns: 'back', wings: 'dragon', tail: 1, eye: '#ffe04a', belly: '#f0c25a' }, god: { size: 'l', skin: '#f3c98a', hair: 'long', hairc: '#fffaf0', beard: 1, halo: 3, eye: '#ffffff', cape: '#ffffff', glow: 1 }
};
const SIZE = { s: [7, 9, 11, 7], m: [10, 11, 12, 7], l: [11, 13, 16, 7], xl: [12, 16, 19, 7.5] };
const METAL = ['#8a6a4a', '#8a6a4a', '#9a7a50', '#aab4c2', '#c3ccd8', '#8fe0f0', '#ffd45a', '#fff6e0'];

function pixels(c) {
  const main = new Array(SW * SH).fill(null), r = seeded(c.seed), k = LOOK[c.race]; let buf;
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

  let [leg, th, tw, hr] = SIZE[k.size]; tw += (k.wide || 0) + Math.round(c.str / 34); const aw = 3 + (c.str > 52) + (c.str > 84);
  const skin = k.skin || ['#f6cfa8', '#e2ab7c', '#b87a4c', '#8a5634', '#fbdcc0'][r() * 5 | 0], hair = k.hairc || ['#3a2a24', '#7a4a26', '#e8bc50', '#c4562a', '#d8d4cc', '#2c3050'][r() * 6 | 0];
  const cloth = ['#3a6ec0', '#a83a4a', '#3f8a5a', '#7a4aa8', '#c07a2a', '#46505e'][r() * 6 | 0], arm = gradeOf(c.dur), metal = METAL[arm], pw = POWERS[c.pow[0]], mast = gradeOf(c.mas);
  const hip = FOOT - leg, top = hip - th, hy = top - hr + 2, lx = CX - tw / 2, hand = { x: CX + tw / 2 + aw - 1, y: top + th - 1 }, off = { x: CX - tw / 2 - aw + 1, y: top + th - 1 };

  // --- behind the body
  if (k.wings === 'feather' || k.wings === 'six') {
    const w = (y, len, rise) => both(s => part(() => { for (let i = 0; i < 5; i++) L(CX + s * 4, y, CX + s * (len - i * 2), y - rise + i * 5, i % 2 ? '#e6ecfa' : '#ffffff', 4); }, '#8a8fb0'));
    if (k.wings === 'six') { w(top + 10, 20, -4); w(top + 4, 27, 16); } w(top + 5, 25, 7);
  }
  if (k.wings === 'bat' || k.wings === 'dragon') { const m = k.wings === 'bat' ? '#6a1a2a' : '#e08a3a', b = k.wings === 'dragon' ? 28 : 25; both(s => part(() => { poly([[CX + s * 3, top + 3], [CX + s * 14, top - 11], [CX + s * b, top - 6], [CX + s * (b + 1), top + 12], [CX + s * (b - 6), top + 7], [CX + s * (b - 9), top + 16], [CX + s * (b - 14), top + 9], [CX + s * 5, top + 14]], m); L(CX + s * 4, top + 3, CX + s * 14, top - 10, skin, 2); L(CX + s * 14, top - 10, CX + s * b, top - 5, skin, 2); L(CX + s * 14, top - 9, CX + s * (b - 9), top + 13, skin); })); }
  if (k.cape) part(() => poly([[lx - 1, top + 1], [lx + tw + 1, top + 1], [lx + tw + 6, FOOT - 1], [lx - 6, FOOT - 1]], k.cape));
  if (k.tail) part(() => { const e = k.tail; L(CX - 3, hip - 1, CX - 13, hip + 4, e === 3 ? '#a02a2a' : skin, e === 2 ? 5 : 3); L(CX - 13, hip + 4, CX - 18, hip - 4, e === 3 ? '#a02a2a' : skin, e === 2 ? 5 : 2); if (e === 3) poly([[CX - 23, hip - 4], [CX - 18, hip - 11], [CX - 13, hip - 4]], '#a02a2a'); });
  if (k.hair === 'long') part(() => { R(CX - hr - 1, hy - 2, hr * 2 + 2, hr + 9, hair); });

  // --- legs
  if (k.smoke) part(() => { poly([[lx, hip - 2], [lx + tw, hip - 2], [CX + 5, hip + 6], [CX - 1, FOOT], [CX - 8, FOOT - 1], [CX - 4, hip + 6]], '#8fd0ff'); });
  else if (k.serpent) part(() => { O(CX, FOOT - 3, 14, 4, skin); O(CX - 1, FOOT - 7, 9, 4, skin); R(CX - 5, hip - 2, 10, 6, skin); L(CX + 12, FOOT - 4, CX + 18, FOOT - 9, skin, 2); for (let i = 0; i < 6; i++) R(CX - 9 + i * 4, FOOT - 2, 2, 1, '#c8e8a8'); });
  else both(s => part(() => { const w = Math.max(4, Math.round(tw * .36)), x = s > 0 ? CX + 1 : CX - 1 - w; R(x, hip - 1, w, leg, k.skull ? skin : k.belly || k.cracks ? mixc(skin, '#2a1a2e', .15) : '#4a4458'); if (!k.bare) R(x - (s < 0), FOOT - 3, w + 1, 3, c.spd > 64 ? '#ffd45a' : arm > 2 ? metal : '#6a4630'); else R(x - (s < 0), FOOT - 2, w + 1, 2, skin); }));
  if (c.spd > 64 && !k.smoke && !k.serpent) both(s => raw(() => { const x = CX + s * (tw * .42 + 2); L(x, FOOT - 3, x + s * 4, FOOT - 7, '#ffffff', 1); L(x, FOOT - 2, x + s * 4, FOOT - 5, '#ffffff', 1); L(x, FOOT - 1, x + s * 3, FOOT - 3, '#bfe4ff', 1); }));

  // --- off arm, torso, armour
  part(() => { L(lx - 1, top + 3, off.x, off.y, arm > 3 && !k.skull ? mixc(metal, skin, .3) : skin, aw); });
  part(() => { poly([[lx, top], [lx + tw, top], [lx + tw - 1, hip + 1], [lx + 1, hip + 1]], k.skull && arm < 3 ? '#4a4458' : k.smoke || k.cracks || k.belly ? skin : cloth); });
  if (k.belly) raw(() => { for (let y = top + 3; y < hip; y++) R(CX - 3, y, 6, 1, y % 2 ? k.belly : mixc(k.belly, '#6a4630', .25)); });
  if (k.skull && arm < 3) raw(() => { for (let y = top + 2; y < hip - 2; y += 2) R(CX - 4, y, 9, 1, skin); R(CX, top + 1, 1, th, skin); });
  if (arm > 1) { part(() => { const h = arm > 4 ? th - 2 : th - 5; poly([[lx + 1, top], [lx + tw - 1, top], [lx + tw - 2, top + h], [CX, top + h + 2], [lx + 2, top + h]], metal); }); raw(() => { R(CX, top + 2, 1, th - 6, mixc(metal, '#2a1a4a', .35)); if (arm > 5) R(CX - 1, top + 4, 3, 3, '#e0405a'); }); }
  if (k.cracks) raw(() => { L(CX - 6, top + 2, CX - 3, top + 7, k.cracks); L(CX - 3, top + 7, CX - 6, top + 12, k.cracks); L(CX + 6, top + 9, CX + 4, hip + 5, k.cracks); L(CX - 5, hip + 3, CX - 4, hip + 8, k.cracks); });
  raw(() => { if (!k.smoke) R(lx + 1, hip - 1, tw - 1, 2, '#6a4630'); else R(lx + 1, hip - 2, tw - 1, 2, '#ffd45a'); R(CX - 1, hip - 1, 3, 2, '#ffd45a'); });

  // --- head
  if (k.halo === 3) part(() => { for (let i = 0; i < 12; i++) { const a = i * Math.PI / 6, q = i % 2 ? 11 : 14; L(CX, hy, CX + Math.cos(a) * q, hy + Math.sin(a) * q, '#ffd45a', 2); } O(CX, hy, 9.5, 9.5, '#fff0a8'); }, '#c98a1a');
  if (k.ears === 'long') both(s => part(() => poly([[CX + s * 5, hy - 3], [CX + s * 15, hy - 6], [CX + s * 6, hy + 4]], skin)));
  if (k.ears === 'elf') both(s => part(() => poly([[CX + s * 5, hy - 2], [CX + s * 11, hy - 6], [CX + s * 6, hy + 3]], skin)));
  if (k.horns === 'back') both(s => part(() => { L(CX + s * 4, hy - 4, CX + s * 9, hy - 10, '#efe2bc', 3); L(CX + s * 9, hy - 10, CX + s * 12, hy - 11, '#efe2bc', 2); }));
  part(() => { O(CX, hy, hr, hr - .5, skin); if (k.skull) R(CX - 4, hy + 4, 8, 4, skin); });
  if (k.ears === 'wolf') both(s => part(() => poly([[CX + s * 1, hy - 4], [CX + s * 6, hy - 13], [CX + s * 8, hy - 2]], skin)));
  if (k.horns === 'big') both(s => part(() => { L(CX + s * 4, hy - 5, CX + s * 9, hy - 8, '#3a2a34', 3); L(CX + s * 9, hy - 8, CX + s * 9, hy - 13, '#3a2a34', 2); }));
  if (k.horns === 'nub') both(s => part(() => L(CX + s * 4, hy - 6, CX + s * 5, hy - 9, '#efe2bc', 2)));
  // face, looking a little to the right
  const eyec = k.eye || ['#4a3020', '#2f6a9a', '#3a7a4a'][r() * 3 | 0];
  if (k.snout) part(() => { O(CX + 3.5, hy + 2.5, 5, 3, k.belly || mixc(skin, '#fff2d8', .35)); });
  raw(() => {
    if (k.skull) { R(CX - 4, hy - 1, 3, 4, '#2a1a2e'); R(CX + 2, hy - 1, 3, 4, '#2a1a2e'); put(CX - 3, hy + 1, eyec); put(CX + 3, hy + 1, eyec); for (let i = 0; i < 4; i++) put(CX - 3 + i * 2, hy + 6, '#2a1a2e'); }
    else { for (const x of [CX - 3, CX + 3]) { R(x - 1, hy - 1, 3, 3, k.glow ? '#ffe9a0' : k.eye ? eyec : '#ffffff'); R(x, hy - 1, 2, 3, k.glow ? '#ffffff' : k.eye ? '#2a1a2e' : eyec); if (!k.snout) R(x - 1, hy - 3, 3, 1, mixc(skin, '#2a1a2e', .5)); } }
    if (k.snout) { R(CX + 6, hy + 1, 2, 1, '#2a1a2e'); L(CX, hy + 4, CX + 6, hy + 4, '#5a2a34'); put(CX + 5, hy + 5, '#ffffff'); }
    else if (!k.skull && !k.beard) R(CX - 1, hy + 4, 3, 1, '#8a3a3a');
    if (k.nose) R(CX, hy + 1, 3, 3, mixc(skin, '#2a4a1a', .3));
    if (k.tusks) { R(CX - 4, hy + 3, 1, 2, '#ffffff'); R(CX + 4, hy + 3, 1, 2, '#ffffff'); }
    if (k.fangs) { put(CX - 1, hy + 5, '#ffffff'); put(CX + 2, hy + 5, '#ffffff'); }
  });
  if (k.beard === 1) part(() => { poly([[CX - hr, hy + 1], [CX - 2, hy + 3], [CX + 3, hy + 3], [CX + hr, hy + 1], [CX + 4, hy + 11], [CX, hy + 14], [CX - 4, hy + 11]], hair); });
  if (k.beard === 2) part(() => poly([[CX - 2, hy + 5], [CX + 3, hy + 5], [CX + 1, hy + 11]], '#22304a'));
  if (k.hair === 'short' || k.hair === 'long' || k.hair === 'slick') part(() => { O(CX, hy - 5, hr - .2, 3.4, k.hair === 'slick' ? '#241c2c' : hair); for (let y = hy - 2; y < hy + 2; y++) { put(CX - hr, y, hair); } if (k.hair === 'slick') poly([[CX - 2, hy - 3], [CX + 3, hy - 3], [CX, hy - 1]], '#241c2c'); });
  if (k.hair === 'curly') part(() => { for (let i = -2; i <= 2; i++) O(CX + i * 3, hy - 6 + Math.abs(i), 2.4, 2.4, hair); });
  if (k.hair === 'mohawk') part(() => R(CX - 1, hy - 10, 3, 6, '#2a2228'));
  if (k.hair === 'top') part(() => { O(CX, hy - 8, 2.5, 3, '#22304a'); R(CX - 1, hy - 6, 3, 1, '#ffd45a'); });
  if (k.halo === 1 || k.halo === 2) raw(() => { for (const [q, y] of k.halo === 2 ? [[8, 11], [5, 14]] : [[7, 11]]) for (let i = 0; i < 40; i++) { const a = i * Math.PI / 20; put(CX + Math.cos(a) * q, hy - y + Math.sin(a) * 1.8, Math.sin(a) > 0 ? '#ffc93a' : '#fff0a8'); } });
  if (arm > 5 && !k.halo && !k.horns && !k.ears) part(() => { R(CX - 6, hy - 7, 13, 3, '#ffd45a'); for (const x of [-6, -1, 4]) R(CX + x, hy - 10, 2, 3, '#ffd45a'); });

  // --- weapon, in the right hand
  const w = WEAPONS[c.wpn].k, hx = Math.min(SW - 10, hand.x + 2), y = hand.y, wood = '#8a5a34', steel = '#dfe6f0', gold = '#ffd45a';
  const blade = (len, wd, col, ln) => { part(() => { L(hx, y - 2, hx, y - len, col, wd); put(hx, y - len - wd / 2, col); }, ln); part(() => { R(hx - 3, y - 3, 7, 2, gold); R(hx, y - 1, 1, 4, wood); }); };
  const pole = (len, col = wood) => part(() => L(hx, y + 7, hx, y - len, col, 2));
  ({
    fist() { part(() => O(hx - 1, y + 1, 2.6, 2.6, '#c9a27a')); }, dagger() { blade(9, 2, '#b98a6a'); }, club() { part(() => { L(hx, y + 2, hx + 1, y - 6, wood, 2); L(hx + 1, y - 6, hx + 2, y - 15, wood, 5); }); }, sword() { blade(15, 2, steel); },
    spear() { pole(22); part(() => poly([[hx - 3, y - 21], [hx + 1, y - 31], [hx + 5, y - 21]], steel)); },
    bow() { part(() => { for (let i = -13; i <= 13; i++) R(hx + 4 - (i / 13) ** 2 * 6, y - 4 + i, 2, 1, wood); }); raw(() => L(hx - 2, y - 17, hx - 2, y + 9, '#f4ecd8')); },
    axe() { pole(18); part(() => poly([[hx + 1, y - 20], [hx + 9, y - 22], [hx + 9, y - 8], [hx + 1, y - 11]], steel)); }, hammer() { pole(18); part(() => R(hx - 5, y - 24, 12, 8, '#9aa4b4')); },
    katana() { part(() => { for (let i = 0; i < 24; i++) R(hx + (i / 24) ** 2 * 5, y - 2 - i, 2, 1, '#e6f0ff'); }, '#3f5a9a'); part(() => { R(hx - 2, y - 2, 5, 1, gold); R(hx, y - 1, 2, 5, '#3a2a4a'); }); },
    great() { blade(25, 5, '#b8c6da'); raw(() => { for (let i = 0; i < 5; i++) put(hx, y - 7 - i * 4, '#4ad0ff'); }); },
    scythe() { pole(25, '#3a2a34'); part(() => poly([[hx + 1, y - 28], [hx + 7, y - 27], [hx + 12, y - 17], [hx + 6, y - 21], [hx + 1, y - 22]], '#cfd6e6')); },
    flame() { blade(21, 4, '#ff7a2a', '#a02a1a'); raw(() => { L(hx, y - 5, hx, y - 20, '#ffe07a'); for (let i = 0; i < 6; i++) put(hx + (i % 2 ? 4 : -4), y - 8 - i * 3, '#ffb03a'); }); },
    trident() { pole(20, '#3f6ab0'); part(() => { R(hx - 5, y - 22, 12, 2, gold); for (const d of [-5, 0, 5]) R(hx + d, y - 30 + Math.abs(d) / 3, 2, 9, gold); }); raw(() => { L(hx - 7, y - 32, hx - 4, y - 28, '#8fe4ff'); L(hx - 4, y - 28, hx - 8, y - 25, '#8fe4ff'); L(hx + 9, y - 31, hx + 7, y - 27, '#8fe4ff'); }); },
    boneaxe() { pole(20, '#efe2bc'); both(s => part(() => poly([[hx + (s > 0 ? 1 : 0), y - 21], [hx + s * 9, y - 26], [hx + s * 7, y - 17], [hx + s * 9, y - 9], [hx + (s > 0 ? 1 : 0), y - 13]], s > 0 ? '#ff8a5a' : '#f6ecd0'))); },
    lance() { pole(12, gold); part(() => poly([[hx - 3, y - 11], [hx + 1, y - 38], [hx + 5, y - 11]], '#fff6d0'), '#c98a1a'); part(() => R(hx - 4, y - 11, 10, 3, gold)); },
    godslayer() { blade(29, 5, '#2c2440', '#ff4a7a'); raw(() => { L(hx, y - 6, hx, y - 27, '#ff7aa8'); }); part(() => { poly([[hx - 7, y - 7], [hx, y - 3], [hx + 8, y - 7], [hx + 5, y - 1], [hx - 4, y - 1]], gold); }); }
  })[w]();
  part(() => { L(lx + tw, top + 3, hand.x, hand.y, arm > 3 && !k.skull ? mixc(metal, skin, .3) : skin, aw); O(hand.x, hand.y + 1, 2, 2, skin); });
  if (arm > 2) both(s => part(() => O(CX + s * (tw / 2 + 1), top + 2, 3 + (arm > 5), 2.6, metal)));

  // --- the power, burning in the off hand
  part(() => O(off.x - 1, off.y - 3, 2 + mast * .35, 2 + mast * .35, pw.c), mixc(pw.c, '#2a1a4a', .35));
  raw(() => { put(off.x - 1, off.y - 4, '#ffffff'); put(off.x - 2, off.y - 4, '#ffffff'); for (let i = 0; i < mast; i++) { const a = r() * 7, q = 5 + r() * 5; put(off.x - 1 + Math.cos(a) * q, off.y - 3 + Math.sin(a) * q, POWERS[c.pow[i % c.pow.length]].c); } });
  return main;
}
const cache = new Map();
// Returns a <canvas> with the champion on it; CSS decides how big it looks
function sprite(c, cls = '') {
  const key = [c.race, c.seed, c.str, c.spd, c.dur, c.mas, c.wpn, c.pow].join(); let px = cache.get(key); if (!px) cache.set(key, px = pixels(c));
  const cv = document.createElement('canvas'), x = cv.getContext('2d'); cv.width = SW; cv.height = SH; cv.className = 'sprite ' + cls; cv.setAttribute('role', 'img'); cv.setAttribute('aria-label', `${c.name}, ${raceOf(c.race).name}`);
  px.forEach((p, i) => { if (p) { x.fillStyle = p; x.fillRect(i % SW, i / SW | 0, 1, 1); } }); return cv;
}
