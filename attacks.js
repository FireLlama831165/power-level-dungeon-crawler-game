// How each hero fights: Ysolde casts from where she stands, Kage steps through smoke, Grukk leaps and slams.
// strike() plays the wind-up and resolves at the moment of impact; recover() brings the hero back to rest.
// G is the game's own state, handed over by game.js because it changes while the game runs.
const Attacks = G => {
const { X, cam, H, sx, sy, tone, wait, burst, mix, calm } = G, FX = [], fx = (ms, f, under = 0, delay = 0) => FX.push({ t: -delay, ms, f, under });
function drawFx(dt, under) {
  for (let i = FX.length - 1; i >= 0; i--) { const e = FX[i]; if (e.under !== under) continue; e.t += dt; if (e.t >= e.ms) FX.splice(i, 1); }
  for (const e of FX) if (e.under === under && e.t >= 0) { X.save(); e.f(e.t / e.ms); X.restore(); }
}
const soft = t => t < 0 ? 0 : t > 1 ? 1 : t * t * (3 - 2 * t), out = t => 1 - (1 - Math.min(1, t)) ** 3, hexa = (c, a) => `rgba(${[1, 3, 5].map(i => parseInt(c.slice(i, i + 2), 16))},${Math.max(0, a).toFixed(3)})`;

// ---------- sound: filtered noise that sweeps, for wind, blades, smoke and rubble ----------
const hiss = (t, d, type, f0, f1, v, q = 1, swell = 0) => {
  if (!G.snd || !G.ac) return; const n = G.ac.sampleRate * d | 0, b = G.ac.createBuffer(1, n, G.ac.sampleRate), a = b.getChannelData(0); for (let i = 0; i < n; i++) a[i] = Math.random() * 2 - 1;
  const s = G.ac.createBufferSource(), w = G.ac.createBiquadFilter(), k = G.ac.createGain(), at0 = G.ac.currentTime + t; w.type = type; w.Q.value = q; w.frequency.setValueAtTime(f0, at0); w.frequency.exponentialRampToValueAtTime(f1, at0 + d);
  k.gain.setValueAtTime(.0008, at0); k.gain.exponentialRampToValueAtTime(v, at0 + (swell ? d * swell : .006)); k.gain.exponentialRampToValueAtTime(.0008, at0 + d); s.buffer = b; s.connect(w).connect(k).connect(G.ac.bus); s.start(at0);
};
const blade = (t = 0, p = 1) => { hiss(t, .13, 'bandpass', 5200 * p, 1500, .34, 1.2, .3); for (const f of [2350, 3520, 4710]) tone(f * p, t + .03, .26, 'sine', .035, f * p * .985); };
const ATK_SFX = {
  mage: {
    cast(big) { hiss(0, .3, 'bandpass', 500, 3200, .09, 2, .8); [659, 880, 1109, 1319, 1760].forEach((f, i) => tone(f, i * .045, .2, 'sine', .055, f * 1.03)); tone(220, 0, .3, 'triangle', .07, big ? 520 : 440); },
    shot() { tone(1500, 0, .16, 'sine', .1, 420); hiss(0, .18, 'bandpass', 3000, 700, .16, 1.4); },
    hit(big) { tone(big ? 130 : 170, 0, .34, 'sine', .3, 48); hiss(0, .3, 'lowpass', 2600, 220, .32); [1568, 2093, 2637, 3136].forEach((f, i) => tone(f, .03 + i * .04, .3, 'sine', .04)); }
  },
  rogue: {
    vanish() { hiss(0, .2, 'lowpass', 1600, 260, .26, .7); hiss(.07, .16, 'bandpass', 2600, 6500, .16, .7, .6); },
    cut(i) { blade(0, 1 + i * .12); },
    hit() { hiss(0, .09, 'bandpass', 3400, 1600, .4); tone(210, 0, .1, 'triangle', .2, 80); },
    appear() { hiss(0, .14, 'lowpass', 900, 300, .13, .7); }
  },
  orc: {
    roar(big) { const d = big ? .42 : .3; tone(105, 0, d, 'sawtooth', .13, 165); tone(78, 0, d, 'square', .06, 120); hiss(0, d, 'bandpass', 420, 700, .14, 1.6, .4); },
    swing() { hiss(0, .2, 'bandpass', 260, 1100, .3, .9, .7); },
    hit(big) { tone(big ? 82 : 98, 0, big ? .55 : .38, 'sine', .46, 30); hiss(0, .16, 'lowpass', 1300, 160, .55); for (let i = 0; i < 5; i++) hiss(.09 + i * .055, .07, 'bandpass', 900 - i * 110, 350, .13 - i * .018, 1.4); tone(620, 0, .09, 'square', .045, 240); }
  }
};

// ---------- drawing, in tile units ----------
const aura = (x, y, r, c, a) => { const q = X.createRadialGradient(sx(x), sy(y), 0, sx(x), sy(y), r * cam.z); q.addColorStop(0, hexa(c, a)); q.addColorStop(.4, hexa(c, a * .45)); q.addColorStop(1, hexa(c, 0)); X.fillStyle = q; X.fillRect(sx(x - r), sy(y - r), r * 2 * cam.z, r * 2 * cam.z); };
const loop0 = (x, y, r, w, c, flat = 1) => { if (r <= 0) return; X.strokeStyle = c; X.lineWidth = Math.max(.5, w * cam.z); X.beginPath(); X.ellipse(sx(x), sy(y), r * cam.z, r * cam.z * flat, 0, 0, 7); X.stroke(); };
const spark = (x, y, r, a = 0) => { X.beginPath(); for (let i = 0; i < 8; i++) { const k = i % 2 ? r * .22 : r, b = a + i * Math.PI / 4; X.lineTo(sx(x + Math.cos(b) * k), sy(y + Math.sin(b) * k)); } X.fill(); };
// a blade's crescent: it sweeps open, then thins away
function slash(x, y, a, len, c, wide = .17, ms = 240) {
  fx(ms, u => { const o = out(u * 2.6), f = u < .35 ? 1 : 1 - (u - .35) / .65; X.translate(sx(x), sy(y)); X.rotate(a); const z = cam.z, l = len * z, e = -l + 2 * l * o, m = (-l + e) / 2, b = l * .34;
    for (const [w, col, al] of [[2.6, c, .3], [1.25, c, .8], [.55, '#ffffff', 1]]) { const t = wide * z * w * f; X.fillStyle = hexa(col, al * f); X.beginPath(); X.moveTo(-l, 0); X.quadraticCurveTo(m, -b - t, e, 0); X.quadraticCurveTo(m, -b + t, -l, 0); X.fill(); } });
}
const smoke = (x, y, s = 1) => { const seed = Array.from({ length: 11 }, () => [Math.random() * 6.3, .2 + Math.random() * .45, .13 + Math.random() * .16]); fx(430, u => { for (const [a, d, r] of seed) { const k = out(u), X0 = sx(x + Math.cos(a) * d * k * s), Y0 = sy(y + Math.sin(a) * d * k * s * .7 - u * .3), R = r * s * cam.z * (.6 + k * .9), q = X.createRadialGradient(X0, Y0, 0, X0, Y0, R); q.addColorStop(0, `rgba(74,66,98,${.75 * (1 - u)})`); q.addColorStop(1, 'rgba(52,44,72,0)'); X.fillStyle = q; X.fillRect(X0 - R, Y0 - R, R * 2, R * 2); } }); };
const ghosts = (x0, y0, x1, y1) => { const im = heroSprite(G.S.hero, G.S.w, G.S.a, G.SP), face = H.face; fx(210, u => { for (let i = 0; i < 5; i++) { const k = i / 4, a = .55 * Math.max(0, 1 - Math.abs(u * 1.5 - k) * 2.1); if (!a) continue; const w = 1.12 * cam.z; X.save(); X.globalAlpha = a; X.translate(sx(x0 + (x1 - x0) * k), sy(y0 + (y1 - y0) * k + .5)); X.scale(face, 1); X.transform(1, 0, -.18, 1, 0, 0); X.drawImage(im, -w * .62, -w * 1.12, w * 1.24, w * 1.24); X.restore(); } }); };
function ring(x, y, r, c, ms = 380, flat = 1, under = 0, w = .12) { fx(ms, u => { const k = out(u); loop0(x, y, r * k, w * 2.4 * (1 - u), hexa(c, .28 * (1 - u)), flat); loop0(x, y, r * k, w * (1 - u), hexa(c, .95 * (1 - u)), flat); }, under); }
function stars(x, y, c, n, r, ms = 420) { const s = Array.from({ length: n }, () => [Math.random() * 6.3, .35 + Math.random() * .65, .07 + Math.random() * .1]); fx(ms, u => { for (const [a, d, k] of s) { X.fillStyle = hexa(d > .7 ? '#ffffff' : c, 1 - u); spark(x + Math.cos(a) * d * r * out(u), y + Math.sin(a) * d * r * out(u), k * (1.5 - u), a + u * 3); } }); }
// broken ground: jagged lines that open at once and linger
function cracks(x, y, r) {
  const ls = Array.from({ length: 8 }, (_, i) => { const a = i * .785 + Math.random() * .5, p = [[0, 0]]; for (let j = 1; j < 5; j++) { const d = r * j / 4 * (.7 + Math.random() * .4), b = a + (Math.random() - .5) * .5; p.push([Math.cos(b) * d, Math.sin(b) * d * .5]); } return p; });
  fx(900, u => { const o = out(u * 7), f = u < .5 ? 1 : 2 - u * 2; X.lineJoin = X.lineCap = 'round'; for (const [w, c] of [[.1, `rgba(20,6,14,${.75 * f})`], [.035, `rgba(255,196,120,${.8 * Math.max(0, 1 - u * 2.4)})`]]) { X.strokeStyle = c; X.lineWidth = w * cam.z; X.beginPath(); for (const p of ls) p.forEach(([a, b], i) => X[i ? 'lineTo' : 'moveTo'](sx(x + a * o), sy(y + b * o))); X.stroke(); } }, 1);
}
const dust = (x, y, n, s) => { const d = Array.from({ length: n }, (_, i) => [i * 6.283 / n + Math.random() * .4, .6 + Math.random() * .5, .16 + Math.random() * .14]); fx(520, u => { for (const [a, k, r] of d) { const X0 = sx(x + Math.cos(a) * k * s * out(u)), Y0 = sy(y + Math.sin(a) * k * s * .42 * out(u) - u * .16), R = r * s * cam.z * (.7 + u); const q = X.createRadialGradient(X0, Y0, 0, X0, Y0, R); q.addColorStop(0, `rgba(226,200,164,${.5 * (1 - u)})`); q.addColorStop(1, 'rgba(226,200,164,0)'); X.fillStyle = q; X.fillRect(X0 - R, Y0 - R, R * 2, R * 2); } }); };

// ---------- the three fighting styles ----------
const home = () => [G.S.x + .5, G.S.y + .4], tip = () => [G.S.x + .5 + H.ox + .34 * H.face, G.S.y - .02 + H.oy - H.up * .12];
const MAGIC = ['#1fd1bd', '#3f8cff', '#b04dff', '#ff9f1c']; // the spell's colour deepens with each better staff
const STYLE = {
  // Ysolde draws light into her staff over a rune, then looses it
  async mage(x, y, dx, dy, big, i) {
    const c = MAGIC[G.S.w], n = ATK_SFX.mage, [hx, hy] = home(), T0 = big ? 300 : 250; n.cast(big);
    fx(T0 + 260, u => { const a = Math.sin(Math.min(1, u * 1.15) * Math.PI), r = .62; aura(hx, hy + .5, 1, c, .6 * a); loop0(hx, hy + .5, r, .09, hexa(c, a * .8), .42); loop0(hx, hy + .5, r, .03, hexa('#ffffff', a), .42); loop0(hx, hy + .5, r * .72, .02, hexa(c, a * .8), .42); X.fillStyle = hexa(c, a); for (let k = 0; k < 6; k++) { const b = k * 1.047 + u * 3; X.beginPath(); X.arc(sx(hx + Math.cos(b) * r * .86), sy(hy + .5 + Math.sin(b) * r * .86 * .42), .035 * cam.z, 0, 7); X.fill(); } }, 1);
    fx(T0, u => { const [a, b] = tip(); aura(a, b, .3 + u * .6, c, .5 + .5 * u); X.fillStyle = hexa(c, .9); for (let k = 0; k < 9; k++) { const v = (u * 1.6 + k / 9) % 1, r = (1 - v) * .8, q = k * 2.4 + v * 3; X.beginPath(); X.arc(sx(a + Math.cos(q) * r), sy(b + Math.sin(q) * r), .05 * v * cam.z, 0, 7); X.fill(); } X.fillStyle = hexa('#ffffff', u); spark(a, b, .1 + u * .16, u * 4); });
    await wait(T0, t => { const k = out(t); H.up = k; H.tilt = -.22 * k; H.ox = -Math.sign(dx) * .12 * k; H.oy = -Math.sign(dy) * .08 * k; });
    if (big && i === 2) { // a falling star for the last blow
      n.shot(); fx(230, u => { const v = u * u, Y = -1.2 + (y + 1.2) * v; X.lineCap = 'round'; for (const [w, al, col] of [[.8, .2, c], [.42, .45, c], [.16, 1, '#ffffff']]) { X.strokeStyle = hexa(col, al); X.lineWidth = w * cam.z; X.beginPath(); X.moveTo(sx(x + (y - Y) * .25 + 1), sy(Y - 3)); X.lineTo(sx(x + (y - Y) * .25), sy(Y)); X.stroke(); } aura(x + (y - Y) * .25, Y, 1.3, c, .9); });
      await wait(230, t => { H.tilt = -.22 + .7 * out(t); });
    } else {
      const shots = big && i === 1 ? [-1, 0, 1] : [0], [a, b] = tip(), far = Math.hypot(x - a, y - b), ms = 110 + far * 34; n.shot();
      for (const s of shots) fx(ms, u => { const nx = -(y - b) / far, ny = (x - a) / far, at1 = v => { const w = Math.sin(v * Math.PI) * (s * .9 + (shots.length > 1 ? 0 : .16)); return [a + (x - a) * v + nx * w, b + (y - b) * v + ny * w]; }; const v = u * u * .4 + u * .6; for (let k = 9; k >= 0; k--) { const q = v - k * .05; if (q < 0) continue; const [e, f] = at1(q), r = (big ? .2 : .15) * (1 - k / 11); X.fillStyle = hexa(c, .5 * (1 - k / 10)); X.beginPath(); X.arc(sx(e), sy(f), r * cam.z, 0, 7); X.fill(); } const [e, f] = at1(v); aura(e, f, big ? .8 : .6, c, .9); X.fillStyle = '#fff'; spark(e, f, big ? .3 : .22, u * 7); });
      await wait(ms, t => { H.tilt = -.22 + .75 * out(t * 1.5); H.ox *= .9; H.oy *= .9; });
    }
    n.hit(big); const r = big ? 1.5 + i * .35 : .95; fx(320, u => { aura(x, y, r * 1.35, c, 1 - u); X.globalCompositeOperation = 'lighter'; aura(x, y, r * .55, '#ffffff', 1 - u * 1.4); }); ring(x, y, r, c); ring(x, y, r * .62, '#ffffff', 300); stars(x, y, c, big ? 16 : 9, r * 1.1); return 7 + (big ? 5 + i * 2 : 0);
  },
  // Kage drops into smoke, crosses the enemy unseen, and leaves only the cuts
  async rogue(x, y, dx, dy, big, i) {
    const c = G.S.w ? TIER[G.S.w] : '#c9d8f0', n = ATK_SFX.rogue, [hx, hy] = home(), l = Math.hypot(dx, dy) || 1, ux = dx / l, uy = dy / l, cuts = big ? 2 + i : 2, len = big ? 1.5 : .72;
    await wait(80, t => { H.sq = -.16 * t; H.tilt = -.5 * t; }); n.vanish(); smoke(hx, hy + .1); H.v = 0; H.sq = 0;
    const o = big ? 1.1 : .55; ghosts(hx, hy, x + ux * o, y + uy * o); fx(170, u => { X.strokeStyle = hexa(c, .8 * (1 - u)); X.lineCap = 'round'; X.lineWidth = .06 * cam.z * (1 - u); const k = out(u * 1.8); X.beginPath(); X.moveTo(sx(hx + (x - hx) * Math.max(0, k - .5)), sy(hy + (y - hy) * Math.max(0, k - .5))); X.lineTo(sx(hx + (x + ux * o - hx) * k), sy(hy + (y + uy * o - hy) * k)); X.stroke(); });
    await wait(90);
    const A = [.75, -.75 + Math.PI, 0, 1.57]; for (let k = 0; k < cuts; k++) { n.cut(k); slash(x, y, A[k], len * (k > 1 ? 1.2 : 1), c, big ? .24 : .15, 300); if (k < cuts - 1) await wait(big ? 75 : 65); }
    await wait(45); n.hit(); fx(150, u => { X.globalCompositeOperation = 'lighter'; aura(x, y, len, '#ffffff', .8 * (1 - u)); }); stars(x, y, c, big ? 12 : 7, len * 1.15, 340); return 5 + (big ? 4 + i * 2 : 0);
  },
  // Grukk bellows, leaves the ground, and brings the axe down through whatever is there
  async orc(x, y, dx, dy, big, i) {
    const c = G.S.w ? TIER[G.S.w] : '#ffdca8', n = ATK_SFX.orc, [hx, hy] = home(), l = Math.hypot(dx, dy) || 1, reach = big ? l * .42 : .5, ux = dx / l, uy = dy / l, F = H.face; n.roar(big);
    if (big && i === 1) { // the middle blow is a whirlwind
      await wait(150, t => { H.tilt = 1.1 * t; H.sq = -.08 * t; }); n.swing(); setTimeout(n.swing, 130);
      fx(300, u => { const X1 = hx + H.ox, Y1 = hy + .1 + H.oy; for (let k = 0; k < 2; k++) { const a = u * 14 + k * Math.PI; X.lineCap = 'round'; for (const [w, al, col] of [[.3, .3, c], [.1, .9, '#ffffff']]) { X.strokeStyle = hexa(col, al * Math.sin(u * Math.PI)); X.lineWidth = w * cam.z; X.beginPath(); X.ellipse(sx(X1), sy(Y1), 1.05 * cam.z, .5 * cam.z, 0, a, a + 1.7); X.stroke(); } } });
      await wait(300, t => { H.face = Math.floor(t * 7) % 2 ? -F : F; H.ox = ux * reach * t; H.oy = uy * reach * t; H.sq = 0; }); H.face = F;
      slash(x, y, .2, 1.8, c, .32, 300);
    } else {
      const up = big ? 1.15 + i * .25 : .62; await wait(big ? 190 : 150, t => { const k = out(t); H.sq = -.17 * k; H.tilt = -.55 * k; H.ox = -ux * .1 * k; });
      n.swing(); dust(hx, hy + .5, 6, .6); await wait(big ? 240 : 180, t => { H.sq = .1 * (1 - t); H.z = Math.sin(Math.min(1, t * 1.02) * Math.PI) * up; H.ox = ux * reach * t; H.oy = uy * reach * t; H.tilt = t < .55 ? -.55 - .25 * t : -.7 + 2 * soft((t - .55) / .45); });
      slash(x, y - .15, 1.2, big ? 1.3 : .7, c, big ? .34 : .22, 230);
    }
    H.z = 0; H.sq = -.14; n.hit(big); const gy = big ? 4.5 : y + .42, r = big ? 2 + i * .3 : 1.15; cracks(x, gy, r); dust(x, gy, big ? 14 : 9, r * .9); ring(x, gy, r * 1.15, '#ffe2b0', 360, .42, 1, .16); fx(120, u => { X.globalCompositeOperation = 'lighter'; aura(x, y, r * .8, '#ffe9c0', .8 * (1 - u)); });
    for (const k of [-1, 1]) burst(x + k * r * .6, gy, mix(G.th.wf, .4), big ? 12 : 5, big ? 6 : 4); return 14 + (big ? 6 + i * 3 : 0);
  }
};
const REST = { ox: 0, oy: 0, sw: 0, up: 0, tilt: 0, sq: 0, z: 0, v: 1, atk: 0, spin: 0 };
async function strike(x, y, big = 0, i = 0) {
  const [hx, hy] = home(), dx = x - hx, dy = y - hy; H.atk = 1; let k = 7;
  if (calm) { // reduced motion: a short step, the hero's own sound, and one soft flash
    const n = ATK_SFX[G.S.hero]; await wait(110, t => { H.ox = Math.sign(dx) * .2 * t; H.oy = Math.sign(dy) * .2 * t; }); G.S.hero === 'rogue' ? (n.cut(0), n.hit()) : n.hit(big); fx(260, u => aura(x, y, big ? 1.6 : .8, '#ffffff', .7 * (1 - u)));
  } else k = await STYLE[G.S.hero](x, y, dx, dy, big, i);
  G.shake = k; burst(x, y, '#fff6dc', big ? 14 : 8, big ? 6 : 5);
}
async function recover(ms = 160) {
  const h = { ...H }; if (h.v === 0) { await wait(70); ATK_SFX.rogue.appear(); smoke(G.S.x + .5, G.S.y + .5, .7); H.v = 1; H.sq = -.14; h.sq = -.14; h.ox = h.oy = 0; H.ox = H.oy = 0; }
  await wait(ms, t => { const k = 1 - soft(t); for (const p of ['ox', 'oy', 'up', 'tilt', 'sq', 'z']) H[p] = h[p] * k; }); Object.assign(H, REST);
}
return { FX, REST, drawFx, strike, recover, ATK_SFX, fx, aura, loop0, spark, ring, stars, slash, smoke, cracks, dust, hiss, hexa, out, soft };
};
