# Spare Change

A mobile idle game: start out panhandling in a doorway, finish as a billionaire trading stocks. Open `index.html` in any browser; there is no build step.

Days run on their own (12 seconds at 1x). Each night you can take promotions, buy businesses, homes, schooling and upgrades, and trade stocks. You can hold several jobs at once: each uses energy, and better homes and more wealth raise your limit. Auto play starts each day for you and pauses for an evening question or a newly available job.

Spoilers: there are also eight hidden trees. The way into each (odds are in `SECRET_CHANCE` in `core.js`):

- Wizardry: a stranger, by chance, usually in the first 60 days
- Superheroics: three kind choices in evening events
- Piracy: master a 4th-tier Transport job
- Espionage: master a 5th-tier Government or Military job
- Time travel: reach day 365
- Vampire court: own the hillside mansion or better
- Atlantis: own the private island or better
- Alien affairs: top Science and space

- `data.js`: all content (24 industries, 302 jobs, 87 businesses, homes, upgrades, stocks, events) and most of the balance numbers
- `core.js`: game rules, no page code
- `scene.js`: the illustrated workplaces, homes and character
- `ui.js`, `style.css`: interface
- `pacing-test.js`: a bot that plays three full games and prints when each milestone lands (`node pacing-test.js`)
- `thumb.png`: 1200×630 preview image
