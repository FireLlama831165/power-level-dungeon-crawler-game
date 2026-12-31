// Rules only, no drawing: races, wheels, odds, power level and combat. Also runs in Node (see fates.test.js).
const TIERS = ['Common', 'Uncommon', 'Rare', 'Epic', 'Legendary', 'Mythic'];
// Where each tier's stat wheels are centred, on the 0-7 grade scale. Raise a number to make that tier luckier.
const TIER_MU = [1.1, 2.1, 3.1, 4.4, 5.5, 6.6];
// w: share of the race wheel in percent. lean: per-stat nudge on top of the tier (str, spd, dur, skl, mas, wpn, pow)
const RACES = [
  { id: 'human', name: 'Human', t: 0, w: 14, lean: { skl: .4, wpn: .3 } },
  { id: 'goblin', name: 'Goblin', t: 0, w: 14, lean: { spd: .3, str: -.4 } },
  { id: 'kobold', name: 'Kobold', t: 0, w: 12, lean: { spd: .2, dur: -.3 } },
  { id: 'halfling', name: 'Halfling', t: 0, w: 10, lean: { skl: .3, str: -.5 } },
  { id: 'skeleton', name: 'Skeleton', t: 0, w: 9, lean: { wpn: .3, dur: -.4, pow: .3 } },
  { id: 'elf', name: 'Elf', t: 1, w: 6.5, lean: { spd: .5, mas: .5, str: -.4 } },
  { id: 'dwarf', name: 'Dwarf', t: 1, w: 6.5, lean: { dur: .5, wpn: .5, spd: -.4 } },
  { id: 'orc', name: 'Orc', t: 1, w: 6, lean: { str: .6, dur: .3, mas: -.4 } },
  { id: 'wolfkin', name: 'Wolfkin', t: 1, w: 5, lean: { spd: .6, str: .2, mas: -.3 } },
  { id: 'vampire', name: 'Vampire', t: 2, w: 3, lean: { spd: .5, mas: .4, dur: -.2 } },
  { id: 'giant', name: 'Giant', t: 2, w: 3, lean: { str: .7, dur: .6, spd: -.5 } },
  { id: 'djinn', name: 'Djinn', t: 2, w: 2.4, lean: { pow: .8, mas: .7, wpn: -.4 } },
  { id: 'naga', name: 'Naga', t: 2, w: 2, lean: { skl: .5, spd: .2 } },
  { id: 'demon', name: 'Demon', t: 3, w: 1.6, lean: { str: .3, spd: .4, pow: .3 } },
  { id: 'angel', name: 'Angel', t: 3, w: 1.5, lean: { spd: .4, skl: .3, wpn: .3 } },
  { id: 'dragonborn', name: 'Dragonborn', t: 3, w: 1.4, lean: { str: .4, dur: .5 } },
  { id: 'titan', name: 'Titan', t: 4, w: .7, lean: { str: .8, dur: .8, spd: -.3 } },
  { id: 'seraph', name: 'Seraph', t: 4, w: .6, lean: { spd: .5, mas: .5, pow: .4 } },
  { id: 'dragon', name: 'Elder Dragon', t: 4, w: .5, lean: { str: .5, pow: .5, dur: .4 } },
  { id: 'god', name: 'God', t: 5, w: .3, lean: {} }
];
const STATS = {
  str: ['Feeble', 'Average', 'Strong', 'Mighty', 'Monstrous', 'Colossal', 'Earthshaking', 'World-breaking'],
  spd: ['Sluggish', 'Steady', 'Quick', 'Swift', 'Blurring', 'Sonic', 'Lightning', 'Light speed'],
  dur: ['Paper-thin', 'Sturdy', 'Tough', 'Ironclad', 'Stoneborn', 'Diamond', 'Unbreakable', 'Immortal'],
  skl: ['Flailing', 'Brawler', 'Trained', 'Seasoned', 'Veteran', 'Master', 'Grandmaster', 'War saint'],
  mas: ['Clueless', 'Novice', 'Apprentice', 'Adept', 'Expert', 'Master', 'Archmage', 'Transcendent']
};
// g: grade 0-7, k: the shape the sprite holds
const WEAPONS = [
  ['Bare fists', 0, 'fist'], ['Rusty dagger', 0, 'dagger'], ['Wooden club', 1, 'club'], ['Short sword', 1, 'sword'], ['Iron spear', 2, 'spear'], ['Hunting bow', 2, 'bow'],
  ['Battle axe', 3, 'axe'], ['Warhammer', 3, 'hammer'], ['Moon katana', 4, 'katana'], ['Runed greatsword', 4, 'great'], ['Reaper scythe', 5, 'scythe'], ['Flame sword', 5, 'flame'],
  ['Storm trident', 6, 'trident'], ['Dragonbone axe', 6, 'boneaxe'], ['Lance of dawn', 7, 'lance'], ['Godslayer', 7, 'godslayer']
].map(([name, g, k]) => ({ name, g, k }));
// fx: what it does in a fight, c: its colour
const POWERS = [
  ['Bubbles', 0, 'none', '#7fd8f0'], ['Candlelight', 0, 'burn', '#ffc860'], ['Breeze', 1, 'none', '#a8e6cf'], ['Healing touch', 1, 'drain', '#6fdc8c'], ['Illusions', 2, 'stun', '#e59af0'], ['Stone skin', 2, 'ward', '#b59a78'],
  ['Fire', 3, 'burn', '#ff6a2a'], ['Ice', 3, 'stun', '#8fe4ff'], ['Shadow', 4, 'drain', '#6b4aa0'], ['Lightning', 4, 'stun', '#ffe94a'], ['Blood magic', 5, 'drain', '#d42646'], ['Gravity', 5, 'stun', '#8a6cff'],
  ['Holy light', 6, 'burn', '#fff0a0'], ['Soul command', 6, 'drain', '#5fe0b0'], ['Time', 7, 'stun', '#4ac8d8'], ['Reality', 7, 'ward', '#ff7ad0']
].map(([name, g, fx, c]) => ({ name, g, fx, c }));
const FX_TEXT = { none: 'No side effect', burn: 'Burns for two turns', stun: 'May cost the enemy a turn', drain: 'Heals you for part of the damage', ward: 'Shields you from the next blow' };

