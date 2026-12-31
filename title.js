// The home screen scene: Mordrath over his dead citadel, wreathed in soul magic. Also used to render thumb.jpg.
const LichScene = (() => {
  const G = '125,255,176', rnd = s => { const v = Math.sin(s * 127.1 + 311.7) * 43758.5453; return v - Math.floor(v); };
  let still = null, id = '';
  // everything that never moves
  function backdrop(w, h, d, m, gy, z) {
    const key = [w, h, d, m, gy, z].join(); if (key === id) return still; id = key; still = document.createElement('canvas'); still.width = w * d; still.height = h * d; const k = still.getContext('2d'); k.scale(d, d);
    let q = k.createLinearGradient(0, 0, 0, gy); q.addColorStop(0, '#010303'); q.addColorStop(.55, '#030b0a'); q.addColorStop(1, '#0a231c'); k.fillStyle = q; k.fillRect(0, 0, w, h);
    const my = gy - z * .72, mr = z * .46; // an eclipse: a black disc with a burning rim
    q = k.createRadialGradient(m, my, mr * .9, m, my, mr * 1.75); q.addColorStop(0, `rgba(${G},.3)`); q.addColorStop(.25, `rgba(${G},.1)`); q.addColorStop(1, `rgba(${G},0)`); k.fillStyle = q; k.fillRect(0, 0, w, h);
    q = k.createRadialGradient(m, my, 0, m, my, mr); q.addColorStop(0, '#04100d'); q.addColorStop(.82, '#071a15'); q.addColorStop(1, '#134536'); k.fillStyle = q; k.beginPath(); k.arc(m, my, mr, 0, 7); k.fill(); k.strokeStyle = 'rgba(190,255,215,.6)'; k.lineWidth = Math.max(1.5, z * .005); k.stroke();
    for (let i = 0; i < 60; i++) { k.fillStyle = `rgba(200,255,225,${.12 + rnd(i) * .4})`; k.fillRect(rnd(i + 90) * w, rnd(i + 200) * gy * .6, 1.4, 1.4); }
    // far spires, then near ones
    const spire = (x, y, sw, sh, c, lit) => { k.fillStyle = c; k.beginPath(); k.moveTo(x - sw / 2, h); k.lineTo(x - sw / 2, y - sh); k.lineTo(x - sw * .66, y - sh); k.quadraticCurveTo(x - sw * .08, y - sh - sw * .7, x, y - sh - sw * 1.9); k.quadraticCurveTo(x + sw * .08, y - sh - sw * .7, x + sw * .66, y - sh); k.lineTo(x + sw / 2, y - sh); k.lineTo(x + sw / 2, h); k.fill(); if (lit) for (let j = 0; j < 2; j++) { const wy = y - sh + sw * (.5 + j * 1.1); k.fillStyle = `rgba(${G},.9)`; k.beginPath(); k.roundRect(x - sw * .11, wy, sw * .22, sw * .42, sw * .11); k.fill(); q = k.createRadialGradient(x, wy + sw * .2, 0, x, wy + sw * .2, sw * .7); q.addColorStop(0, `rgba(${G},.3)`); q.addColorStop(1, `rgba(${G},0)`); k.fillStyle = q; k.fillRect(x - sw, wy - sw, sw * 2, sw * 2); } };
    for (let i = 0; i < 9; i++) spire(m + (i - 4) * z * .24, gy, z * (.05 + rnd(i) * .03), z * (.16 + rnd(i + 5) * .22), '#071914');
    for (const s of [-1, 1]) { spire(m + s * z * .66, gy, z * .15, z * .36, '#061512', 1); spire(m + s * z * .5, gy, z * .1, z * .17, '#081b16', 1); spire(m + s * z * .92, gy, z * .13, z * .24, '#050f0d', 1); }
    k.fillStyle = '#050f0d'; k.beginPath(); k.moveTo(0, h); for (let x = 0; x <= w + 12; x += 12) k.lineTo(x, gy - 4 - Math.sin(x / 41) * 5 - Math.sin(x / 17) * 3); k.lineTo(w, h); k.fill(); return still;
  }
  // a tapering ribbon of magic that curls as it climbs
  function tendril(k, x, y, dir, len, rise, wide, t, p, a) {
    const n = 26, pt = []; for (let i = 0; i <= n; i++) { const s = i / n, c = Math.sin(s * 5.5 - t * 1.5 + p) * len * .17 * s, e = Math.cos(s * 4.2 - t * 1.1 + p * 1.7) * len * .13 * s; pt.push([x + dir * len * Math.pow(s, .8) * (.75 + .25 * Math.sin(t * .5 + p)) + e, y - rise * s * (.85 + .15 * Math.sin(t * .7 + p)) + c]); }
    for (const [f, al] of [[3.4, .07], [1.7, .16], [.8, .5], [.25, .85]]) {
      const l = [], r = []; pt.forEach(([u, v], i) => { const [a0, b0] = pt[Math.max(0, i - 1)], [a1, b1] = pt[Math.min(n, i + 1)], h = Math.hypot(a1 - a0, b1 - b0) || 1, ww = wide * f * Math.pow(1 - i / n, .75) * .5 + .2; l.push([u - (b1 - b0) / h * ww, v + (a1 - a0) / h * ww]); r.unshift([u + (b1 - b0) / h * ww, v - (a1 - a0) / h * ww]); });
      k.fillStyle = f < .5 ? `rgba(228,255,240,${al * a})` : `rgba(${f < 1 ? '95,240,150' : '46,190,120'},${al * a})`; k.beginPath(); [...l, ...r].forEach(([u, v], i) => i ? k.lineTo(u, v) : k.moveTo(u, v)); k.fill();
    }
  }
  function bolt(k, x0, y0, x1, y1, seed, a, wide) {
    let p = [[x0, y0], [x1, y1]], sp = Math.hypot(x1 - x0, y1 - y0) * .2, s = seed; const forks = [];
    for (let j = 0; j < 5; j++) { const q = [p[0]]; for (let i = 1; i < p.length; i++) { const [u, v] = p[i - 1], [e, f] = p[i], l = Math.hypot(e - u, f - v) || 1, o = (rnd(++s) - .5) * sp; q.push([(u + e) / 2 - (f - v) / l * o, (v + f) / 2 + (e - u) / l * o], p[i]); } p = q; sp *= .55; }
    for (let i = 6; i < p.length - 6; i += 7) if (rnd(seed + i) < .6) { const [u, v] = p[i], an = Math.atan2(y1 - y0, x1 - x0) + (rnd(seed + i * 3) - .5) * 2, l = Math.hypot(x1 - x0, y1 - y0) * (.1 + rnd(seed + i * 5) * .16), f = [[u, v]]; for (let e = 1; e < 6; e++) f.push([u + Math.cos(an) * l * e / 5 + (rnd(seed + i + e * 11) - .5) * l * .22, v + Math.sin(an) * l * e / 5 + (rnd(seed + i + e * 17) - .5) * l * .22]); forks.push(f); }
    k.lineCap = k.lineJoin = 'round'; for (const [ww, c] of [[9, `rgba(${G},${.1 * a})`], [4, `rgba(${G},${.32 * a})`], [1.5, `rgba(236,255,244,${a})`]]) { k.strokeStyle = c; for (const line of [p, ...forks]) { k.lineWidth = ww * wide * (line === p ? 1 : .55); k.beginPath(); line.forEach(([u, v], i) => i ? k.lineTo(u, v) : k.moveTo(u, v)); k.stroke(); } }
  }
  const soft = (k, x, y, r, a) => { const q = k.createRadialGradient(x, y, 0, x, y, r); q.addColorStop(0, `rgba(${G},${a})`); q.addColorStop(1, `rgba(${G},0)`); k.fillStyle = q; k.fillRect(x - r, y - r, r * 2, r * 2); };
  // Mordrath in shadow, so that only his magic lights the scene
  let dark = null, darkPx = 0;
  function shadowed(px) {
    if (px === darkPx) return dark; darkPx = px; dark = buildRig(BOSSES.lich, px);
    for (const l of dark.layers) { const c = l.el.getContext('2d'); c.setTransform(1, 0, 0, 1, -l.dx, -l.dy); c.globalCompositeOperation = 'source-atop'; const q = c.createLinearGradient(0, 0, 0, dark.w); q.addColorStop(0, 'rgba(1,12,12,.3)'); q.addColorStop(.4, 'rgba(1,12,12,.46)'); q.addColorStop(1, 'rgba(1,10,10,.86)'); c.fillStyle = q; c.fillRect(0, 0, dark.w, dark.w); } return dark;
  }
  // k: context, w and h: size in CSS pixels, d: pixel ratio, t: seconds, o: { m, gy, z } to place the lich, still: no motion
  return function draw(k, w, h, d, t, o) {
    const { m, gy, z } = o; if (o.still) t = 2.12;
    k.setTransform(d, 0, 0, d, 0, 0); k.drawImage(backdrop(w, h, d, m, gy, z), 0, 0, w, h);
    const left = m - z * .62, top = gy - z * 1.06, at = (x, y) => [left + (24 + x) * z / 200, top + (24 + y) * z / 200], orb = at(160, 18), hand = at(18, 152), heart = at(100, 146);
    k.globalCompositeOperation = 'lighter';
    for (let i = 0; i < 5; i++) { const x = ((rnd(i) * w * 1.6 + t * (9 + i * 4)) % (w * 1.6)) - w * .3; soft(k, x, gy - z * (.05 + i * .07), z * .42, .03); } // drifting fog
    for (let i = 0; i < 8; i++) { const s = i % 2 ? 1 : -1; tendril(k, m + s * z * (.1 + (i >> 1) * .07), gy - z * .02, s, z * (.3 + rnd(i + 3) * .4), z * (.4 + (i >> 1) * .2), z * .034, t, i * 1.9, .8); }
    // lightning: two independent storms, each a short strike followed by a long quiet
    const storm = (per, off, f) => { const c = (t + off) / per, n = Math.floor(c), u = (c - n) * per; if (u < .5) f(n * 53 + Math.floor(u / .085) * 7 + off * 13, n, Math.pow(1 - u / .5, .7)); };
    let flash = 0; const strikes = []; storm(1.9, 0, (s, n, a) => { flash = a; const side = rnd(n) < .5 ? 0 : 1; strikes.push([orb, [side ? w * (.88 + rnd(n + 2) * .15) : w * rnd(n + 4) * .4, h * .02 + rnd(n + 5) * gy * .22], s, a, 1]); });
    storm(2.7, 1.1, (s, n, a) => { flash = Math.max(flash, a * .7); strikes.push([hand, [m - z * (.45 + rnd(n) * .3), gy + 2], s, a, .8]); }); storm(3.3, 2.0, (s, n, a) => strikes.push([orb, [m + z * (.5 + rnd(n + 1) * .25), gy - z * .34], s, a, .7]));
    if (flash) soft(k, m, gy - z * .6, z * 1.1, .11 * flash); k.globalCompositeOperation = 'source-over';
    // Mordrath himself
    const rg = shadowed(Math.ceil(z * d)), q = z * 1.24 / rg.w, br = Math.sin(t * 1.3) * .008; k.save(); k.translate(m, gy + Math.sin(t * .9) * z * .012); k.scale(q * (1 - br), q * (1 + br)); k.translate(-rg.w / 2, -rg.w * 1.06 / 1.24); drawRig(k, rg, t * .8, 1.2); k.restore();
    k.globalCompositeOperation = 'lighter'; const pulse = .75 + .25 * Math.sin(t * 2.6);
    soft(k, ...orb, z * .22, .38 * pulse + flash * .35); soft(k, ...heart, z * .13, .4 * pulse); for (const e of [87, 113]) soft(k, ...at(e, 50), z * .065, .6 * pulse); soft(k, ...hand, z * .1, .35 * pulse);
    for (const [a, b, s, al, ww] of strikes) bolt(k, ...a, ...b, s, al, ww * Math.max(.8, z / 420));
    for (let i = 0; i < 9; i++) { const s = i % 2 ? 1 : -1, near = i % 3 === 2; tendril(k, m + s * z * (.1 + (i % 5) * .11), gy + z * .1, s * (near ? -1 : 1), z * (.2 + rnd(i + 30) * .26), z * (.32 + rnd(i + 40) * .42), z * (near ? .03 : .042), t * 1.15, i * 2.3 + 9, near ? .55 : .9); }
    for (let i = 0; i < 34; i++) { const v = (rnd(i + 60) + t * (.05 + rnd(i) * .07)) % 1, x = m + (rnd(i + 20) - .5) * z * 1.7 + Math.sin(t * 1.2 + i) * 9, r = 1 + rnd(i + 8) * 1.8; k.fillStyle = `rgba(190,255,215,${Math.sin(v * Math.PI) * .75})`; k.beginPath(); k.arc(x, gy + z * .12 - v * z * .95, r, 0, 7); k.fill(); }
    k.globalCompositeOperation = 'source-over'; const f = k.createLinearGradient(0, gy - z * .2, 0, gy + z * .1 + 24); f.addColorStop(0, 'rgba(5,15,13,0)'); f.addColorStop(1, 'rgba(5,15,13,.96)'); k.fillStyle = f; k.fillRect(0, gy - z * .2, w, h);
  };
})();
