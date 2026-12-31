// All sprites are drawn in code. Heroes and monsters live in a 100x100 box, bosses in 200x200, feet near the bottom.
let g; const INK = '#160a12';
const TIER = ['#b08a5e', '#cfd8e2', '#58d6ff', '#ffd24d'];
const SOFT = '#2a1522'; // drawn lines are a soft plum, never pure black
const rgb = c => { if (c[0] !== '#') return null; const h = c.length < 6 ? [...c.slice(1, 4)].map(x => x + x).join('') : c.slice(1, 7); return [0, 2, 4].map(i => parseInt(h.slice(i, i + 2), 16)); };
const tint = (c, k) => { const v = rgb(c); return v ? `rgb(${v.map((n, i) => Math.round(k > 0 ? n + ([255, 246, 226][i] - n) * k : n + ([34, 8, 44][i] - n) * -k))})` : c; };
// Turns an M/L/Q/Z path string into a Path2D with every hard corner rounded, and measures it.
const shapes = new Map();
function shape(d, r = 4) {
  const id = r + d, hit = shapes.get(id); if (hit) return hit;
  const out = new Path2D(), box = [1e9, 1e9, -1e9, -1e9], tk = d.match(/[a-z]|-?\d*\.?\d+/gi); let i = 0, x = 0, y = 0, cmd = 'M', pts = [];
  const flush = closed => {
    const n = pts.length; if (n < 2) { pts = []; return; }
    const cut = (p, q) => { const l = Math.hypot(q[0] - p[0], q[1] - p[1]) || 1, t = Math.min(r, l * .42) / l; return [p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t]; };
    pts.forEach((p, j) => { box[0] = Math.min(box[0], p[0]); box[1] = Math.min(box[1], p[1]); box[2] = Math.max(box[2], p[0]); box[3] = Math.max(box[3], p[1]); const u = cut(p, pts[(j + n - 1) % n]), v = cut(p, pts[(j + 1) % n]); if (!p[2]) out[j ? 'lineTo' : 'moveTo'](p[0], p[1]); else { out[j ? 'lineTo' : 'moveTo'](u[0], u[1]); out.quadraticCurveTo(p[0], p[1], v[0], v[1]); } });
    out.closePath(); pts = [];
  };
  const add = (a, b, c) => { const l = pts[pts.length - 1]; if (l && Math.hypot(l[0] - a, l[1] - b) < .01) { l[2] ||= c; return; } pts.push([a, b, c]); };
  while (i < tk.length) {
    if (/[a-z]/i.test(tk[i])) cmd = tk[i++]; const rel = cmd !== cmd.toUpperCase(), n = () => +tk[i++], ox = rel ? x : 0, oy = rel ? y : 0;
    if (cmd === 'Z' || cmd === 'z') { const f = pts[0], l = pts[pts.length - 1]; if (f && l && f !== l && Math.hypot(f[0] - l[0], f[1] - l[1]) < .01) pts.pop(); flush(true); continue; }
    if (cmd === 'M') { flush(); x = n(); y = n(); add(x, y, 1); cmd = 'L'; }
    else if (cmd === 'L' || cmd === 'l') { x = ox + n(); y = oy + n(); add(x, y, 1); }
    else if (cmd === 'Q' || cmd === 'q') { const a = ox + n(), b = oy + n(), e = ox + n(), f = oy + n(); for (let k = 1; k < 24; k++) { const t = k / 24, m = 1 - t; add(m * m * x + 2 * m * t * a + t * t * e, m * m * y + 2 * m * t * b + t * t * f, 0); } x = e; y = f; add(x, y, 1); }
    else throw Error('path ' + d);
  }
  flush(); const o = { p: out, box }; shapes.set(id, o); return o;
}
const px = () => { const m = g.getTransform(); return Math.hypot(m.a, m.b); };
// A soft, rounded form: light falls from the top left, shade gathers bottom right, and a little light bounces back at the far edge.
function P(d, col, lw = 3) {
  const { p, box: [x0, y0, x1, y1] } = typeof d === 'string' ? shape(d) : d, w = x1 - x0, h = y1 - y0, R = Math.max(w, h), k = px(), sm = Math.min(w, h); g.dirty = 1;
  if (!lw) { g.fillStyle = col; g.fill(p); return; } // below 0: shaded, but with no outline
  const q = g.createRadialGradient(x0 + w * .36, y0 + h * .26, 0, x0 + w * .42, y0 + h * .38, R * .82); q.addColorStop(0, tint(col, .16)); q.addColorStop(.42, col); q.addColorStop(1, tint(col, -.34)); g.fillStyle = q; g.fill(p);
  g.save(); g.clip(p); const hole = new Path2D(); hole.rect(-900, -900, 2000, 2000); hole.addPath(p); g.fillStyle = '#000';
  const inner = (dx, dy, bl, c) => { g.shadowColor = c; g.shadowBlur = bl * k; g.shadowOffsetX = dx * k; g.shadowOffsetY = dy * k; g.fill(hole, 'evenodd'); }, z = Math.min(1.5, .35 + sm / 45);
  inner(-4.5 * z, -5.5 * z, 11 * z, 'rgba(38,6,50,.55)'); inner(3 * z, 3.6 * z, 7 * z, 'rgba(255,240,200,.3)'); inner(-1 * z, -1 * z, 2.4 * z, 'rgba(255,200,170,.18)');
  g.restore(); if (lw < 0) return; g.strokeStyle = tint(col, -.72); g.globalAlpha *= .7; g.lineWidth = lw * .36; g.lineJoin = g.lineCap = 'round'; g.stroke(p); g.globalAlpha /= .7;
}
// three rounded toes with curved, shaded claws
const toes = (x, y, w, c, claw) => { const z = w / 5.2, X = i => x + w * (i + .5) / 3; for (const i of [0, 2, 1]) { const t = X(i); P(`M${t - z * .55} ${y + z * .1} Q${t - z * .5} ${y + z * 1.5} ${t} ${y + z * 1.7} Q${t + z * .5} ${y + z * 1.5} ${t + z * .55} ${y + z * .1}Z`, claw, 2); } melt(0, y - z * 1.3, 0, y - z * .05, () => { for (const i of [0, 2, 1]) E(X(i), y - z * .3, z * 1.02, z * .95, c, 2.4); }); };
const E = (x, y, rx, ry, c, lw = 3, rot = 0) => { const p = new Path2D(); p.ellipse(x, y, rx, ry, rot, 0, 7); P({ p, box: [x - rx, y - ry, x + rx, y + ry] }, c, lw); };
const F = (d, c) => { g.dirty = 1; g.fillStyle = c; g.fill(shape(d, 1.1).p); };
const D = (x, y, rx, ry, c) => { g.dirty = 1; g.fillStyle = c; g.beginPath(); g.ellipse(x, y, rx, ry ?? rx, 0, 0, 7); g.fill(); };
const L_ = (d, c, w) => {
  g.dirty = 1; const b = c === INK && w >= 3.5 && /^M(-?[\d.]+) (-?[\d.]+) L(-?[\d.]+) (-?[\d.]+)$/.exec(d);
  if (b) { // a lone heavy ink line is a brow: a tapered, arched fold, thicker toward the nose
    const [x, y, u, v] = b.slice(1).map(Number), l = Math.hypot(u - x, v - y), nx = -(v - y) / l, ny = (u - x) / l, up = ny > 0 ? -1 : 1, q = new Path2D(); q.moveTo(x, y); q.quadraticCurveTo((x + u) / 2 + nx * up * w * 1.5, (y + v) / 2 + ny * up * w * 1.5, u, v - w * .5); q.quadraticCurveTo(u + (u - x) * .06, v + w * .5, u - (u - x) * .08, v + w * .55); q.quadraticCurveTo((x + u) / 2, (y + v) / 2 + w * .1, x, y); g.fillStyle = SOFT; g.fill(q); return;
  }
 g.strokeStyle = c === INK ? SOFT : c; g.lineWidth = c === INK ? w * .85 : w; g.lineCap = g.lineJoin = 'round'; g.stroke(new Path2D(d)); };
