{
const $ = i => document.getElementById(i), calm = matchMedia('(prefers-reduced-motion: reduce)').matches;
const el = (tag, cls = '', txt) => { const e = document.createElement(tag); if (cls) e.className = cls; if (txt !== undefined) e.textContent = txt; return e; };
const btn = (txt, fn, cls = '') => { const b = el('button', cls, txt); b.onclick = fn; return b; };
const fmt = n => n.toLocaleString('en-US'), pct = p => p * 100 >= 10 ? (p * 100).toFixed(0) + '%' : (p * 100).toFixed(1) + '%';
// one entry per wheel: name, short name, sky top, sky bottom, slice colour, question, 24x24 icon
const traitRow = id => { const t = TRAITS[id], m = W[t ? t.kind : 'mark']; return [t ? t.title : 'Personal trait', m[1], m[2], m[3], t ? t.ask : '', m[5]]; }; // every race has its own
const W = {
  get trt() { return traitRow(D && D.race); },
  enc: ['Enchantment', '#0c2a4a', '#04060f', '#5ab8ff', 'What magic wakes in your weapon? Finer weapons hold finer spells.', 'M3 21l9-9M14 3l1.5 4.5L20 9l-4.5 1.5L14 15l-1.5-4.5L8 9l4.5-1.5zM20 15v4M18 17h4'],
  get enc2() { return ['Second enchantment', ...W.enc.slice(1, 4), 'Your runes make room for one more. What joins the first?', W.enc[5]]; },
  age: ['', '#3a2c10', '#0c0806', '#ffc05a', '', 'M12 2a10 10 0 1 1 0 20 10 10 0 0 1 0-20M12 6v6l4 3'], size: ['', '#0f3a34', '#040c0c', '#3ae0b0', '', 'M12 2v20M7 7l5-5 5 5M7 17l5 5 5-5M3 2h18M3 22h18'], mark: ['', '#3a1238', '#0c040c', '#ff7a6a', '', 'M5 3q2 9-1 18M12 2q2 10-1 20M19 3q2 9-1 18'],
  var: ['Variant', '#4a1038', '#0c0410', '#ff5ab8', 'Great bloodlines branch. Which one runs in you? The rarest are the luckiest.', 'M7 2q0 5 5 10t5 10M17 2q0 5-5 10t-5 10M8.5 6h7M8.5 18h7'],
  race: ['Race', '#2a1450', '#0d0718', '#9a5cff', 'What are you? The mightiest bloodlines have the thinnest slices.', 'M12 3a4 4 0 1 1 0 8 4 4 0 0 1 0-8M4 21q0-8 8-8t8 8'],
  str: ['Strength', '#4a1030', '#12060f', '#d0386a', 'How hard do you hit?', 'M2 20L9 5l4 8 3-5 6 12zM9 5l-1 7 3 3-2 5'],
  spd: ['Speed', '#1c1a66', '#080818', '#5a7cff', 'How fast are you? Speed dodges blows and steals extra turns.', 'M13 2L5 14h6l-1 8 9-13h-6z'],
  dur: ['Durability', '#1c2f52', '#080b18', '#4a9ac0', 'How much can you take?', 'M12 2l8 3q1 11-8 17Q3 16 4 5z'],
  skl: ['Fighting skill', '#521048', '#130614', '#d84ab8', 'How well do you fight? Skill lands blows and finds weak points.', 'M4 3l13 13M20 3L7 16M14 19l5-5M10 19l-5-5M18 18l3 3M6 18l-3 3'],
  wpn: ['Weapon', '#4a1c3a', '#140810', '#d0607a', 'What does the forge hand you?', 'M20 3l-1 5-9 9-3-3 9-9zM5 12l7 7M8 16l-5 5'],
  pow: ['Power', '#3c1280', '#0e0620', '#9a4dff', 'Which power answers you?', 'M12 2q7 7 6 13a6 6 0 0 1-12 0q0-4 3-6 0 3 2 3 2-4 1-10'],
  abs: ['Abyss force', '#2a0a5a', '#030107', '#a04aff', 'Does the abyss answer you, and how loudly? The strong are rarely ignored.', 'M12 12q1-2 3 0t-2 4-6-1-1-7 8-3 6 9-8 7-11-3'],
  frc: ['The force that answers', '#101a5c', '#04030c', '#c05aff', 'Something vast has noticed you. What is it?', 'M2 12q10-12 20 0-10 12-20 0zM12 7q4 5 0 10-4-5 0-10'],
  mas: ['Power mastery', '#17104a', '#05040f', '#7a6aff', 'How well do you wield it? Low mastery can fizzle.', 'M12 2l2.500 7H22l-6 4.500 2.300 7.500L12 16.500 5.700 21 8 13.500 2 9h7.500z']
};
const TCOL = ['#352c4c', '#453c8c', '#6440c4', '#9440d4', '#c850cc', '#ff8ae4', '#f6eeff'];
const aRace = r => r.t === 6 ? 'the ' + r.name : (/^[AEIO]/.test(r.name) ? 'an ' : 'a ') + r.name;
const icon = k => `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${W[k][5]}"/></svg>`;
const describe = (k, c, n = 0) => k === 'race' ? raceOf(c.race).name : k === 'var' ? raceFor(c).name : k === 'trt' ? TRAITS[c.race].list[c.trt] : k === 'enc' || k === 'enc2' ? ENCHANTS[c[k]].name : k === 'wpn' ? WEAPONS[c.wpn].name : k === 'pow' ? POWERS[c.pow[n]].name : k === 'abs' ? ABYSS[c.abs] : k === 'frc' ? FORCES[c.frc].name : `${STATS[k][gradeOf(c[k])]}, ${c[k]}`;

// ---------- save ----------
const KEY = 'heavens-wheels-1'; let mem = {};
const S = (() => { let o; try { o = JSON.parse(localStorage.getItem(KEY)); } catch { } o = o && typeof o === 'object' ? o : {}; return { champs: (Array.isArray(o.champs) ? o.champs : []).map(cleanChampion).filter(Boolean), cur: o.cur, draft: o.draft, snd: o.snd !== false, auto: o.auto === true, fast: o.fast === true, sort: typeof o.sort === 'string' ? o.sort : 'new', cup: cleanCup(o.cup), cupSize: CUP_SIZES.includes(o.cupSize) ? o.cupSize : 8, pace: [1, 3, 8].includes(o.pace) ? o.pace : 1 }; })();
S.news = []; // champions whose weapons were just enchanted, told once in the hall
const awaken = c => { if (enchantOld(c)) S.news.push(c.id); };
const save = () => { try { localStorage.setItem(KEY, JSON.stringify(S)); } catch { } };
{ let o; try { o = JSON.parse(localStorage.getItem(KEY)); } catch { } if (Array.isArray(o?.news)) S.news = o.news.filter(x => typeof x === 'string'); S.champs.forEach(awaken); S.cup?.t.forEach(c => { if (c.id !== GATEKEEPER.id) enchantOld(c); }); if (S.news.length) save(); }
const byId = id => S.champs.find(c => c.id === id), me = () => byId(S.cur) || S.champs.at(-1);
// On claude.ai the hall also lives in the player's private storage, so it follows them between devices. Elsewhere this stays idle.
let cloud = null, chain = Promise.resolve();
const push = c => { if (cloud) chain = chain.then(async () => { const { synced, ...d } = c; await cloud.doc(cloud.path + '/' + c.id).set(d); if (!c.synced) { c.synced = true; save(); } }).catch(() => { }); };
const keep = c => { save(); push(c); };
const drop = c => { S.champs = S.champs.filter(x => x !== c); if (S.cur === c.id) S.cur = S.champs.at(-1)?.id; save(); if (cloud) chain = chain.then(() => cloud.doc(cloud.path + '/' + c.id).delete()).catch(() => { }); };
(async () => {
  try {
    const db = await window.claude?.use?.('db'), user = await window.claude?.use?.('user'), uid = user && await user.id(); if (!db || !uid) return;
    const path = 'data/users/' + uid, snap = await db.collection(path).get(); cloud = { doc: p => db.doc(p), path };
    const there = new Map(snap.docs.map(d => [d.id, cleanChampion({ ...d.data(), id: d.id, synced: true })]).filter(x => x[1]));
    if (!snap.metadata?.fromCache) S.champs = S.champs.filter(c => !c.synced || there.has(c.id)); // released on another device
    const old = new Set(S.news); for (const [id, c] of there) { if (enchantOld(c)) { old.add(id); if (!byId(id)) S.news.push(id); } const mine = byId(id); if (!mine) S.champs.push(c); else { mine.synced = true; mine.wins = Math.max(mine.wins, c.wins); mine.losses = Math.max(mine.losses, c.losses); mine.cups = Math.max(mine.cups, c.cups); } }
    S.champs.sort((a, b) => a.at - b.at); save(); S.champs.filter(c => !c.synced || old.has(c.id)).forEach(push); nav(); if (view === 'hall') hall();
  } catch { }
})();

// ---------- sound ----------
let ac; const wake = () => { try { ac ??= new (window.AudioContext || webkitAudioContext)(); if (ac.state === 'suspended') ac.resume().catch(() => { }); } catch { } };
const tone = (f, t = 0, d = .15, type = 'sine', v = .12, to = f) => { if (!S.snd || !ac || duel?.skip) return; const o = ac.createOscillator(), a = ac.createGain(), s = ac.currentTime + t; o.type = type; o.frequency.setValueAtTime(f, s); o.frequency.exponentialRampToValueAtTime(Math.max(20, to), s + d); a.gain.setValueAtTime(v, s); a.gain.exponentialRampToValueAtTime(.0008, s + d); o.connect(a).connect(ac.destination); o.start(s); o.stop(s + d); };
const harp = (g, base = 392) => [0, 4, 7, 11, 12, 16, 19, 24].slice(0, 2 + g).forEach((n, i) => tone(base * 2 ** (n / 12), i * .08, .7, 'triangle', .11));
const SND = { hit: () => tone(160, 0, .16, 'square', .1, 60), crit: () => { tone(220, 0, .22, 'square', .13, 50); tone(1200, .03, .2); }, power: () => tone(300, 0, .5, 'sawtooth', .09, 1100), guard: () => tone(520, 0, .25, 'triangle', .1, 660), miss: () => tone(700, 0, .12, 'sine', .07, 300), fizzle: () => tone(400, 0, .4, 'sawtooth', .06, 90), regen: () => tone(440, 0, .35, 'sine', .08, 880), burn: () => tone(240, 0, .2, 'sawtooth', .06, 120), stun: () => tone(900, 0, .3, 'sine', .08, 450) };

// ---------- views ----------
let view = '', burst = null, duel = null, run = null;
function show(v, k = 'race') { view = v; burst = null; for (const s of ['spin', 'crown', 'hall', 'arena', 'cup']) $(s).hidden = s !== v; const st = document.body.style; st.setProperty('--s1', W[k][1]); st.setProperty('--s2', W[k][2]); nav(); }
function nav() { $('bCup').textContent = view === 'cup' ? 'Back to the wheels' : 'Tournament'; $('bHall').textContent = view === 'hall' ? 'Back to the wheels' : `Hall (${S.champs.length})`; $('bSnd').textContent = S.snd ? 'Sound on' : 'Sound off'; }
$('bCup').onclick = () => { wake(); if (spinning) settle(); duel = run = null; if (view === 'cup') begin(); else cupView(); scrollTo(0, 0); };
$('bHall').onclick = () => { wake(); if (spinning) settle(); duel = run = null; if (view === 'hall') begin(); else hall(); scrollTo(0, 0); };
$('bSnd').onclick = () => { S.snd = !S.snd; wake(); save(); nav(); if (S.snd) harp(1); };

// ---------- wheels ----------
let D, key, sl, rot = 0, spinning = null, won = null, disc = null, hub = null, lastI = -1, kick = 0, energy = 0, P = [], lit = 0, glint = 0;
const cv = $('wheel'), X = cv.getContext('2d'), fx = $('fx'), Y = fx.getContext('2d');
const cleanDraft = d => { if (!d || typeof d !== 'object' || !Number.isInteger(d.i) || d.i < 0) return null; const R = raceOf(d.race); if (d.i > 0 && !R) return null; if (d.i > 1 && VARIANTS[d.race] && !VARIANTS[d.race][d.var]) { d.var = 0; d.i++; } /* begun before variants existed */ if (d.i > (VARIANTS[d.race] ? 2 : 1) && !TRAITS[d.race].list[d.trt]) { d.trt = 2; d.i++; } /* or before traits */ if (d.i > steps(R, d).indexOf('enc') && !ENCHANTS[d.enc]) { delete d.enc; delete d.enc2; const e = { ...d, id: 'draft' + d.seed }; enchantOld(e); d.enc = e.enc; if (e.enc2) d.enc2 = e.enc2; d.i += e.enc2 ? 2 : 1; } /* or before enchantments */ { const j = steps(R, d).indexOf('enc2'); if (j > 0 && d.i > j && !ENCHANTS[d.enc2]) { const e = { ...d, id: 'draft' + d.seed }; enchantOld(e); d.enc2 = e.enc2; d.i++; } } const st = steps(R, d); if (d.i > st.length) return null; const done = st.slice(0, d.i); if (!Array.isArray(d.pow) || d.pow.length !== done.filter(k => k === 'pow').length || !d.pow.every(i => POWERS[i])) return null; return done.every(k => k === 'race' || k === 'pow' || (k === 'trt' ? TRAITS[d.race].list[d.trt] : k === 'var' ? VARIANTS[d.race][d.var] : k === 'enc' || k === 'enc2' ? ENCHANTS[d[k]] : k === 'wpn' ? WEAPONS[d.wpn] : k === 'abs' ? Number.isInteger(d.abs) && ABYSS[d.abs] : k === 'frc' ? FORCES[d.frc] : d[k] >= 5 && d[k] <= MAX)) ? d : null; };
const stepsOf = () => steps(raceFor(D), D);
function begin(fresh) { D = !fresh && cleanDraft(S.draft) || { i: 0, pow: [], seed: Math.random() * 2 ** 31 | 0 }; const n = stepsOf().length; if (D.i >= n) return crown(); setWheel(); }
function setWheel() {
  const race = raceFor(D), st = stepsOf(); key = st[D.i]; sl = slices(key, race, D.pow); won = null; rot = rnd(TAU); P = []; lastI = -1; let a = 0; for (const s of sl) { s.a = a; a += s.p * TAU; }
  show('spin', key); const second = key === 'pow' && D.pow.length; $('wName').textContent = second ? 'Second power' : W[key][0];
  $('note').textContent = second ? `${aRace(race).replace(/^./, c => c.toUpperCase())} carries two powers. Which is the other?` : W[key][4]; $('plaque').className = ''; label(); quitBar(false); sides(); build();
}
const label = () => { $('bSpin').textContent = won === null ? spinning ? 'Hurry it along' : 'Spin the wheel' : D.i >= stepsOf().length ? 'Meet your champion' : `On to ${(W[stepsOf()[D.i]][0]).toLowerCase()}`; };
// Cancel run: asks once, in place, then throws the unfinished character away. Saved champions are never touched.
function quitBar(ask) { const had = document.activeElement; $('quit').hidden = !D.i && !spinning; $('quitAsk').hidden = $('bKeep').hidden = !ask; $('bQuit').textContent = ask ? 'Scrap it' : 'Cancel run'; $('bQuit').classList.toggle('danger', !!ask); if (had === $('bKeep') && !ask) $('bQuit').focus(); }
$('bQuit').onclick = () => { if ($('bKeep').hidden) return quitBar(true); spinning = burst = null; S.draft = null; save(); begin(true); $('bSpin').focus({ preventScroll: true }); };
$('bKeep').onclick = () => quitBar(false);
const colour = s => s.g === BEST ? TCOL[6] : key === 'race' ? TCOL[s.g] : s.g === 7 ? '#d9a8ff' : mixc('#1c122e', W[key][3], .08 + s.g * .13);
const giftText = c => { const g = giftOf(c); return g ? `. Unique gift, ${g.name}: ${g.t}` : ''; };
const names = l => l.map(k => W[k][0].toLowerCase()).join(', ').replace(/, ([^,]*)$/, ' and $1'), traitText = (id, i) => { const l = TRAIT_LUCK[i]; return l ? `${l > 1.2 ? 'Far luckier' : l > .6 ? 'Much luckier' : l > .25 ? 'Luckier' : 'A little luckier'} with ${names(TRAITS[id].best)}${giftText({ race: id, trt: i })}` : 'No bonus'; };
const varText = v => luckText(v) + (v.own ? `. Unique power, ${v.own.name}: ${v.own.t}` : ''), luckText = v => { const n = v.best.map(k => W[k][0].toLowerCase()).join(' and '); return v.luck ? `${v.luck > 1 ? 'Far luckier' : v.luck > .5 ? 'Much luckier' : v.luck > .3 ? 'Luckier' : 'A little luckier'} on every wheel, most of all ${n}` : `A little luckier with ${n}`; };
function sides() {
  const race = raceFor(D), st = stepsOf(), ol = $('ledger').querySelector('ol'); let pn = 0, at = 0;
  ol.replaceChildren(...['race', 'var', 'trt', ...st.filter(k => k !== 'race' && k !== 'var' && k !== 'trt' && k !== 'frc'), 'frc'].map(k => { // every wheel is a button that opens its odds
    const skip = !st.includes(k), i = skip ? 99 : at++, li = el('li', i < D.i ? '' : i === D.i ? 'now' : 'off'), b = btn('', () => showOdds(k, D.race, n ? D.pow.slice(0, 1) : [])), d = el('div'), n = k === 'pow' ? pn++ : 0, name = n ? 'Second power' : W[k][0];
    b.innerHTML = icon(k); d.append(el('small', '', name), el('b', '', skip ? k === 'var' ? D.i ? 'None' : 'If your race has them' : D.abs === 0 ? 'None' : 'If the abyss answers' : i < D.i ? describe(k, D, n) : i === D.i ? 'Not yet spun' : 'Waiting')); b.append(d, el('span', 'chip', 'Odds')); b.setAttribute('aria-label', `Show the odds for ${name}`); li.append(b); return li;
  }));
  $('odds').querySelector('h3').textContent = key === 'race' ? 'Your odds' : `Odds for ${aRace(key === 'var' ? raceOf(D.race) : race)}`;
  const top = Math.max(...sl.map(s => s.p)); $('odds').querySelector('ul').replaceChildren(...sl.map((s, i) => ({ s, i })).sort((a, b) => b.s.g - a.s.g || a.s.p - b.s.p).map(({ s, i }) => { const li = el('li', i === won ? 'hit' : ''); li.append(el('span', '', s.label), el('span', '', pct(s.p))); const b = el('i'); b.style.setProperty('--p', s.p / top * 100 + '%'); b.style.setProperty('--k', key === 'race' ? TCOL[s.g] : s.g === BEST ? TCOL[6] : s.g === 7 ? '#d9a8ff' : W[key][3]); li.append(b); return li; }));
  const ul = $('odds').querySelector('ul'), hit = ul.querySelector('.hit'); ul.scrollTop = hit ? hit.offsetTop - ul.clientHeight / 2 : 0;
}
// ---------- odds window: any wheel, for any race ----------
const dlg = $('oddsDlg'), oW = $('oWheel'), oR = $('oRace'), oV = $('oVar'), oT = $('oTrt'), oG = $('oWpn'); oG.append(...WEAPONS.map((x, i) => [x, i]).sort((a, b) => b[0].g - a[0].g).map(([x, i]) => new Option(x.name, i)));
oW.append(...['race', 'var', 'trt', 'str', 'spd', 'dur', 'skl', 'wpn', 'enc', 'enc2', 'pow', 'mas', 'abs', 'frc'].map(k => new Option(k === 'trt' ? 'Personal trait' : W[k][0], k)));
oR.append(...TIERS.map((t, i) => { const g = el('optgroup'); g.label = t; g.append(...RACES.filter(r => r.t === i).map(r => new Option(r.name, r.id))); return g; }).reverse());
function showOdds(k, race, taken = []) { oW.value = k; oR.value = race || (k === 'var' ? 'primordial' : 'human'); fillVars(D.var, D.trt); oG.value = WEAPONS[D.wpn] ? D.wpn : 4; fillOdds(taken); if (!dlg.open) dlg.showModal(); }
const fillVars = (v, t) => { const T = TRAITS[oR.value]; $('oTrtName').textContent = T.title; oT.replaceChildren(new Option('Not counted', ''), ...T.list.map((x, i) => new Option(x, i))); oT.value = T.list[t] ? t : ''; oV.replaceChildren(new Option('No variant', ''), ...(VARIANTS[oR.value] || []).map((x, i) => new Option(x.name, i))); oV.value = VARIANTS[oR.value]?.[v] ? v : ''; };
function fillOdds(taken = []) {
  if (oW.value === 'enc2' && oR.value !== 'dwarf') { oR.value = 'dwarf'; fillVars(null, 6); }
  const k = oW.value, w = k === 'trt' ? traitRow(oR.value) : W[k], race = raceFor({ race: oR.value, wpn: +oG.value, enc: D.race === 'dwarf' ? D.enc : 0, trt: k === 'var' || oT.value === '' ? null : +oT.value, var: k === 'var' || k === 'trt' || oV.value === '' ? null : +oV.value }), list = slices(k, race, taken).sort((a, b) => b.g - a.g || a.p - b.p), top = Math.max(...list.map(s => s.p)), src = { wpn: WEAPONS, frc: FORCES, enc: ENCHANTS, enc2: ENCHANTS }[k];
  $('oTitle').textContent = `${w[0]} odds`; oT.parentNode.hidden = ['race', 'var', 'trt', 'enc'].includes(k); oG.parentNode.hidden = k !== 'enc' && k !== 'enc2'; oR.parentNode.hidden = k === 'race' || k === 'enc2'; oV.parentNode.hidden = k === 'race' || k === 'var' || k === 'trt' || !VARIANTS[race.id];
  $('oNote').textContent = !list.length ? `${race.name} has no variants. Angels, Demons and races from legendary up do.` : `${list.length} options, strongest first. ` + (k === 'race' ? 'These are the same for everyone.' : taken.length ? `For ${aRace(race)}, with your first power left out.` : k === 'frc' ? `For ${aRace(race)}, once the abyss has answered.` : k === 'enc2' ? 'Only for Dwarves whose beard is 5\u20326\u2033 or longer. The longer the beard, the better the luck.' : k === 'enc' ? `For ${aRace(race)} with this weapon. Finer weapons take finer enchantments.` : `For ${aRace(race)}. Change the race to compare.`);
  $('oList').replaceChildren(...list.map(s => { const li = el('li'), t = k === 'race' ? TIERS[s.g] : k === 'trt' ? traitText(race.id, s.val) : k === 'var' ? varText(VARIANTS[race.id][s.val]) : k === 'pow' ? FX_TEXT[POWERS[s.val].fx] : k === 'wpn' ? WEAPONS[s.val].fx?.t : src?.[s.val].t, d = el('div'), b = el('i'); d.append(el('b', '', s.label)); if (t) d.append(el('small', '', t)); b.style.setProperty('--p', s.p / top * 100 + '%'); b.style.setProperty('--k', s.g === (k === 'race' ? 6 : BEST) ? TCOL[6] : k === 'race' ? TCOL[Math.max(1, s.g)] : s.g === 7 ? '#d9a8ff' : w[3]); li.append(d, el('strong', '', pct(s.p)), b); return li; })); $('oList').scrollTop = 0;
}
oW.onchange = oV.onchange = oT.onchange = oG.onchange = () => fillOdds(); oR.onchange = () => { fillVars(); fillOdds(); }; $('oClose').onclick = () => dlg.close(); dlg.onclick = e => { if (e.target === dlg) dlg.close(); };
function build() { // paint the turning disc once; every frame after that only rotates it
  const n = $('stage').clientWidth, dpr = Math.min(2, devicePixelRatio || 1); if (!n) return; const px = Math.round(n * dpr); cv.width = cv.height = px; fx.width = fx.height = Math.round(px * 1.5);
  disc = el('canvas'); disc.width = disc.height = px; const x = disc.getContext('2d'), r = px / 2 * .9; x.translate(px / 2, px / 2); const stars = [];
  for (const s of sl) {
    const a0 = s.a - TAU / 4, a1 = a0 + s.p * TAU, c = colour(s); x.beginPath(); x.moveTo(0, 0); x.arc(0, 0, r, a0, a1); x.closePath(); x.fillStyle = c; x.fill(); x.strokeStyle = '#8a5ae0'; x.lineWidth = s.p < .01 ? dpr * .5 : dpr * 1.5; x.stroke();
    if (s.g === (key === 'race' ? 6 : BEST)) { const m = (a0 + a1) / 2; x.save(); x.translate(Math.cos(m) * r * .9, Math.sin(m) * r * .9); x.scale(dpr * 1.1, dpr * 1.1); stars.push([x.getTransform(), STAR]); x.restore(); }
    const size = Math.min(17 * dpr, s.p * TAU * r * .76); if (size < 6.5 * dpr) continue;
    x.save(); x.rotate((a0 + a1) / 2); x.font = `800 ${size}px "Alegreya Sans",sans-serif`; x.textAlign = 'right'; x.textBaseline = 'middle'; const q = rgb(c); x.fillStyle = q[0] * .3 + q[1] * .59 + q[2] * .11 > 135 ? '#1a0b33' : '#fff'; x.fillText(s.label, r * .95, 0, r * .66); x.restore();
  }
  const sh = x.createRadialGradient(0, 0, r * .2, 0, 0, r); sh.addColorStop(0, '#c090ff30'); sh.addColorStop(.5, '#fff0'); sh.addColorStop(.93, '#fff0'); sh.addColorStop(1, '#00000070'); x.fillStyle = sh; x.beginPath(); x.arc(0, 0, r, 0, TAU); x.fill();
  for (const [m, p] of stars) { x.save(); x.setTransform(m); x.fillStyle = '#ffffff'; x.strokeStyle = '#5a1ad0'; x.lineWidth = 2; x.stroke(p); x.fill(p); x.restore(); } // marks the best slice, too thin for its name
  hub = new Path2D(W[key][5]);
}
function paint() {
  const n = cv.width, h = n / 2, g = (a, b) => { const l = X.createLinearGradient(0, -h, 0, h); l.addColorStop(0, a); l.addColorStop(1, b); return l; }; X.setTransform(1, 0, 0, 1, h, h); X.clearRect(-h, -h, n, n);
  X.fillStyle = '#00000080'; X.beginPath(); X.arc(0, h * .02, h * .975, 0, TAU); X.fill();
  X.fillStyle = g('#a66bff', '#2a0f5e'); X.beginPath(); X.arc(0, 0, h * .97, 0, TAU); X.fill(); X.fillStyle = '#0c0616'; X.beginPath(); X.arc(0, 0, h * .955, 0, TAU); X.fill(); X.fillStyle = g('#35127a', '#a66bff'); X.beginPath(); X.arc(0, 0, h * .915, 0, TAU); X.fill();
  X.save(); X.rotate(rot); X.drawImage(disc, -h, -h); for (let i = 0; i < 24; i++) { X.rotate(TAU / 24); X.fillStyle = i % 2 ? '#8a4dff' : '#ecdcff'; X.strokeStyle = '#1a0b33'; X.lineWidth = n / 500; X.beginPath(); X.arc(0, -h * .936, h * .013, 0, TAU); X.fill(); X.stroke(); } X.restore();
  sl.forEach((s, i) => { // the strongest slices glint as they turn
    const v = strong(s); if (v < 3) return; X.save(); X.rotate(rot); X.strokeStyle = v > 3 ? '#ffffff' : '#f0d0ff'; X.globalAlpha = calm ? .7 : .45 + .45 * Math.sin(glint * 3 + i); X.lineWidth = h * (v > 3 ? .014 : .009); X.beginPath(); X.moveTo(0, 0); X.arc(0, 0, h * .9, s.a - TAU / 4, s.a - TAU / 4 + s.p * TAU); X.closePath(); X.stroke();
    X.rotate(s.a - TAU / 4 + s.p * TAU / 2); for (let j = 0; j < v - 2; j++) { const u = calm ? .8 : (glint * .55 + i * .37 + j * .5) % 1; X.save(); X.translate(h * (.24 + .64 * u), 0); X.rotate(glint * 2); const z = h * (v > 3 ? .0065 : .0042) * Math.sin(u * Math.PI); X.scale(z, z); X.globalAlpha = 1; X.fillStyle = '#fff'; X.fill(STAR); X.restore(); } X.restore();
  });
  if (won !== null && !spinning) { const s = sl[won]; X.save(); X.rotate(rot); X.strokeStyle = `rgba(255,255,255,${.65 + .35 * Math.sin(lit * 6)})`; X.lineWidth = h * .025; X.beginPath(); X.moveTo(0, 0); X.arc(0, 0, h * .9, s.a - TAU / 4, s.a - TAU / 4 + s.p * TAU); X.closePath(); X.stroke(); X.restore(); }
  X.fillStyle = g('#b88aff', '#35127a'); X.beginPath(); X.arc(0, 0, h * .2, 0, TAU); X.fill(); X.fillStyle = '#0c0616'; X.beginPath(); X.arc(0, 0, h * .17, 0, TAU); X.fill();
  X.save(); X.scale(h * .0095, h * .0095); X.translate(-12, -12); X.strokeStyle = W[key][3]; X.lineWidth = 2; X.lineJoin = X.lineCap = 'round'; X.stroke(hub); X.restore();
  X.save(); X.translate(0, -h * .985); X.rotate(-kick * .35); X.beginPath(); X.moveTo(0, h * .17); X.quadraticCurveTo(-h * .075, h * .06, -h * .06, 0); X.lineTo(h * .06, 0); X.quadraticCurveTo(h * .075, h * .06, 0, h * .17); X.fillStyle = g('#f0e2ff', '#8a4dff'); X.fill(); X.strokeStyle = '#1a0b33'; X.lineWidth = h * .012; X.stroke(); X.fillStyle = W[key][3]; X.beginPath(); X.arc(0, h * .05, h * .024, 0, TAU); X.fill(); X.restore();
}
const strong = s => Math.max(0, s.g - (key === 'race' ? 2 : 4)); // 0 for ordinary, 1-4 for the top four grades or race tiers
const bu = $('burst'), Z = bu.getContext('2d'); let buOn = false;
function showBurst(dt) {
  if (!burst) { if (buOn) { Z.clearRect(0, 0, bu.width, bu.height); buOn = false; } return; } if (bu.width !== innerWidth || bu.height !== innerHeight) { bu.width = innerWidth; bu.height = innerHeight; }
  Z.clearRect(0, 0, bu.width, bu.height); buOn = true; burst.s += dt; if (burst.s >= BURST_TIME[burst.lvl]) { burst = null; return; } const r = $('stage').getBoundingClientRect(); drawBurst(Z, burst, r.left + r.width / 2, r.top + r.height / 2, r.width * .487, bu.width, bu.height, [$('plaque'), $('bSpin'), $('quit')].map(e => e.getBoundingClientRect()));
}
const under = () => { const a = ((-rot % TAU) + TAU) % TAU; let i = sl.findIndex(s => a >= s.a && a < s.a + s.p * TAU); return i < 0 ? sl.length - 1 : i; };
function spin() {
  wake(); if (spinning) { spinning.rush = true; return; }
  if (won !== null) { if (D.i >= stepsOf().length) crown(); else setWheel(); return; }
  const i = pick(sl), s = sl[i], aim = s.a + s.p * TAU * rnd(.08, .92), base = ((-aim - rot) % TAU + TAU) % TAU;
  spinning = { i, from: rot, to: rot + base + TAU * (calm ? 0 : 7), t: 0, ms: calm ? 500 : 5600 }; $('plaque').className = ''; $('note').textContent = 'The abyss is deciding.'; label(); quitBar(!$('bKeep').hidden);
}
function settle() {
  const { i, to } = spinning, s = sl[i]; rot = to; spinning = null; won = i; kick = 0;
  if (key === 'race') D.race = s.val; else if (key === 'pow') D.pow.push(s.val); else D[key] = key === 'var' || key === 'trt' || key === 'enc' || key === 'enc2' || key === 'wpn' || key === 'abs' || key === 'frc' ? s.val : gradeToValue(s.g);
  D.i++; S.draft = D; save(); const race = raceFor(D), chance = `${pct(s.p)} chance`;
  $('plaque').textContent = s.label; $('plaque').className = 'won';
  $('note').textContent = key === 'race' ? `${TIERS[race.t]} race, ${chance}. ${['The other wheels are not on your side, but any slice can hit.', 'The other wheels lean slightly your way.', 'The other wheels now favour you.', 'The other wheels bend toward you, and you will spin for two powers.', 'The other wheels are heavy with glory, and you will spin for two powers.', 'The abyss itself holds its breath. Two powers await.', 'Nothing stands higher. Two powers await, and the best slice of every wheel is now 10%.'][race.t]}`
    : key === 'enc' || key === 'enc2' ? `${chance}. ${ENCHANTS[s.val].t}.`
    : key === 'trt' ? `${chance}. ${giftOf(D) ? `You gain ${giftOf(D).name}. ${giftOf(D).t}` : traitText(D.race, s.val)}.`
    : key === 'var' ? `${chance}. ${race.v.own ? `You gain ${race.v.own.name}, a move of your own. ${race.v.own.t}` : varText(race.v)}.`
    : key === 'abs' ? `${chance}. ${s.g ? 'Something answers. One more wheel will name it.' : 'Nothing answers. You walk on alone.'}` : key === 'frc' ? `${chance}. ${FORCES[s.val].t}.`
    : key === 'pow' ? `${chance}. ${FX_TEXT[POWERS[s.val].fx]}.` : key === 'wpn' ? `${chance}. ${WEAPONS[s.val].fx ? WEAPONS[s.val].fx.t + '.' : 'It is yours now.'}` : s.g === BEST ? `${D[key]}, past the limit of 100. ${chance}, the best there is.` : `${D[key]} out of 100, ${chance}.`;
  label(); sides(); harp(key === 'race' ? s.g + 1 : Math.max(0, s.g - 1), W[key] === W.mas ? 330 : 392); lit = 0;
  const v = strong(s); if (v) { $('plaque').classList.add('lvl' + v); if (!calm) burst = makeBurst(v, key === 'trt' ? TRAITS[D.race].kind : key, [0, W[key][3], '#c06aff', '#ff8ae4', '#e6d0ff'][v]); }
}
$('bSpin').onclick = spin; cv.onclick = () => { if (won === null) spin(); };
// Tendrils and lightning from the pillars, on one canvas behind the panels. Drawn at about 30 frames a second.
const ab = $('abyss'), A = ab.getContext('2d'); let abAt = -99, bolts = [], boltAt = 1200;
function abyss(t) {
  if (t - abAt < 32 || (calm && abAt > 0 && ab.width === innerWidth && ab.height === innerHeight && ab.top === scrollY)) return; abAt = Math.max(1, t); ab.top = scrollY;
  const w = innerWidth, h = innerHeight, col = document.querySelector('.col').offsetWidth, top = document.querySelector('.col').offsetTop - scrollY, s = calm ? 1 : t / 1000; if (ab.width !== w || ab.height !== h) { ab.width = w; ab.height = h; } A.clearRect(0, 0, w, h);
  const step = 150, i0 = Math.max(0, Math.floor((-top - 200) / step)), i1 = Math.ceil((h - top) / step);
  for (const d of [1, -1]) { const at = x => d > 0 ? x : w - x;
    for (let i = i0; i <= i1; i++) { const y = top + 70 + i * step, q = i * 2.7 + d; tendril(A, at(col * .6), y + 34, (d > 0 ? 0 : Math.PI) + Math.sin(q) * .5, Math.min(w * .2, 230) * (.75 + .25 * Math.sin(q * 3)), Math.max(5, col * .13), s, q, d * (i % 2 ? 1 : -1)); coil(A, at(col * .5), y, col * .4, step, s, q); } }
  if (calm) return; if (t > boltAt) {
    boltAt = t + rnd(500, 1900); const d = Math.random() < .5 ? 1 : -1, at = x => d > 0 ? x : w - x, y = rnd(Math.max(60, top + 40), h * .85);
    if (Math.random() < .45) bolts.push({ l: .3, p: zap(at(col * rnd(.2, .8)), y - 130, at(col * rnd(.2, .8)), y + 130, 12, 9) });
    else { const r = (view === 'spin' ? $('stage') : document.querySelector('main')).getBoundingClientRect(), a = rnd(-.6, .6); bolts.push({ l: .32, p: zap(at(col * .85), y, r.left + r.width / 2 - d * r.width * .46 * Math.cos(a), r.top + r.height / 2 + r.height * .46 * Math.sin(a), 16, 20) }); }
  }
  bolts = bolts.filter(b => (b.l -= .033) > 0); for (const b of bolts) drawBolt(A, b.p, Math.min(1, b.l * 5));
}
let last = 0;
function loop(t) {
  const dt = Math.min(.05, (t - last) / 1000); last = t; requestAnimationFrame(loop); abyss(t); showBurst(dt); if (view !== 'spin' || !disc) return; lit += dt; glint += dt; kick *= .86;
  if (spinning) {
    const s = spinning; s.t = Math.min(1, s.t + dt * 1000 / s.ms * (s.rush ? 9 : 1)); rot = s.from + (s.to - s.from) * (1 - (1 - s.t) ** 3.6); energy += (1 - s.t - energy) * .15;
    const i = under(); if (i !== lastI) { lastI = i; $('plaque').textContent = sl[i].label; kick = 1; tone(900 + sl[i].g * 60, 0, .04, 'triangle', .06); } if (s.t >= 1) settle();
  } else { energy *= .95; if (won === null) { if (!calm) rot += dt * .05; const i = under(); if (i !== lastI) { lastI = i; $('plaque').textContent = sl[i].label; } } }
  paint(); const n = fx.width; Y.setTransform(1, 0, 0, 1, 0, 0); Y.clearRect(0, 0, n, n); Y.setTransform(n / 3 * .97, 0, 0, n / 3 * .97, n / 2, n / 2); rimTendrils(Y, calm ? 1 : t / 1000, calm ? 0 : Math.min(1, energy)); FXS[key === 'trt' ? TRAITS[D.race].kind : key](Y, calm ? 1 : t / 1000, calm ? 0 : Math.min(1, energy), P, calm ? 0 : dt);
}
const ro = new ResizeObserver(() => { if (view === 'spin') build(); }); ro.observe($('stage')); document.fonts?.ready.then(() => { if (view === 'spin') build(); });
document.fonts?.load('800 16px "Alegreya Sans"').then(() => { if (view === 'spin') build(); }).catch(() => { });

// ---------- the finished champion ----------
function crown() {
  const { i, ...f } = D, c = cleanChampion({ ...f, id: Date.now().toString(36) + (Math.random() * 1e6 | 0).toString(36), name: newName(), at: Date.now() }); S.draft = null;
  if (!c) return begin(true); S.champs.push(c); S.cur = c.id; keep(c); harp(6, 262); portrait(c, true);
}
const rivalFor = c => S.champs.filter(x => x !== c).at(-1) || GATEKEEPER;
const statRows = c => { const dl = el('dl'); for (const k of ['str', 'spd', 'dur', 'skl', 'mas']) { const d = el('div'); d.innerHTML = icon(k); const b = el('span', 'bar'), i = el('i'); i.style.width = Math.min(100, c[k]) + '%'; b.append(i); d.append(el('dt', '', W[k][0].replace('Fighting skill', 'Skill').replace('Power mastery', 'Mastery')), el('dd', '', STATS[k][gradeOf(c[k])]), el('dd', '', c[k]), b); dl.append(d); } const T = TRAITS[c.race], add = (k, t, v) => { const d = el('div'); d.innerHTML = icon(k); d.append(el('dt', '', t), el('dd', '', v)); dl.append(d); }; if (T.list[c.trt]) { add(T.kind, T.title, T.list[c.trt]); } const Gf = giftOf(c), O = ownOf(c); if (Gf) { add(T.kind, 'Gift', Gf.name); dl.lastChild.append(el('dd', 'wfx', Gf.t)); } if (O) { add('var', 'Own move', O.name); dl.lastChild.append(el('dd', 'wfx', O.t)); } add('wpn', 'Weapon', WEAPONS[c.wpn].name); if (WEAPONS[c.wpn].fx) { const e = el('dd', 'wfx', WEAPONS[c.wpn].fx.t); dl.lastChild.append(e); } for (const e of [c.enc, c.enc2]) if (e) { add('enc', 'Enchantment', ENCHANTS[e].name); dl.lastChild.append(el('dd', 'wfx', ENCHANTS[e].t)); } add('pow', c.pow.length > 1 ? 'Powers' : 'Power', c.pow.map(i => POWERS[i].name).join(' and ')); if (c.abs) { add('frc', 'Abyss', `${FORCES[c.frc].name}, ${ABYSS[c.abs].toLowerCase()}`); dl.lastChild.append(el('dd', 'wfx', FORCES[c.frc].t)); } return dl; };
function portrait(c, fresh) {
  show('crown'); const box = $('crown'), r = raceFor(c), th = el('div', 'throne'), m = el('div', 'marble'), rival = rivalFor(c); th.append(sprite(c));
  const name = el('input'); name.id = 'champName'; name.value = c.name; name.maxLength = 24; name.setAttribute('aria-label', 'Champion name'); const go = btn('', () => fight(c, rivalFor(c)), 'gold'); go.textContent = `Fight ${rival.name}`;
  name.oninput = () => { const v = name.value.trim(); if (v) { c.name = v; save(); } }; name.onchange = () => { name.value = c.name; keep(c); };
  const pl = el('div', 'pl'); pl.append(el('small', '', `${TIERS[r.t]} ${r.name}. Power level`), fmt(powerLevel(c))); const row = el('div', 'row'); row.style.marginTop = '16px'; row.append(go, btn('Choose a rival', () => { hall(); scrollTo(0, 0); }), btn('Spin a new character', () => { begin(); scrollTo(0, 0); }));
  m.append(name, pl, statRows(c), row); const p = el('p', '', rival === GATEKEEPER ? 'Saved to your hall. The next character you spin will be able to face this one.' : `${rival.name} is waiting in your hall at power level ${fmt(powerLevel(rival))}.`); p.style.marginTop = '12px'; m.append(p);
  box.replaceChildren(el('h2', '', fresh ? 'A champion is made' : 'Your champion'), th, m); scrollTo(0, 0);
}

// ---------- hall ----------
// The hall's order is only how it is shown: the saved list itself stays oldest to newest
const SORTS = { new: ['Newest', (a, b) => b.at - a.at], old: ['Oldest', (a, b) => a.at - b.at], strong: ['Strongest', (a, b) => powerLevel(b) - powerLevel(a)], weak: ['Weakest', (a, b) => powerLevel(a) - powerLevel(b)] };
const runes = c => [c.enc, c.enc2].filter(Boolean).map(e => ENCHANTS[e].name).join(' and ') || 'no enchantment took hold';
function hall() {
  show('hall'); const cur = me(), box = $('hall'), cards = el('div', 'cards');
  const card = c => {
    const d = el('div', 'marble card' + (c === cur ? ' me' : '')), r = raceFor(c), row = el('div', 'row'); d.append(sprite(c), el('h3', '', c.name), el('p', '', `${TIERS[r.t]} ${r.name}`), el('strong', '', fmt(powerLevel(c))), el('p', '', c === GATEKEEPER ? 'Always at the gate' : `${c.wins} won, ${c.losses} lost${c.cups ? `, ${c.cups} tournament title${c.cups > 1 ? 's' : ''}` : ''}`));
    if (c === cur) row.append(btn('View', () => portrait(c))); else { if (cur) row.append(btn('Challenge', () => fight(cur, c))); if (c !== GATEKEEPER) row.append(btn('Play as', () => { S.cur = c.id; save(); hall(); })); }
    if (c !== GATEKEEPER) { const b = btn('Release', () => { if (b.dataset.sure) { drop(c); hall(); } else { b.dataset.sure = 1; b.textContent = 'Delete for good?'; setTimeout(() => { if (b.isConnected) { delete b.dataset.sure; b.textContent = 'Release'; } }, 3500); } }); row.append(b); } d.append(row); return d;
  };
  const by = Object.hasOwn(SORTS, S.sort) ? S.sort : 'new'; cards.append(...[...S.champs].reverse().sort(SORTS[by][1]).map(card), card(GATEKEEPER));
  const sort = el('div', 'row sort'); sort.setAttribute('role', 'group'); sort.setAttribute('aria-label', 'Sort champions'); sort.hidden = S.champs.length < 2;
  sort.append(el('span', '', 'Sort by'), ...Object.keys(SORTS).map(k => { const b = btn(SORTS[k][0], () => { S.sort = k; save(); hall(); $('hall').querySelector('.sort [aria-pressed=true]').focus({ preventScroll: true }); }); b.setAttribute('aria-pressed', k === by); return b; }));
  const row = el('div', 'row'); row.append(btn(cleanDraft(S.draft) ? 'Continue your spin' : 'Spin a new character', () => { begin(); scrollTo(0, 0); }, 'gold'));
  const told = S.news.map(byId).filter(Boolean), news = el('div', 'marble news'); news.hidden = !told.length;
  if (told.length) { const ul = el('ul'); ul.append(...told.map(c => { const li = el('li'); li.append(el('b', '', c.name), ` ${WEAPONS[c.wpn].name}: `, el('span', '', runes(c))); return li; })); news.append(el('h3', '', 'The enchanting wheel has spun for your champions'), ul, btn('Got it', () => { S.news = []; save(); hall(); })); }
  box.replaceChildren(el('h2', '', 'Hall of champions'), el('p', '', cur ? `You are playing as ${cur.name}. Pick anyone here to challenge.` : 'Nobody has been crowned yet. Spin a character and they will stand here.'), row, news, sort, cards);
}

// ---------- arena ----------
let hurry = null; const wait = ms => new Promise(r => { if (duel?.skip) return r(); const id = setTimeout(r, ms * (calm ? .6 : 1) / (duel?.cup || run ? S.pace : S.auto && S.fast ? 3 : 1)); hurry = () => { clearTimeout(id); r(); }; });
function fight(c, foe, cup) { // cup: {title} when this is a tournament match, which plays itself
  show('arena', 'spd'); const G = duel = { f: [fighter(c), fighter(foe)], ui: [], busy: true, done: false, cup }, ring = el('div', 'ring');
  G.f.forEach((f, i) => { const s = el('div', 'side' + (i ? ' foe' : '')), pose = el('div', 'pose'), tag = el('div', 'marble tag'), hp = el('div', 'hp'), bar = el('i'), txt = el('span'), mv = el('div'); mv.style.cssText = 'width:100%;display:grid;justify-items:center'; mv.append(sprite(f.c)); pose.append(mv); hp.append(bar); tag.append(el('h3', '', f.c.name), hp, txt); s.append(pose, tag); ring.append(s); G.ui.push({ pose, mv, hp, bar, txt }); });
  const log = el('div', 'marble'); log.id = 'log'; log.setAttribute('role', 'status'); const mv = el('div'), au = el('div', 'row'); mv.id = 'moves'; au.id = 'auto'; $('arena').replaceChildren(el('h2', '', cup ? cup.title : 'The abyssal arena'), ring, log, mv, au); G.log = log; G.mv = mv; G.au = au; (cup ? cupBar : autoBar)(G); scrollTo(0, 0);
  G.turn = c.spd >= foe.spd ? 0 : 1; bars(G); moves(G); log.textContent = G.turn ? `${foe.name} is faster and moves first.` : `${c.name} is faster and moves first.`; wait(1100).then(() => next(G));
}
const bars = G => G.f.forEach((f, i) => { const u = G.ui[i]; u.bar.style.width = f.hp / f.max * 100 + '%'; u.hp.classList.toggle('low', f.hp < f.max * .3); u.txt.textContent = `${f.hp} of ${f.max} health${f.burn ? ', burning' : ''}${f.stun ? ', stunned' : ''}${f.weak ? ', weakened' : ''}${weary(f) ? ', tiring' : ''}`; u.pose.classList.toggle('guard', f.guard); u.pose.classList.toggle('ward', f.ward); });
function moves(G) {
  if (G.cup) return;
  const f = G.f[0], c = f.c, mk = (t, s, m, off, cls) => { const b = btn(t, () => { if (!G.busy) go(G, m); }, cls); b.append(el('small', '', s)); b.disabled = G.busy || off; return b; };
  G.mv.replaceChildren(mk('Strike', WEAPONS[c.wpn].name + [c.enc, c.enc2].map(e => e ? `, ${ENCHANTS[e].name}` : '').join('') + (WEAPONS[c.wpn].fx ? '. ' + WEAPONS[c.wpn].fx.t : ''), 'strike', false, 'gold'), ...c.pow.map((p, i) => mk(POWERS[p].name, f.cd[i] ? `Ready in ${f.cd[i]} turn${f.cd[i] > 1 ? 's' : ''}` : FX_TEXT[POWERS[p].fx], i, f.cd[i] > 0)), ...(c.abs ? [mk(FORCES[c.frc].name, f.fcd ? `Wakes in ${f.fcd} turn${f.fcd > 1 ? 's' : ''}` : FORCES[c.frc].t, 'abyss', f.fcd > 0, 'force')] : []), ...(ownOf(c) ? [mk(ownOf(c).name, f.vcd ? `Ready in ${f.vcd} turn${f.vcd > 1 ? 's' : ''}` : ownOf(c).t, 'own', f.vcd > 0, 'force')] : []), mk('Guard', f.gcd ? 'Ready in 1 turn' : 'Halve the next blows, recover', 'guard', f.gcd > 0));
}
function autoBar(G) { // auto plays the best move for both sides; it can be switched at any moment and is remembered
  const a = btn(S.auto ? 'Auto fight is on' : 'Auto fight', () => { wake(); S.auto = !S.auto; save(); autoBar(G); if (S.auto && !G.busy) go(G, bestMove(G.f[0], G.f[1])); }), s = btn(S.fast ? 'Speed: fast' : 'Speed: normal', () => { S.fast = !S.fast; save(); autoBar(G); });
  a.id = 'bAuto'; a.setAttribute('aria-pressed', S.auto); s.id = 'bFast'; const had = document.activeElement?.id; G.au.replaceChildren(a, ...(S.auto ? [s] : []), el('p', '', S.auto ? 'Both fighters choose their best move.' : 'Let both fighters choose their best move.')); if (had === 'bAuto' || had === 'bFast') $(had)?.focus();
}
const flash = (n, cls, ms) => { n.classList.remove(cls); void n.offsetWidth; n.classList.add(cls); setTimeout(() => n.classList.remove(cls), ms); };
const pop = (u, t, c, cls = '') => { const p = el('span', 'pop ' + cls, t); if (c) p.style.color = c; u.pose.append(p); setTimeout(() => p.remove(), 1000); };
async function next(G) { // the side to move takes its burn and stun, then acts
  if (duel !== G) return; if (G.paused) { G.held = true; return; } const a = G.f[G.turn], u = G.ui[G.turn], { ev, go: can } = upkeep(a);
  for (const e of ev) { G.log.textContent = e.text; SND[e.type](); pop(u, { burn: '-' + e.n, regen: '+' + e.n, stun: 'Stunned' }[e.type], e.type === 'regen' ? '#a8ffc0' : '#ffc04a'); bars(G); await wait(900); if (duel !== G) return; }
  if (a.hp <= 0) return finish(G, 1 - G.turn); if (!can) { bars(G); G.turn = 1 - G.turn; return next(G); }
  if (S.auto || G.cup) go(G, bestMove(a, G.f[1 - G.turn])); else if (G.turn) go(G, foeMove(a, G.f[0])); else { G.busy = false; moves(G); }
}
async function go(G, move) {
  const i = G.turn, a = G.f[i], b = G.f[1 - i], ua = G.ui[i], ub = G.ui[1 - i]; G.busy = true; const [e] = act(a, b, move); moves(G);
  if (move !== 'guard') { flash(ua.mv, 'lunge', 420); await wait(190); if (duel !== G) return; }
  SND[e.type](); G.log.textContent = e.text;
  if (e.type === 'hit' || e.type === 'crit' || e.type === 'power') { if (e.c) { const l = el('i', 'blast'); l.style.setProperty('--b', e.c); ub.pose.append(l); setTimeout(() => l.remove(), 600); } flash(ub.mv, 'hurt', 400); pop(ub, (e.type === 'crit' ? 'Crit ' : '') + '-' + e.n, e.type === 'crit' ? '#ffe04a' : '#fff'); if (e.say) pop(ua, e.say, e.c || '#d8bcff', 'say'); }
  else pop(e.type === 'miss' ? ub : ua, { miss: 'Dodged', fizzle: 'Fizzled', guard: e.n ? '+' + e.n : 'Guard' }[e.type], e.type === 'guard' ? '#a8ffc0' : '#fff');
  bars(G); await wait(1250); if (duel !== G) return; if (b.hp <= 0) return finish(G, i);
  if (extraTurn(a, b)) { G.log.textContent = `${a.c.name} is fast enough to move again.`; await wait(800); if (duel !== G) return; } else G.turn = 1 - i; next(G);
}
function finish(G, w) {
  if (G.done) return; G.done = true; if (G.cup) return cupResult(G, w); G.au.remove(); const [c, foe] = G.f.map(f => f.c), win = G.f[w].c, lose = G.f[1 - w].c; win.wins++; lose.losses++; for (const x of [c, foe]) if (x !== GATEKEEPER && byId(x.id)) keep(x);
  G.ui[1 - w].mv.classList.add('down'); $('arena').querySelector('h2').textContent = w ? 'You have fallen' : 'Victory'; G.log.textContent = w ? `${win.name} holds the arena. ${lose.name} will want another try.` : `${win.name} defeats ${lose.name}.`; if (w) tone(260, 0, 1, 'triangle', .1, 90); else harp(6);
  G.mv.replaceChildren(btn('Spin a new character', () => { duel = null; begin(); scrollTo(0, 0); }, 'gold'), btn('Fight again', () => fight(c, foe)), btn('Choose a rival', () => { duel = null; hall(); scrollTo(0, 0); }));
}

// ---------- tournament ----------
// S.cup is the bracket: {size, t: copies of the entrants in draw order, w: winners so far}. It is saved after every match.
let picks = [], mode = 'strong', seeded = true; // mode: how the places were filled, or 'hand' once you choose your own
const roundName = n => ({ 2: 'Final', 4: 'Semifinals', 8: 'Quarterfinals' })[n] || `Round of ${n}`, guest = c => c.id.startsWith('guest-');
const strongest = () => [...S.champs].sort(SORTS.strong[1]).map(c => c.id), mixed = l => { l = [...l]; for (let i = l.length - 1; i > 0; i--) { const j = Math.random() * (i + 1) | 0;[l[i], l[j]] = [l[j], l[i]]; } return l; };
const paceBtn = redraw => btn(`Speed: ${{ 1: 'normal', 3: 'fast', 8: 'very fast' }[S.pace]}`, () => { S.pace = { 1: 3, 3: 8, 8: 1 }[S.pace]; save(); redraw(); });
const chips = (name, list, on, set) => { const d = el('div', 'row sort'); d.setAttribute('role', 'group'); d.setAttribute('aria-label', name); d.append(el('span', '', name), ...list.map(([k, t]) => { const b = btn(t, () => set(k)); if (on !== null) b.setAttribute('aria-pressed', k === on); return b; })); return d; };
function cupView() { if (S.cup) cupBracket(); else cupSetup(); }
const fill = m => { mode = m; picks = (m === 'none' ? [] : m === 'strong' ? strongest() : m === 'new' ? [...S.champs].reverse().map(c => c.id) : m === 'random' ? mixed(S.champs.map(c => c.id)) : picks.filter(byId)).slice(0, S.cupSize); };
function cupSetup(keep) {
  show('cup', 'frc'); const n = S.cupSize; if (!keep) fill(mode); const left = n - picks.length, again = l => { mode = 'hand'; picks = l; cupSetup(true); };
  const cards = el('div', 'cards picks'); cards.append(...[...S.champs].sort(SORTS.strong[1]).map(c => {
    const on = picks.includes(c.id), b = btn('', () => { if (!on && !left) return; const y = scrollY; again(on ? picks.filter(x => x !== c.id) : [...picks, c.id]); scrollTo(0, y); $('cup').querySelector(`[data-id="${c.id}"]`)?.focus({ preventScroll: true }); }), d = el('div');
    b.dataset.id = c.id; b.setAttribute('aria-pressed', on); b.disabled = !on && !left; d.append(el('b', '', c.name), el('small', '', raceFor(c).name), el('small', '', `Power level ${fmt(powerLevel(c))}`)); b.append(sprite(c), d); return b;
  }));
  const go = el('div', 'row'); go.append(btn('Start the tournament', () => { wake(); startCup(); }, 'gold'));
  $('cup').replaceChildren(el('h2', '', 'Tournament'), chips('Bracket size', CUP_SIZES.map(k => [k, `${k} fighters`]), n, k => { S.cupSize = k; save(); cupSetup(); }),
    chips('Draw', [[true, 'Seeded'], [false, 'Random']], seeded, k => { seeded = k; cupSetup(true); }), el('p', '', seeded ? 'The strongest are kept apart until the later rounds.' : 'Anyone can meet anyone in the first round.'), go,
    el('h3', '', 'Your champions'), el('p', '', S.champs.length ? `${picks.length} of ${n} places taken.${left ? ` Newly spun challengers of similar strength take the other ${left}.` : ' The bracket is full.'}` : `Your hall is empty, so ${n} newly spun challengers will fight it out.`), ...(S.champs.length ? [chips('Pick', [['strong', 'Strongest'], ['new', 'Newest'], ['random', 'Random'], ['none', 'Nobody']], mode, k => { fill(k); cupSetup(true); }), cards] : []));
}
function startCup(same) { // empty places go to the closest matches from a crowd of fresh spins
  let t = same || picks.map(id => ({ ...byId(id) }));
  if (!same) { const n = S.cupSize, crowd = Array.from({ length: n * 14 }, (_, i) => rollChampion('guest-' + i)), aim = t.map(powerLevel); for (let i = 0; t.length < n; i++) { const p = aim.length ? aim[i % aim.length] : null, j = p === null ? 0 : crowd.reduce((b, c, k) => Math.abs(Math.log(powerLevel(c) / p)) < Math.abs(Math.log(powerLevel(crowd[b]) / p)) ? k : b, 0); t.push(...crowd.splice(j, 1)); } }
  t = seeded ? [...t].sort(SORTS.strong[1]) : mixed(t); if (seeded) t = seedOrder(t.length).map(s => t[s]); S.cup = cleanCup({ size: t.length, t, w: [] }); save(); playCup();
}
function cupBracket(note) {
  show('cup', 'frc'); const { size, t, w } = S.cup, R = cupRounds(size, w), now = cupMatch(size, w), box = $('cup'), br = el('div', 'bracket'), row = el('div', 'row'); let hot = null;
  for (let k = 0; k < R.length - 1; k++) {
    const col = el('div', 'round'), list = el('div', 'ms'); col.append(el('h3', '', roundName(R[k].length)), list);
    for (let i = 0; i < R[k].length / 2; i++) {
      const m = el('div', 'm'), d = el('div', 'marble'), won = R[k + 1][i]; if (now && now.round === k && now.i === i) { m.classList.add('now'); hot = m; }
      for (const p of [R[k][i * 2], R[k][i * 2 + 1]]) { const c = t[p], e = el('div', 'who' + (c ? (guest(c) ? '' : ' mine') + (won === undefined ? '' : won === p ? ' won' : ' out') : ' tba')); if (c) e.append(sprite(c), el('span', '', c.name), el('small', '', fmt(powerLevel(c)))); else e.append(el('span', '', 'To be decided')); d.append(e); }
      m.append(d); list.append(m);
    } br.append(col);
  }
  br.tabIndex = 0; br.setAttribute('role', 'region'); br.setAttribute('aria-label', 'Tournament bracket'); const fresh = btn('New tournament', () => { if (now && w.length && !fresh.dataset.sure) { fresh.dataset.sure = 1; fresh.textContent = 'Scrap this one?'; setTimeout(() => { if (fresh.isConnected) { delete fresh.dataset.sure; fresh.textContent = 'New tournament'; } }, 3500); return; } duel = run = null; S.cup = null; save(); cupSetup(); scrollTo(0, 0); }), top = [];
  if (now) {
    row.append(btn(run ? 'Pause' : w.length ? 'Resume the tournament' : 'Start the fights', () => { wake(); if (run) { run = null; cupBracket(); } else playCup(); }, 'gold'), paceBtn(() => { const y = scrollY; cupBracket(note); scrollTo(0, y); }), btn('Skip to the end', skipCup), fresh);
    top.push(el('p', '', note || `${roundName(R[now.round].length)}, match ${now.i + 1} of ${now.of}: ${t[now.a].name} against ${t[now.b].name}.`));
  } else {
    const c = t[w.at(-1)], th = el('div', 'throne'); th.append(sprite(c)); top.push(th, el('p', 'champ', `${c.name} wins the tournament`), el('p', '', `${TIERS[raceFor(c).t]} ${raceFor(c).name}, power level ${fmt(powerLevel(c))}. ${guest(c) ? 'A wandering challenger takes the title.' : 'The title is on their card in your hall.'}`));
    row.append(btn('Run it again', () => { wake(); startCup(t); }, 'gold'), fresh);
  }
  box.replaceChildren(el('h2', '', now ? `Tournament of ${size}` : 'Tournament champion'), ...top, row, br); if (hot) { br.scrollLeft = hot.offsetLeft - (br.clientWidth - hot.offsetWidth) / 2; }
  return hot;
}
// run is set while the tournament is playing itself; leaving the page or pausing clears it
async function playCup() {
  const R = run = {}, m = cupMatch(S.cup.size, S.cup.w); duel = null; if (!m) { run = null; cupBracket(); scrollTo(0, 0); return; }
  const hot = cupBracket(), r = hot.getBoundingClientRect(); scrollTo(0, Math.max(0, r.bottom - innerHeight + 40 + scrollY)); await wait(2200); if (run !== R || view !== 'cup') return;
  const { t } = S.cup, name = roundName(m.of * 2); fight(t[m.a], t[m.b], { m, title: m.of > 1 ? `${name}, match ${m.i + 1} of ${m.of}` : 'The final' });
}
function cupBar(G) {
  const had = [...G.au.children].indexOf(document.activeElement), pause = btn(G.paused ? 'Resume' : 'Pause', () => { G.paused = !G.paused; cupBar(G); if (!G.paused && G.held) { G.held = false; next(G); } });
  G.au.replaceChildren(pause, paceBtn(() => cupBar(G)), btn('Skip this fight', () => { G.skip = true; G.paused = false; if (G.held) { G.held = false; next(G); } else hurry?.(); }), btn('Show the bracket', () => { duel = run = null; cupBracket(); scrollTo(0, 0); })); if (had >= 0) G.au.children[had]?.focus();
}
const record = p => { S.cup.w.push(p); if (S.cup.w.length === S.cup.size - 1) { const c = byId(S.cup.t[p].id); if (c) { c.cups++; keep(c); } } save(); };
async function cupResult(G, w) {
  const { m } = G.cup, win = G.f[w].c, lose = G.f[1 - w].c; G.skip = false; record(w ? m.b : m.a); G.au.replaceChildren(); bars(G); G.ui[1 - w].mv.classList.add('down');
  $('arena').querySelector('h2').textContent = m.of > 1 ? `${win.name} advances` : `${win.name} is champion`; G.log.textContent = `${win.name} defeats ${lose.name}.`; harp(m.of > 1 ? 3 : 6); await wait(2000); if (duel === G) playCup();
}
function skipCup() { duel = run = null; for (let m; (m = cupMatch(S.cup.size, S.cup.w));) record(settleFight([fighter(S.cup.t[m.a]), fighter(S.cup.t[m.b])]) ? m.b : m.a); harp(6); cupBracket(); scrollTo(0, 0); }

begin(); requestAnimationFrame(loop);
}
