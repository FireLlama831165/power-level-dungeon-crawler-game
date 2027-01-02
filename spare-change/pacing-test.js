// Plays the game with a simple bot and prints when each milestone lands: node pacing-test.js
const fs = require('fs'), vm = require('vm');
const code = ['data.js', 'core.js'].map(f => fs.readFileSync(__dirname + '/' + f, 'utf8')).join('\n');
vm.runInThisContext(code + `
;(function(){
  const bad = JOB_LIST.filter(j => j.edu === undefined || Number.isNaN(j.edu)); if (bad.length) throw Error('edu missing: ' + bad[0].id);
  for (const I of INDUSTRIES) { if (I.edu.length !== I.rows.length || (I.s + I.rows.length !== 11 && !I.secret)) throw Error('rows: ' + I.id); }
  console.log(JOB_LIST.length, 'jobs,', INDUSTRIES.length, 'industries,', BIZ.length, 'businesses');
  for (let run = 0; run < 3; run++) {
    S = newGame(); recalc(); const log = []; let st = 0, days = 0;
    while (days++ < 4000 && INDUSTRIES.some(I => indOpen(I) ? !S.topped[I.id] : !I.secret)) {
      const top = Object.keys(S.topped).length; for (let i = 0; i < 5; i++) hustle(); tick(12); if (S.event != null) { const f = EVENTS[S.event].secret; answer(0); if (f) log.push('d' + S.day + ' FOUND ' + f); }
      if (!(S.cash >= 0) || !Number.isFinite(S.cash)) throw Error('bad cash');
      if (Object.keys(S.topped).length > top) log.push('d' + S.day + ' TOP ' + S.newTop);
      enrol(); if (HOMES[S.home + 1] && HOMES[S.home + 1].cost < S.cash * .6) buyHome(S.home + 1);
      for (const u of UPGRADES) if (u.cost < S.cash * .7) buyUp(u.id);
      // fill the day with the best jobs still worth learning, dropping mastered ones to make room
      for (const j of JOB_LIST.filter(j => !S.topped[j.ind] && !done(j) && canTake(j)).sort((a, b) => b.t - a.t || b.pay - a.pay))
        if (canTake(j) && !takeJob(j.id)) for (const h of S.jobs) if (done(JOBS[h]) && takeJob(j.id, h)) break;
      if (energyUsed() > energyMax()) throw Error('over energy'); if (S.day % 100 === 0) log.push('d' + S.day + ' holds ' + S.jobs.length + ' (' + energyUsed() + '/' + energyMax() + ')');
      reinvest(.7); startDay();
      const s = stageOf(netWorth()); while (st < s) log.push('d' + S.day + ' ' + STAGES[++st][1]);
    }
    console.log('run', run, 'day', S.day, 'home', S.home, 'topped', Object.keys(S.topped).length, '\\n ', log.join(' | '));
  }
  const back = loadState(JSON.parse(JSON.stringify(S))); if (back.jobs.join() !== S.jobs.join() || back.cash !== S.cash) throw Error('save round trip');
  loadState({ cash:'x', stocks:[null, { h:['<b>'] }], own:{ cans:-4 }, job:'nope', jobs:['x', 4, null] });
  if (loadState({ job:'food-2-0', home:5 }).jobs.join() !== 'food-2-0') throw Error('old save');
})()`);