// a round limb: nested strokes build a smooth tube
const T = (d, c, w) => { const m = g.getTransform(), k = px(); L_(d, tint(c, -.72), w + 2.4); for (let i = 0; i < 9; i++) { const t = i / 8; g.setTransform(new DOMMatrix([1, 0, 0, 1, -w * .17 * t * k, -w * .2 * t * k]).multiply(m)); L_(d, tint(c, -.42 + t * .74), w * (1 - t * .84)); } g.setTransform(m); };
const eye = (x, y, r, c = '#fff', pu = INK) => { D(x, y, r + .9, r + .9, SOFT); const q = g.createRadialGradient(x, y - r * .3, r * .2, x, y, r); q.addColorStop(0, c); q.addColorStop(1, tint(c, -.3)); D(x, y, r, r, q); D(x + r * .15, y + r * .15, r * .52, r * .64, pu); D(x - r * .28, y - r * .32, r * .27, r * .27, '#fff'); D(x + r * .35, y + r * .45, r * .13, r * .13, '#ffffffaa'); };
const glow = (x, y, r, c) => { g.dirty = 1; const v = rgb(c), a = c.length > 7 ? parseInt(c.slice(7), 16) / 255 : 1, q = g.createRadialGradient(x, y, 0, x, y, r); q.addColorStop(0, `rgba(${v},${a})`); q.addColorStop(.5, `rgba(${v},${a * .3})`); q.addColorStop(1, `rgba(${v},0)`); g.fillStyle = q; g.fillRect(x - r, y - r, r * 2, r * 2); };
const mirror = (cx, f) => { f(); const m = g.getTransform(); g.translate(cx * 2, 0); g.scale(-1, 1); f(); g.setTransform(m); };
const at = (x, y, s, f, r = 0) => { const m = g.getTransform(); g.translate(x, y); g.rotate(r); g.scale(s, s); f(); g.setTransform(m); };
// ---- blending ----
// veil() draws f on a spare canvas and lets mask() remove some of it before it lands, so forms can grow out of each other without a seam
const pads = []; let deep = 0;
const spare = () => { const { width: w, height: h } = g.canvas, c = pads[deep] ??= document.createElement('canvas').getContext('2d'); if (c.canvas.width !== w || c.canvas.height !== h) { c.canvas.width = w; c.canvas.height = h; } else { c.setTransform(1, 0, 0, 1, 0, 0); c.globalCompositeOperation = 'source-over'; c.globalAlpha = 1; c.clearRect(0, 0, w, h); } return c; };
const veil = (f, mask) => { const old = g, m = g.getTransform(), c = spare(); deep++; g = c; g.setTransform(m); try { f(); mask(); } finally { deep--; g = old; } g.dirty = 1; g.setTransform(1, 0, 0, 1, 0, 0); g.drawImage(c.canvas, 0, 0); g.setTransform(m); };
const wipe = q => { q.addColorStop(0, '#000'); q.addColorStop(.08, '#000'); q.addColorStop(.35, 'rgba(0,0,0,.85)'); q.addColorStop(.75, 'rgba(0,0,0,.18)'); q.addColorStop(1, 'rgba(0,0,0,0)'); g.globalCompositeOperation = 'destination-out'; g.fillStyle = q; g.fillRect(-500, -500, 1200, 1200); };
// gone at (x0, y0), solid from (x1, y1) on
const melt = (x0, y0, x1, y1, f) => veil(f, () => wipe(g.createLinearGradient(x0, y0, x1, y1)));
// gone within r0 of each root point, solid beyond r1
const root = (pts, f) => veil(f, () => { for (const [x, y, r0, r1] of pts) wipe(g.createRadialGradient(x, y, r0, x, y, r1)); });
const oval = (x, y, rx, ry) => { const p = new Path2D(); p.ellipse(x, y, rx, ry, 0, 0, 7); return { p, box: [x - rx, y - ry, x + rx, y + ry] }; };
// a change of colour with a feathered edge and no outline: bellies, muzzles, cheeks. The feather uses a canvas shadow, because Safari has no canvas blur filter.
const patch = (d, c, soft = 4) => {
  const { p, box: [x0, y0, x1, y1] } = typeof d === 'string' ? shape(d) : d, w = x1 - x0, h = y1 - y0, b = soft * 2, k = px(), m = g.getTransform();
  veil(() => { const q = g.createRadialGradient(x0 + w * .4, y0 + h * .28, 0, x0 + w * .42, y0 + h * .4, Math.max(w, h) * .85); q.addColorStop(0, tint(c, .16)); q.addColorStop(.42, c); q.addColorStop(1, tint(c, -.26)); g.fillStyle = q; g.fillRect(x0 - b, y0 - b, w + b * 2, h + b * 2); },
    () => { const s = spare(); s.save(); s.shadowColor = '#000'; s.shadowBlur = soft * k; s.shadowOffsetX = 5000; s.setTransform(new DOMMatrix([1, 0, 0, 1, -5000, 0]).multiply(m)); s.fill(p); s.restore(); g.globalCompositeOperation = 'destination-in'; g.setTransform(1, 0, 0, 1, 0, 0); g.drawImage(s.canvas, 0, 0); });
};
// a closed hand hanging from a wrist above it; bare = it is the same skin as the arm and melts into it
const fist = (x, y, r, c, a = 0, bare = true, thumb = 1) => at(x, y, 1, () => { const b = () => E(0, 0, r * .96, r, c, 3); bare ? melt(0, -r * 1.05, 0, -r * .15, b) : b(); L_([-.4, 0, .4].map(i => `M${i * r} ${r * .3} L${i * r * 1.08} ${r * .82}`).join(' '), tint(c, -.45), Math.max(.9, r * .1)); E(thumb * r * .62, r * .02, r * .27, r * .46, c, 1.8, -thumb * .45); }, a);
// four fingers closed around the front of a shaft that runs up and down, turned by a
const grip = (x, y, r, c, a = 0) => at(x, y, 1, () => { for (let i = 0; i < 4; i++) E(0, (i - 1.5) * r * .5, r * (i === 3 ? .66 : .76), r * .33, c, 1.9, .06); }, a);