const raceOf = id => RACES.find(r => r.id === id);
const muOf = (race, key) => TIER_MU[race.t] + (race.lean[key] || 0);
// chance of each grade: a bell curve around the race's centre, with a sliver of hope (or doom) at every grade
const gradeOdds = (mu, sd = 1.35) => { const w = Array.from({ length: 8 }, (_, i) => Math.exp(-((i - mu) ** 2) / (2 * sd * sd)) + .003), s = w.reduce((a, b) => a + b); return w.map(x => x / s); };
// spreads neighbours apart so that good and bad slices alternate round the wheel
const shuffleOrder = n => { const h = Math.ceil(n / 2), o = []; for (let i = 0; i < h; i++) { o.push(i); if (i + h < n) o.push(i + h); } return o; };

// The slices of one wheel: [{label, p, g, val}], where p sums to 1 and is also the slice's true size
function slices(key, race, taken = []) {
  if (key === 'race') { const s = RACES.reduce((a, r) => a + r.w, 0); return shuffleOrder(RACES.length).map(i => ({ label: RACES[i].name, p: RACES[i].w / s, g: RACES[i].t, val: RACES[i].id })); }
  const list = key === 'wpn' ? WEAPONS : key === 'pow' ? POWERS : null;
  if (list) {
    const odds = gradeOdds(muOf(race, key), 1.5), out = shuffleOrder(list.length).filter(i => !taken.includes(i)).map(i => ({ label: list[i].name, p: odds[list[i].g], g: list[i].g, val: i })), s = out.reduce((a, x) => a + x.p, 0);
    out.forEach(x => x.p /= s); return out;
  }
  const odds = gradeOdds(muOf(race, key)); return shuffleOrder(8).map(i => ({ label: STATS[key][i], p: odds[i], g: i, val: i }));
}
const pick = (sl, r = Math.random()) => { for (let i = 0; i < sl.length; i++) if ((r -= sl[i].p) < 0) return i; return sl.length - 1; };
const powerCount = race => race.t >= 3 ? 2 : 1; // epic races and above get a second power
const steps = race => ['race', 'str', 'spd', 'dur', 'skl', 'wpn', ...Array(race ? powerCount(race) : 1).fill('pow'), 'mas'];

