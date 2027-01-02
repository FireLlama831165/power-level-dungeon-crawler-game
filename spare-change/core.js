// Game rules. No page code here, so the same file runs in the browser and in the pacing test.
const DAY_SECONDS = 12, TAPS = 10;
let S, M; // S: saved state, M: multipliers worked out from it

function newGame() {
  return { v:1, cash:0, day:1, phase:'day', t:0, job:'street-0-0', jobs:['street-0-0'], xp:{}, own:{}, up:{}, home:0, edu:0, study:0, topped:{}, secret:{}, good:0, spent:0,
    peak:0, made:0, taps:0, tapped:0, today:null, last:null, event:null, stocks:STOCKS.map(s => ({ h:[s.p], tr:0, n:0, paid:0 })),
    seen:{}, speed:1, auto:false, reinvest:false, at:Date.now(), stage:0 };
}
function loadState(raw) { // accepts any older or hand-edited save and keeps only what makes sense
  const g = newGame(), num = (x, d) => Number.isFinite(+x) && x !== null ? +x : d;
  if (!raw || typeof raw !== 'object') return g;
  for (const k of ['cash','day','t','home','edu','study','spent','peak','made','taps','tapped','good','speed','at','stage']) g[k] = Math.max(0, num(raw[k], g[k]));
  g.day = Math.max(1, Math.floor(g.day)); g.home = Math.min(HOMES.length - 1, Math.floor(g.home)); g.edu = Math.min(SCHOOL.length - 1, Math.floor(g.edu));
  g.stage = Math.min(STAGES.length - 1, Math.floor(g.stage)); g.t = Math.min(g.t, 1); if (![1, 2, 4].includes(g.speed)) g.speed = 1;
  if (g.edu === SCHOOL.length - 1) g.study = 0;
  g.phase = raw.phase === 'night' ? 'night' : 'day'; g.auto = !!raw.auto; g.reinvest = !!raw.reinvest;
  const held = (Array.isArray(raw.jobs) ? raw.jobs : [raw.job]).filter((x, i, a) => typeof x === 'string' && JOBS[x] && a.indexOf(x) === i); // saves from before energy hold one job
  if (held.length) g.jobs = held;
  for (const j of JOB_LIST) if (raw.xp?.[j.id] > 0) g.xp[j.id] = num(raw.xp[j.id], 0);
  for (const b of BIZ) if (raw.own?.[b.id] > 0) g.own[b.id] = Math.floor(num(raw.own[b.id], 0));
  for (const u of UPGRADES) if (raw.up?.[u.id]) g.up[u.id] = 1;
  for (const i of INDUSTRIES) if (raw.topped?.[i.id]) g.topped[i.id] = 1;
  for (const i of INDUSTRIES) if (i.secret && raw.secret?.[i.id]) g.secret[i.id] = 1;
  if (raw.seen && typeof raw.seen === 'object') for (const k of Object.keys(raw.seen).slice(0, 900)) g.seen[k] = 1;
  if (Array.isArray(raw.stocks)) g.stocks.forEach((s, i) => { const r = raw.stocks[i]; if (!r) return;
    const h = Array.isArray(r.h) ? r.h.map(Number).filter(x => x > 0 && Number.isFinite(x)).slice(-40) : []; if (h.length) s.h = h;
    s.n = Math.max(0, num(r.n, 0)); s.paid = Math.max(0, num(r.paid, 0)); s.tr = Math.sign(num(r.tr, 0)); });
  const line = o => o && typeof o === 'object' ? { pay:num(o.pay,0), biz:num(o.biz,0), tap:num(o.tap,0), div:num(o.div,0), cost:num(o.cost,0) } : null;
  g.today = line(raw.today); g.last = line(raw.last);
  if (g.phase === 'night' && EVENTS[raw.event]) g.event = +raw.event;
  while (g.jobs.length > 1 && energyUsed(g) > energyMax(g)) g.jobs.pop();
  setLead(g);
  return g;
}