// ---- moving parts ----
// part() marks a piece of a boss that moves by itself. A plain sprite just draws it; a rig gives it its own layer and joint.
let rig = null, inPart = false;
function part(kind, x, y, f, ph = 0) {
  if (!rig || inPart) return f();
  const m = g.getTransform(), j = m.transformPoint({ x, y }); g = rig.layer(kind, j.x, j.y, m.a * m.d - m.b * m.c < 0 ? -1 : 1, ph); g.setTransform(m); inPart = true; f(); inPart = false; g = rig.layer('', 0, 0, 1, 0); g.setTransform(m);
}
// one light over the whole creature, so its parts read as a single body
function relight(c, w) { c.save(); c.setTransform(1, 0, 0, 1, 0, 0); c.globalCompositeOperation = 'source-atop'; const q = c.createLinearGradient(w * .2, 0, w * .72, w); q.addColorStop(0, 'rgba(255,240,205,.17)'); q.addColorStop(.42, 'rgba(255,240,205,0)'); q.addColorStop(1, 'rgba(30,6,52,.36)'); c.fillStyle = q; c.fillRect(0, 0, w, w); c.restore(); }
// keep only the painted area of a layer: far less memory, and far cheaper to draw each frame
function trim(l, w) {
  const a = l.c.getImageData(0, 0, w, w).data; let x0 = w, y0 = w, x1 = 0, y1 = 0; for (let y = 0; y < w; y += 2) for (let x = 0; x < w; x += 2) if (a[(y * w + x) * 4 + 3]) { if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; }
  x0 = Math.max(0, x0 - 2); y0 = Math.max(0, y0 - 2); x1 = Math.min(w, x1 + 3); y1 = Math.min(w, y1 + 3); const el = document.createElement('canvas'); el.width = Math.max(1, x1 - x0); el.height = Math.max(1, y1 - y0); el.getContext('2d').drawImage(l.el, -x0, -y0); l.el.width = l.el.height = 0; l.el = el; l.dx = x0; l.dy = y0; l.c = null;
}
function buildRig(draw, size, box = 200) {
  const w = Math.ceil(size * 1.24), layers = [], old = g; rig = { layer(kind, x, y, s, ph) { let l = layers[layers.length - 1]; if (!l || l.c.dirty) { const el = document.createElement('canvas'); el.width = el.height = w; l = { el, c: el.getContext('2d') }; layers.push(l); } Object.assign(l, { kind, x, y, s, ph }); return l.c; } };
  g = rig.layer('', 0, 0, 1, 0); g.scale(size / box, size / box); g.translate(box * .12, box * .12); try { draw(); } finally { rig = null; g = old; }
  const use = layers.filter(l => l.c.dirty); use.forEach(l => { relight(l.c, w); trim(l, w); }); return { w, u: size / 200, layers: use };
}
const MOVE = { // kind: [turn, turn speed, lift, lift speed]
  '': [0, 0, 0, 0], head: [.028, 1.15, 1.7, 1.75], neck: [.05, 1.25, 1.2, 1.7], wing: [.085, 2.1, 1.5, 2.1], tail: [.075, 1.6, 0, 0], arm: [.05, 1.4, .8, 1.75], tent: [.075, 1.7, 0, 0],
  hair: [.035, 1.5, 0, 0], leg: [0, 0, 0, 0], weapon: [.05, 1.6, .8, 1.75], flap: [.3, 9, 4, 9], claw: [.13, 2.6, 1.5, 2.6], lid: [.02, 1.3, 5, 2.3], float: [.03, 1.2, 5, 1.6], jelly: [.03, 1.7, 0, 0]
};
// o.walk (0 to 1) blends in a stride, o.swing (0 to 1) carries a weapon through its blow, o.tilt turns it and o.up raises it
function drawRig(X, r, t, amp = 1, o = {}) {
  const walk = o.walk || 0, sw = o.swing || 0, step = t * 21;
  for (const l of r.layers) {
    X.save();
    if (l.kind === 'spin') { X.translate(l.x, l.y); X.rotate(t * .7 * amp); X.translate(-l.x, -l.y); }
    else if (l.kind) {
      const [a, b, u, v] = MOVE[l.kind], side = l.x > r.w / 2 ? 1 : -1; let turn = l.s * Math.sin(t * b + l.ph) * a * amp, lift = Math.sin(t * v + l.ph) * u * r.u * amp;
      if (l.kind === 'leg') { const q = Math.sin(step + (side > 0 ? Math.PI : 0)); lift = -Math.max(0, q) * 13 * r.u * walk; turn = q * .2 * walk; }
      if (l.kind === 'arm' || l.kind === 'weapon') turn += Math.sin(step + (side > 0 ? 0 : Math.PI)) * .16 * walk;
      if (l.kind === 'weapon') { turn += side * (o.tilt || 0); lift -= (o.up || 0) * 18 * r.u; }
      if (l.kind === 'weapon') turn += side * (.95 * sw * sw - .7 * Math.sin(sw * Math.PI));
      if (l.kind === 'hair' || l.kind === 'tail') turn += Math.sin(step * .5) * .07 * walk;
      let ax = 0, ay = 0, as = 0; // o.act pushes a kind of part on purpose: r turn, x and y shift, s swell, w whip, b snap; a kind can end in L or R for one side
      if (o.act) for (const q of [o.act[l.kind], o.act[l.kind + (side > 0 ? 'R' : 'L')]]) if (q) { const p = r.w / 248; turn += (q.r || 0) * side + (q.w || 0) * Math.sin(t * 22 + l.ph * 3); ax += (q.x || 0) * side * p; ay += ((q.y || 0) + (q.b || 0) * Math.max(0, Math.sin(t * 20 + l.ph * 3))) * p; as += q.s || 0; }
      X.translate(l.x + ax, l.y + lift + ay); X.rotate(turn); if (as) X.scale(1 + as, 1 + as); if (l.kind === 'jelly') { const q = Math.sin(t * 3.2 + l.ph) * .055 * amp; X.scale(1 - q, 1 + q); } X.translate(-l.x, -l.y);
    }
    X.drawImage(l.el, l.dx, l.dy); X.restore();
  }
}

const HEROES = {
  mage(w = 0, a = 0) {
    const m = TIER[a], o = TIER[w];
    part('hair', 50, 38, () => { P('M31 36 Q17 62 25 86 Q36 92 50 86 Q66 92 76 85 Q83 60 69 36Z', '#d8572a'); });
    P('M39 54 L61 54 Q72 74 79 92 Q50 100 21 92 Q28 74 39 54Z', '#2f6fb8');
    P('M45 56 L55 56 L60 96 L40 96Z', a ? m : '#f0e2c0', 2);
    P('M36 67 L64 67 L65 73 L35 73Z', '#6e3a22', 2); D(50, 70, 4, 4, m);
    part('arm', 38, 59, () => { E(25.5, 80.5, 4.6, 5, '#f7c9a4', 2); E(29.4, 79.5, 1.9, 3.2, '#f7c9a4', 1.6, -.5); melt(44, 0, 35, 0, () => P('M47 55 L39 55 Q26 61 20 76 Q26 81 34 81 Q38 72 47 68Z', '#2f6fb8')); });
    part('weapon', 64, 61, () => { E(77.5, 70, 4.4, 5.2, '#f7c9a4', 2); melt(56, 0, 65, 0, () => P('M53 55 L61 55 Q72 58 77 64 Q76 72 70 77 Q63 70 53 68Z', '#2f6fb8')); T('M80 95 L80 30', '#8a5a35', 4); glow(80, 20, 22, w ? o + 'aa' : '#ffd9a066');
    P('M70 30 Q66 14 80 12 Q94 14 90 30 Q86 22 80 34 Q74 22 70 30Z', w ? o : '#8a5a35', 2.5); E(80, 20, 6 + w, 6 + w, w ? '#fff' : '#7fe0d0', 2.5);
    for (const y of [66.8, 70, 73.2]) E(80.4, y, 3.7, 2, '#f7c9a4', 1.6, .08); });
    if (a) mirror(50, () => P('M36 52 Q26 52 26 62 Q35 64 42 58Z', m, 2.5));
    part('head', 50, 56, () => { E(50, 42, 17, 16, '#fbd3b0');
    mirror(50, () => { D(43, 44, 3.6, 5, INK); D(42.2, 42.4, 1.4, 1.8, '#fff'); L_('M39 40 Q38 38 36.5 38', INK, 1.8); D(38, 50, 3, 2, '#f08a7a88'); });
    L_('M47 52 Q50 54.5 53 52', '#a03a3a', 2);
    P('M31 42 Q30 27 50 26 Q70 27 69 42 Q62 38 58 31 Q48 40 31 42Z', '#ee6c33', 2.5); mirror(50, () => P('M32 38 Q26 52 31 66 Q36 58 35 44Z', '#ee6c33', 2.5));
    P('M20 32 Q50 20 80 31 Q72 39 50 36 Q28 40 20 32Z', '#254f8c'); P('M32 30 Q38 8 66 1 Q60 9 68 29 Q50 25 32 30Z', '#2f6fb8'); P('M33 25 Q50 20 66.5 24 L68 30 Q50 25 32 31Z', a ? m : '#f0c453', 2); });
  },
  rogue(w = 0, a = 0) {
    const m = TIER[a], o = TIER[w], c = '#33394f';
    part('tail', 64, 57, () => { P('M62 52 Q84 48 96 60 Q88 60 90 68 Q80 60 62 62Z', '#d62f3c'); });
    const blade = () => { P('M17 74 L5 44 Q14 46 22 70Z', w ? o : '#aab3bf', 2.5); P('M12 74 L25 68 L27 72 L14 78Z', '#6e3a22', 2); };
    mirror(50, () => part('weapon', 38, 58, blade));
    mirror(50, () => part('leg', 43, 74, () => { P('M38 72 L49 72 L48 92 L34 92 Q35 84 38 72Z', '#262b3e'); P('M34 86 L48 86 L48 94 L31 94Z', a ? m : '#5b4636', 2.5); }));
    P('M36 52 L64 52 L66 78 Q50 84 34 78Z', c); L_('M38 56 L63 74 M62 56 L37 74', a ? m : '#8a6a4c', 4);
    P('M34 71 L66 71 L66 77 L34 77Z', '#d62f3c', 2);
    mirror(50, () => part('weapon', 38, 58, () => { melt(45, 0, 36, 0, () => P('M47 53 L38 53 Q24 56 17 70 L26 77 Q33 67 47 65Z', c)); fist(21, 74, 5.6, '#6e4a34', .62, false, -1); if (a) P('M38 50 Q25 49 24 62 Q33 63 41 58Z', m, 2.5); }));
    P('M34 52 Q50 62 66 52 L68 58 Q50 68 32 58Z', '#d62f3c', 2.5);
    part('head', 50, 56, () => { P('M50 12 Q74 14 71 42 Q68 58 50 59 Q32 58 29 42 Q26 14 50 12Z', c);
    P('M33 36 Q50 30 67 36 L66 47 Q50 51 34 47Z', '#d99b6c', 2);
    mirror(50, () => { F('M38 40 Q43 37 48 42 Q43 47 38 44Z', '#fff'); D(44, 42.4, 2.2, 2.8, INK); L_('M36 36 L47 39', INK, 2.6); });
    P('M29 28 Q50 20 71 28 L70 35 Q50 27 30 35Z', '#d62f3c', 2.5); P('M42 23 Q50 20 58 23 L57 32 Q50 30 43 32Z', a ? m : '#cfd8e2', 2); });
  },
  orc(w = 0, a = 0) {
    const m = TIER[a], o = TIER[w], s = '#7fae45';
    mirror(50, () => part('leg', 42, 76, () => { P('M34 74 L49 74 L48 90 L32 90Z', s); P('M29 84 L49 84 L49 95 L26 95Z', a ? m : '#6e4a34', 2.5); }));
    P('M24 50 Q50 38 76 50 Q74 72 66 80 L34 80 Q26 72 24 50Z', s); L_('M38 62 Q44 67 50 62 Q56 67 62 62 M50 64 L50 73', '#4f7628', 2.5);
    L_('M28 52 L66 78', '#6e3a22', 6); if (a) P('M30 50 L70 50 L66 68 Q50 76 34 68Z', m);
    P('M30 74 L70 74 L73 86 L66 82 L60 90 L54 83 L47 91 L41 83 L34 89 L27 86Z', '#8c5a34'); D(50, 77, 5, 4.5, '#efe3c8');
    part('arm', 28, 55, () => { melt(38, 0, 27, 0, () => P('M40 49 L26 49 Q12 54 11 70 Q12 80 22 80 Q28 68 40 63Z', s)); fist(17.5, 79, 7, s, .12, true, 1); });
    part('weapon', 74, 55, () => { melt(62, 0, 73, 0, () => P('M60 49 L74 49 Q89 53 89 68 Q87 77 78 76 Q72 68 60 63Z', s)); melt(0, 63, 0, 71, () => E(82, 72, 6.6, 7, s)); T('M86 96 L78 22', '#7a4a2a', 5); P('M76 14 Q92 2 99 22 Q98 38 84 42 Q88 28 76 26Z', w ? o : '#9aa3ab'); P('M76 16 Q62 8 58 24 Q60 38 72 40 Q70 28 78 26Z', w ? o : '#9aa3ab'); grip(83.6, 73, 6.8, s, -.11); });
    mirror(50, () => { P('M36 45 Q18 40 14 58 Q24 64 38 56Z', a ? m : '#8c5a34', 2.5); P('M22 44 L15 34 L28 42Z', '#efe3c8', 2); });
    part('head', 50, 52, () => { P('M44 14 Q48 0 60 3 Q56 8 60 16Z', '#2a1a18');
    mirror(50, () => P('M32 32 L17 25 L31 42Z', s, 2.5));
    P('M50 12 Q70 13 69 34 Q72 50 62 54 Q50 58 38 54 Q28 50 31 34 Q30 13 50 12Z', s);
    L_('M34 31 L46 35 M66 31 L54 35', INK, 4); mirror(50, () => { D(42, 38, 3.4, 3, '#ffe9a8'); D(42.8, 38.4, 1.6, 2, '#a01818'); });
    L_('M41 48 Q50 45 59 48', INK, 2.5); mirror(50, () => P('M40 49 L42 39.5 L46 48Z', '#fff6dc', 2)); L_('M60 18 L57 27', '#c5352b', 3); L_('M65 21 L61 29', '#c5352b', 3); });
  }
};

