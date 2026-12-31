// node --test heavens-wheels/
const test = require('node:test'), assert = require('node:assert'), F = require('./fates.js');
const roll = race => { const c = { id: 'x', name: 'X', race: race.id, seed: 1, pow: [], wins: 0, losses: 0 }; for (let i = 1, k; (k = F.steps(race, c)[i]); i++) { const s = F.slices(k, F.raceFor(c), c.pow), v = s[F.pick(s)].val; if (k === 'pow') c.pow.push(v); else c[k] = ['var', 'trt', 'wpn', 'enc', 'enc2', 'abs', 'frc'].includes(k) ? v : F.gradeToValue(v); } return c; };
const mean = (race, k) => F.slices(k, race).reduce((a, s) => a + s.p * s.g, 0);
const duel = (x, y) => { const f = [F.fighter(x), F.fighter(y)]; let t = x.spd >= y.spd ? 0 : 1, n = 0; while (n++ < 400) { const a = f[t], b = f[1 - t]; if (F.upkeep(a).go) F.act(a, b, F.foeMove(a, b)); if (a.hp <= 0) return [1 - t, n]; if (b.hp <= 0) return [t, n]; if (!F.extraTurn(a, b)) t = 1 - t; } return [-1, n]; };

test('every wheel adds up to 100%', () => { for (const r of F.RACES) for (const k of ['race', 'str', 'spd', 'dur', 'skl', 'wpn', 'pow', 'mas', 'abs', 'frc']) assert.ok(Math.abs(F.slices(k, r).reduce((a, s) => a + s.p, 0) - 1) < 1e-9); });
test('at least 50 races, weapons and powers, one supreme slice at 0.5% on every wheel (10% for One Above All), the rest at 1% or more', () => {
  assert.ok(F.RACES.length >= 50 && F.WEAPONS.length >= 50 && F.POWERS.length >= 50); assert.equal(new Set(F.POWERS.map(p => p.name)).size, F.POWERS.length); for (const p of F.POWERS) assert.ok(['none', 'burn', 'stun', 'drain', 'ward', 'all'].includes(p.fx) && /^#[0-9a-f]{6}$/.test(p.c), p.name); assert.equal(new Set(F.RACES.map(r => r.id)).size, F.RACES.length); assert.equal(new Set(F.WEAPONS.map(w => w.name)).size, F.WEAPONS.length);
  assert.ok(Math.abs(Math.min(...F.slices('race').filter(s => s.g < 6).map(s => s.p)) - .01) < 1e-9); assert.deepEqual(F.slices('race').filter(s => s.p < .0099).map(s => [s.g, +s.p.toFixed(9)]), [[6, .005]]); for (const r of F.RACES) for (const k of ['str', 'spd', 'dur', 'skl', 'mas', 'wpn', 'pow', 'abs', 'frc']) for (const had of k === 'pow' ? [[], [3]] : [[]]) { const s = F.slices(k, r, had); assert.deepEqual(s.filter(x => x.g === 8).map(x => x.p), [r.id === 'oneabove' ? .1 : .005], r.id + k); assert.ok(Math.abs(s.reduce((a, x) => a + x.p, 0) - 1) < 1e-9, r.id + k); assert.ok(Math.min(...s.filter(x => x.g < 8).map(x => x.p)) >= .01, r.id + k); }
  assert.equal(F.slices('pow', F.raceOf('god'), [F.POWERS.length - 1]).filter(x => x.g === 8).length, 0);
});
test('weapons and powers in old saves keep their place', () => { assert.equal(F.POWERS[0].name, 'Bubbles'); assert.equal(F.POWERS[9].name, 'Lightning'); assert.equal(F.POWERS[15].name, 'Reality'); assert.equal(F.WEAPONS[0].name, 'Bare fists'); assert.equal(F.WEAPONS[10].name, 'Reaper scythe'); assert.equal(F.WEAPONS[15].name, 'Godslayer'); });
test('each stronger tier is rarer, race by race', () => { for (const a of F.RACES) for (const b of F.RACES) if (a.t < b.t) assert.ok(a.w > b.w, a.id + ' ' + b.id); });
test('a stronger tier averages better on every wheel', () => { for (const k of ['str', 'spd', 'dur', 'skl', 'wpn', 'pow', 'mas', 'abs', 'frc']) for (let t = 0; t < 6; t++) { const av = q => { const l = F.RACES.filter(r => r.t === q); return l.reduce((a, r) => a + mean(r, k), 0) / l.length; }; assert.ok(av(t + 1) > av(t), k + t); } });
test('a demon is likelier than a goblin to reach any given speed', () => { const at = (id, g) => F.slices('spd', F.raceOf(id)).filter(s => s.g >= g).reduce((a, s) => a + s.p, 0); for (let g = 1; g < 8; g++) assert.ok(at('demon', g) > at('goblin', g)); console.log('swift or better: demon', at('demon', 3).toFixed(3), 'goblin', at('goblin', 3).toFixed(3)); });
test('grade and value round-trip', () => { for (let g = 0; g < 9; g++) for (const r of [0, .5, .9999]) assert.equal(F.gradeOf(F.gradeToValue(g, r)), g); });
test('a second power never repeats the first', () => { for (let i = 0; i < 500; i++) { const c = roll(F.raceOf('god')); assert.equal(new Set(c.pow).size, 2); } });
test('legendary weapons: every one has its own effect, and it pays off', () => {
  for (const w of F.WEAPONS) assert.equal(!!w.fx, w.g >= 5 || w.name === 'Sting', w.name); const fx = F.WEAPONS.filter(w => w.fx); assert.equal(new Set(fx.map(w => w.fx.t)).size, fx.length);
  const mk = (n, race) => ({ id: 'x', name: 'X', race, seed: 1, str: 50, spd: 50, dur: 50, skl: 50, mas: 50, wpn: F.WEAPONS.findIndex(w => w.name === n), pow: [6], wins: 0, losses: 0 }), N = 3000;
  const rate = (n, foe = 'human') => { let k = 0; for (let i = 0; i < N; i++) { const flip = i % 2, r = flip ? duel(mk('Iron spear', foe), mk(n, 'human'))[0] : duel(mk(n, 'human'), mk('Iron spear', foe))[0]; k += r === flip; } return k / N; };
  const by = {}; for (const w of [...fx].sort((a, b) => a.g - b.g)) { const r = rate(w.name, w.name === 'Godslayer' ? 'demon' : 'human'); console.log(`grade ${w.g + 1} ${w.name.padEnd(18)} beats an iron spear ${(r * 100).toFixed(0)}%`); assert.ok(r > .53, w.name + r); (by[w.g] ??= []).push(r); }
  const av = Object.values(by).map(l => l.reduce((a, b) => a + b) / l.length); console.log('average by grade', av.map(x => x.toFixed(2)).join(' ')); for (let i = 1; i < av.length; i++) assert.ok(av[i] > av[i - 1]);
});
test('nobody is stunned twice running', () => { const m = F.WEAPONS.findIndex(w => w.name === 'Mjolnir'), a = F.fighter({ ...F.GATEKEEPER, wpn: m }), b = F.fighter(F.GATEKEEPER); b.stun = true; assert.equal(F.upkeep(b).go, false); for (let i = 0; i < 50; i++) { b.hp = b.max; a.turns = 0; F.act(a, b, 'strike', () => .3); assert.equal(b.stun, false); } assert.equal(F.upkeep(b).go, true); a.turns = 0; F.act(a, b, 'strike', () => .3); assert.equal(b.stun, true); });
test('the abyss: 25 forces, silent for the weak, loud for the strong', () => {
  assert.equal(F.FORCES.length, 25); assert.equal(new Set(F.FORCES.map(f => f.name)).size, 25); assert.equal(new Set(F.FORCES.map(f => f.t)).size, 25);
  let q = 1; for (let t = 0; t < 7; t++) { const r = F.RACES.find(r => r.t === t), s = F.slices('abs', r), f = F.slices('frc', r), none = s.find(x => x.g === 0).p, top = l => l.filter(x => x.g > 4).reduce((a, x) => a + x.p, 0); assert.ok(t > 5 ? none <= q + 1e-9 : none < q, r.id); q = none; console.log(`${r.name.padEnd(14)} no force ${(none * 100).toFixed(1)}%  strong call ${(top(s) * 100).toFixed(1)}%  top-grade force ${(top(f) * 100).toFixed(1)}%`); }
  const god = F.raceOf('god'); assert.ok(!F.steps(god, { abs: 0 }).includes('frc') && F.steps(god, { abs: 3 }).at(-1) === 'frc');
  assert.equal(F.cleanChampion(F.GATEKEEPER).abs, 0); assert.equal(F.cleanChampion({ ...F.GATEKEEPER, abs: 4, frc: 99 }).abs, 0); assert.equal(F.cleanChampion({ ...F.GATEKEEPER, abs: 4, frc: 24 }).frc, 24); assert.equal(F.powerLevel(F.GATEKEEPER), 385);
  const c = { ...F.GATEKEEPER, abs: 4 }; F.FORCES.forEach((_, frc) => { let w = 0; for (let i = 0; i < 1500; i++) w += duel(i % 2 ? { ...c, frc } : F.GATEKEEPER, i % 2 ? F.GATEKEEPER : { ...c, frc })[0] === (i % 2 ? 0 : 1); assert.ok(w / 1500 > .55, F.FORCES[frc].name + w); });
});
test('auto fight picks better moves than the ordinary opponent, and picks them quickly', () => {
  const F1 = { ...F.GATEKEEPER, str: 50, spd: 50, dur: 60, skl: 50, mas: 60, wpn: 4, pow: [6, 3], abs: 5, frc: 9 }; let w = 0, n = 400, calls = 0; const t0 = Date.now();
  for (let g = 0; g < n; g++) { const f = [F.fighter(F1), F.fighter(F1)]; let t = g % 2; for (;;) { const a = f[t], b = f[1 - t]; if (F.upkeep(a).go) { const m = t ? F.foeMove(a, b) : (calls++, F.bestMove(a, b, 60)); assert.ok(F.movesOf(a).includes(m)); F.act(a, b, m); } if (a.hp <= 0 || b.hp <= 0) break; if (!F.extraTurn(a, b)) t = 1 - t; } w += f[0].hp > 0; }
  console.log('auto beats the ordinary opponent', (w / n * 100).toFixed(0) + '%', 'at 60 tries', ((Date.now() - t0) / calls).toFixed(1), 'ms a move'); assert.ok(w / n > .54);
});
test('rebalanced forces sit between the grades around them', () => {
  const B = [[55, 55, 60, 55, 60, 4, [6, 3]], [85, 30, 85, 50, 40, 12, [0]], [40, 90, 35, 70, 75, 20, [9, 14]], [30, 40, 50, 35, 30, 2, [1]], [95, 90, 95, 90, 95, 30, [20, 30]]].map(([str, spd, dur, skl, mas, wpn, pow]) => ({ ...F.GATEKEEPER, str, spd, dur, skl, mas, wpn, pow }));
  const win = F.FORCES.map((_, frc) => { let w = 0, n = 1500; for (const b of B) for (let i = 0; i < n; i++) w += duel(i % 2 ? { ...b, abs: 4, frc } : b, i % 2 ? b : { ...b, abs: 4, frc })[0] === (i % 2 ? 0 : 1); return w / n / B.length; });
  const avg = g => { const l = win.filter((_, i) => F.FORCES[i].g === g); return l.reduce((a, x) => a + x, 0) / l.length; };
  for (const n of ['Event Horizon', 'Hollow Star', 'Dying Universe', 'Aurora Mantle', 'Raven Omen']) { const i = F.FORCES.findIndex(f => f.name === n), g = F.FORCES[i].g; console.log(n, (win[i] * 100).toFixed(0) + '%, grade below', (avg(g - 1) * 100).toFixed(0) + '%, above', (avg(g + 1) * 100).toFixed(0) + '%'); assert.ok(win[i] > avg(g - 1) && win[i] < avg(g + 1), n); }
});
test('nobody can guard two turns running', () => {
  const a = F.fighter(F.GATEKEEPER), b = F.fighter(F.GATEKEEPER); a.hp = 5; F.act(a, b, 'guard'); assert.ok(!F.movesOf(a).includes('guard')); for (let i = 0; i < 300; i++) assert.notEqual(F.foeMove(a, b), 'guard');
  F.act(a, b, 'strike'); assert.ok(F.movesOf(a).includes('guard'));
});
test('two perfect healers still finish their fight', () => {
  const H = { ...F.GATEKEEPER, str: 60, spd: 60, dur: 70, skl: 60, mas: 70, wpn: 40, pow: [3, 6], abs: 7, frc: 21 }; let worst = 0;
  for (let g = 0; g < 25; g++) { const f = [F.fighter(H), F.fighter(H)]; let t = 0, n = 0; for (; n < 200; n++) { const a = f[t], b = f[1 - t]; if (F.upkeep(a).go) F.act(a, b, F.bestMove(a, b, 25)); if (a.hp <= 0 || b.hp <= 0) break; if (!F.extraTurn(a, b)) t = 1 - t; } worst = Math.max(worst, n); }
  console.log('longest healer duel', worst); assert.ok(worst < 80);
});
test('variants: six for every legendary race and above, the rarer the luckier', () => {
  const names = []; for (const r of F.RACES) {
    const s = F.slices('var', r), V = F.VARIANTS[r.id]; const has = r.t >= 4 || r.id === 'angel' || r.id === 'demon'; assert.equal(!!V, has, r.id); assert.equal(F.steps(r).includes('var'), has); if (!V) { assert.equal(s.length, 0); continue; } names.push(...V.map(v => v.name));
    assert.equal(s.length, 6); assert.ok(Math.abs(s.reduce((a, x) => a + x.p, 0) - 1) < 1e-9); assert.deepEqual(s.filter(x => x.g === 8).map(x => x.p), [r.t === 6 ? .1 : .005]); assert.ok(s.every(x => x.g === 8 || x.p >= .01));
    const by = s.slice().sort((a, b) => a.val - b.val); for (let i = 1; i < 5; i++) assert.ok(by[i].p < by[i - 1].p, r.id + i);
    const luck = i => ['str', 'spd', 'dur', 'skl', 'mas', 'wpn', 'pow', 'abs', 'frc'].reduce((a, k) => a + mean(F.raceFor({ race: r.id, var: i }), k), 0); for (let i = 1; i < 6; i++) assert.ok(luck(i) > luck(i - 1), V[i].name);
    for (let i = 0; i < 6; i++) for (const k of ['str', 'wpn', 'pow', 'abs', 'frc']) { const q = F.slices(k, F.raceFor({ race: r.id, var: i })); assert.ok(Math.abs(q.reduce((a, x) => a + x.p, 0) - 1) < 1e-9 && q.every(x => x.g === 8 || x.p >= .01 - 1e-12)); }
  }
  assert.equal(names.length, 78); assert.equal(new Set(names).size, 78);
  const p = { ...F.GATEKEEPER, race: 'primordial' }; assert.equal(F.cleanChampion(p).var, undefined); assert.equal(F.cleanChampion({ ...p, var: 4 }).var, 4); assert.equal(F.cleanChampion({ ...p, var: 40 }).var, undefined); assert.equal(F.cleanChampion({ ...F.GATEKEEPER, race: 'human', var: 1 }).var, undefined); assert.equal(F.raceFor({ race: 'primordial', var: 4 }).name, 'Void Primordial');
});
test('traits: every race has its own wheel, more of it is luckier, and heights suit the race', () => {
  for (const r of F.RACES) {
    const T = F.TRAITS[r.id], s = F.slices('trt', r); assert.ok(T && ['age', 'size', 'mark'].includes(T.kind), r.id); assert.equal(new Set(T.list).size, 9, r.id); assert.ok(T.list.every(l => l && !/NaN|undefined|#/.test(l)), r.id); assert.ok(F.steps(r).includes('trt')); assert.ok(T.best.every(k => ['str', 'spd', 'dur', 'skl', 'mas', 'wpn', 'pow'].includes(k)));
    assert.equal(s.length, 9); assert.ok(Math.abs(s.reduce((a, x) => a + x.p, 0) - 1) < 1e-9); assert.deepEqual(s.filter(x => x.g === 8).map(x => x.p), [r.t === 6 ? .1 : .005]); assert.ok(s.every(x => x.g === 8 || x.p >= .01));
    for (const k of T.best) for (let i = 1; i < 9; i++) assert.ok(mean(F.raceFor({ race: r.id, trt: i }), k) > mean(F.raceFor({ race: r.id, trt: i - 1 }), k), r.id + k + i);
    for (let i = 0; i < 9; i++) for (const k of T.best) { const q = F.slices(k, F.raceFor({ race: r.id, trt: i, var: 5 })); assert.ok(Math.abs(q.reduce((a, x) => a + x.p, 0) - 1) < 1e-9 && q.every(x => x.g === 8 || x.p >= .01 - 1e-12)); }
  }
  const inch = l => { const m = /^(\d+)\u2032(\d+)\u2033$/.exec(l); return m ? m[1] * 12 + +m[2] : parseFloat(l) * 12; }, H = id => F.TRAITS[id].list.map(inch); assert.ok(H('ewok').at(-1) < H('human')[0] && H('human')[6] < H('wookiee')[2] && H('ewok').at(-1) < H('wookiee')[0] && H('wookiee').at(-2) < H('giant')[0] && H('giant')[7] < H('titan')[0]);
  assert.equal(F.cleanChampion(F.GATEKEEPER).trt, undefined); assert.equal(F.cleanChampion({ ...F.GATEKEEPER, trt: 8 }).trt, 8); assert.equal(F.cleanChampion({ ...F.GATEKEEPER, trt: 9 }).trt, undefined);
});
test('tournaments: brackets fill, seeds stay apart, and bad saves are dropped', () => {
  for (const n of F.CUP_SIZES) {
    const o = F.seedOrder(n); assert.deepEqual([...o].sort((a, b) => a - b), [...Array(n).keys()]); assert.ok(o.indexOf(0) < n / 2 !== o.indexOf(1) < n / 2); for (let i = 0; i < n; i += 2) assert.equal(o[i] + o[i + 1], n - 1);
    const t = Array.from({ length: n }, (_, i) => F.rollChampion('guest-' + i)), w = []; assert.ok(t.every(c => c && c.pow.length && F.TRAITS[c.race].list[c.trt])); let m, k = 0;
    while ((m = F.cupMatch(n, w))) { assert.ok(t[m.a] && t[m.b] && m.a !== m.b); assert.ok(!w.slice(-m.i || w.length).includes(undefined)); const s = F.settleFight([F.fighter(t[m.a]), F.fighter(t[m.b])]); w.push(s ? m.b : m.a); assert.ok(F.cleanCup({ size: n, t, w })); k++; }
    assert.equal(k, n - 1); assert.equal(F.cupRounds(n, w).at(-1)[0], w.at(-1));
    assert.equal(F.cleanCup({ size: n, t: t.slice(1), w }), null); assert.equal(F.cleanCup({ size: n, t, w: [n - 1] }), null); assert.equal(F.cleanCup({ size: n, t, w: [...w, 0] }), null);
  }
  for (const b of [null, 3, {}, { size: 5, t: [], w: [] }, { size: 4, t: [1, 2, 3, 4], w: [] }]) assert.equal(F.cleanCup(b), null); assert.equal(F.cleanChampion(F.GATEKEEPER).cups, 0);
});
test('unique powers: the rarest traits and variants each grant one, and every one helps', () => {
  const names = new Set(), dup = n => { assert.ok(!names.has(n), n); names.add(n); };
  for (const r of F.RACES) {
    const size = F.TRAITS[r.id].kind === 'size'; assert.equal(!!F.GIFTS[r.id], !size, r.id); for (let i = 0; i < 9; i++) assert.equal(!!F.giftOf({ race: r.id, trt: i }), !size && i > 5); assert.equal(F.giftOf({ race: r.id }), null);
    if (!size) for (const n of new Set(F.GIFTS[r.id].map(g => g.name))) dup(n); (F.VARIANTS[r.id] || []).forEach((v, i) => { assert.equal(!!v.own, i > 2, v.name); if (v.own) dup(v.own.name); });
  }
  const B = [[55, 55, 60, 55, 60, 4, [6, 3]], [85, 30, 85, 50, 40, 12, [0]], [40, 90, 35, 70, 75, 20, [9, 14]], [90, 85, 90, 85, 90, 30, [20, 30]]].map(([str, spd, dur, skl, mas, wpn, pow]) => ({ ...F.GATEKEEPER, str, spd, dur, skl, mas, wpn, pow }));
  const rate = x => { let w = 0, n = 600; for (const b of B) { const p = { ...b, race: x.race }, q = { ...b, ...x }; for (let i = 0; i < n; i++) w += duel(i % 2 ? q : p, i % 2 ? p : q)[0] === (i % 2 ? 0 : 1); } return w / n / B.length; }, out = [[], []];
  for (const r of F.RACES) { if (F.GIFTS[r.id] && r.id !== 'dwarf') out[0].push([F.GIFTS[r.id][0].name, [6, 7, 8].map(trt => rate({ race: r.id, trt }))]); if (F.VARIANTS[r.id]) out[1].push([F.VARIANTS[r.id].slice(3).map(v => v.own.name).join(', '), [3, 4, 5].map(v => rate({ race: r.id, var: v }))]); }
  for (const l of out) for (const [n, w] of l) { if (process.env.SHOW) console.log(n, w.map(x => (x * 100).toFixed(0)).join(' ')); assert.ok(w[0] > .55 && w[0] < .93 && w[2] > w[1] && w[1] > w[0], n + w); }
});
test('enchantments: finer weapons and stronger races enchant better, and Dwarves match the One Above All', () => {
  const E = (race, wpn) => F.slices('enc', F.raceFor({ race, wpn })), av = s => s.reduce((a, x) => a + x.p * x.g, 0), at = g => F.WEAPONS.findIndex(w => w.g === g); assert.equal(new Set(F.ENCHANTS.map(e => e.name)).size, F.ENCHANTS.length);
  for (const r of F.RACES) for (let g = 0; g < 9; g++) { const s = E(r.id, at(g)); assert.ok(Math.abs(s.reduce((a, x) => a + x.p, 0) - 1) < 1e-9); assert.ok(s.every(x => x.g === 8 || x.p >= .01 - 1e-12)); assert.deepEqual(s.filter(x => x.g === 8).map(x => x.p), [r.t === 6 || r.id === 'dwarf' ? .1 : .005]); if (g) assert.ok(av(s) > av(E(r.id, at(g - 1))), r.id + g); assert.equal(F.steps(r)[F.steps(r).indexOf('wpn') + 1], 'enc'); }
  for (let g = 0; g < 9; g++) { const by = s => Array.from({ length: 9 }, (_, q) => s.filter(x => x.g === q).reduce((a, x) => a + x.p, 0)), d = by(E('dwarf', at(g))); by(E('oneabove', at(g))).forEach((p, q) => assert.ok(Math.abs(p - d[q]) < .04, `grade ${q}: ${p} ${d[q]}`)); for (const r of F.RACES) for (const x of E(r.id, at(g))) if (x.g) assert.equal(F.ENCHANTS[x.val].dwarf, r.id === 'dwarf'); const tier = ['human', 'elf', 'vampire', 'demon', 'titan', 'god', 'oneabove'].map(r => av(E(r, at(g)))); for (let i = 1; i < 7; i++) assert.ok(tier[i] > tier[i - 1]); assert.equal(av(E('elf', at(g))), av(E('orc', at(g)))); }
  if (process.env.SHOW) for (const r of ['human', 'elf', 'demon', 'god', 'dwarf']) console.log('ENC', r, [0, 4, 7].map(g => { const s = E(r, at(g)), q = f => (s.filter(f).reduce((a, x) => a + x.p, 0) * 100).toFixed(0) + '%'; return `weapon grade ${g + 1}: none ${q(x => !x.g)} top ${q(x => x.g > 5)}`; }).join('; '));
  const b = { ...F.GATEKEEPER, str: 60, spd: 55, dur: 60, skl: 60, mas: 55, pow: [6] }, sets = [[], []]; assert.equal(F.ENCHANTS.filter(e => e.g && !e.dwarf).length, 20); assert.equal(new Set(F.ENCHANTS.map(e => e.t)).size, 37); F.ENCHANTS.forEach((e, enc) => { if (!enc) return; let w = 0; const n = 3000; for (let i = 0; i < n; i++) w += duel(i % 2 ? { ...b, enc } : b, i % 2 ? b : { ...b, enc })[0] === (i % 2 ? 0 : 1); (sets[+e.dwarf][e.g] ??= []).push(w / n); if (process.env.SHOW) console.log('ENC', e.dwarf ? 'D' : 'N', e.g + 1, e.name, (w / n * 100).toFixed(0) + '%'); });
  for (const by of sets) { const m = by.map(l => l.reduce((a, x) => a + x) / l.length); for (let g = 2; g < 9; g++) assert.ok(m[g] > m[g - 1], 'grade ' + g + m); assert.ok(m[1] > .5); }
  // Dwarves with a long beard spin twice: never the same one, never nothing, and luckier the longer it is
  let last = 0; for (const trt of [6, 7, 8]) { assert.ok(F.steps(F.raceOf('dwarf'), { trt }).includes('enc2')); for (let enc = 0; enc < 17; enc++) { const s = F.slices('enc2', F.raceFor({ race: 'dwarf', trt, wpn: 4, enc })); assert.ok(Math.abs(s.reduce((a, x) => a + x.p, 0) - 1) < 1e-9 && s.every(x => x.g > 0 && x.val !== enc && x.p >= .01 - 1e-12)); if (enc === 1) { assert.ok(av(s) > last); last = av(s); } } }
  assert.ok(!F.steps(F.raceOf('dwarf'), { trt: 5 }).includes('enc2') && !F.steps(F.raceOf('elf'), { trt: 8 }).includes('enc2'));
  const D = { ...F.GATEKEEPER, race: 'dwarf', enc: 3 }; assert.equal(F.cleanChampion({ ...D, trt: 7 }).enc2, undefined); assert.equal(F.cleanChampion({ ...D, trt: 7, enc2: 5 }).enc2, 5); assert.equal(F.cleanChampion({ ...D, trt: 2, enc2: 5 }).enc2, undefined); assert.deepEqual([F.fighter({ ...D, trt: 6, enc2: 5 }).W].map(W => [W.burn, W.drain])[0], [.18, .15]);
  for (let i = 0; i < 300; i++) { const c = F.rollChampion('guest-1', 'dwarf'); assert.equal(c.enc2 !== undefined, c.trt > 5); if (c.enc2) assert.notEqual(c.enc2, c.enc); }
  assert.equal(F.cleanChampion(F.GATEKEEPER).enc, undefined); assert.equal(F.cleanChampion({ ...F.GATEKEEPER, enc: 16 }).enc, 16); assert.equal(F.cleanChampion({ ...F.GATEKEEPER, enc: 99 }).enc, undefined);
});
test('champions from before enchantments get one fair spin that never changes', () => {
  for (const [race, wpn, trt] of [['goblin', 0, 2], ['god', 30, 2], ['dwarf', 4, 7]]) {
    const n = 20000, got = {}, base = { ...F.GATEKEEPER, race, wpn, trt }; for (let i = 0; i < n; i++) { const c = { ...base, id: 'm' + (1e9 + i * 7919).toString(36) }; assert.ok(F.enchantOld(c)); got[c.enc] = (got[c.enc] || 0) + 1; assert.equal(c.enc2 !== undefined, race === 'dwarf'); if (c.enc2) assert.notEqual(c.enc, c.enc2); }
    for (const s of F.slices('enc', F.raceFor({ race, wpn, trt }))) assert.ok(Math.abs((got[s.val] || 0) / n - s.p) < .015, race + s.label);
  }
  const a = { ...F.GATEKEEPER, id: 'old1' }, b = { ...a }; F.enchantOld(a); F.enchantOld(b); assert.equal(a.enc, b.enc); assert.equal(F.enchantOld(a), false); assert.equal(F.cleanChampion(a).enc, a.enc);
  const none = { ...F.GATEKEEPER, enc: 0 }; assert.equal(F.enchantOld(none), false);
});
test('damaged saves are rejected', () => { assert.equal(F.cleanChampion({ race: 'nope' }), null); assert.equal(F.cleanChampion(null), null); assert.ok(F.cleanChampion(F.GATEKEEPER)); });
test('fights end, and strength usually tells', () => {
  let turns = 0, worst = 0, up = 0, n = 4000; for (let i = 0; i < n; i++) { const s = F.slices('race'), a = roll(F.raceOf(s[F.pick(s)].val)), b = roll(F.raceOf(s[F.pick(s)].val)), [w, t] = duel(a, b); assert.notEqual(w, -1); turns += t; worst = Math.max(worst, t); up += (F.powerLevel(a) >= F.powerLevel(b)) === (w === 0); }
  console.log('avg turns', (turns / n).toFixed(1), 'longest', worst, 'stronger wins', (up / n).toFixed(2)); assert.ok(up / n > .6);
});
test('average power level by race (report)', () => { for (const r of F.RACES) { let s = 0; for (let i = 0; i < 400; i++) s += F.powerLevel(roll(r)); console.log(r.name.padEnd(14), Math.round(s / 400)); } });
