// One effect per wheel, drawn on a canvas half as big again as the wheel. The wheel's radius is 1 unit here.
// Each is (x: 2d context, t: seconds, k: energy 0 idle to 1 spinning, P: its own particles)
const TAU = Math.PI * 2, rnd = (a = 1, b) => b === undefined ? Math.random() * a : a + Math.random() * (b - a);
const spot = (x, a, r, f, s = 1, turn = 0) => { x.save(); x.translate(Math.cos(a) * r, Math.sin(a) * r); x.rotate(turn); x.scale(s, s); f(); x.restore(); };
const fillStroke = (x, p, f, s, w) => { x.fillStyle = f; x.fill(p); x.strokeStyle = s; x.lineWidth = w; x.lineJoin = 'round'; x.stroke(p); };
const ROCK = [new Path2D('M-9 4 L-7 -6 L1 -9 L9 -3 L7 7 L-2 9Z'), new Path2D('M-8 -3 L-1 -8 L8 -5 L9 5 L0 8 L-7 6Z')], SHIELD = new Path2D('M0 -11 L9 -8 Q10 5 0 12 Q-10 5 -9 -8Z'), FEATHER = new Path2D('M0 -12 Q7 -4 3 7 L0 13 L-3 7 Q-7 -4 0 -12Z'), STAR = new Path2D('M0 -10 Q1 -1 10 0 Q1 1 0 10 Q-1 1 -10 0 Q-1 -1 0 -10Z'), SWORD = new Path2D('M-1.600 6 L-1.600 -12 L0 -15 L1.600 -12 L1.600 6 L5 6 L5 8 L1.200 8 L1.200 13 L-1.200 13 L-1.200 8 L-5 8 L-5 6Z');
const drift = (P, n, make, step, dt) => { while (P.length < n) P.push(make(true)); P.forEach((p, i) => { step(p, dt); p.l -= dt; if (p.l <= 0) P[i] = make(); }); if (P.length > n + 30) P.length = n + 30; };
const FXS = {
  race(x, t, k, P, dt) { // feathers and golden motes falling through the light
    drift(P, 26, first => ({ x: rnd(-1.45, 1.45), y: first ? rnd(-1.45, 1.4) : -1.5, v: rnd(.1, .25), a: rnd(TAU), l: 12, f: Math.random() < .55 }), p => { p.y += p.v * dt * (1 + k * 3); p.a += dt; if (p.y > 1.5) p.l = 0; }, dt);
    for (const p of P) { if (Math.hypot(p.x, p.y) < .97 || (p.y < -1 && Math.abs(p.x) < .85)) continue; // not over the wheel or the heading
      x.save(); x.translate(p.x + Math.sin(p.a) * .05, p.y); if (p.f) { x.rotate(Math.sin(p.a) * .9); x.scale(.0085, .0085); fillStroke(x, FEATHER, '#fff', '#c9b270', 1); } else { x.fillStyle = '#ffe07a'; x.scale(.006, .006); x.fill(STAR); } x.restore(); }
  },
  str(x, t, k, P) { // boulders torn from the ground, and shockwaves
    for (let i = 0; i < 3; i++) { const q = (t * (.35 + k * .8) + i / 3) % 1; x.strokeStyle = `rgba(255,236,200,${(1 - q) * (.35 + k * .5)})`; x.lineWidth = .05 * (1 - q); x.beginPath(); x.arc(0, 0, 1.02 + q * .42, 0, TAU); x.stroke(); }
    for (let i = 0; i < 14; i++) { const a = i / 14 * TAU + .2, j = k * .025, r = 1.2 + (i % 3) * .08 + Math.sin(t * 1.4 + i * 2) * .035; spot(x, a, r + rnd(-j, j), () => { fillStroke(x, ROCK[i % 2], i % 3 ? '#8c5a48' : '#a8705a', '#3f1a18', 1.6); x.fillStyle = '#ffffff40'; x.fillRect(-4, -5, 6, 2); }, .0075 + (i % 4) * .002, i + t * (i % 2 ? .3 : -.3)); }
    x.strokeStyle = '#ffcf6a'; x.lineWidth = .014 + k * .008; for (let i = 0; i < 9; i++) { const a = i / 9 * TAU + .5; x.beginPath(); for (let s = 0; s < 4; s++) x.lineTo(Math.cos(a + (s % 2 ? .05 : -.02)) * (1.01 + s * .045), Math.sin(a + (s % 2 ? .05 : -.02)) * (1.01 + s * .045)); x.stroke(); }
  },
  spd(x, t, k, P) { // lightning that leaps in from the sky and runs round the rim
    if (!P.length || t > P[0].next) {
      P.length = 0; const n = 3 + Math.round(k * 5); for (let b = 0; b < n; b++) { const a = rnd(TAU), pts = [], run = Math.random() < .45; if (run) { const d = rnd(.7, 1.5); for (let i = 0; i <= 14; i++) pts.push([a + d * i / 14, 1.06 + rnd(-.035, .06)]); } else for (let i = 0; i <= 9; i++) pts.push([a + rnd(-.07, .07), 1.46 - .44 * i / 9]); P.push({ pts, next: 0 }); if (!run) { const m = pts[4], s = rnd() < .5 ? -1 : 1; P.push({ pts: [m, [m[0] + s * .1, m[1] - .07], [m[0] + s * .15, m[1] - .15], [m[0] + s * .24, m[1] - .18]] }); } }
      P[0].next = t + (k > .3 ? .07 : .16);
    }
    for (const [c, w] of [['#5fa8ff70', .055], ['#ffe94a', .02], ['#ffffff', .009]]) { x.strokeStyle = c; x.lineWidth = w; x.lineJoin = 'miter'; for (const b of P) { x.beginPath(); for (const [a, r] of b.pts) x.lineTo(Math.cos(a) * r, Math.sin(a) * r); x.stroke(); } }
  },
  dur(x, t, k) { // a ring of shields inside a hexagonal ward
    for (let r = 0; r < 2; r++) { x.strokeStyle = `rgba(255,255,255,${.4 + .3 * Math.sin(t * 2 + r)})`; x.lineWidth = .014; x.beginPath(); for (let i = 0; i <= 6; i++) { const a = i / 6 * TAU + (r ? t * .1 : -t * .1); x.lineTo(Math.cos(a) * 1.44, Math.sin(a) * 1.44); } x.stroke(); }
    for (let i = 0; i < 12; i++) { const a = i / 12 * TAU + t * (.12 + k * .5), r = 1.19 + Math.sin(t * 2.2 + i * Math.PI) * .02; spot(x, a, r, () => { fillStroke(x, SHIELD, i % 2 ? '#fdfdff' : '#5d9aa0', '#a86f12', 2); x.strokeStyle = i % 2 ? '#e3ac35' : '#fff'; x.lineWidth = 1.6; x.beginPath(); x.moveTo(0, -8); x.lineTo(0, 9); x.moveTo(-7, -2); x.lineTo(7, -2); x.stroke(); }, .0125, a + Math.PI / 2); }
  },
  skl(x, t, k, P, dt) { // sword cuts sweeping past
    drift(P, 5 + Math.round(k * 6), () => ({ a: rnd(TAU), r: rnd(1.1, 1.34), d: rnd(.5, 1.1), s: Math.random() < .5 ? -1 : 1, l: rnd(.5, .95), m: .95 }), () => { }, dt);
    for (const p of P) { const q = 1 - p.l / p.m, e = p.a + p.s * p.d * Math.min(1, q * 2.2), n = 14; x.globalAlpha = Math.min(1, p.l * 3); x.beginPath(); for (let i = 0; i <= n; i++) { const a = p.a + (e - p.a) * i / n; x.lineTo(Math.cos(a) * p.r, Math.sin(a) * p.r); } for (let i = n; i >= 0; i--) { const a = p.a + (e - p.a) * i / n, w = Math.sin(i / n * Math.PI) * .07; x.lineTo(Math.cos(a) * (p.r - w), Math.sin(a) * (p.r - w)); } x.fillStyle = '#fff'; x.fill(); x.strokeStyle = '#ffd0dc'; x.lineWidth = .008; x.stroke(); }
    x.globalAlpha = 1; for (let i = 0; i < 4; i++) { const a = i * TAU / 4 + TAU / 8; for (const s of [-1, 1]) spot(x, a, 1.3, () => fillStroke(x, SWORD, '#f2f5ff', '#7a2444', 1.2), .0115, s * .75 + Math.sin(t * 3 + i) * .05 * (1 + k * 3)); }
  },
  wpn(x, t, k, P, dt) { // the forge: blades hanging round the wheel, sparks off the grindstone
    drift(P, 34 + Math.round(k * 80), () => { const a = rnd(TAU), s = rnd(.2, .5 + k * .8); return { x: Math.cos(a) * 1.02, y: Math.sin(a) * 1.02, vx: -Math.sin(a) * s + Math.cos(a) * .15, vy: Math.cos(a) * s + Math.sin(a) * .15 - .15, l: rnd(.3, 1) }; }, (p, d) => { p.x += p.vx * d; p.y += p.vy * d; p.vy += d * .35; }, dt);
    for (let i = 0; i < 10; i++) { const a = i / 10 * TAU - t * .08; spot(x, a, 1.25, () => fillStroke(x, SWORD, i % 2 ? '#fff' : '#ffe2a0', '#7a3408', 1.3), .0115, a + Math.PI / 2); }
    x.lineWidth = .013; x.lineCap = 'round'; for (const p of P) { x.strokeStyle = p.l > .5 ? '#fff6c0' : '#ffb03a'; x.beginPath(); x.moveTo(p.x, p.y); x.lineTo(p.x - p.vx * .07, p.y - p.vy * .07); x.stroke(); }
  },
  pow(x, t, k) { // every element in orbit
    x.strokeStyle = '#ffffff90'; x.lineWidth = .01; for (const r of [1.13, 1.36]) { x.beginPath(); x.arc(0, 0, r, 0, TAU); x.stroke(); }
    for (let i = 0; i < 24; i++) { const a = i / 24 * TAU - t * .15; spot(x, a, 1.245, () => { x.strokeStyle = '#fff3c0'; x.lineWidth = 1.6; x.beginPath(); x.moveTo(-4, 5); x.lineTo(i % 3 ? 0 : 4, -5); x.lineTo(4, i % 2 ? 5 : 0); if (i % 4 === 0) x.lineTo(-4, 0); x.stroke(); }, .009, a + Math.PI / 2); }
    ['#ff6a2a', '#8fe4ff', '#ffe94a', '#6fdc8c', '#d42646', '#c59aff', '#ffffff', '#ff7ad0'].forEach((c, i) => { const dir = i % 2 ? 1 : -1, a0 = i / 8 * TAU + dir * t * (.35 + k * 1.8), r = i % 2 ? 1.13 : 1.36; for (let j = 9; j >= 0; j--) { x.globalAlpha = (1 - j / 10) * .8; x.fillStyle = c; x.beginPath(); const a = a0 - dir * j * .045; x.arc(Math.cos(a) * r, Math.sin(a) * r, .06 * (1 - j / 12), 0, TAU); x.fill(); } x.globalAlpha = 1; x.fillStyle = '#fff'; x.beginPath(); x.arc(Math.cos(a0) * r - .015, Math.sin(a0) * r - .015, .02, 0, TAU); x.fill(); });
  },
  mas(x, t, k) { // constellations wheeling overhead
    const pt = i => { const a = i * 2.39996 + t * (.03 + k * .25), r = 1.12 + (i * 37 % 34) / 100; return [Math.cos(a) * r, Math.sin(a) * r]; }, N = 46, pts = Array.from({ length: N }, (_, i) => pt(i));
    x.strokeStyle = `rgba(255,240,190,${.45 + k * .4})`; x.lineWidth = .008; for (let i = 0; i < N; i++) for (let j = i + 1; j < N; j++) if (Math.hypot(pts[i][0] - pts[j][0], pts[i][1] - pts[j][1]) < .24) { x.beginPath(); x.moveTo(...pts[i]); x.lineTo(...pts[j]); x.stroke(); }
    pts.forEach(([a, b], i) => { x.save(); x.translate(a, b); const s = (.0035 + (i % 5) * .0014) * (1 + .3 * Math.sin(t * 3 + i)); x.scale(s, s); x.fillStyle = i % 4 ? '#fff' : '#ffe07a'; x.fill(STAR); x.restore(); });
  }
};