// S.jobs holds every job you work; S.job is the best paid of them
const working = id => S.jobs.includes(id);
const setLead = s => s.job = s.jobs.reduce((a, b) => JOBS[b].pay > JOBS[a].pay ? b : a);
const energyUsed = (s = S) => s.jobs.reduce((a, id) => a + JOBS[id].energy, 0);
const energyMax = (s = S) => ENERGY_BASE + s.home + Math.floor(stageOf(s.peak) / 2); // from your richest moment, so spending never costs you energy
const allPay = () => S.jobs.reduce((a, id) => a + jobPay(JOBS[id]), 0);
function recalc() {
  M = { pay:1, xp:1, biz:1, cost:1, tap:1 };
  for (const u of UPGRADES) if (S.up[u.id]) { if (u.kind === 'cost') M.cost -= u.v; else if (u.kind in M) M[u.kind] *= 1 + u.v; }
  const tops = Object.keys(S.topped).length;
  M.pay *= (1 + .08 * S.home) * (1 + .2 * tops); M.xp *= (1 + .03 * S.home) * (1 + .05 * S.edu) * (1 + .05 * tops); M.biz *= 1 + .1 * tops;
}
const jobPay = j => j.pay * M.pay;
const boost = n => 2 ** MILESTONES.filter(m => n >= m).length;
const bizEach = b => b.inc * boost(S.own[b.id] || 0) * M.biz * (b.ind && S.topped[b.ind] ? 2 : 1);
const bizTotal = () => BIZ.reduce((a, b) => a + (S.own[b.id] ? S.own[b.id] * bizEach(b) : 0), 0);
const upkeep = () => HOMES[S.home].upkeep * M.cost;
const bizCost = (b, n = 1) => b.cost * GROW ** (S.own[b.id] || 0) * (GROW ** n - 1) / (GROW - 1);
const bizMax = b => Math.max(0, Math.floor(Math.log(S.cash * (GROW - 1) / (b.cost * GROW ** (S.own[b.id] || 0)) + 1) / Math.log(GROW) + 1e-9));
const price = i => S.stocks[i].h[S.stocks[i].h.length - 1];
const stockValue = () => S.stocks.reduce((a, s, i) => a + s.n * price(i), 0);
const netWorth = () => S.cash + S.spent * .8 + stockValue();
const stageOf = w => { let i = 0; while (STAGES[i + 1] && w >= STAGES[i + 1][0]) i++; return i; };

const done = j => (S.xp[j.id] || 0) >= j.need;
const best = ind => IND[ind].jobs.flat().reduce((a, j) => S.xp[j.id] > 0 || working(j.id) ? Math.max(a, j.t) : a, -1);
const indOpen = I => I.secret ? !!(best(I.id) >= 0 || S.secret[I.id] || (I.id === 'alien' && S.topped.science)) : !I.open.length || best(I.id) >= 0 || I.open.some(([o, t]) => JOB_LIST.some(j => j.ind === o && j.t >= t && done(j)));
function needs(j) { // what a job asks for: [text, met]
  if (S.xp[j.id] > 0) return [];
  const I = IND[j.ind], out = [];
  if (j.row) out.push([`${j.need && JOBS[j.par[0]].need} days as ${j.par.map(p => JOBS[p].name).join(' or ')}`, j.par.some(p => done(JOBS[p]))]);
  else if (I.secret || I.open.length) out.push([openText(I), indOpen(I)]);
  if (j.edu) out.push([SCHOOL[j.edu].name, S.edu >= j.edu]);
  if (j.home) out.push([`${HOMES[j.home].name} or better`, S.home >= j.home]);
  return out;
}
const openText = I => I.secret || 'Finish ' + I.open.map(([o, t]) => { const x = IND[o]; return `${x.jobs[t - x.s].map(j => j.name).join(' or ')} (${x.name})`; }).join(', or ');
const canTake = j => !working(j.id) && needs(j).every(n => n[1]);
const bizOpen = b => S.own[b.id] || (b.ind ? best(b.ind) >= b.tier : S.peak >= b.cost * .35);