const MONSTERS = {
  slime(c = '#46c46b') { part('jelly', 50, 92, () => { g.globalAlpha = .94; P('M15 88 Q6 84 12 66 Q21 39 50 38 Q79 39 88 66 Q94 84 85 88 Q50 97 15 88Z', c); g.globalAlpha = 1; D(62, 78, 7, 5, '#ffffff33'); D(28, 80, 5, 4, '#ffffff33'); g.globalAlpha = .7; patch(oval(33, 52, 8, 4.5), '#ffffff', 2); g.globalAlpha = 1; eye(38, 66, 7); eye(62, 66, 7); P('M42 78 Q50 88 58 78Z', '#5a1030', 2); }); },
  bat(c = '#6d4a8c') { mirror(50, () => part('flap', 42, 57, () => P('M42 48 Q28 24 4 30 Q12 42 8 60 Q18 52 24 62 Q32 54 42 66Z', c))); mirror(50, () => P('M35 46 Q32 28 33 15 Q42 22 50 36Z', c)); E(50, 52, 17, 20, c); mirror(50, () => { eye(43, 47, 5, '#ffe14d'); F('M43 61 L46 69 L49 61Z', '#fff'); }); L_('M41 60 Q50 63 59 60', INK, 2.2); },
  skeleton() {
    const b = '#efe6d0'; mirror(50, () => part('leg', 45, 74, () => T('M45 74 L41 92 L36 93', b, 4))); part('arm', 40, 57, () => T('M40 56 Q30 60 30 72', b, 4)); T('M50 52 L50 76', b, 5);
    part('arm', 60, 57, () => { T('M60 56 Q70 59 73 70', b, 4); at(74, 71, 1, () => { P('M-3.4 -8 L3.4 -8 L3 -36 L0 -43 L-3 -36Z', '#b4bec8', 2.5); L_('M0 -10 L0 -34', '#7d8894', 1); T('M0 7 L0 -6', '#6e3a22', 3); T('M-6 -8 L6 -8', '#b98a3a', 2.4); grip(0, 0, 4, b); }, .26); });
    for (const y of [56, 63, 70]) T(`M39 ${y} Q50 ${y + 5} 61 ${y}`, b, 3); part('arm', 40, 57, () => { E(12 + 14, 72, 13, 14, '#8a4a34'); D(26, 72, 4, 4, '#cfd8e2'); });
    part('head', 50, 52, () => { P('M50 10 Q74 11 72 34 Q71 42 63 43 L62 51 L38 51 L37 43 Q29 42 28 34 Q26 11 50 10Z', b); mirror(50, () => { D(41, 31, 7, 8, INK); D(41, 32, 2.6, 2.6, '#ff5a3c'); }); F('M50 37 L46.5 43 L53.5 43Z', INK); L_('M44 45 L44 51 M50 46 L50 51 M56 45 L56 51', INK, 2); });
  },
  goblin(c = '#8fae3a') {
    mirror(50, () => part('leg', 43, 78, () => P('M40 76 L49 76 L48 93 L35 93Z', c, 2.5)));
    part('arm', 36, 62, () => { T('M38 62 Q25 67 24 78', c, 7); fist(23.5, 80, 5, c); });
    part('arm', 66, 63, () => { T('M62 62 Q75 67 77 77', c, 7); at(78, 79, 1, () => { P('M-3 -7 L3 -7 Q5 -20 1 -33 Q-4 -20 -3 -7Z', '#b8c0c8', 2.5); T('M-5 -7 L5 -7', '#6e3a22', 2.4); T('M0 6 L0 -5', '#6e3a22', 3); grip(0, 0, 4.6, c); }, .42); });
    P('M34 58 L66 58 L70 84 Q50 90 30 84Z', '#8a4a2a'); P('M32.4 71 Q50 75 67.6 71 L68.2 76 Q50 80 31.8 76Z', '#e0b04a', 2);
    part('head', 50, 58, () => { mirror(50, () => P('M32 38 L4 26 Q12 46 34 50Z', c)); P('M50 16 Q72 18 70 42 Q66 60 50 60 Q34 60 30 42 Q28 18 50 16Z', c); eye(41, 38, 6, '#ffe14d'); eye(59, 38, 6, '#ffe14d'); L_('M33 28 L46 33 M67 28 L54 33', INK, 3); melt(0, 40, 0, 48, () => P('M46 41 L50 52 L54 41Z', c, 2)); L_('M38 53 Q50 58 62 53', INK, 2.5); F('M42 54 L44 49 L47 55Z M54 55 L57 49 L59 54Z', '#fff'); });
  },
  spider(c = '#4a3550') { mirror(50, () => { for (const [a, b] of [[24, 20], [6, 44], [4, 72], [18, 94]]) part('claw', 42, 62, () => T(`M42 62 Q${a + 6} ${b - 24} ${a} ${b + 2}`, c, 4.5), b * .06); }); E(50, 48, 25, 22, c); P('M50 32 L58 44 L50 54 L42 44Z', '#e0403a', 2); part('head', 50, 62, () => { melt(0, 55, 0, 70, () => E(50, 70, 17, 14, c)); eye(43, 68, 5, '#ff6a4a'); eye(57, 68, 5, '#ff6a4a'); D(36, 62, 2.4, 2.4, '#ff6a4a'); D(64, 62, 2.4, 2.4, '#ff6a4a'); mirror(50, () => P('M44 80 L43 90 L49 82Z', '#fff', 2)); }); },
  ghost(c = '#cfeaf0') { glow(50, 52, 50, c + '55'); g.globalAlpha = .92; P('M50 12 Q80 14 78 50 Q80 74 86 90 Q74 84 68 92 Q60 84 50 94 Q40 84 32 92 Q26 84 14 90 Q20 74 22 50 Q20 14 50 12Z', c); g.globalAlpha = 1; mirror(50, () => { D(40, 42, 6, 9, INK); D(39, 40, 2, 3, '#7ff'); }); D(50, 62, 7, 10, INK); mirror(50, () => part('claw', 26, 60, () => melt(37, 0, 25, 0, () => P('M40 54 L24 55 Q8 54 7 66 Q17 71 28 67 L40 66Z', c, 2.5)))); },
  gazer(c = '#c2455c') { for (const [x, y] of [[20, 22], [38, 10], [62, 10], [80, 22]]) part('claw', 50, 46, () => { T(`M50 50 Q${x} ${y + 22} ${x} ${y}`, c, 5); eye(x, y, 6, '#ffe9a8'); }, x * .07); E(50, 56, 33, 31, c); eye(50, 48, 17, '#fff', '#1e7f78'); D(50, 50, 5, 7, INK); P('M29 69 Q50 82 71 69 Q65 84.5 50 84.5 Q35 84.5 29 69Z', '#3a0a1a', 2.5); F('M34 71.5 L38 79 L42 74.5Z M46 75.5 L50 82 L54 75.5Z M58 74.5 L62 79 L66 71.5Z', '#fff'); },
  imp(c = '#e0472e') { mirror(50, () => part('flap', 38, 64, () => P('M38 58 Q18 34 6 42 Q12 52 10 66 Q20 60 26 70 Q32 64 40 70Z', '#8f1f2e'))); part('tail', 58, 84, () => { T('M58 84 Q84 92 84 70', c, 4); P('M78 72 L84 58 L91 72Z', c, 2.5); }); mirror(50, () => part('leg', 44, 78, () => P('M40 76 L49 76 L48 93 L36 93Z', c, 2.5))); E(50, 70, 16, 17, c); part('head', 50, 56, () => { mirror(50, () => P('M34 28 Q20 20 24 4 Q32 14 44 20Z', '#f3e3bf', 2.5)); E(50, 38, 21, 20, c); eye(42, 37, 6, '#ffe14d'); eye(58, 37, 6, '#ffe14d'); L_('M34 27 L46 32 M66 27 L54 32', INK, 3); P('M38 47 Q50 60 62 47 Q50 52 38 47Z', '#fff', 2); }); },
  golem(c = '#8d8a80') { mirror(50, () => { part('leg', 41, 76, () => P('M34 74 L48 74 L48 94 L28 94Z', c)); part('arm', 27, 48, () => { P('M28 42 L10 48 L6 78 L20 86 L30 64Z', c); patch(oval(17, 52, 5, 2.6), '#6f9a45', 1.6); }); }); P('M28 38 L72 38 L78 62 L66 80 L34 80 L22 62Z', c); part('head', 50, 42, () => { P('M36 14 L64 12 L70 32 L60 44 L40 44 L31 32Z', c); mirror(50, () => { D(43, 29, 4.5, 3, '#7dffe0'); }); }); glow(50, 60, 18, '#7dffe0aa'); P('M50 50 L58 60 L50 70 L42 60Z', '#7dffe0', 2); L_('M30 48 L37 53 L35 60 M68 72 L62 66', INK, 2); patch(oval(69, 46, 5.5, 2.8), '#6f9a45', 1.6); patch(oval(40, 76, 6, 2.4), '#6f9a45', 1.6); },
  mimic() {
    P('M12 58 L88 58 L84 92 L16 92Z', '#8a5230'); F('M14 40 L86 40 L86 66 L14 66Z', '#3a0a1a'); for (let i = 0; i < 7; i++) F(`M${15 + i * 10} 68 L${20 + i * 10} 58 L${25 + i * 10} 68Z`, '#fff6dc'); mirror(50, () => P('M20 69 L26.5 69 L28.5 90.5 L22 90.5Z', '#e0b04a', 1.8)); part('claw', 52, 60, () => P('M44 60 Q52 56 60 60 Q64 82 54 86 Q46 82 44 60Z', '#e0506a', 2.5));
    part('lid', 50, 50, () => { P('M10 44 Q12 16 50 15 Q88 16 90 44 L88 50 L12 50Z', '#a5653a'); for (let i = 0; i < 7; i++) F(`M${15 + i * 10} 48 L${20 + i * 10} 58 L${25 + i * 10} 48Z`, '#fff6dc'); mirror(50, () => P('M21 25 L27.5 21 L26 48.5 L19 48.5Z', '#e0b04a', 1.8)); eye(36, 33, 7, '#ffe14d'); eye(64, 33, 7, '#ffe14d'); });
  }
};

