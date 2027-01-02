{
const $ = id => document.getElementById(id), KEY = 'spare-change-save';
let tab = 'today', openInd = null, qty = 1, autoWait = 0, why = '', shown = '', saveAt = 0, taken = false;

const UNITS = ['', '', 'M', 'B', 'T', 'Qa', 'Qi', 'Sx', 'Sp', 'Oc', 'No'];
function money(n) {
  const s = n < 0 ? '-$' : '$'; n = Math.abs(n);
  if (n < 100 && n % 1 > .004) return s + n.toFixed(2);
  if (n < 1e6) return s + Math.floor(n).toLocaleString('en-US');
  const e = Math.min(UNITS.length - 1, Math.floor(Math.log10(n) / 3 + 1e-9)), v = n / 1000 ** e;
  return s + (Math.floor(v * 100) / 100).toFixed(v < 100 ? 2 : 1) + UNITS[e];
}
const plural = (n, w) => `${n} ${w}${n === 1 ? '' : 's'}`;
const daysLeft = j => Math.max(0, Math.ceil((j.need - (S.xp[j.id] || 0)) / M.xp - 1e-9));
const ICON = {
  today:'M12 3v2M12 19v2M3 12h2M19 12h2M6 6l1 1M17 17l1 1M6 18l1-1M17 7l1-1M12 8a4 4 0 1 0 0 8 4 4 0 0 0 0-8', jobs:'M12 20v-6M12 14H6V9M12 14h6V9M4 4h4v5H4zM16 4h4v5h-4zM10 17h4v4h-4z', biz:'M4 10v10h16V10M3 10l2-6h14l2 6zM10 20v-6h4v6', life:'M3 11l9-7 9 7M6 9v11h12V9M10 20v-5h4v5', market:'M3 17l5-6 4 4 8-10M15 5h5v5',
  street:'M12 20s-7-5-7-10a4 4 0 0 1 7-2 4 4 0 0 1 7 2c0 5-7 10-7 10z', food:'M7 3v7M4 3v4a3 3 0 0 0 6 0V3M7 10v11M17 21V3c-3 1-4 5-4 9h4', retail:'M5 8h14l1 13H4zM8 8a4 4 0 0 1 8 0', farm:'M12 21v-9M12 12c0-5-3-7-8-7 0 5 3 7 8 7zM12 15c0-4 3-6 8-6 0 4-3 6-8 6', build:'M4 21h16M8 21V4h3v17M3 7h18M18 7v6', factory:'M3 21V11l6-4v4l6-4v4l6-4v14zM7 16h2M13 16h2', transport:'M2 6h12v11H2zM14 10h4l4 4v3h-8M6 17a2 2 0 1 0 .1 0M17 17a2 2 0 1 0 .1 0', media:'M3 8h18v12H3zM3 8l3-5M9 8l3-5M15 8l3-5', sport:'M7 4h10v6a5 5 0 0 1-10 0zM7 6H3c0 4 2 5 4 5M17 6h4c0 4-2 5-4 5M12 15v5M8 20h8', health:'M9 3h6v6h6v6h-6v6H9v-6H3V9h6z', office:'M2 9l10-5 10 5-10 5zM6 11v6c4 3 8 3 12 0v-6', public:'M3 21h18M5 21V11M10 21V11M14 21V11M19 21V11M3 11h18M12 3l8 8H4z', estate:'M4 21V8l6-5v18M10 21V9h10v12M14 13h2M14 17h2', tech:'M4 4h16v12H4zM9 20h6M12 16v4M9 8l-2 2 2 2M15 8l2 2-2 2', energy:'M13 2L5 14h6l-1 8 8-12h-6z', finance:'M12 3v18M17 7c-1-2-9-3-9 1s9 3 9 7-8 4-10 1', law:'M12 3v18M7 21h10M5 6h14M5 6l-3 7h6zM19 6l-3 7h6z', science:'M12 2c4 4 4 10 2 14h-4C8 12 8 6 12 2zM10 13l-4 5h4M14 13l4 5h-4M12 19v3',
  military:'M12 2l8 3v6c0 5-3 9-8 11-5-2-8-6-8-11V5zM8 11l4-3 4 3M8 15l4-3 4 3', fashion:'M8 3l4 3 4-3 5 4-3 4-2-1v11H8V10l-2 1-3-4z', mining:'M5 21L15 9M6 6c5-4 11-2 14 6M13 7l4 4', auto:'M3 16v-4l3-1 2-5h8l2 5 3 1v4zM7 16a2 2 0 1 0 .1 0M17 16a2 2 0 1 0 .1 0M7 11h10', telecom:'M12 11v10M9 21h6M12 8a1.5 1.5 0 1 0 .1 0M8 13a5 5 0 0 1 0-7M16 13a5 5 0 0 0 0-7M5 16a9 9 0 0 1 0-13M19 16a9 9 0 0 0 0-13', wizard:'M12 2l5 14H7zM3 19c4-4 14-4 18 0-4 3-14 3-18 0zM11 9l2 2', alien:'M7 11a5 6 0 0 1 10 0M2 13c0-3 20-3 20 0s-20 4-20 0M7 17l-2 4M17 17l2 4M12 17v4', hero:'M4 4h16l-3 5-5 12L7 9zM9 8h6', pirate:'M12 3a7 7 0 0 0-4 13v3h8v-3a7 7 0 0 0-4-13zM9 10v1M15 10v1M4 21l16-3M20 21L4 18', spy:'M3 10h18M6 10l2-6h8l2 6M7 13a3 3 0 1 0 .1 0M17 13a3 3 0 1 0 .1 0M10 16h4', time:'M12 5a8 8 0 1 0 .1 0M12 9v4l3 2M10 2h4', vampire:'M3 6c3 0 5 2 6 4l3-3 3 3c1-2 3-4 6-4-1 3-1 6-3 9-2-1-4 0-6 4-2-4-4-5-6-4-2-3-2-6-3-9z', sea:'M12 3v18M6 5v4a6 6 0 0 0 12 0V5M9 21h6M4 7l2-2 2 2M16 7l2-2 2 2M10 5l2-2 2 2', insure:'M12 3v1M3 13a9 9 0 0 1 18 0zM12 13v6a2 2 0 0 0 4 0'
};
const svg = k => `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="${ICON[k]}"/></svg>`;
const ico = I => `<span class="ico" style="background:${I.color}">${svg(I.id)}</span>`;
const bar = f => `<div class="bar"><i style="width:${Math.min(100, Math.max(0, f * 100)).toFixed(1)}%"></i></div>`;
const buy = (act, label, ok, sub = '') => `<button class="buy" data-a="${act}" ${ok && S.phase === 'night' ? '' : 'disabled'}>${label}${sub ? `<small>${sub}</small>` : ''}</button>`;
const row = (name, note, btn) => `<div class="row"><div class="g"><b>${name}</b><p class="s">${note}</p></div>${btn}</div>`;
const closed = () => S.phase === 'day' ? `<p class="s">Have a look around. You can buy things and change jobs tonight.</p>` : '';
const KIND = { pay:'job pay', xp:'experience', biz:'business income' };
const effect = u => u.kind in KIND ? `+${Math.round(u.v * 100)}% ${KIND[u.kind]}` : u.kind === 'cost' ? `-${u.v * 100}% living costs` : '';

const VIEW = {
  today() {
    const n = S.phase === 'night', d = n ? S.last : S.today, w = netWorth(), st = stageOf(w), nx = STAGES[st + 1]; let h = '';
    if (d) {
      const inn = d.pay + d.biz + d.tap + d.div;
      h += `<div class="card"><h2>${n ? `Day ${S.day} is done` : 'Working the day'}</h2>${n ? `<p class="big">${money(inn - d.cost)}</p>` : ''}<div class="led">
        <span>${n ? 'Job pay' : S.jobs.length > 1 ? `${S.jobs.length} jobs, about` : JOBS[S.job].name + ', about'}</span><b>${money(n ? d.pay : allPay())}</b>${d.biz ? `<span>Businesses</span><b>${money(d.biz)}</b>` : ''}${d.tap ? `<span>Hustle</span><b id="tapsum">${money(d.tap)}</b>` : ''}${d.div ? `<span>Dividends</span><b>${money(d.div)}</b>` : ''}${d.cost ? `<span>Living costs</span><b>-${money(d.cost)}</b>` : ''}</div></div>`;
    }
    const o = offers();
    if (n) {
      const jobs = o.filter(x => x.kind === 'job').sort((a, b) => !!from(b.x) - !!from(a.x) || b.x.pay - a.x.pay), more = jobs.length - 4;
      if (jobs.length) h += `<h3 class="head">Jobs on offer</h3><div class="list">${jobs.slice(0, 4).map(({ x }) => row(x.name, `${from(x) ? `Move up from ${JOBS[from(x)].name}` : IND[x.ind].name}. ${money(jobPay(x))} a day, ${x.energy} energy`, shortBy(x) <= 0 ? buy('job:' + x.id, from(x) ? 'Move up' : 'Take it', true) : buy('node:' + x.id, 'Swap', true))).join('')}${more > 0 ? `<p class="s">${more} more in Careers</p>` : ''}</div>`;
      const b = bestBiz(), rest = o.filter(x => x.kind !== 'job').sort((a, c) => c.x.cost - a.x.cost).slice(0, 4);
      let L2 = rest.map(({ kind, x }) => kind === 'up' ? row(x.name, effect(x) || x.note, buy('up:' + x.id, money(x.cost), true)) : kind === 'home' ? row(x.name, 'New home. ' + x.note, buy('home:' + x.i, money(x.cost), true)) : row(x.name, `${plural(x.days, 'day')} of evening classes`, buy('edu', money(x.cost), true))).join('');
      if (b && bizCost(b) <= S.cash) L2 += row(b.name, `Best value business, +${money(bizEach(b))} a day`, buy('biz:' + b.id + ':1', money(bizCost(b)), true));
      if (L2) h += `<h3 class="head">You can afford</h3><div class="list">${L2}</div>`;
      else if (!jobs.length) h += `<div class="card"><h3>Save up tonight</h3><p class="s">${nextGoal()}</p></div>`;
    } else h += `<div class="card"><h3>Up next</h3><p class="s">${nextGoal()}</p></div>`;
    h += `<div class="card"><div class="row"><div class="g"><h3>${STAGES[st][1]}</h3><p class="s">Net worth ${money(w)}</p></div>${nx ? `<p class="s" style="text-align:right">${nx[1]}<br>at ${money(nx[0])}</p>` : ''}</div>${nx ? '<div style="height:8px"></div>' + bar((w - STAGES[st][0]) / (nx[0] - STAGES[st][0])) : ''}
      <p class="s" style="margin-top:10px">${INDUSTRIES.filter(I => !I.secret && S.topped[I.id]).length} of ${INDUSTRIES.filter(I => !I.secret).length} industries topped${INDUSTRIES.some(I => I.secret && indOpen(I)) ? `, ${INDUSTRIES.filter(I => I.secret && indOpen(I)).length} secret found` : ''}. Lifetime earnings ${money(S.made)}.</p></div>`;
    return h;
  },
  jobs() {
    if (openInd) return careerTree(IND[openInd]);
    const list = INDUSTRIES.filter(I => !I.secret || indOpen(I)).sort((a, b) => S.jobs.some(x => JOBS[x].ind === b.id) - S.jobs.some(x => JOBS[x].ind === a.id) || indOpen(b) - indOpen(a));
    return `<h2>Careers</h2>${closed()}${jobsCard()}<h3 class="head">Industries</h3><div class="list" style="padding:0 14px">${list.map(I => {
      const t = best(I.id), ok = indOpen(I), all = I.rows.length, at = t < 0 ? 0 : t - I.s + 1;
      return `<button class="ind row ${ok ? '' : 'off'}" data-a="ind:${I.id}">${ico(I)}<span class="g"><b>${I.name}</b><span class="s" style="display:block">${S.topped[I.id] ? 'Topped: +20% job pay, +10% business income' : at ? `Rung ${at} of ${all}: ${I.jobs[at - 1].filter(j => S.xp[j.id] || working(j.id)).map(j => j.name).join(', ')}` : ok ? `Open. Starts as ${I.jobs[0][0].name}` : openText(I)}</span>${at ? bar(at / all) : ''}</span></button>`; }).join('')}</div>`;
  },
  biz() {
    const vis = BIZ.filter(bizOpen).sort((a, b) => a.cost - b.cost), g = BIZ.find(b => !b.ind && !bizOpen(b)), lock = BIZ.filter(b => b.ind && !bizOpen(b) && indOpen(IND[b.ind])).sort((a, b) => a.cost - b.cost).slice(0, 4);
    const items = vis.map(b => { const own = S.own[b.id] || 0, n = qty || Math.max(1, bizMax(b)), c = bizCost(b, n), m = MILESTONES.find(x => x > own);
      return row(`${b.name}${own ? ` &times;${own}` : ''}`, `${own ? `<span class="good">${money(own * bizEach(b))} a day</span>. ` : `+${money(bizEach(b))} a day each. `}${own && m ? `Doubles at ${m}.` : ''}`, buy(`biz:${b.id}:${n}`, money(c), c <= S.cash, 'Buy ' + n)); }).join('');
    return `<div class="row"><div class="g"><h2>Businesses</h2><p class="s">Earning <span class="good">${money(bizTotal())} a day</span> without you</p></div></div>${closed()}
      <div class="seg">${[1, 10, 0].map(q => `<button data-a="qty:${q}" aria-pressed="${q === qty}">${q ? 'Buy ' + q : 'Buy max'}</button>`).join('')}</div>
      ${items ? `<div class="list">${items}</div>` : `<div class="card"><p>Nothing yet. Your first is the recycling route at ${money(BIZ[0].cost)}.</p></div>`}
      <h3 class="head">Not open yet</h3><div class="list">${g ? row(g.name, `Appears at a net worth of about ${money(g.cost * .35)}`, '') : ''}${lock.map(b => { const I = IND[b.ind]; return row(b.name, `Work as ${I.jobs[b.tier - I.s].map(j => j.name).join(' or ')} in ${I.name.toLowerCase()}`, ''); }).join('') || (g ? '' : '<p class="s">You have found them all.</p>')}</div>`;
  },
  life() {
    const h = HOMES[S.home], next = HOMES.slice(S.home + 1, S.home + 4), e = SCHOOL[S.edu + 1], ups = UPGRADES.filter(u => !S.up[u.id]), show = ups.slice(0, 7);
    return `<h2>Your life</h2>${closed()}<div class="card"><h3>${h.name}</h3><p class="s">${h.note} ${h.upkeep ? `Costs ${money(upkeep())} a day.` : 'Costs nothing.'}</p></div>
      ${next.length ? `<h3 class="head">Move somewhere better</h3><div class="list">${next.map(x => row(x.name, `${money(x.upkeep * M.cost)} a day. +${8 * (x.i - S.home)}% job pay, +${x.i - S.home} energy${x.i < 10 ? ", opens better jobs" : ""}.`, buy('home:' + x.i, money(x.cost), x.cost <= S.cash))).join('')}</div>` : ''}
      <h3 class="head">School</h3><div class="card">${e ? S.study ? `<b>${e.name}</b><p class="s">In evening classes, ${plural(S.study, 'day')} left</p><div style="height:8px"></div>${bar(1 - S.study / e.days)}` : row(e.name, `${plural(e.days, 'day')} of evening classes. You have: ${SCHOOL[S.edu].name.toLowerCase()}.`, buy('edu', money(e.cost), e.cost <= S.cash)) : '<b>Doctorate</b><p class="s">You have learned all they can teach.</p>'}</div>
      <div class="head"><h3>Upgrades</h3><span class="s">${UPGRADES.length - ups.length} of ${UPGRADES.length} owned</span></div>${show.length ? `<div class="list">${show.map(u => row(u.name, `${effect(u) ? `<span class="good">${effect(u)}</span>. ` : ''}${u.note}`, buy('up:' + u.id, money(u.cost), u.cost <= S.cash))).join('')}</div>` : '<div class="card"><p>You own every upgrade.</p></div>'}`;
  },
  market() {
    if (!S.up.broker) { const u = UPGRADES.find(x => x.id === 'broker'); return `<h2>Stock market</h2>${closed()}<div class="card">${row(u.name, 'Buy and sell shares in eight companies. Prices move once a day, and some pay dividends.', buy('up:broker', money(u.cost), u.cost <= S.cash))}</div>`; }
    const v = stockValue(), paid = S.stocks.reduce((a, s) => a + s.paid, 0);
    return `<h2>Stock market</h2><div class="card"><p class="big">${money(v)}</p><p class="s">${v ? `${v >= paid ? 'Up' : 'Down'} ${money(Math.abs(v - paid))} on what you paid` : 'You hold no shares yet.'}</p></div>${closed()}
      <div class="list">${STOCKS.map((d, i) => { const s = S.stocks[i], p = price(i), y = s.h[s.h.length - 2] || p, ch = (p / y - 1) * 100, c = ch < 0 ? 'var(--act)' : 'var(--good)', lo = Math.min(...s.h), hi = Math.max(...s.h);
        const line = s.h.length > 1 ? 'M' + s.h.map((q, k) => `${(k / (s.h.length - 1) * 76).toFixed(1)} ${(31 - (q - lo) / (hi - lo || 1) * 28).toFixed(1)}`).join('L') : 'M0 17H76', dis = S.phase === 'night' ? '' : 'disabled';
        return `<div><div class="row"><div class="g"><b>${d.t}</b> <span class="s">${d.name}</span><p class="s">${s.n ? `Holding ${money(s.n * p)}` : d.div ? `Pays ${(d.div * 100).toFixed(2)}% a day` : 'No dividend'}${S.up.analyst ? `. Trend ${s.tr > 0 ? 'rising' : s.tr < 0 ? 'falling' : 'flat'}` : ''}</p></div><svg class="spark" viewBox="0 0 76 34" aria-hidden="true"><path d="${line}" style="stroke:${c}"/></svg><div style="text-align:right"><b>${'$' + p.toFixed(2)}</b><p class="s" style="color:${c}">${ch < 0 ? '' : '+'}${ch.toFixed(1)}%</p></div></div>
          <div class="btns"><button class="ghost" data-a="tr:${i}:.1" ${S.cash < 10 ? 'disabled' : dis}>Buy 10%</button><button class="ghost" data-a="tr:${i}:.5" ${S.cash < 2 ? 'disabled' : dis}>Buy 50%</button><button class="ghost" data-a="tr:${i}:-.5" ${s.n ? dis : 'disabled'}>Sell half</button><button class="ghost" data-a="tr:${i}:-1" ${s.n ? dis : 'disabled'}>Sell all</button></div></div>`; }).join('')}</div><p class="s">Buy buttons spend that share of your cash.</p>`;
  }
};
const TABS = [['today', 'Today'], ['jobs', 'Careers'], ['biz', 'Business'], ['life', 'Life'], ['market', 'Market']];

const pips = () => { const ends = []; S.jobs.reduce((a, id) => (ends.push(a + JOBS[id].energy), a + JOBS[id].energy), 0); return `<div class="pips" aria-hidden="true">${Array.from({ length:energyMax() }, (_, i) => `<i class="${i < energyUsed() ? 'on' : ''}${ends.includes(i + 1) ? ' end' : ''}"></i>`).join('')}</div>`; };
function jobsCard() {
  const nx = (Math.floor(stageOf(S.peak) / 2) + 1) * 2;
  return `<div class="card"><div class="row"><h3 class="g">Your jobs</h3><b>${energyUsed()} of ${energyMax()} energy</b></div><div style="height:8px"></div>${pips()}<p class="s" style="margin-top:8px">Every job you hold pays and earns experience each day. Each better home adds 1 energy${STAGES[nx] ? `, and so does reaching ${STAGES[nx][1].toLowerCase()} (${money(STAGES[nx][0])})` : ''}.</p></div>
    <div class="list">${S.jobs.map(id => { const j = JOBS[id]; return `<div class="row">${ico(IND[j.ind])}<div class="g"><b>${j.name}</b><p class="s">${money(jobPay(j))} a day, ${j.energy} energy. ${done(j) ? 'Mastered' : plural(daysLeft(j), 'day') + ' to master'}</p></div><button class="ghost sm" data-a="quit:${id}" aria-label="Quit ${j.name}" ${S.jobs.length > 1 && S.phase === 'night' ? '' : 'disabled'}>Quit</button></div>`; }).join('')}</div>`;
}
function nextGoal() { // talks about whichever job is closest to being mastered
  const j = S.jobs.map(id => JOBS[id]).filter(x => !done(x)).sort((a, b) => daysLeft(a) - daysLeft(b))[0] || JOBS[S.job], I = IND[j.ind], up = I.jobs[j.row + 1], u = UPGRADES.find(x => !S.up[x.id]), save = u ? ` Next upgrade: ${u.name.toLowerCase()} at ${money(u.cost)}.` : '';
  if (!done(j)) return `${plural(daysLeft(j), 'more day')} as ${j.name} ${up ? `towards ${up.filter(x => x.par.includes(j.id)).map(x => x.name).join(' or ')}` : 'and you will have topped this industry'}.` + save;
  if (!up) return `You have topped ${I.name.toLowerCase()}. Pick another industry in Careers.` + save;
  const t = up.find(x => x.par.includes(j.id)), miss = needs(t).filter(n => !n[1]).map(n => n[0]);
  return miss.length ? `To become ${t.name} you still need: ${miss.join(', ')}.` + save : `${t.name} is ready for you tonight.` + save;
}
function careerTree(I) {
  const rows = [...I.jobs].reverse(), H = 98, n = rows.length, X = j => j.n === 1 ? 50 : j.c ? 75 : 25, Y = j => (n - 1 - j.row) * H + H / 2;
  const lines = I.jobs.flat().flatMap(j => j.par.map(p => { p = JOBS[p]; const m = (Y(p) + Y(j)) / 2; return `<path class="${done(p) ? 'on' : ''}" d="M${X(p)} ${Y(p)}V${m}H${X(j)}V${Y(j)}"/>`; })).sort((a, b) => a.includes('"on"') - b.includes('"on"')).join('');
  return `<button class="ghost" data-a="back">All careers</button><div class="row">${ico(I)}<div class="g"><h2>${I.name}</h2><p class="s">${S.topped[I.id] ? 'Topped. Its businesses earn double.' : indOpen(I) ? `Reach ${I.top.name} and hold it for ${daysLeft(I.top)} days to top this industry.` : openText(I)}</p></div></div>
    <div class="tree"><svg viewBox="0 0 100 ${n * H}" preserveAspectRatio="none" aria-hidden="true">${lines}</svg>${rows.map(r => `<div class="tr">${r.map(j => {
      const now = working(j.id), k = now ? 'now' : done(j) ? 'done' : S.xp[j.id] ? '' : canTake(j) ? 'can' : 'lock';
      return `<div><button class="node ${k}" data-a="node:${j.id}" aria-label="${j.name}, ${money(jobPay(j))} a day, ${j.energy} energy, ${{ now:'your job', can:'hiring', done:'mastered', lock:'locked' }[k] || 'worked before'}">${j.name}<span>${money(jobPay(j))}, ${j.energy} energy</span></button></div>`; }).join('')}</div>`).join('')}</div>`;
}

function render(top) {
  const p = $('page'), y = p.scrollTop, f = document.activeElement?.dataset?.a;
  p.innerHTML = VIEW[tab](); p.scrollTop = top ? 0 : y;
  if (f && document.activeElement === document.body) [...document.querySelectorAll('[data-a]')].find(e => e.dataset.a === f && !e.disabled)?.focus({ preventScroll:true });
  const o = S.phase === 'night' ? offers() : [], n = { jobs:o.filter(x => x.kind === 'job').length, life:o.filter(x => x.kind !== 'job').length };
  $('tabs').innerHTML = TABS.map(([k, name]) => `<button data-a="tab:${k}" ${k === tab ? 'aria-current="page"' : ''}>${svg(k)}${name}${n[k] ? `<em>${Math.min(99, n[k])}</em>` : ''}</button>`).join('');
  frame(true);
}
function frame(full) { // cheap per-tick text updates
  const j = shownJob(), night = S.phase === 'night'; if (j.id !== shown) { shown = j.id; full = true; }
  $('cash').textContent = money(S.cash); $('clock').firstElementChild.style.width = (night ? 100 : S.t * 100) + '%';
  paint();
  if (!full) return;
  document.body.classList.toggle('night', night);
  $('rate').textContent = `about ${money(allPay() + bizTotal() - upkeep())} a day`; $('title').textContent = STAGES[stageOf(netWorth())][1]; $('day').textContent = `Day ${S.day}${night ? ', night' : ''}`;
  $('jobname').textContent = j.name; $('jobinfo').textContent = done(j) ? (IND[j.ind].top === j ? 'Top of the industry' : 'Ready to move up') : `${plural(daysLeft(j), 'day')} to master`;
  $('jobfill').style.width = Math.min(100, (S.xp[j.id] || 0) / j.need * 100) + '%';
  $('energy').innerHTML = `<span>${energyUsed()} of ${energyMax()} energy</span>${pips()}`;
  $('start').textContent = night ? (S.auto && autoWait > 0 ? 'Starting day ' + (S.day + 1) : 'Start day ' + (S.day + 1)) : 'Day in progress'; $('start').disabled = !night;
  for (const x of [2, 4]) $('x' + x).setAttribute('aria-pressed', S.speed === x);
  $('auto').textContent = S.auto ? 'Auto play on' : 'Auto play'; $('auto').setAttribute('aria-pressed', S.auto); $('why').textContent = night ? why : '';
  $('hint').textContent = night ? '' : S.taps < TAPS ? `Tap to hustle, ${TAPS - S.taps} left` : ''; $('hustle').disabled = night; $('hustle').style.background = 'none';
  $('hustle').setAttribute('aria-label', 'Hustle for a little extra');
}
function paint() { drawScene($('scene')); if (S.phase === 'day') paintSky($('scene')); }
function pop(txt, x, y) { const e = document.createElement('span'); e.className = 'pop'; e.textContent = txt; e.style.left = x + 'px'; e.style.top = y + 'px'; $('hustle').append(e); setTimeout(() => e.remove(), 1000); }
let toastT; function toast(t) { $('toast').textContent = t; $('toast').classList.add('on'); clearTimeout(toastT); toastT = setTimeout(() => $('toast').classList.remove('on'), 3200); }
function sheet(h) { const d = $('sheet'); d.innerHTML = h; if (!d.open) d.showModal(); d.scrollTop = 0; }
const close = () => $('sheet').open && $('sheet').close();

function nodeSheet(j) {
  const n = needs(j), now = working(j.id), night = S.phase === 'night', up = from(j), short = now ? 0 : shortBy(j), swaps = !now && canTake(j) && short > 0 ? S.jobs.filter(id => id !== up && shortBy(j, id) <= 0) : [], biz = BIZ.filter(b => b.ind === j.ind && b.tier === j.t && !bizOpen(b)), opens = j.t && !S.topped[j.ind] ? INDUSTRIES.filter(I => !indOpen(I) && I.open.some(([o, t]) => o === j.ind && t <= j.t)) : [];
  sheet(`<h2>${j.name}</h2><p class="s">${IND[j.ind].name}</p><p><b class="good">${money(jobPay(j))} a day</b> for <b>${j.energy} energy</b>. ${done(j) ? 'You have mastered this.' : `Takes ${plural(daysLeft(j), 'day')} to master at your pace.`}</p>
    ${n.length ? `<ul class="req">${n.map(([t, ok]) => `<li class="${ok ? 'ok' : ''}">${t}<b>${ok ? 'Have it' : 'Needed'}</b></li>`).join('')}</ul>` : ''}
    ${biz.length ? `<p class="s">Taking it opens a business: ${biz.map(b => b.name).join(', ')}.</p>` : ''}${opens.length ? `<p class="s">Mastering it opens: ${opens.map(I => I.name).join(', ')}.</p>` : ''}
    ${!now && canTake(j) && up ? `<p class="s">You move up from ${JOBS[up].name}, which frees its ${JOBS[up].energy} energy.</p>` : ''}${!now && canTake(j) && short > 0 ? `<p>You are ${short} energy short. ${swaps.length ? 'Swap it for a job you hold, or free some up.' : 'Quit some jobs in Careers, or find a better home.'}</p>` : ''}
    ${swaps.map(id => `<button class="main" data-a="swap:${j.id}:${id}" ${night ? '' : 'disabled'}>Swap with ${JOBS[id].name}</button>`).join('')}
    ${now ? `<button class="ghost" style="width:100%" data-a="quit:${j.id}" ${night && S.jobs.length > 1 ? '' : 'disabled'}>${S.jobs.length > 1 ? night ? 'Quit this job' : 'You can quit tonight' : 'Your only job'}</button>` : swaps.length ? '' : `<button class="main" data-a="job:${j.id}" ${canTake(j) && night && short <= 0 ? '' : 'disabled'}>${!canTake(j) ? 'Not yet' : short > 0 ? 'Not enough energy' : !night ? 'Apply tonight' : up ? 'Move up' : 'Take this job'}</button>`}<button class="ghost" data-a="close" style="width:100%">Close</button>`);
}
function eventSheet() { const e = EVENTS[S.event]; if (e) sheet(`<h2>${e.t}</h2><p>${e.p}</p><div class="btns">${e.a.map((a, i) => `<button class="${i ? 'ghost' : 'main'}" style="min-height:50px" data-a="ans:${i}">${a[0]}</button>`).join('')}</div>`); }
const secretBit = id => `<div class="card row" style="background:var(--bg)">${ico(IND[id])}<div class="g"><b>Secret career found: ${IND[id].name}</b><p class="s">Starts as ${IND[id].jobs[0][0].name}</p></div></div><button class="ghost" data-a="found:${id}" style="width:100%">See the career tree</button>`;
function contact() { S.seen.contact = 1; save(); sheet(`<h2>They were listening</h2><p>You run every space programme on Earth, so the reply comes to your phone. A green light fills the window. “We have reviewed your career,” says a voice. “We are hiring.”</p>${secretBit('alien')}<button class="main" data-a="close">Carry on</button>`); }
function settings() {
  sheet(`<h2>Settings</h2><p class="s">Day speed</p><div class="seg">${[1, 2, 4].map(s => `<button data-a="speed:${s}" aria-pressed="${S.speed === s}">${s}&times;</button>`).join('')}</div>
    ${S.up.manager ? `<label class="sw" for="reinv"><span><b>Portfolio manager</b><br><span class="s">Puts a quarter of your cash into businesses each night</span></span><input type="checkbox" id="reinv" ${S.reinvest ? 'checked' : ''}></label>` : ''}
    <p class="s">The game saves itself in this browser. While you are away, a day passes every five minutes for up to eight hours. To move to another device, copy your save code and load it there.</p>
    <textarea id="code" aria-label="Save code" spellcheck="false"></textarea><div class="btns"><button class="ghost" data-a="copy">Copy save code</button><button class="ghost" data-a="load">Load this code</button></div>
    <button class="ghost" data-a="wipe" style="width:100%">Start over</button><button class="main" data-a="close">Done</button>`);
}

function save() { if (taken) return; S.at = Date.now(); try { localStorage.setItem(KEY, JSON.stringify(S)); } catch {} }
window.addEventListener('storage', e => { if (e.key === KEY && e.newValue && document.hidden) taken = true; }); // another tab is playing
const newJobs = () => JOB_LIST.filter(j => !S.xp[j.id] && !S.seen['job:' + j.id] && canTake(j));
function nightfall() {
  save(); tab = tab === 'market' || tab === 'biz' ? tab : 'today'; openInd = null;
  const st = stageOf(netWorth()); if (st > S.stage) { S.stage = st; toast(`New standing: ${STAGES[st][1]}`); }
  if (S.newTop?.length) { toast(`You topped ${S.newTop.map(id => IND[id].name.toLowerCase()).join(' and ')}`); S.newTop = null; }
  const jobs = newJobs(); // auto play stops for these and for questions, nothing else
  why = !S.auto || S.event != null ? '' : jobs.length === 1 ? `Auto play paused: you can now be ${jobs[0].name}` : jobs.length ? `Auto play paused: ${jobs.length} new jobs are open to you` : '';
  autoWait = S.auto && !jobs.length && S.event == null ? 1.6 : 0;
  render(tab === 'today'); if (S.event != null) eventSheet(); else if (S.topped.science && !S.seen.contact) { autoWait = 0; contact(); }
}
function begin() { if (S.phase !== 'night') return; close(); autoWait = 0; why = ''; newJobs().forEach(j => S.seen['job:' + j.id] = 1); startDay(); save(); render(tab === 'today'); }

const ACT = {
  found:k => { close(); tab = 'jobs'; ACT.ind(k); },
  tab:k => { tab = k; openInd = null; autoWait = 0; render(true); }, ind:k => { openInd = k; render(true); const e = document.querySelector('.node.now,.node.can'); (e || $('page').lastElementChild.lastElementChild).scrollIntoView({ block:'center' }); if (!e) return; },
  back:() => { openInd = null; render(true); }, node:k => nodeSheet(JOBS[k]), close, qty:q => { qty = +q; render(); },
  job:k => { if (takeJob(k)) { close(); toast(`You start as ${JOBS[k].name} tomorrow`); after(); } },
  swap:(k, old) => { if (takeJob(k, old)) { close(); toast(`You start as ${JOBS[k].name} tomorrow`); after(); } }, quit:k => { if (quitJob(k)) { close(); after(); } }, up:k => { if (buyUp(k)) after(); }, home:k => { if (buyHome(+k)) { toast(`Welcome home: ${HOMES[k].name}`); after(); } },
  edu:() => { if (enrol()) after(); }, biz:(k, n) => { if (buyBiz(k, +n)) after(); }, tr:(i, f) => { if (trade(+i, +f)) after(); },
  ans:i => { const r = answer(+i); if (!r) return close(); sheet(`<h2>${r.title ? r.title : r.cash > 0 ? '+' + money(r.cash) : r.cash < 0 ? money(r.cash) : 'So it goes'}</h2><p>${r.say}</p>${r.xp ? `<p class="s">${r.xp > 0 ? 'You gained' : 'You lost'} ${plural(Math.abs(r.xp), 'day')} of experience.</p>` : ''}${r.secret ? secretBit(r.secret) : ''}<button class="main" data-a="close">Carry on</button>`); after(); },
  speed:s => { S.speed = +s; save(); frame(true); settings(); },
  copy:() => { const c = btoa(JSON.stringify(S)); $('code').value = c; $('code').select(); navigator.clipboard?.writeText(c).then(() => toast('Save code copied'), () => toast('Select the code and copy it')); },
  load:() => { try { const r = JSON.parse(atob($('code').value.trim())); if (!JOBS[r.job] && !Array.isArray(r.jobs)) throw 0; S = loadState(r); S.at = Date.now(); recalc(); close(); drawn = ''; save(); render(true); toast('Save loaded'); } catch { toast('That code does not work'); } },
  wipe:() => sheet(`<h2>Start over?</h2><p>This erases ${plural(S.day, 'day')} of progress in this browser.</p><div class="btns"><button class="ghost" data-a="close">Keep playing</button><button class="main" data-a="wiped">Erase and restart</button></div>`),
  wiped:() => { S = newGame(); recalc(); planDay(); drawn = ''; tab = 'today'; openInd = null; close(); save(); render(true); }
};
function after() { S.peak = Math.max(S.peak, netWorth()); autoWait = 0; const st = stageOf(netWorth()); if (st > S.stage) S.stage = st; save(); render(); }

document.addEventListener('click', e => { const b = e.target.closest('[data-a]'); if (!b || b.disabled) return; const [k, ...a] = b.dataset.a.split(':'); ACT[k]?.(...a); });
document.addEventListener('change', e => { if (e.target.id === 'reinv') S.reinvest = e.target.checked; else return; save(); });
$('start').onclick = begin;
for (const x of [2, 4]) $('x' + x).onclick = () => { S.speed = S.speed === x ? 1 : x; save(); frame(true); }; // tap the lit one for normal speed
$('auto').onclick = () => { S.auto = !S.auto; autoWait = 0; why = ''; save(); if (S.auto && S.phase === 'night') begin(); else frame(true); }; $('menu').onclick = settings;
$('page').addEventListener('scroll', () => { if (autoWait > 0 && autoWait < 1.4) { autoWait = 0; frame(true); } }, { passive:true });
$('hustle').onclick = e => { const c = hustle(), r = $('hustle').getBoundingClientRect(); if (!c) return; pop('+' + money(c), e.clientX ? e.clientX - r.left - 14 : 120, e.clientY ? e.clientY - r.top - 24 : 90); if (tab === 'today' && $('tapsum')) $('tapsum').textContent = money(S.today.tap); frame(true); };
$('sheet').addEventListener('click', e => { if (e.target === $('sheet')) close(); });

let lastT = Date.now();
function welcome(ms) { const r = away(ms); if (!r) return; S.stage = Math.max(S.stage, stageOf(netWorth())); save(); tab = 'today'; render(true); sheet(`<h2>While you were away</h2><p class="big">${r.cash < 0 ? '' : '+'}${money(r.cash)}</p><p>${plural(r.days, 'day')} passed. You kept working ${S.jobs.length > 1 ? `your ${S.jobs.length} jobs` : 'as ' + JOBS[S.job].name}, and your businesses kept earning.</p><button class="main" data-a="close">Back to it</button>`); }
function loop() {
  const now = Date.now(), dt = (now - lastT) / 1000; lastT = now;
  if (taken) { if (document.hidden) return; taken = false; let raw = null; try { raw = JSON.parse(localStorage.getItem(KEY)); } catch {} if (raw) { S = loadState(raw); recalc(); render(true); } return; }
  if (dt > 60) return welcome(dt * 1000);
  if ($('sheet').open) return; // reading a sheet pauses the day
  if (S.phase === 'day') { if (tick(Math.min(dt, 3) * S.speed)) nightfall(); else frame(); }
  else if (autoWait > 0 && (autoWait -= dt) <= 0) begin();
  if (now - saveAt > 5000) { saveAt = now; save(); }
}
function boot(d) {
  let raw = d?.S; if (!raw) try { raw = JSON.parse(localStorage.getItem(KEY)); } catch {}
  S = loadState(raw); recalc(); if (S.phase === 'day' && !S.today) planDay(); const gone = raw ? Date.now() - S.at : 0;
  S.stage = Math.max(S.stage, stageOf(netWorth())); render(true); if (gone >= 3e5) welcome(gone); else if (S.event != null) eventSheet();
  setInterval(loop, 100); window.claude?.hot?.snapshot?.(() => ({ S }));
  addEventListener('pagehide', save); document.addEventListener('visibilitychange', () => { if (document.hidden) save(); });
}
if (window.claude?.hot?.ready) window.claude.hot.ready(boot); else boot(window.claude?.hot?.data);
}
