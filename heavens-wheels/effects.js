// One effect per wheel, drawn on a canvas half as big again as the wheel. The wheel's radius is 1 unit here.
// Each is (x: 2d context, t: seconds, k: energy 0 idle to 1 spinning, P: its own particles)
const TAU = Math.PI * 2, rnd = (a = 1, b) => b === undefined ? Math.random() * a : a + Math.random() * (b - a);
const spot = (x, a, r, f, s = 1, turn = 0) => { x.save(); x.translate(Math.cos(a) * r, Math.sin(a) * r); x.rotate(turn); x.scale(s, s); f(); x.restore(); };
const fillStroke = (x, p, f, s, w) => { x.fillStyle = f; x.fill(p); x.strokeStyle = s; x.lineWidth = w; x.lineJoin = 'round'; x.stroke(p); };
const ROCK = [new Path2D('M-9 4 L-7 -6 L1 -9 L9 -3 L7 7 L-2 9Z'), new Path2D('M-8 -3 L-1 -8 L8 -5 L9 5 L0 8 L-7 6Z')], SHIELD = new Path2D('M0 -11 L9 -8 Q10 5 0 12 Q-10 5 -9 -8Z'), FEATHER = new Path2D('M0 -12 Q7 -4 3 7 L0 13 L-3 7 Q-7 -4 0 -12Z'), STAR = new Path2D('M0 -10 Q1 -1 10 0 Q1 1 0 10 Q-1 1 -10 0 Q-1 -1 0 -10Z'), SWORD = new Path2D('M-1.600 6 L-1.600 -12 L0 -15 L1.600 -12 L1.600 6 L5 6 L5 8 L1.200 8 L1.200 13 L-1.200 13 L-1.200 8 L-5 8 L-5 6Z');
const drift = (P, n, make, step, dt) => { while (P.length < n) P.push(make(true)); P.forEach((p, i) => { step(p, dt); p.l -= dt; if (p.l <= 0) P[i] = make(); }); if (P.length > n + 30) P.length = n + 30; };
// a writhing, tapering arm: from (ax, ay), heading dir, len long and w thick at the root
function tendril(x, ax, ay, dir, len, w, t, seed, curl = 1, lw = 1.6) {
  const n = 20, L = [], R = [], s = len / n; let px = ax, py = ay, a = dir; const dots = [];
  for (let i = 0; i <= n; i++) { const k = i / n, q = (w * (1 - k) ** .8 / 2 + w * .02) * Math.min(1, .15 + i * .3); a = dir + Math.sin(t * .9 + seed - i * .34) * (.12 + k * .75) + curl * k * k * 2.6; L.push([px + Math.sin(a) * q, py - Math.cos(a) * q]); R.push([px - Math.sin(a) * q, py + Math.cos(a) * q]); if (i % 2 && k < .8) dots.push([px - Math.sin(a) * q * .45 * curl, py + Math.cos(a) * q * .45 * curl, q * .3]); px += Math.cos(a) * s; py += Math.sin(a) * s; }
  x.beginPath(); for (const p of L) x.lineTo(...p); for (const p of R.reverse()) x.lineTo(...p); x.closePath(); x.fillStyle = '#0b0516'; x.fill(); x.strokeStyle = '#8a4dff'; x.lineWidth = lw; x.lineJoin = 'round'; x.stroke();
  x.fillStyle = '#5a2aa8'; for (const [a, b, r] of dots) { x.beginPath(); x.arc(a, b, r, 0, TAU); x.fill(); }
}
// one turn of an arm wound round a pillar: thick in front, gone behind
function coil(x, cx, y, r, h, t, seed) {
  const up = [], dn = []; for (let i = 0; i <= 14; i++) { const k = i / 14, w = r * (.1 + .13 * Math.sin(k * Math.PI)) * (1 + .15 * Math.sin(t * 1.6 + seed + k * 5)), px = cx - r + 2 * r * k, py = y + h * .3 * (k - .5) + Math.sin(k * Math.PI) * h * .1 + Math.sin(t * .8 + seed + k * 3) * 4; up.push([px, py - w]); dn.push([px, py + w]); }
  x.beginPath(); for (const p of up) x.lineTo(...p); for (const p of dn.reverse()) x.lineTo(...p); x.closePath(); x.fillStyle = '#0b0516'; x.fill(); x.strokeStyle = '#8a4dff'; x.lineWidth = 1.6; x.stroke();
}
const zap = (x0, y0, x1, y1, n, j) => { const p = []; for (let i = 0; i <= n; i++) { const k = i / n, e = i && i < n ? j : 0; p.push([x0 + (x1 - x0) * k + rnd(-e, e), y0 + (y1 - y0) * k + rnd(-e, e)]); } return p; };
function drawBolt(x, p, a, u = 1) { x.globalAlpha = a; x.lineJoin = 'miter'; for (const [c, w] of [['#8a4dff60', 9], ['#c79aff', 3], ['#ffffff', 1.3]]) { x.strokeStyle = c; x.lineWidth = w * u; x.beginPath(); for (const q of p) x.lineTo(...q); x.stroke(); } x.globalAlpha = 1; }
// every wheel: arms reaching out from behind the rim, and now and then a spark along it
let rimBolt = null, rimNext = 0;
function rimTendrils(x, t, k) {
  x.save(); x.beginPath(); x.rect(-2, -2, 4, 4); x.arc(0, 0, .985, 0, TAU, true); x.clip('evenodd');
  for (let i = 0; i < 11; i++) { const a = i / 11 * TAU + .28 + Math.sin(t * .3 + i) * .05; if (Math.abs(Math.sin(a) + 1) < .12) continue; tendril(x, Math.cos(a) * .9, Math.sin(a) * .9, a + Math.sin(i * 5) * .3, (.46 + .1 * Math.sin(i * 2.3)) * (1 + k * .15), .1, t * (1 + k), i * 1.9, i % 2 ? 1 : -1, .009); }
  x.restore();
  if (t > rimNext && t !== 1) { const a = rnd(TAU), d = rnd(.4, 1), p = []; for (let i = 0; i <= 10; i++) { const b = a + d * i / 10, r = 1.03 + rnd(-.03, .05); p.push([Math.cos(b) * r, Math.sin(b) * r]); } rimBolt = { p, until: t + .16 }; rimNext = t + rnd(.25, 1.4) * (1 - k * .7); }
  if (rimBolt && t < rimBolt.until) drawBolt(x, rimBolt.p, 1, .0055);
}
// ---------- landing on something strong ----------
// lvl 1-4 by rarity. Particles take the wheel's own shape. s: seconds since landing, R: wheel radius in pixels.
const BURST_TIME = [0, 1.5, 2.2, 3.2, 4.6], CHIP = { race: FEATHER, var: STAR, age: STAR, size: ROCK[0], mark: FEATHER, enc: STAR, enc2: STAR, str: ROCK[0], dur: SHIELD, skl: SWORD, wpn: SWORD, pow: STAR, mas: STAR, abs: FEATHER, frc: STAR };
const makeBurst = (lvl, key, c) => ({ lvl, key, c, s: 0, z: [], zAt: 0, p: Array.from({ length: 14 + lvl * 22 }, () => ({ a: rnd(TAU), v: rnd(.5, 1.2 + lvl * .45), r: rnd(TAU), w: rnd(-5, 5), k: rnd(.7, 1.5) * (1 + lvl * .12), d: rnd(0, lvl * .25), pale: Math.random() < .35 })) });
function drawBurst(x, B, cx, cy, R, W, H, holes) {
  const { lvl, s, c } = B, T = BURST_TIME[lvl], q = s / T, ease = 1 - (1 - Math.min(1, s / .9)) ** 3, fade = Math.min(1, (1 - q) * 2.5), full = new Path2D(); full.rect(0, 0, W, H); full.arc(cx, cy, R, 0, TAU, true); full.closePath(); for (const h of holes) full.rect(h.left, h.top, h.width, h.height);
  x.save(); x.clip(full, 'evenodd'); // nothing here covers the wheel, the result or the button
  if (lvl > 3) { x.fillStyle = `rgba(3,1,8,${.72 * ease * fade})`; x.fillRect(0, 0, W, H); }
  if (lvl > 2) { // slow rays, and for the very best a pillar of light
    x.save(); x.translate(cx, cy); x.rotate(s * .25); const L = R * (lvl > 3 ? 3.4 : 2.3) * ease, g = x.createRadialGradient(0, 0, R * .9, 0, 0, L + R * .95); g.addColorStop(0, c); g.addColorStop(1, c + '00'); x.fillStyle = g; x.globalAlpha = .55 * fade; for (let i = 0; i < 14; i++) { const a = i / 14 * TAU, d = i % 2 ? .07 : .13; x.beginPath(); x.moveTo(0, 0); x.lineTo(Math.cos(a - d) * (L + R), Math.sin(a - d) * (L + R)); x.lineTo(Math.cos(a + d) * (L + R), Math.sin(a + d) * (L + R)); x.fill(); } x.restore();
    if (lvl > 3) { const w = R * .75 * ease, h = x.createLinearGradient(cx - w, 0, cx + w, 0); h.addColorStop(0, '#ffffff00'); h.addColorStop(.5, '#f0e2ffd0'); h.addColorStop(1, '#ffffff00'); x.globalAlpha = fade; x.fillStyle = h; x.fillRect(cx - w, 0, w * 2, H); }
    x.globalAlpha = fade; const n = lvl > 3 ? 18 : 11; for (let i = 0; i < n; i++) { const a = i / n * TAU + .2; tendril(x, cx + Math.cos(a) * R * .9, cy + Math.sin(a) * R * .9, a, R * (lvl > 3 ? 1.35 : .85) * ease * (.8 + .3 * Math.sin(i * 2.7)) + 1, R * .15, s * 2.2, i * 1.7, i % 2 ? 1 : -1, 2); }
  }
  for (let i = 0; i <= lvl; i++) { const r = (s - i * .22) / 1.1; if (r < 0 || r > 1) continue; x.globalAlpha = (1 - r) * .9; x.strokeStyle = i % 2 ? '#ffffff' : c; x.lineWidth = R * .07 * (1 - r) + 1; x.beginPath(); x.arc(cx, cy, R * (1 + (1 - (1 - r) ** 2) * (.5 + lvl * .22)), 0, TAU); x.stroke(); }
  if (lvl > 1 || B.key === 'spd') { if (s > B.zAt && s < T * .55) { B.zAt = s + .14; B.z = Array.from({ length: 3 + lvl * 2 }, () => { const a = rnd(TAU), b = a + rnd(-.25, .25), l = R * rnd(1.35, 1.5 + lvl * .22); return zap(cx + Math.cos(a) * R, cy + Math.sin(a) * R, cx + Math.cos(b) * l, cy + Math.sin(b) * l, 8, R * .045); }); } if (s < T * .55 + .14) for (const z of B.z) drawBolt(x, z, Math.max(0, Math.min(1, (B.zAt - s) * 9)), .9); }
  for (const p of B.p) { const u = s - p.d; if (u < 0) continue; const d = R * (1 + p.v * (1 - Math.exp(-u * 1.7))), px = cx + Math.cos(p.a) * d, py = cy + Math.sin(p.a) * d + u * u * R * .1; x.globalAlpha = fade; x.save(); x.translate(px, py); x.rotate(p.r + p.w * u); const k = p.k * R / 230; x.scale(k, k);
    if (B.key === 'spd') { x.strokeStyle = p.pale ? '#ffffff' : c; x.lineWidth = 2.5; x.beginPath(); x.moveTo(-4, -11); x.lineTo(3, -2); x.lineTo(-3, 1); x.lineTo(4, 11); x.stroke(); } else if (B.key === 'pow') { x.fillStyle = ['#ff6a2a', '#8fe4ff', '#ffe94a', '#6fdc8c', '#ff7ad0', '#c59aff'][Math.floor(p.r)] || c; x.beginPath(); x.arc(0, 0, 6, 0, TAU); x.fill(); x.fillStyle = '#ffffff'; x.beginPath(); x.arc(-2, -2, 2, 0, TAU); x.fill(); } else fillStroke(x, CHIP[B.key], p.pale ? '#ffffff' : c, '#1a0b33', 1.2); x.restore(); }
  x.restore(); x.globalAlpha = 1;
}
const FXS = {
  enc(x, t, k, P, dt) { // a turning spell circle, with motes of every enchantment drawn in to the blade
    const HUE = ['#5ab8ff', '#c06aff', '#ff6a2a', '#9aff4a', '#8affea', '#ff4a6a', '#fff6c0'];
    for (const [r, n, s, q] of [[1.16, 7, .22, 3], [1.4, 9, -.14, 4]]) { const a0 = t * s * (1 + k * 5), p = i => [Math.cos(a0 + i * q / n * TAU) * r, Math.sin(a0 + i * q / n * TAU) * r]; x.strokeStyle = '#5ab8ff'; x.globalAlpha = .35 + k * .3; x.lineWidth = .009; x.beginPath(); for (let i = 0; i <= n; i++) x.lineTo(...p(i)); x.stroke(); x.beginPath(); x.arc(0, 0, r, 0, TAU); x.stroke(); x.globalAlpha = 1; for (let i = 0; i < n; i++) { const [u, v] = p(i), f = .5 + .5 * Math.sin(t * 2.4 + i * 1.9); x.fillStyle = HUE[i % 7]; x.save(); x.translate(u, v); x.rotate(t + i); x.scale(.011 + f * .008, .011 + f * .008); x.fill(STAR); x.restore(); } }
    drift(P, 34 + Math.round(k * 40), () => ({ a: rnd(TAU), r: rnd(1.35, 1.5), c: HUE[Math.random() * 7 | 0], l: 5 }), (p, d) => { p.r -= d * (.09 + k * .5); p.a += d * (.35 + k); if (p.r < 1.02) p.l = 0; }, dt); for (const p of P) { x.fillStyle = p.c; x.beginPath(); x.arc(Math.cos(p.a) * p.r, Math.sin(p.a) * p.r, .011, 0, TAU); x.fill(); }
  },
  age(x, t, k, P, dt) { // a great clock around the wheel: ticks, two sweeping hands and falling sand
    x.strokeStyle = '#ffc05a'; for (let i = 0; i < 60; i++) { const a = i / 60 * TAU, big = i % 5 === 0; x.globalAlpha = big ? .95 : .45; x.lineWidth = big ? .022 : .009; x.beginPath(); x.moveTo(Math.cos(a) * 1.12, Math.sin(a) * 1.12); x.lineTo(Math.cos(a) * (big ? 1.23 : 1.17), Math.sin(a) * (big ? 1.23 : 1.17)); x.stroke(); }
    for (const [r, s, w, c] of [[1.3, .9 + k * 9, .03, '#fff0c0'], [1.4, .12 + k * 1.4, .045, '#ff9a3a']]) { const a = t * s - TAU / 4; x.strokeStyle = c; x.lineCap = 'round'; for (let j = 0; j < 14; j++) { x.globalAlpha = (1 - j / 14) ** 2; x.lineWidth = w * (1 - j / 18); x.beginPath(); x.arc(0, 0, r, a - (j + 1) * .06, a - j * .06); x.stroke(); } x.globalAlpha = 1; x.fillStyle = c; x.beginPath(); x.arc(Math.cos(a) * r, Math.sin(a) * r, w * .9, 0, TAU); x.fill(); }
    drift(P, 46, first => ({ x: (Math.random() < .5 ? -1 : 1) * rnd(1, 1.45), y: first ? rnd(-1.4, 1.4) : -1.45, v: rnd(.25, .6), l: 9 }), p => { p.y += p.v * dt * (1 + k * 3); if (p.y > 1.5) p.l = 0; }, dt); x.fillStyle = '#ffe0a0'; for (const p of P) { if (Math.hypot(p.x, p.y) < 1.05) continue; x.globalAlpha = .75; x.fillRect(p.x, p.y, .013, .03); } x.globalAlpha = 1;
  },
  size(x, t, k) { // measuring marks that swell outward, as if the wheel itself were growing
    for (let i = 0; i < 90; i++) { const a = i / 90 * TAU, big = i % 9 === 0, g = .5 + .5 * Math.sin(a * 5 - t * (1.4 + k * 7)), l = (big ? .13 : .05) + g * (big ? .16 : .1); x.strokeStyle = big ? '#c8fff0' : '#3ae0b0'; x.globalAlpha = .4 + g * .6; x.lineWidth = big ? .024 : .011; x.beginPath(); x.moveTo(Math.cos(a) * 1.11, Math.sin(a) * 1.11); x.lineTo(Math.cos(a) * (1.11 + l), Math.sin(a) * (1.11 + l)); x.stroke(); }
    for (let i = 0; i < 3; i++) { const q = (t * (.25 + k * .7) + i / 3) % 1; x.globalAlpha = (1 - q) * .8; x.strokeStyle = '#7affd8'; x.lineWidth = .02 * (1 - q) + .004; x.beginPath(); x.arc(0, 0, 1.05 + q * .43, 0, TAU); x.stroke(); } x.globalAlpha = 1;
  },
  mark(x, t, k) { // claw marks and rune strokes that flare one after another
    for (let i = 0; i < 14; i++) { const a = i / 14 * TAU + t * (.08 + k * .7), f = Math.max(0, Math.sin(t * (1.6 + k * 6) - i * TAU / 7)) ** 3; spot(x, a, 1.27, () => { x.lineCap = 'round'; for (const [c, w] of [['#5a1438', 5.5], [f > .4 ? '#fff0e8' : '#ff7a6a', 1.6 + f * 2]]) { x.strokeStyle = c; x.lineWidth = w; x.beginPath(); if (i % 2) for (const q of [-6, 0, 6]) { x.moveTo(q - 2, -11); x.quadraticCurveTo(q + 4, 0, q - 2, 11); } else { x.moveTo(0, -12); x.lineTo(8, 0); x.lineTo(0, 12); x.lineTo(-8, 0); x.closePath(); x.moveTo(0, -5); x.lineTo(0, 5); } x.stroke(); } }, .0088 * (1 + f * .35), a + TAU / 4); }
  },
  var(x, t, k) { // a double helix of blood and light, twisting around the rim
    const N = 132, S = 11, w = t * (.7 + k * 3), pt = (i, q) => { const a = i / N * TAU + t * .06, r = 1.27 + Math.sin(i / N * TAU * S + w + q) * .115; return [Math.cos(a) * r, Math.sin(a) * r]; }, deep = (i, q) => Math.cos(i / N * TAU * S + w + q);
    for (let i = 0; i < N; i += 3) { const [a, b] = pt(i, 0), [c, d] = pt(i, Math.PI); x.strokeStyle = ['#ff8ad0', '#b07aff', '#ffc0e8', '#7a4aff'][i / 3 % 4]; x.globalAlpha = .75; x.lineWidth = .013; x.beginPath(); x.moveTo(a, b); x.lineTo(c, d); x.stroke(); } x.globalAlpha = 1;
    for (const front of [0, 1]) for (const q of [0, Math.PI]) for (let i = 0; i < N; i++) { if ((deep(i, q) > 0) !== !!front) continue; const [a, b] = pt(i, q); x.fillStyle = q ? front ? '#c89aff' : '#5a34a8' : front ? '#ff5ab8' : '#8a2a68'; x.beginPath(); x.arc(a, b, front ? .025 : .017, 0, TAU); x.fill(); }
  },
  race(x, t, k, P, dt) { // black feathers and violet motes sinking into the dark
    drift(P, 26, first => ({ x: rnd(-1.45, 1.45), y: first ? rnd(-1.45, 1.4) : -1.5, v: rnd(.1, .25), a: rnd(TAU), l: 12, f: Math.random() < .55 }), p => { p.y += p.v * dt * (1 + k * 3); p.a += dt; if (p.y > 1.5) p.l = 0; }, dt);
    for (const p of P) { if (Math.hypot(p.x, p.y) < .97 || (p.y < -1 && Math.abs(p.x) < .85)) continue; // not over the wheel or the heading
      x.save(); x.translate(p.x + Math.sin(p.a) * .05, p.y); if (p.f) { x.rotate(Math.sin(p.a) * .9); x.scale(.0085, .0085); fillStroke(x, FEATHER, '#1a0f2c', '#a66bff', 1); } else { x.fillStyle = '#d0a8ff'; x.scale(.006, .006); x.fill(STAR); } x.restore(); }
  },
  str(x, t, k, P) { // boulders torn from the ground, and shockwaves
    for (let i = 0; i < 3; i++) { const q = (t * (.35 + k * .8) + i / 3) % 1; x.strokeStyle = `rgba(224,120,190,${(1 - q) * (.35 + k * .5)})`; x.lineWidth = .05 * (1 - q); x.beginPath(); x.arc(0, 0, 1.02 + q * .42, 0, TAU); x.stroke(); }
    for (let i = 0; i < 14; i++) { const a = i / 14 * TAU + .2, j = k * .025, r = 1.2 + (i % 3) * .08 + Math.sin(t * 1.4 + i * 2) * .035; spot(x, a, r + rnd(-j, j), () => { fillStroke(x, ROCK[i % 2], i % 3 ? '#3a2140' : '#54304f', '#c04a8a', 1.6); x.fillStyle = '#ffffff20'; x.fillRect(-4, -5, 6, 2); }, .0075 + (i % 4) * .002, i + t * (i % 2 ? .3 : -.3)); }
    x.strokeStyle = '#ff6aa8'; x.lineWidth = .014 + k * .008; for (let i = 0; i < 9; i++) { const a = i / 9 * TAU + .5; x.beginPath(); for (let s = 0; s < 4; s++) x.lineTo(Math.cos(a + (s % 2 ? .05 : -.02)) * (1.01 + s * .045), Math.sin(a + (s % 2 ? .05 : -.02)) * (1.01 + s * .045)); x.stroke(); }
  },
  spd(x, t, k, P) { // lightning that leaps in from the sky and runs round the rim
    if (!P.length || t > P[0].next) {
      P.length = 0; const n = 3 + Math.round(k * 5); for (let b = 0; b < n; b++) { const a = rnd(TAU), pts = [], run = Math.random() < .45; if (run) { const d = rnd(.7, 1.5); for (let i = 0; i <= 14; i++) pts.push([a + d * i / 14, 1.06 + rnd(-.035, .06)]); } else for (let i = 0; i <= 9; i++) pts.push([a + rnd(-.07, .07), 1.46 - .44 * i / 9]); P.push({ pts, next: 0 }); if (!run) { const m = pts[4], s = rnd() < .5 ? -1 : 1; P.push({ pts: [m, [m[0] + s * .1, m[1] - .07], [m[0] + s * .15, m[1] - .15], [m[0] + s * .24, m[1] - .18]] }); } }
      P[0].next = t + (k > .3 ? .07 : .16);
    }
    for (const [c, w] of [['#6a5aff80', .055], ['#b8a0ff', .02], ['#ffffff', .009]]) { x.strokeStyle = c; x.lineWidth = w; x.lineJoin = 'miter'; for (const b of P) { x.beginPath(); for (const [a, r] of b.pts) x.lineTo(Math.cos(a) * r, Math.sin(a) * r); x.stroke(); } }
  },
  dur(x, t, k) { // a ring of shields inside a hexagonal ward
    for (let r = 0; r < 2; r++) { x.strokeStyle = `rgba(255,255,255,${.4 + .3 * Math.sin(t * 2 + r)})`; x.lineWidth = .014; x.beginPath(); for (let i = 0; i <= 6; i++) { const a = i / 6 * TAU + (r ? t * .1 : -t * .1); x.lineTo(Math.cos(a) * 1.44, Math.sin(a) * 1.44); } x.stroke(); }
    for (let i = 0; i < 12; i++) { const a = i / 12 * TAU + t * (.12 + k * .5), r = 1.19 + Math.sin(t * 2.2 + i * Math.PI) * .02; spot(x, a, r, () => { fillStroke(x, SHIELD, i % 2 ? '#2a1c4c' : '#4a7ab0', '#b48aff', 2); x.strokeStyle = i % 2 ? '#b48aff' : '#e6dcff'; x.lineWidth = 1.6; x.beginPath(); x.moveTo(0, -8); x.lineTo(0, 9); x.moveTo(-7, -2); x.lineTo(7, -2); x.stroke(); }, .0125, a + Math.PI / 2); }
  },
  skl(x, t, k, P, dt) { // sword cuts sweeping past
    drift(P, 5 + Math.round(k * 6), () => ({ a: rnd(TAU), r: rnd(1.1, 1.34), d: rnd(.5, 1.1), s: Math.random() < .5 ? -1 : 1, l: rnd(.5, .95), m: .95 }), () => { }, dt);
    for (const p of P) { const q = 1 - p.l / p.m, e = p.a + p.s * p.d * Math.min(1, q * 2.2), n = 14; x.globalAlpha = Math.min(1, p.l * 3); x.beginPath(); for (let i = 0; i <= n; i++) { const a = p.a + (e - p.a) * i / n; x.lineTo(Math.cos(a) * p.r, Math.sin(a) * p.r); } for (let i = n; i >= 0; i--) { const a = p.a + (e - p.a) * i / n, w = Math.sin(i / n * Math.PI) * .07; x.lineTo(Math.cos(a) * (p.r - w), Math.sin(a) * (p.r - w)); } x.fillStyle = '#fff'; x.fill(); x.strokeStyle = '#ff8ae0'; x.lineWidth = .008; x.stroke(); }
    x.globalAlpha = 1; for (let i = 0; i < 4; i++) { const a = i * TAU / 4 + TAU / 8; for (const s of [-1, 1]) spot(x, a, 1.3, () => fillStroke(x, SWORD, '#d8c8f0', '#7a1a6a', 1.2), .0115, s * .75 + Math.sin(t * 3 + i) * .05 * (1 + k * 3)); }
  },
  wpn(x, t, k, P, dt) { // the forge: blades hanging round the wheel, sparks off the grindstone
    drift(P, 34 + Math.round(k * 80), () => { const a = rnd(TAU), s = rnd(.2, .5 + k * .8); return { x: Math.cos(a) * 1.02, y: Math.sin(a) * 1.02, vx: -Math.sin(a) * s + Math.cos(a) * .15, vy: Math.cos(a) * s + Math.sin(a) * .15 - .15, l: rnd(.3, 1) }; }, (p, d) => { p.x += p.vx * d; p.y += p.vy * d; p.vy += d * .35; }, dt);
    for (let i = 0; i < 10; i++) { const a = i / 10 * TAU - t * .08; spot(x, a, 1.25, () => fillStroke(x, SWORD, i % 2 ? '#e0d0f4' : '#a88ad0', '#2a0f3e', 1.3), .0115, a + Math.PI / 2); }
    x.lineWidth = .013; x.lineCap = 'round'; for (const p of P) { x.strokeStyle = p.l > .5 ? '#ffd8ff' : '#e05ac0'; x.beginPath(); x.moveTo(p.x, p.y); x.lineTo(p.x - p.vx * .07, p.y - p.vy * .07); x.stroke(); }
  },
  pow(x, t, k) { // every element in orbit
    x.strokeStyle = '#ffffff90'; x.lineWidth = .01; for (const r of [1.13, 1.36]) { x.beginPath(); x.arc(0, 0, r, 0, TAU); x.stroke(); }
    for (let i = 0; i < 24; i++) { const a = i / 24 * TAU - t * .15; spot(x, a, 1.245, () => { x.strokeStyle = '#d0a8ff'; x.lineWidth = 1.6; x.beginPath(); x.moveTo(-4, 5); x.lineTo(i % 3 ? 0 : 4, -5); x.lineTo(4, i % 2 ? 5 : 0); if (i % 4 === 0) x.lineTo(-4, 0); x.stroke(); }, .009, a + Math.PI / 2); }
    ['#ff6a2a', '#8fe4ff', '#ffe94a', '#6fdc8c', '#d42646', '#c59aff', '#ffffff', '#ff7ad0'].forEach((c, i) => { const dir = i % 2 ? 1 : -1, a0 = i / 8 * TAU + dir * t * (.35 + k * 1.8), r = i % 2 ? 1.13 : 1.36; for (let j = 9; j >= 0; j--) { x.globalAlpha = (1 - j / 10) * .8; x.fillStyle = c; x.beginPath(); const a = a0 - dir * j * .045; x.arc(Math.cos(a) * r, Math.sin(a) * r, .06 * (1 - j / 12), 0, TAU); x.fill(); } x.globalAlpha = 1; x.fillStyle = '#fff'; x.beginPath(); x.arc(Math.cos(a0) * r - .015, Math.sin(a0) * r - .015, .02, 0, TAU); x.fill(); });
  },
  abs(x, t, k, P, dt) { // everything nearby spirals down into the dark
    for (let i = 0; i < 6; i++) { x.beginPath(); for (let j = 0; j <= 26; j++) { const q = j / 26, a = i / 6 * TAU + q * 2.6 + t * (.35 + k * 1.6), r = 1.47 - q * .47; x.lineTo(Math.cos(a) * r, Math.sin(a) * r); } x.strokeStyle = i % 2 ? '#7a3cffa0' : '#d08aff70'; x.lineWidth = i % 2 ? .03 : .012; x.stroke(); }
    drift(P, 40 + Math.round(k * 40), () => ({ a: rnd(TAU), r: 1.5, s: rnd(.006, .018), l: 6 }), (p, d) => { p.r -= d * (.12 + k * .5); p.a += d * (.6 + k * 2); if (p.r < 1) p.l = 0; }, dt); for (const p of P) { x.fillStyle = '#e6d0ff'; x.beginPath(); x.arc(Math.cos(p.a) * p.r, Math.sin(p.a) * p.r, p.s, 0, TAU); x.fill(); }
  },
  frc(x, t, k) { // worlds and watching eyes in orbit
    x.strokeStyle = '#b08aff60'; x.lineWidth = .008; for (const r of [1.14, 1.28, 1.42]) { x.beginPath(); x.arc(0, 0, r, 0, TAU); x.stroke(); }
    [['#ff8ab0', 1.14, .07], ['#8af0ff', 1.28, .055], ['#ffd86a', 1.42, .06], ['#a06aff', 1.28, .08], ['#7affc0', 1.42, .045]].forEach(([c, r, s], i) => { const a = i * 1.31 + t * (.5 - r * .22) * (1 + k * 4) * (i % 2 ? 1 : -1), X = Math.cos(a) * r, Y = Math.sin(a) * r; x.fillStyle = c; x.beginPath(); x.arc(X, Y, s, 0, TAU); x.fill(); x.save(); x.clip(); x.fillStyle = '#0a0418c0'; x.beginPath(); x.arc(X + s * .5, Y + s * .4, s, 0, TAU); x.fill(); x.restore(); if (i === 3) { x.strokeStyle = '#e6d0ff'; x.lineWidth = .012; x.beginPath(); x.ellipse(X, Y, s * 1.8, s * .5, -.4, 0, TAU); x.stroke(); } });
    for (let i = 0; i < 7; i++) { const a = i / 7 * TAU + .45 - t * .06, open = Math.max(.08, Math.min(1, 1.6 * Math.abs(Math.sin(t * .5 + i * 1.7)))); spot(x, a, 1.22, () => { x.beginPath(); x.moveTo(-11, 0); x.quadraticCurveTo(0, -12 * open, 11, 0); x.quadraticCurveTo(0, 12 * open, -11, 0); x.fillStyle = '#e6d0ff'; x.fill(); x.strokeStyle = '#5a1ad0'; x.lineWidth = 1.5; x.stroke(); x.fillStyle = '#1a0638'; x.beginPath(); x.ellipse(0, 0, 2, 5.5 * open, 0, 0, TAU); x.fill(); }, .0075); }
  },
  mas(x, t, k) { // constellations wheeling overhead
    const pt = i => { const a = i * 2.39996 + t * (.03 + k * .25), r = 1.12 + (i * 37 % 34) / 100; return [Math.cos(a) * r, Math.sin(a) * r]; }, N = 46, pts = Array.from({ length: N }, (_, i) => pt(i));
    x.strokeStyle = `rgba(190,150,255,${.45 + k * .4})`; x.lineWidth = .008; for (let i = 0; i < N; i++) for (let j = i + 1; j < N; j++) if (Math.hypot(pts[i][0] - pts[j][0], pts[i][1] - pts[j][1]) < .24) { x.beginPath(); x.moveTo(...pts[i]); x.lineTo(...pts[j]); x.stroke(); }
    pts.forEach(([a, b], i) => { x.save(); x.translate(a, b); const s = (.0035 + (i % 5) * .0014) * (1 + .3 * Math.sin(t * 3 + i)); x.scale(s, s); x.fillStyle = i % 4 ? '#fff' : '#c79aff'; x.fill(STAR); x.restore(); });
  }
};
FXS.enc2 = FXS.enc;