// Night-time actions. Each returns true when it happened.
const night = () => S.phase === 'night';
function pay(c) { if (!night() || S.cash < c) return false; S.cash -= c; return true; }
const from = j => j.par.find(working); // moving up a rung replaces the job below it
const shortBy = (j, drop) => j.energy + energyUsed() - energyMax() - [...new Set([from(j), drop])].reduce((a, id) => a + (id && working(id) ? JOBS[id].energy : 0), 0);
function takeJob(id, drop) {
  const j = JOBS[id]; if (!night() || !canTake(j) || shortBy(j, drop) > 0) return false;
  const up = from(j); S.jobs = S.jobs.filter(x => x !== up && x !== drop); S.jobs.push(id); setLead(S); return true;
}
function quitJob(id) { if (!night() || S.jobs.length < 2 || !working(id)) return false; S.jobs = S.jobs.filter(x => x !== id); setLead(S); return true; }
function buyUp(id) { const u = UPGRADES.find(x => x.id === id); if (S.up[id] || !pay(u.cost)) return false; S.up[id] = 1; recalc(); return true; }
function buyHome(i) { if (i <= S.home || !HOMES[i] || !pay(HOMES[i].cost)) return false; S.home = i; S.spent += HOMES[i].cost; recalc(); return true; }
function enrol() { const s = SCHOOL[S.edu + 1]; if (!s || S.study || !pay(s.cost)) return false; S.study = s.days; return true; }
function buyBiz(id, n) { const b = BIZ_BY[id], c = bizCost(b, n); if (n < 1 || !bizOpen(b) || !pay(c)) return false; S.own[id] = (S.own[id] || 0) + n; S.spent += c; return true; }
function trade(i, frac) { // frac > 0 spends that share of cash, frac < 0 sells that share of the holding
  const s = S.stocks[i], p = price(i); if (!night() || !S.up.broker) return false;
  if (frac > 0) { const c = S.cash * frac; if (c < 1) return false; S.cash -= c; s.n += c / p; s.paid += c; }
  else { if (!s.n) return false; const f = -frac; S.cash += s.n * f * p; s.n *= 1 - f; s.paid *= 1 - f; if (f === 1) s.n = s.paid = 0; }
  return true;
}
function answer(k) {
  const e = EVENTS[S.event]; if (!e || !night()) return ''; const r = e.a[k][1], d = allPay() + bizTotal() * .5;
  const win = r.odds == null || Math.random() < r.odds; S.event = null;
  if (r.good) S.good++;
  if (win && r.secret) S.secret[r.secret] = 1;
  const c = Math.max(-S.cash, d * (win ? r.cash || 0 : r.lose || 0)); S.cash += c; if (c > 0) S.made += c;
  const x = win ? r.xp || 0 : 0; if (x) for (const id of S.jobs) S.xp[id] = Math.max(.1, (S.xp[id] || 0) + x); S.newTop = [...(S.newTop || []), ...checkTop()];
  return { title:r.title, secret:r.secret, say:win ? r.say : r.bad, cash:c, xp:x };
}