const gradeToValue = (g, r = Math.random()) => g * 12 + 5 + Math.floor(r * 12); // 5-100
const gradeOf = v => Math.min(7, Math.max(0, Math.floor((v - 5) / 12)));
const gs = g => (g + 1) * 12.5, bestPower = c => Math.max(...c.pow.map(i => POWERS[i].g));
function powerLevel(c) {
  const s = c.str * .2 + c.spd * .16 + c.dur * .2 + c.skl * .14 + c.mas * .09 + gs(WEAPONS[c.wpn].g) * .12 + gs(bestPower(c)) * .09;
  return Math.round(100 * 100 ** (s / 100));
}

// ---------- combat ----------
const fighter = c => ({ c, max: Math.round(60 + c.dur * 1.6), hp: Math.round(60 + c.dur * 1.6), cd: c.pow.map(() => 0), guard: false, ward: false, burn: 0, burnD: 0, stun: false });
const clamp = (v, a, b) => Math.min(b, Math.max(a, v));
// One action. Returns events for the screen to play: {who, type, n, text}
function act(a, b, move, rnd = Math.random) {
  const ev = [], A = a.c, B = b.c; a.guard = false; a.cd = a.cd.map(x => Math.max(0, x - 1));
  const hurt = (n, kind) => { n *= (1 - B.dur / 300) * (.88 + rnd() * .24); if (b.ward) { n *= .35; b.ward = false; } if (b.guard) n *= .5; n = Math.max(1, Math.round(n)); b.hp = Math.max(0, b.hp - n); ev.push({ type: kind, n }); return n; };
  if (move === 'guard') { const h = Math.min(a.max - a.hp, Math.round(a.max * .07)); a.hp += h; a.guard = true; a.cd = a.cd.map(x => Math.max(0, x - 1)); ev.push({ type: 'guard', n: h, text: `${A.name} takes guard${h ? ' and catches their breath' : ''}.` }); }
  else if (move === 'strike') {
    const w = WEAPONS[A.wpn];
    if (rnd() > clamp(.9 + (A.skl - B.spd) * .0025, .62, .98)) ev.push({ type: 'miss', text: `${B.name} slips past the ${w.name.toLowerCase()}.` });
    else { const crit = rnd() < .04 + A.skl / 450, n = hurt((8 + (A.str * .45 + gs(w.g) * .25 + A.skl * .3) * .35) * (crit ? 1.6 : 1), crit ? 'crit' : 'hit'); ev[0].text = `${A.name} ${crit ? 'lands a perfect blow' : 'strikes'} with ${w.k === 'fist' ? 'bare fists' : 'the ' + w.name.toLowerCase()} for ${n}.`; }
  } else {
    const i = +move, p = POWERS[A.pow[i]]; a.cd[i] = 3;
    if (rnd() < clamp((40 - A.mas) / 110, 0, .32)) ev.push({ type: 'fizzle', text: `${A.name} loses control of ${p.name}. It fizzles.` });
    else {
      const n = hurt(14 + (gs(p.g) * .5 + A.mas * .5) * .48, 'power'); let t = `${A.name} unleashes ${p.name} for ${n}.`; ev[0].c = p.c;
      if (p.fx === 'burn') { b.burn = 2; b.burnD = Math.max(2, Math.round(n * .2)); t += ' It keeps burning.'; }
      if (p.fx === 'drain') { const h = Math.min(a.max - a.hp, Math.round(n * .4)); a.hp += h; if (h) t += ` ${h} health returns.`; }
      if (p.fx === 'ward') { a.ward = true; t += ' A ward rises.'; }
      if (p.fx === 'stun' && rnd() < .2 + A.mas / 300) { b.stun = true; t += ` ${B.name} is stunned.`; }
      ev[0].text = t;
    }
  }
  return ev;
}
// Called as a fighter's turn begins; false means the turn is lost
function upkeep(f) {
  const ev = []; if (f.burn > 0) { f.burn--; f.hp = Math.max(0, f.hp - f.burnD); ev.push({ type: 'burn', n: f.burnD, text: `${f.c.name} burns for ${f.burnD}.` }); }
  if (f.hp > 0 && f.stun) { f.stun = false; f.guard = false; ev.push({ type: 'stun', text: `${f.c.name} is stunned and loses the turn.` }); return { ev, go: false }; }
  return { ev, go: f.hp > 0 };
}
const extraTurn = (a, b, rnd = Math.random) => rnd() < clamp((a.c.spd - b.c.spd) / 160, 0, .4);
const foeMove = (a, b, rnd = Math.random) => { const r = a.cd.findIndex(x => x === 0); if (r >= 0 && a.c.mas > 14 && rnd() < .75) return r; if (a.hp < a.max * .35 && !a.guard && rnd() < .3) return 'guard'; return 'strike'; };