const BOSSES = {
  minotaur() {
    const c = '#8a4b2c'; 
    mirror(100, () => { P('M66 134 L98 134 L94 174 L64 176Z', c, 4); P('M58 170 L96 170 L98 192 L52 192Z', '#2a1a18', 4); });
    P('M40 86 Q100 60 160 86 Q158 128 136 148 L64 148 Q42 128 40 86Z', '#a4603a', 4); L_('M72 106 Q86 118 100 106 Q114 118 128 106 M100 110 L100 134', '#6a3420', 4);
    P('M58 138 L142 138 L148 164 L128 156 L112 172 L98 158 L82 172 L70 156 L52 164Z', '#b3262e', 4); E(100, 144, 12, 9, '#ffcf4a', 3);
    part('arm', 50, 92, () => { melt(74, 0, 50, 0, () => P('M78 80 L46 83 Q14 96 13 130 Q16 150 36 148 Q46 126 78 116Z', '#97552f', 4)); fist(25, 148, 14, '#8a4b2c', .1); }); melt(126, 0, 150, 0, () => P('M122 80 L154 83 Q182 95 176 124 Q168 138 152 132 Q144 118 122 116Z', '#97552f', 4)); melt(0, 104, 0, 120, () => E(161, 122, 13, 14, c, 4)); T('M168 192 L150 40', '#5a3a26', 7); P('M148 22 Q186 0 196 42 Q192 72 164 80 Q174 56 150 50Z', '#c3ccd6', 4); P('M146 24 Q116 14 112 48 Q116 72 138 76 Q134 56 152 50Z', '#c3ccd6', 4); grip(160.5, 124, 14, c, -.118);
    part('head', 100, 92, () => { mirror(100, () => { P('M72 48 Q36 52 26 14 Q50 34 82 28Z', '#f3e3bf', 4); P('M68 52 L46 60 L70 68Z', c, 3); });
    P('M100 22 Q136 24 132 60 Q128 80 122 92 Q100 108 78 92 Q72 80 68 60 Q64 24 100 22Z', c, 4); patch('M78 78 Q100 66 122 78 Q126 98 100 102 Q74 98 78 78Z', '#d9a27a', 3);
    mirror(100, () => { D(90, 84, 4, 5, INK); D(84, 56, 8, 6, INK); D(85, 57, 5, 4, '#ff4a2a'); L_('M72 46 L92 54', INK, 5); }); g.strokeStyle = '#ffcf4a'; g.lineWidth = 4; g.beginPath(); g.arc(100, 95, 9, .2, 2.95); g.stroke(); P('M84 28 Q100 10 116 28 Q100 40 84 28Z', '#3a1c14', 3); });
  },
  medusa() {
    const s = '#9cc78a', t = '#2f8f6b'; T('M60 176 Q22 182 26 148', t, 15); T('M38 170 Q38 152 104 152 Q170 152 170 170 Q170 186 104 186 Q38 186 38 170 L38 171', t, 25); T('M62 146 Q62 132 100 132 Q140 132 140 146 Q140 161 100 161 Q62 161 62 146 L62 147', t, 25); L_('M56 190 l5 -9 M80 193 l5 -9 M106 194 l5 -9 M132 192 l5 -9 M152 187 l6 -8 M82 166 l5 -9 M112 167 l5 -9', '#1c5f4c', 4);
    mirror(100, () => { P('M90 78 L76 79 Q50 90 37 121 Q42 130 50 130 Q62 112 90 104Z', s, 4); fist(42, 129, 9, s, .35); L_('M50 104 L64 112', '#ffcf4a', 6); }); P('M74 78 L126 78 Q120 104 128 134 Q100 148 72 134 Q80 104 74 78Z', '#c9a13b', 4);
    for (const [a, b, c, d] of [[56, 44, 40, 20], [66, 20, 60, 2], [88, 10, 92, -4 + 10], [60, 74, 26, 62], [58, 60, 22, 40]]) mirror(100, () => part('tent', 90, 50, () => { T(`M88 46 Q${a} ${b} ${c} ${d + 6}`, '#4faa5e', 9); E(c, d + 6, 8, 7, '#4faa5e', 3); D(c - 2, d + 4, 2.4, 2.4, '#ffe14d'); L_(`M${c - 6} ${d + 9} l-6 3`, '#e0403a', 2); }, a));
    part('head', 100, 82, () => { P('M100 28 Q128 30 126 58 Q122 80 100 86 Q78 80 74 58 Q72 30 100 28Z', s, 4); mirror(100, () => { glow(88, 56, 16, '#ffe14dcc'); F('M78 56 Q88 46 97 58 Q88 64 78 56Z', '#fff6a8'); D(88, 56, 2, 5, INK); L_('M76 48 L95 52', INK, 3.5); }); L_('M88 73 Q100 78 112 73', '#7a1a2a', 4); F('M92 74 L94 81 L96 75Z M104 75 L106 81 L108 74Z', '#fff'); P('M78 40 Q100 26 122 40 L120 47 Q100 35 80 47Z', '#ffcf4a', 3); });
  },
  kraken() {
    const c = '#c04a6a'; const ten = (d, w) => { T(d, c, w); }; mirror(100, () => part('tent', 84, 138, () => { ten('M76 130 Q10 150 14 96 Q18 66 38 76', 17); ten('M84 140 Q40 196 14 170 Q4 154 20 148', 16); ten('M90 150 Q70 198 50 188', 15); ten('M70 116 Q36 96 44 46 Q50 26 64 40', 14); for (const [x, y] of [[16, 104], [22, 124], [38, 136], [44, 60], [47, 82], [30, 176], [50, 170]]) { D(x, y, 4, 4, '#ffd3c4'); } }));
    part('head', 100, 150, () => { P('M100 4 Q150 20 152 84 Q154 128 130 150 Q100 164 70 150 Q46 128 48 84 Q50 20 100 4Z', c, 4); for (const [x, y, r] of [[84, 34, 7], [116, 28, 5], [104, 54, 6], [128, 58, 7], [70, 64, 5]]) D(x, y, r, r * .8, '#8c2c4e'); mirror(100, () => { eye(76, 98, 15, '#ffe14d'); D(77, 99, 3.5, 12, INK); L_('M58 78 L92 90', INK, 6); }); P('M84 126 Q100 116 116 126 L100 148Z', '#2a1a28', 3.5); });
  },
  cerberus() {
    const c = '#4b3a4a', dark = '#2f2231'; part('tail', 150, 140, () => { T('M150 140 Q190 130 184 84', c, 12); P('M176 92 Q174 66 188 62 Q198 80 190 98Z', '#ff7a2a', 3); });
    P('M44 104 Q100 76 156 104 Q170 140 154 170 L46 170 Q30 140 44 104Z', c, 4); mirror(100, () => { melt(0, 120, 0, 162, () => P('M42 126 Q30 140 34 162 Q40 176 36 190 L74 190 Q72 174 76 160 Q82 140 74 126 Q58 114 42 126Z', c, 4)); toes(34, 187, 42, c, '#f6efe0'); });
    patch('M78 124 Q100 116 122 124 L117 168 Q100 172 83 168Z', '#6d5264', 5);
    const head = (x, y, s, r) => {
      g.save(); g.translate(x, y); g.rotate(r); g.scale(s, s); P('M-24 26 L24 26 L28 44 L-28 44Z', '#a8232e', 4); for (const q of [-20, 0, 20]) F(`M${q - 6} 42 L${q} 56 L${q + 6} 42Z`, '#e6e0d0');
      mirror(0, () => P('M-26 -8 L-32 -46 L-6 -22Z', dark, 4)); P('M0 -30 Q34 -28 30 4 Q26 34 0 38 Q-26 34 -30 4 Q-34 -28 0 -30Z', c, 4); patch('M-18 2 Q0 -10 18 2 Q26 26 14 34 Q0 38 -14 34 Q-26 26 -18 2Z', '#6d5264', 3); E(0, 4, 8, 6, INK, 0); P('M-16 18 Q0 26 16 18 Q14 40 0 41 Q-14 40 -16 18Z', '#7a1020', 3); F('M-13 20 L-10 31 L-6 22Z M13 20 L10 31 L6 22Z', '#fff'); mirror(0, () => { glow(-15, -9, 13, '#ff7a2acc'); F('M-24 -12 Q-14 -16 -8 -5 Q-18 -2 -24 -12Z', '#ffd24d'); D(-15, -9, 2.4, 3.4, INK); }); g.restore();
    }; part('neck', 62, 118, () => head(42, 76, .92, -.22), 1); part('neck', 138, 118, () => head(158, 76, .92, .22), 2.6); part('head', 100, 100, () => head(100, 58, 1.12, 0));
  },
  phoenix() {
    const O = '#ff7a24', Y = '#ffc93c', RD = '#d8322c'; glow(100, 100, 110, '#ffb03c66'); part('tail', 100, 140, () => { T('M100 140 Q80 176 58 192', RD, 9); T('M100 140 Q104 176 100 196', O, 9); T('M100 140 Q122 176 142 192', RD, 9); for (const [x, y, a] of [[62, 184, .7], [100, 184, 0], [138, 184, -.7]]) at(x, y, 1, () => { P('M0 -18 Q15 -2 0 20 Q-15 -2 0 -18Z', Y, 3); patch('M0 -6 Q7 2 0 12 Q-7 2 0 -6Z', RD, 1.5); }, a); });
    mirror(100, () => part('wing', 88, 104, () => { P('M84 80 Q50 30 4 14 Q10 34 6 46 Q14 54 10 72 Q22 76 20 94 Q32 96 34 112 Q46 110 52 124 Q66 122 88 128Z', RD, 4); P('M86 84 Q58 48 26 38 Q32 52 30 62 Q38 68 38 82 Q48 84 50 98 Q64 100 88 116Z', O, 3.5); P('M88 88 Q70 66 50 60 Q56 74 58 84 Q70 90 88 106Z', Y, 3); }));
    P('M100 58 Q130 80 124 122 Q116 148 100 154 Q84 148 76 122 Q70 80 100 58Z', O, 4); for (let i = 0; i < 3; i++) L_(`M${88 - i} ${100 + i * 14} Q100 ${108 + i * 14} ${112 + i} ${100 + i * 14}`, Y, 4); mirror(100, () => T('M90 150 L86 164 M86 164 L78 168 M86 164 L90 170', '#ffd98a', 3));
    part('head', 100, 64, () => { P('M84 34 Q72 12 82 -2 Q88 12 94 14 Q94 0 104 -8 Q104 8 110 14 Q120 6 126 6 Q118 20 118 36Z', RD, 3.5); E(100, 46, 22, 21, O, 4); mirror(100, () => { eye(91, 42, 6, '#fff6a8'); L_('M80 32 L96 38', INK, 3.5); }); P('M90 50 Q100 44 110 50 L100 72Z', '#4a2a22', 3); });
  },
  hydra() {
    const c = '#4f9a4a', k = '#d8c45a'; part('tail', 142, 160, () => { T('M140 160 Q196 170 188 118', c, 14); }); P('M50 130 Q100 96 150 130 Q168 160 156 186 L44 186 Q32 160 50 130Z', c, 4); patch('M78 138 Q100 124 122 138 L119 180 L81 180Z', k, 5); L_('M84 158 Q100 163 116 158 M84 171 Q100 176 116 171', '#9a8432', 3); mirror(100, () => { melt(0, 146, 0, 176, () => P('M46 148 Q28 168 27 191 L67 191 Q72 168 68 150Z', c, 4)); toes(26, 187, 42, c, '#f3e3bf'); });
    const head = (x, y, s, r, d) => part('neck', 100, 140, () => { const [bx, by] = d.slice(1).split(' ').map(parseFloat); root([[bx, by, 9, 30]], () => T(d, c, 17)); g.save(); g.translate(x, y); g.rotate(r); g.scale(s, s); mirror(0, () => P('M-14 -10 L-28 -26 L-20 2Z', '#d8572a', 3)); P('M0 -20 Q22 -20 20 2 Q18 26 0 28 Q-18 26 -20 2 Q-22 -20 0 -20Z', c, 4); P('M-13 10 Q0 17 13 10 Q12 26 0 27 Q-12 26 -13 10Z', '#7a1020', 3); F('M-10 12 L-7 20 L-4 14Z M10 12 L7 20 L4 14Z', '#fff'); mirror(0, () => { D(-9, -4, 6, 4.5, INK); D(-9, -4, 4.4, 3.2, '#ffe14d'); D(-9, -4, 1.4, 3, INK); L_('M-17 -11 L-4 -7', INK, 3); }); D(-3, 5, 1.6, 1.6, INK); D(3, 5, 1.6, 1.6, INK); g.restore(); }, x * .05);
    head(22, 84, .95, -.3, 'M74 140 Q24 142 24 92'); head(178, 84, .95, .3, 'M126 140 Q176 142 176 92'); head(56, 40, 1, -.15, 'M86 134 Q50 100 56 50'); head(144, 40, 1, .15, 'M114 134 Q150 100 144 50'); head(100, 26, 1.2, 0, 'M100 134 Q96 90 100 40');
  },
  anubis() {
    const c = '#2c2a3c', G = '#f0b93a', B = '#1f7f9c'; 
    mirror(100, () => { P('M72 140 L96 140 L94 190 L66 190Z', c, 4); P('M66 176 L95 176 L95 184 L65 184Z', G, 3); }); P('M64 128 L136 128 L146 170 L100 178 L54 170Z', '#f3e6cf', 4); P('M88 128 L112 128 L116 178 L84 178Z', B, 3.5); L_('M88 142 L112 142 M87 156 L113 156', G, 4);
    P('M56 76 Q100 62 144 76 Q138 112 130 132 L70 132 Q62 112 56 76Z', c, 4); melt(128, 0, 146, 0, () => P('M126 76 L146 78 Q170 84 177 108 Q174 118 163 118 Q150 106 126 102Z', c, 4)); melt(0, 101, 0, 112, () => E(166, 113, 9.5, 10, c, 4)); L_('M155 105 L165 95', G, 7);
    T('M168 194 L168 34', G, 6); P('M152 34 Q154 12 168 14 Q184 12 186 34 L176 28 L168 40 L160 28Z', G, 3.5); glow(168, 24, 24, '#7dffe088'); E(168, 24, 6, 6, '#7dffe0', 3); grip(168, 114, 10, '#3a3850');
    part('arm', 58, 84, () => { melt(74, 0, 56, 0, () => P('M76 76 L56 78 Q34 92 33 124 Q38 131 47 129 Q53 110 76 102Z', c, 4)); fist(40, 132, 10, c, .1); L_('M36 113 L50 117', G, 7); });
    P('M62 124 L138 124 L137 134 L63 134Z', G, 3.5); P('M52 76 Q100 60 148 76 Q136 102 100 106 Q64 102 52 76Z', B, 4); P('M66 78 Q100 68 134 78 Q124 92 100 94 Q76 92 66 78Z', G, 3);
    part('head', 100, 78, () => { mirror(100, () => { P('M82 30 L70 -6 Q92 4 98 30Z', c, 4); P('M78 26 Q58 40 62 84 L80 80 Q74 54 84 40Z', B, 3.5); L_('M66 48 L76 48 M64 60 L75 60 M64 72 L76 72', G, 4); }); P('M100 18 Q122 20 120 44 Q116 58 112 76 Q100 86 88 76 Q84 58 80 44 Q78 20 100 18Z', c, 4); E(100, 74, 8, 5, INK, 0); mirror(100, () => { F('M83 42 Q91 35 97 45 Q90 49 83 42Z', '#7dffe0'); D(90, 43, 2, 3, INK); L_('M81 44 L74 50 M82 36 L95 38', G, 3); }); L_('M92 62 Q100 66 108 62', G, 2.5); });
  },
  jormungandr() {
    const c = '#3f7fa8', k = '#bfe0dc'; coil(c, k);
    part('head', 100, 92, () => { mirror(100, () => { P('M76 34 Q48 26 40 -6 Q62 10 90 16Z', '#e9dcc0', 4); P('M68 50 L36 54 L66 72Z', '#24506e', 3.5); P('M70 66 L46 84 L76 84Z', '#24506e', 3.5); }); P('M100 6 Q138 8 136 46 Q134 72 122 92 Q100 108 78 92 Q66 72 64 46 Q62 8 100 6Z', c, 4); P('M78 72 Q100 84 122 72 Q124 104 100 108 Q76 104 78 72Z', '#6a1226', 3.5); F('M82 76 L87 95 L93 80Z M118 76 L113 95 L107 80Z M94 104 L97 96 L100 105Z M100 105 L103 96 L106 104Z', '#fff'); T('M100 98 L100 114 M100 114 L92 124 M100 114 L108 124', '#e0405a', 3); mirror(100, () => { glow(82, 44, 18, '#7dffe0aa'); F('M68 40 Q82 32 94 50 Q80 54 68 40Z', '#d8fff0'); D(82, 44, 2.4, 6, INK); L_('M64 32 L94 42', INK, 5); }); D(92, 64, 3, 3, INK); D(108, 64, 3, 3, INK); P('M92 12 L100 -10 L108 12 L100 26Z', '#24506e', 3); });
  },
  dragon(c = '#c22f2a', k = '#ffc46b', w = '#7a1420', e = '#ffe14d', fire = '#ff7a24') {
    part('tail', 142, 164, () => { T('M140 164 Q198 176 188 124', c, 14); P('M178 130 L188 102 L200 128Z', w, 3.5); });
    mirror(100, () => part('wing', 74, 112, () => { P('M74 98 Q40 40 -4 22 Q8 44 0 66 Q14 70 12 94 Q26 92 30 114 Q44 106 72 134Z', w, 4); L_('M72 104 Q40 60 2 28 M66 110 Q36 84 6 66 M66 116 Q44 100 20 94', c, 6); F('M-6 24 L4 14 L10 28Z', '#f3e3bf'); }));
    P('M62 104 Q100 78 138 104 Q156 144 144 184 L56 184 Q44 144 62 104Z', c, 4); patch('M81 96 Q100 88 119 96 Q128 140 117 182 L83 182 Q72 140 81 96Z', k, 4); L_('M82 116 Q100 121 118 116 M81 134 Q100 139 119 134 M82 152 Q100 157 118 152 M84 169 Q100 173 116 169', 'rgba(80,20,10,.45)', 3.5);
    mirror(100, () => { melt(0, 138, 0, 172, () => P('M58 138 Q34 160 37 191 L79 191 Q84 164 76 144Z', c, 4)); toes(37, 188, 42, c, '#f3e3bf'); melt(72, 104, 56, 120, () => P('M74 100 L62 104 Q40 117 42 140 Q48 146 57 142 Q60 130 78 124Z', c, 3.5)); });
    part('head', 100, 92, () => { mirror(100, () => { P('M78 28 Q56 16 54 -12 Q74 4 94 14Z', '#f3e3bf', 4); P('M70 42 L44 36 L66 60Z', w, 3.5); P('M70 58 L50 66 L74 72Z', w, 3); }); P('M100 10 Q136 12 134 44 Q130 62 124 80 Q118 100 100 102 Q82 100 76 80 Q70 62 66 44 Q64 12 100 10Z', c, 4); melt(0, 60, 0, 76, () => P('M80 66 Q100 54 120 66 Q124 84 100 88 Q76 84 80 66Z', c, 3)); P('M80 80 Q100 90 120 80 Q116 104 100 105 Q84 104 80 80Z', '#5a0c18', 3); glow(100, 96, 20, fire); F('M84 82 L88 94 L93 85Z M116 82 L112 94 L107 85Z M96 86 L98 93 L101 86Z', '#fff');
    mirror(100, () => { D(91, 70, 3.4, 4, INK); glow(84, 44, 16, e + 'aa'); F('M70 38 Q86 32 95 50 Q82 54 70 38Z', e); D(84, 44, 2.2, 6, INK); L_('M66 30 L95 42', INK, 5); }); P('M92 16 L100 -6 L108 16 L100 30Z', w, 3); });
  },
  lich() {
    const c = '#4a2a5e', b = '#ece3cc', G = '#7dffb0'; glow(100, 100, 108, '#7dffb044');
    P('M62 82 Q100 60 138 82 Q152 130 166 176 L150 170 L142 192 L126 176 L112 196 L98 178 L84 196 L70 176 L56 192 L50 170 L34 178 Q48 130 62 82Z', c, 4); P('M84 84 L116 84 L122 180 L112 194 L98 178 L86 194 L78 178Z', '#2a1638', 3.5); for (const y of [100, 114, 128]) T(`M88 ${y} Q100 ${y + 7} 112 ${y}`, b, 4); D(100, 146, 6, 7, G); glow(100, 146, 20, '#7dffb099');
    part('arm', 64, 90, () => { melt(83, 0, 62, 0, () => P('M90 82 L64 82 Q30 94 15 128 Q24 144 37 151 Q52 128 90 118Z', c, 4)); E(26, 140, 4.6, 14.5, '#1d0e28', 2.5, -.72); T('M28 137 L21 147', b, 4.5); for (const f of ['M20 147 Q12 148 7 155', 'M20 148 Q13 153 11 162', 'M21 149 Q19 156 19 164', 'M22 148 Q27 153 27 160']) T(f, b, 3); E(21, 147, 4.6, 4.4, b, 2); });
    // the staff arm: sleeve, wrist and palm behind the shaft, fingers closed around the front of it
    melt(118, 0, 137, 0, () => P('M110 82 L136 82 Q152 88 158 105 Q154 124 141 137 Q132 120 110 118Z', c, 4)); E(149, 121, 4.8, 16, '#1d0e28', 2.5, .5); T('M149 118 L157 111', b, 5); E(158, 110, 6, 8, b, 2);
    T('M165 196 L160 30', '#5a4636', 6); glow(160, 18, 34, '#7dffb0cc'); P('M144 34 Q136 6 150 2 Q148 16 160 16 Q172 16 170 2 Q184 6 176 34 Q160 44 144 34Z', '#c9a13b', 3.5); E(160, 18, 9, 10, G, 3);
    for (const y of [103, 108, 113, 118]) T(`M157 ${y} Q164 ${y - 3} 168 ${y + 1}`, b, 3.2);
    part('head', 100, 88, () => { P('M48 92 Q50 66 100 66 Q150 66 152 92 Q126 84 100 98 Q74 84 48 92Z', '#c9a13b', 4); P('M100 8 Q146 10 140 60 Q134 84 100 92 Q66 84 60 60 Q54 10 100 8Z', c, 4); P('M100 20 Q130 20 128 50 Q126 62 118 66 L117 80 L83 80 L82 66 Q74 62 72 50 Q70 20 100 20Z', b, 4);
    mirror(100, () => { D(87, 50, 9, 10, INK); glow(87, 50, 15, '#7dffb0dd'); D(87, 50, 3.6, 4, '#eafff2'); L_('M75 39 L95 44', INK, 3.5); }); F('M100 56 L95 65 L105 65Z', INK); L_('M88 70 L112 70 M92 70 L92 79 M100 70 L100 80 M108 70 L108 79', INK, 2.5); L_('M110 24 L106 32 L112 37', '#8a7f68', 2.5);
    P('M70 24 L64 -8 L82 8 L100 -14 L118 8 L136 -8 L130 24 Q100 12 70 24Z', '#ffd24d', 4); E(100, 9, 5, 6, G, 2.5); });
  },
  frost() {
    BOSSES.dragon('#5fb4dc', '#eefaff', '#2a5f9a', '#e8fbff', '#9fe8ff');
    mirror(100, () => { P('M60 108 L44 84 L74 98Z', '#dff6ff', 3); P('M50 126 L30 112 L56 114Z', '#dff6ff', 3); }); for (const x of [84, 100, 116]) F(`M${x - 5} 102 L${x} ${116 + (x === 100 ? 8 : 0)} L${x + 5} 102Z`, '#dff6ff');
  }
};

