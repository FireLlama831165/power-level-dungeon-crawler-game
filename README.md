# power-level-dungeon-crawler-game

Two browser games. Neither needs a build step: open the HTML file.

- `index.html`: **Depths of Might**, a power-number dungeon crawler.
- `heavens-wheels/index.html`: **Wheels of the Abyss**. Spin wheels for race, strength, speed, durability, fighting skill, weapon, powers, mastery and an abyss force. Each finished character gets a pixel sprite, joins the hall of champions and can be fought by later ones.

## Wheels of the Abyss

- `fates.js`: races, weapons, powers, odds and combat. To rebalance, change `TIER_SHARE` (each race's share of the race wheel), `FLOOR` (the thinnest ordinary slice on every other wheel), `SILENCE` (how often the abyss ignores each tier), `TRAITS` (each race's own wheel: age, height, beard length and so on), `TRAIT_LUCK` (how much it helps), `ENCHANTS` (what the enchanting wheel after the weapon can give), `GIFTS` and `OWN` (the unique powers of the rarest traits and variants), `VAR_SHARE` and `VAR_LUCK` (how rare and how lucky the variants of legendary races and above, Angels and Demons are), `BEST_ODDS` (each wheel's single best slice, the same for every race except One Above All, which gets `SUPREME_ODDS`) and `TIER_MU` (how lucky each tier is on the other wheels).
- `sprite.js`: draws a champion from its results. `effects.js`: the effect around each wheel. `game.js`: screens and saving.
- Champions are saved in the browser's localStorage.
- Tests: `node --test heavens-wheels/fates.test.js`
