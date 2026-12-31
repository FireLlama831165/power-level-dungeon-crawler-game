// node --test heavens-wheels/
const test = require('node:test'), assert = require('node:assert'), F = require('./fates.js');
const roll = race => { const c = { id: 'x', name: 'X', race: race.id, seed: 1, pow: [], wins: 0, losses: 0 }; for (const k of F.steps(race).slice(1)) { const s = F.slices(k, race, c.pow), v = s[F.pick(s)].val; if (k === 'pow') c.pow.push(v); else c[k] = k === 'wpn' ? v : F.gradeToValue(v); } return c; };
const mean = (race, k) => F.slices(k, race).reduce((a, s) => a + s.p * s.g, 0);
const duel = (x, y) => { const f = [F.fighter(x), F.fighter(y)]; let t = x.spd >= y.spd ? 0 : 1, n = 0; while (n++ < 400) { const a = f[t], b = f[1 - t]; if (F.upkeep(a).go) F.act(a, b, F.foeMove(a, b)); if (a.hp <= 0) return [1 - t, n]; if (b.hp <= 0) return [t, n]; if (!F.extraTurn(a, b)) t = 1 - t; } return [-1, n]; };

test('every wheel adds up to 100%', () => { for (const r of F.RACES) for (const k of ['race', 'str', 'spd', 'dur', 'skl', 'wpn', 'pow', 'mas']) assert.ok(Math.abs(F.slices(k, r).reduce((a, s) => a + s.p, 0) - 1) < 1e-9); });
test('at least 50 races, weapons and powers, one supreme slice at 0.5% on every wheel, the rest at 1% or more', () => {
  assert.ok(F.RACES.length >= 50 && F.WEAPONS.length >= 50 && F.POWERS.length >= 50); assert.equal(new Set(F.POWERS.map(p => p.name)).size, F.POWERS.length); for (const p of F.POWERS) assert.ok(['none', 'burn', 'stun', 'drain', 'ward', 'all'].includes(p.fx) && /^#[0-9a-f]{6}$/.test(p.c), p.name); assert.equal(new Set(F.RACES.map(r => r.id)).size, F.RACES.length); assert.equal(new Set(F.WEAPONS.map(w => w.name)).size, F.WEAPONS.length);
  assert.ok(Math.abs(Math.min(...F.slices('race').filter(s => s.g < 6).map(s => s.p)) - .01) < 1e-9); assert.deepEqual(F.slices('race').filter(s => s.p < .0099).map(s => [s.g, +s.p.toFixed(9)]), [[6, .005]]); for (const r of F.RACES) for (const k of ['str', 'spd', 'dur', 'skl', 'mas', 'wpn', 'pow']) for (const had of k === 'pow' ? [[], [3]] : [[]]) { const s = F.slices(k, r, had); assert.deepEqual(s.filter(x => x.g === 8).map(x => x.p), [.005], r.id + k); assert.ok(Math.min(...s.filter(x => x.g < 8).map(x => x.p)) >= .01, r.id + k); }
  assert.equal(F.slices('pow', F.raceOf('god'), [F.POWERS.length - 1]).filter(x => x.g === 8).length, 0);
});
test('weapons and powers in old saves keep their place', () => { assert.equal(F.POWERS[0].name, 'Bubbles'); assert.equal(F.POWERS[9].name, 'Lightning'); assert.equal(F.POWERS[15].name, 'Reality'); assert.equal(F.WEAPONS[0].name, 'Bare fists'); assert.equal(F.WEAPONS[10].name, 'Reaper scythe'); assert.equal(F.WEAPONS[15].name, 'Godslayer'); });
test('each stronger tier is rarer, race by race', () => { for (const a of F.RACES) for (const b of F.RACES) if (a.t < b.t) assert.ok(a.w > b.w, a.id + ' ' + b.id); });
test('a stronger tier averages better on every wheel', () => { for (const k of ['str', 'spd', 'dur', 'skl', 'wpn', 'pow', 'mas']) for (let t = 0; t < 6; t++) { const av = q => { const l = F.RACES.filter(r => r.t === q); return l.reduce((a, r) => a + mean(r, k), 0) / l.length; }; assert.ok(av(t + 1) > av(t), k + t); } });
test('a demon is likelier than a goblin to reach any given speed', () => { const at = (id, g) => F.slices('spd', F.raceOf(id)).filter(s => s.g >= g).reduce((a, s) => a + s.p, 0); for (let g = 1; g < 8; g++) assert.ok(at('demon', g) > at('goblin', g)); console.log('swift or better: demon', at('demon', 3).toFixed(3), 'goblin', at('goblin', 3).toFixed(3)); });
test('grade and value round-trip', () => { for (let g = 0; g < 9; g++) for (const r of [0, .5, .9999]) assert.equal(F.gradeOf(F.gradeToValue(g, r)), g); });
test('a second power never repeats the first', () => { for (let i = 0; i < 500; i++) { const c = roll(F.raceOf('god')); assert.equal(new Set(c.pow).size, 2); } });
test('damaged saves are rejected', () => { assert.equal(F.cleanChampion({ race: 'nope' }), null); assert.equal(F.cleanChampion(null), null); assert.ok(F.cleanChampion(F.GATEKEEPER)); });
test('fights end, and strength usually tells', () => {
  let turns = 0, worst = 0, up = 0, n = 4000; for (let i = 0; i < n; i++) { const s = F.slices('race'), a = roll(F.raceOf(s[F.pick(s)].val)), b = roll(F.raceOf(s[F.pick(s)].val)), [w, t] = duel(a, b); assert.notEqual(w, -1); turns += t; worst = Math.max(worst, t); up += (F.powerLevel(a) >= F.powerLevel(b)) === (w === 0); }
  console.log('avg turns', (turns / n).toFixed(1), 'longest', worst, 'stronger wins', (up / n).toFixed(2)); assert.ok(up / n > .6);
});
test('average power level by race (report)', () => { for (const r of F.RACES) { let s = 0; for (let i = 0; i < 400; i++) s += F.powerLevel(roll(r)); console.log(r.name.padEnd(14), Math.round(s / 400)); } });
