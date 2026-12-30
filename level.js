// Floor generator + exact solver. No drawing here, so it also runs in node.
const COLS = 3, PITCH = 6, ARENA = 7; // tiles: rooms sit on a 6-tile grid below a 7-row boss arena
const rng = s => () => { s = s + 0x6D2B79F5 | 0; let t = Math.imul(s ^ s >>> 15, 1 | s); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; };
// round down to 3 significant digits so the number on screen is the exact number
const sig3 = n => { n = Math.floor(n); if (n < 1000) return n; const k = 10 ** (Math.floor(Math.log10(n)) - 2); return Math.floor(n / k) * k; };

// ---- hero rules: the only places a hero changes the maths ----
const gearMult = (hero, m) => hero === 'mage' ? m + .25 : m;
const absorb = (hero, n) => hero === 'orc' ? Math.floor(n * 1.25) : n;

// power after taking entity e, or -1 if that is not allowed
function gain(hero, e, p, keysLeft) {
  if (e.kind === 'mon') return p > e.n ? p + absorb(hero, e.n) : -1;
  if (e.kind === 'gear') return Math.floor(p * gearMult(hero, e.m));
  if (e.kind === 'lock') return keysLeft > 0 ? p : -1;
  return p; // key
}
function keysIn(L, mask) { let k = 0; for (const e of L.ents) if (mask >> e.i & 1) k += e.kind === 'key' ? 1 : e.kind === 'lock' ? -1 : 0; return k; }

// Best reachable power for every set of taken entities. More power is never worse, so keeping only the max per set is exact.
function solve(L, hero, mask0, p0) {
  const n = L.ents.length, N = 1 << n, best = new Float64Array(N).fill(-1), prev = new Int8Array(N).fill(-1);
  best[mask0] = p0; let top = -1, at = -1;
  for (let m = mask0; m < N; m++) {
    const p = best[m]; if (p < 0) continue;
    if ((m & L.bossReq) === L.bossReq && p > top) { top = p; at = m; }
    const k = keysIn(L, m);
    for (const e of L.ents) {
      const b = 1 << e.i; if (m & b || (m & e.req) !== e.req) continue;
      const q = gain(hero, e, p, k); if (q > best[m | b]) { best[m | b] = q; prev[m | b] = e.i; }
    }
  }
  const route = []; for (let m = at; m > 0 && m !== mask0;) { const i = prev[m]; if (i < 0) break; route.unshift(i); m &= ~(1 << i); }
  return { top, route };
}
// play one route: pick(options, power) chooses among everything currently winnable
function rollout(L, hero, p, pick) {
  let m = 0;
  for (; ;) {
    const k = keysIn(L, m), o = L.ents.filter(e => !(m >> e.i & 1) && (m & e.req) === e.req && gain(hero, e, p, k) >= 0);
    if (!o.length) break;
    const e = pick(o, p); p = gain(hero, e, p, k); m |= 1 << e.i;
  }
  return (m & L.bossReq) === L.bossReq ? p : 0;
}

