# Spare Change

A mobile idle game: start out panhandling in a doorway, finish as a billionaire trading stocks. Open `index.html` in any browser; there is no build step.

Days run on their own (12 seconds at 1x). Each night you can take promotions, buy businesses, homes, schooling and upgrades, and trade stocks.

Spoilers: there are also two hidden trees. A stranger may offer Wizardry, usually in the first 60 days, and topping Science and space opens Alien affairs.

- `data.js`: all content (24 industries, 302 jobs, 87 businesses, homes, upgrades, stocks, events) and most of the balance numbers
- `core.js`: game rules, no page code
- `scene.js`: the illustrated workplaces, homes and character
- `ui.js`, `style.css`: interface
- `pacing-test.js`: a bot that plays three full games and prints when each milestone lands (`node pacing-test.js`)
- `thumb.png`: 1200×630 preview image