// chests, keys, doors, gear icons
const ITEMS = {
  weapon_mage(c) { T('M30 90 L64 28', '#8a5a35', 7); glow(70, 20, 26, c); P('M54 30 Q54 8 72 6 Q92 10 86 32 Q78 22 68 36 Q62 24 54 30Z', c); E(71, 20, 8, 8, '#fff'); },
  weapon_rogue(c) { mirror(50, () => { P('M30 74 L64 12 Q72 24 42 80Z', c); P('M22 70 L46 84 L43 90 L19 76Z', '#6e3a22'); T('M30 82 L24 92', '#3a2a28', 6); }); },
  weapon_orc(c) { T('M50 94 L50 16', '#7a4a2a', 7); mirror(50, () => P('M48 22 Q22 4 12 32 Q14 56 30 62 Q30 46 48 44Z', c)); },
  armor(c) { mirror(50, () => P('M32 26 Q12 26 10 46 Q22 52 36 44Z', c)); P('M30 24 Q50 40 70 24 L76 62 Q66 84 50 90 Q34 84 24 62Z', c); L_('M50 38 L50 84 M34 58 L66 58', 'rgba(20,5,25,.45)', 3); E(50, 56, 7, 7, '#d62f3c'); },
  key() { glow(50, 50, 48, '#ffd24d55'); T('M50 46 L50 88 M50 86 L64 86 M50 72 L62 72', '#ffd24d', 6); E(50, 30, 18, 18, '#ffd24d'); E(50, 30, 7, 7, '#5a2a18'); },
  lock() { P('M8 12 L92 12 L92 96 L8 96Z', '#7a4a2a', 4); L_('M30 14 L30 94 M50 14 L50 94 M70 14 L70 94', '#4a2816', 3); P('M4 24 L96 24 L96 36 L4 36Z M4 74 L96 74 L96 86 L4 86Z', '#8f98a0', 3); P('M34 46 L66 46 L66 72 L34 72Z', '#ffd24d', 3.5); D(50, 56, 5, 5, INK); L_('M50 57 L50 65', INK, 4); },
  tome() { glow(50, 50, 50, '#7fe0d066'); P('M16 24 L76 14 L86 74 L26 86Z', '#b3262e'); P('M26 86 L86 74 L88 82 L30 94Z', '#f3e6cf'); P('M50 34 L62 46 L54 60 L41 49Z', '#ffd24d'); },
  shadowblade() { glow(50, 50, 50, '#9ab0ff66'); P('M40 66 L74 8 Q90 14 54 74Z', '#dfe8ff'); P('M30 60 L60 78 L56 85 L26 67Z', '#ffd24d'); T('M38 78 L26 96', '#d62f3c', 8); },
  totem() { glow(50, 50, 50, '#ffb35a66'); mirror(50, () => P('M36 40 L8 26 L16 52 L36 56Z', '#d8572a')); P('M34 10 L66 10 L68 92 L32 92Z', '#8a5230'); L_('M33 50 L67 50', INK, 3); for (const y of [28, 66]) { eye(42, y, 5, '#ffe14d'); eye(58, y, 5, '#ffe14d'); P(`M40 ${y + 11} L60 ${y + 11} L50 ${y + 18}Z`, '#fff6dc', 2); } },
  plinth() { P('M14 74 L86 74 L80 96 L20 96Z', '#8b7f78'); P('M8 64 L92 64 L92 76 L8 76Z', '#a89b90'); }
};