function build(f, p0, hero, R) {
  const d = Math.min(f, 10), rows = d < 3 ? 3 : d < 6 ? 4 : 5, want = Math.min(7 + Math.floor((d - 1) * .7), 13);
  const ri = (a, b) => a + Math.floor(R() * (b - a + 1)), pickOf = a => a[Math.floor(R() * a.length)];
  const shuf = a => { for (let i = a.length; i-- > 1;) { const j = ri(0, i);[a[i], a[j]] = [a[j], a[i]]; } return a; };
  const rooms = [], at = {}, W = COLS * PITCH + 1, H = ARENA + rows * PITCH + 1;
  const add = (c, r, par) => { const o = { id: rooms.length, c, r, par, kids: [], x: c * PITCH + 3, y: ARENA + r * PITCH + 3, hw: ri(1, 2), hh: ri(1, 2), deep: par ? par.deep + 1 : 0, used: [] }; rooms.push(o); at[c + ',' + r] = o; par && par.kids.push(o); return o; };
  add(1, rows - 1, null);
  for (let g = 0; rooms.length < want && g < 400; g++) {
    const a = R() < .45 ? rooms[rooms.length - 1] : pickOf(rooms), [dx, dy] = pickOf([[1, 0], [-1, 0], [0, -1], [0, -1], [0, 1]]), c = a.c + dx, r = a.r + dy;
    if (c < 0 || c >= COLS || r < 0 || r >= rows || at[c + ',' + r] || a.kids.length > 2) continue;
    add(c, r, a);
  }
  const tops = rooms.filter(r => r.r === 0); if (!tops.length) return null;
  const gate = tops.sort((a, b) => b.deep - a.deep)[0]; if (!gate.par) return null;
  const spine = new Set(); for (let r = gate; r; r = r.par) spine.add(r);
  const inSub = (r, a) => { for (; r; r = r.par) if (r === a) return true; return false; };
  const leaves = shuf(rooms.filter(r => !r.kids.length && !spine.has(r) && r.par));
  const nSecret = d < 4 ? 1 : 2; if (leaves.length < nSecret) return null;
  const secret = leaves.slice(0, nSecret); secret.forEach(r => r.edge = 'secret');
  let keyRoom = null;
  if (d >= 3) {
    const side = shuf(rooms.filter(r => r.par && !r.edge && !spine.has(r) && !secret.some(s => inSub(s, r)))).slice(0, d >= 5 ? 2 : 1);
    if (side.length < (d >= 5 ? 2 : 1)) return null;
    if (side.length > 1 && (inSub(side[0], side[1]) || inSub(side[1], side[0]))) return null;
    side.forEach(r => r.edge = 'lock');
    const ok = rooms.filter(r => r.par && !r.edge && !side.some(s => inSub(r, s))); if (!ok.length) return null;
    keyRoom = pickOf(ok);
  }
  const ents = [], secrets = [];
  const ent = (o) => { o.i = ents.length; ents.push(o); return o; };
  const spot = r => { const s = shuf([[-1, -1], [1, -1], [-1, 1], [1, 1]]).find(([a, b]) => !r.used.includes(a + ',' + b)); r.used.push(s + ''); return { x: r.x + s[0], y: r.y + s[1] }; };
  // doors, parents first so each requirement mask is complete
  for (const r of rooms) {
    if (!r.par) { r.req = 0; continue; }
    const x = (r.x + r.par.x) / 2, y = (r.y + r.par.y) / 2; r.dx = x; r.dy = y; r.req = r.par.req;
    if (r.edge === 'secret') secrets.push({ x, y, room: r.id });
    else if (r.edge === 'lock') r.req |= 1 << ent({ kind: 'lock', x, y, req: r.par.req, door: 1 }).i;
    else if (R() < .82) r.req |= 1 << ent({ kind: 'mon', x, y, req: r.par.req, door: 1 }).i;
  }
  const mults = d < 2 ? [1.5, 2] : d < 4 ? [1.5, 2, 2] : d < 8 ? [1.5, 1.5, 2, 3] : [1.5, 1.5, 2, 2, 3];
  const gearRooms = [...secret, ...rooms.filter(r => r.edge === 'lock'), ...shuf(rooms.filter(r => r.par && !r.edge && r !== keyRoom))].slice(0, mults.length);
  const ms = shuf(mults.slice()); let slot = R() < .5 ? 0 : 1;
  for (const r of gearRooms) { const lone = !r.kids.length; ent({ kind: 'gear', m: ms.pop(), slot: slot++ % 2 ? 'armor' : 'weapon', req: r.req, ...(lone ? (r.used.push('0,0'), { x: r.x, y: r.y }) : spot(r)) }); }
  if (keyRoom) ent({ kind: 'key', req: keyRoom.req, ...spot(keyRoom) });
  for (const r of shuf(rooms.slice(1))) if (!r.edge || r.edge === 'lock') if (ents.length < 16 && R() < (gearRooms.includes(r) ? .35 : .8)) ent({ kind: 'mon', req: r.req, ...spot(r) });
  if (ents.length > 16 || ents.filter(e => e.kind === 'mon').length < 5) return null;
  const L = { f, W, H, rows, rooms, ents, secrets, gate, spine, bossReq: gate.req, boss: { x: Math.max(5, Math.min(W - 6, gate.x)), y: 3 } };
  // hand out monster numbers along one hidden route, so at least that route always works
  let p = p0, m = 0;
  const setN = (e, p) => e.n = Math.max(1, sig3(p * (R() < .6 ? .14 + R() * .34 : .55 + R() * .38)));
  for (; ;) {
    const k = keysIn(L, m), o = ents.filter(e => !(m >> e.i & 1) && (m & e.req) === e.req && (e.kind !== 'lock' || k > 0)); if (!o.length) break;
    const w = o.map(e => e.kind === 'gear' ? .35 : 1); let t = R() * w.reduce((a, b) => a + b), j = 0; while ((t -= w[j]) > 0 && j < o.length - 1) j++;
    const e = o[j]; if (e.kind === 'mon') { setN(e, p); if (e.n >= p) e.n = p - 1; }
    p = gain(hero, e, p, k); m |= 1 << e.i;
  }
  for (const e of ents) if (e.kind === 'mon' && !e.n) setN(e, p * .7);
  return L;
}

// Boss strength: above what careless routes reach, below what the best route reaches.
function generate(f, p0, seed, hero) {
  let back = null; const share = Math.max(.04, .34 - .035 * (Math.min(f, 10) - 1));
  for (let t = 0; t < 400; t++) {
    const R = rng(seed + t * 7919), L = build(f, p0, hero, R); if (!L) continue;
    const { top } = solve(L, hero, 0, p0); if (top < p0 * 3) continue;
    const v = Array.from({ length: 240 }, () => rollout(L, hero, p0, o => o[Math.floor(R() * o.length)])).sort((a, b) => b - a);
    const grab = rollout(L, hero, p0, o => o.find(e => e.kind === 'gear') || o[0]); // takes every item on sight
    const B = sig3(Math.max(v[Math.floor(share * 240)], grab, top * .55));
    L.boss.n = B; L.top = top; L.luck = v.filter(x => x > B).length / 240;
    if (B < top * .97) return L;
    if (!back && B < top) back = L;
  }
  return back;
}
if (typeof module !== 'undefined') module.exports = { generate, solve, rollout, gain, gearMult, keysIn };