const NAMES = [['Ka', 'Ael', 'Vor', 'Thal', 'Ser', 'Bryn', 'Mor', 'Zeph', 'Ori', 'Gar', 'Lys', 'Eza', 'Dra', 'Isk', 'Cael', 'Nim'], ['a', 'i', 'o', 'e', 'ar', 'en', 'u', 'ith'], ['dor', 'riel', 'gash', 'mir', 'thas', 'nox', 'wyn', 'rak', 'los', 'vane', 'zul', 'bel']];
const newName = (rnd = Math.random) => NAMES.map(l => l[Math.floor(rnd() * l.length)]).join('');
// The rival you meet when nobody has been crowned yet
const GATEKEEPER = { id: 'gate', name: 'Ostiar the Gatekeeper', race: 'human', seed: 7, str: 28, spd: 24, dur: 30, skl: 34, mas: 26, wpn: 4, pow: [3], wins: 0, losses: 0 };
// Saved data is never trusted: returns a well-formed champion or null
function cleanChampion(c) {
  if (!c || typeof c !== 'object' || !raceOf(c.race) || !WEAPONS[c.wpn] || !Array.isArray(c.pow) || !c.pow.length || !c.pow.every(i => POWERS[i])) return null;
  const o = { id: String(c.id), name: String(c.name || 'Nameless').slice(0, 24), race: c.race, seed: c.seed >>> 0, at: +c.at || 0, wpn: +c.wpn, pow: c.pow.slice(0, 2).map(Number), wins: Math.max(0, c.wins | 0), losses: Math.max(0, c.losses | 0) };
  for (const k of ['str', 'spd', 'dur', 'skl', 'mas']) o[k] = clamp(Math.round(+c[k]) || 5, 5, 100);
  if (c.synced) o.synced = true; return /^[\w-]{1,40}$/.test(o.id) ? o : null;
}
if (typeof module !== 'undefined') module.exports = { TIERS, RACES, STATS, WEAPONS, POWERS, slices, pick, steps, raceOf, gradeToValue, gradeOf, powerLevel, fighter, act, upkeep, extraTurn, foeMove, cleanChampion, GATEKEEPER, newName };