// cached offscreen sprite
const cache = {};
function sprite(key, box, px, draw) {
  const id = key + '|' + px; if (cache[id]) return cache[id];
  const c = document.createElement('canvas'), pad = box * .12; c.width = c.height = Math.ceil(px * 1.24);
  const old = g; g = c.getContext('2d'); g.scale(px / box, px / box); g.translate(pad, pad); draw(); relight(g, c.width); g = old; return cache[id] = c;
}
const heroSprite = (h, w, a, px) => sprite('h' + h + w + a, 100, px, () => HEROES[h](w, a));
const monSprite = (k, col, px) => sprite('m' + k + (col || ''), 100, px, () => MONSTERS[k](col));
const bossSprite = (k, px) => sprite('b' + k, 200, px, () => BOSSES[k]());
const bossRig = (k, px) => cache['b' + k + '|rig' + px] ??= buildRig(BOSSES[k], px);
const heroRig = (h, w, a, px) => cache['h' + h + w + a + '|rig' + px] ??= buildRig(() => HEROES[h](w, a), px, 100);
const monRig = (k, col, px) => cache['m' + k + (col || '') + '|rig' + px] ??= buildRig(() => MONSTERS[k](col), px, 100);
const itemSprite = (k, c, px) => sprite('i' + k + (c || ''), 100, px, () => ITEMS[k](c));