function planDay() { S.today = { pay:allPay() * (.88 + Math.random() * .24), biz:bizTotal(), tap:0, div:0, cost:upkeep() }; S.taps = 0; }
function startDay() { if (!night()) return; S.event = null; S.day++; S.phase = 'day'; S.t = 0; planDay(); }
function tick(sec) { // moves the working day on; returns true when it ends
  if (S.phase !== 'day') return false; if (!S.today) planDay();
  const was = S.t; S.t = Math.min(1, S.t + sec / DAY_SECONDS);
  const m = (S.t - was) * (S.today.pay + S.today.biz); S.cash += m; S.made += m;
  if (S.t < 1) return false; endDay(); return true;
}
function hustle() {
  if (S.phase !== 'day' || S.taps >= TAPS || !S.today) return 0;
  const c = Math.max(.25, S.today.pay * .02 * M.tap); S.taps++; S.tapped++; S.cash += c; S.made += c; S.today.tap += c; return c;
}
function checkTop() { // ids of industries topped just now
  const t = S.jobs.map(id => IND[JOBS[id].ind]).filter(I => !S.topped[I.id] && done(I.top)).map(I => I.id); for (const id of t) S.topped[id] = 1; if (t.length) recalc(); return t;
}
function moveMarket() {
  let div = 0;
  S.stocks.forEach((s, i) => { const d = STOCKS[i];
    if (Math.random() < .07) s.tr = [-1, 0, 1, 1][Math.floor(Math.random() * 4)];
    const z = Math.random() + Math.random() + Math.random() + Math.random() - 2; // roughly bell shaped
    s.h.push(Math.max(.5, price(i) * (1 + d.drift + (s.tr - .25) * d.vol * .16 + z * d.vol * 1.7))); if (s.h.length > 40) s.h.shift();
    div += s.n * price(i) * d.div; });
  return div;
}
// The man in the bathrobe: about four in five players meet him in the first 60 days; after that he is a little rarer.
// The others wait for something you have done, then turn up within a few nights. Refusing only puts them off.
const mastered = (ind, t) => JOB_LIST.some(j => j.ind === ind && j.t >= t && done(j));
const SECRET_CHANCE = {
  wizard:() => S.day < 3 ? 0 : S.day <= 60 ? .03 : .02,
  hero:() => S.good >= 3 ? .1 : 0,                                          // three kind choices in evening events
  pirate:() => mastered('transport', 4) ? .06 : 0,
  spy:() => mastered('public', 5) || mastered('military', 5) ? .06 : 0,
  time:() => S.day >= 365 ? .1 : 0,
  vampire:() => S.home >= 12 ? .1 : 0,                                      // hillside mansion
  sea:() => S.home >= 14 ? .1 : 0                                           // private island
};
const secretEvent = () => EVENTS.findIndex(e => e.secret && !S.secret[e.secret] && Math.random() < SECRET_CHANCE[e.secret]());
function endDay() {
  const T = S.today; T.div = moveMarket(); S.cash += T.div; S.made += T.div;
  T.cost = Math.min(T.cost, S.cash); S.cash -= T.cost;
  for (const id of S.jobs) S.xp[id] = (S.xp[id] || 0) + M.xp;
  if (S.study && --S.study <= 0) { S.study = 0; S.edu++; }
  S.newTop = checkTop(); recalc(); S.last = T; S.today = null; S.phase = 'night'; S.t = 1;
  if (S.reinvest && S.up.manager) reinvest(.25);
  S.peak = Math.max(S.peak, netWorth());
  const found = secretEvent(); S.event = found >= 0 ? found : S.day > 3 && Math.random() < .16 ? Math.floor(Math.random() * STRANGER) : null;
}
const bestBiz = () => BIZ.filter(b => bizOpen(b)).sort((a, b) => bizCost(a) / bizEach(a) - bizCost(b) / bizEach(b))[0];
function reinvest(share) { let left = S.cash * share; for (let i = 0; i < 60; i++) { const b = BIZ.filter(x => bizOpen(x) && bizCost(x) <= left).sort((a, c) => bizCost(a) / bizEach(a) - bizCost(c) / bizEach(c))[0]; if (!b) break; left -= bizCost(b); buyBiz(b.id, 1); } }
function away(ms) { // one game day per five minutes away, up to eight hours
  const n = Math.min(96, Math.floor(ms / 3e5)); if (n < 1) return null;
  const c = S.cash, d0 = S.day; if (S.phase === 'day') tick(DAY_SECONDS);
  for (let i = 0; i < n; i++) { startDay(); tick(DAY_SECONDS); }
  S.event = null; return { days:S.day - d0, cash:S.cash - c };
}
// One-off things worth stopping for: promotions, affordable upgrades, homes and courses.
function offers() {
  const o = [], lead = JOBS[S.job].t;
  for (const x of JOB_LIST) if (!S.xp[x.id] && canTake(x) && (x.t > lead || from(x) || shortBy(x) <= 0)) o.push({ k:'job:' + x.id, kind:'job', x });
  for (const u of UPGRADES) if (!S.up[u.id] && u.cost <= S.cash) o.push({ k:'up:' + u.id, kind:'up', x:u });
  const h = HOMES[S.home + 1]; if (h && h.cost <= S.cash) o.push({ k:'home:' + h.i, kind:'home', x:h });
  const s = SCHOOL[S.edu + 1]; if (s && !S.study && s.cost <= S.cash) o.push({ k:'edu:' + (S.edu + 1), kind:'edu', x:s });
  return o;
}
