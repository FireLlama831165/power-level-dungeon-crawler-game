// Rules only, no drawing: races, wheels, odds, power level and combat. Also runs in Node (see fates.test.js).
const TIERS = ['Common', 'Uncommon', 'Rare', 'Epic', 'Legendary', 'Mythic', 'Supreme'];
// Where each tier's stat wheels are centred, on the 0-7 grade scale. Raise a number to make that tier luckier.
const TIER_MU = [1.1, 2.1, 3.1, 4.4, 5.5, 6.6, 7.4];
// Each race's share of the race wheel, in percent, by tier. With the races below they add up to 100.
// The last is the one supreme race, held at the same 0.5% as the best slice of every other wheel.
const TIER_SHARE = [31.9 / 12, 2.2, 1.8, 1.5, 1.2, 1, .5];
// [id, name, lean]. lean: per-stat nudge on top of the tier (str, spd, dur, skl, mas, wpn, pow)
const RACES = [
  [ // common
    ['human', 'Human', { skl: .4, wpn: .3 }], ['goblin', 'Goblin', { spd: .3, str: -.4 }], ['kobold', 'Kobold', { spd: .2, dur: -.3 }], ['halfling', 'Halfling', { skl: .3, str: -.5 }],
    ['skeleton', 'Skeleton', { wpn: .3, dur: -.4, pow: .3 }], ['gnome', 'Gnome', { mas: .4, str: -.4 }], ['zombie', 'Zombie', { dur: .5, spd: -.5 }], ['ratfolk', 'Ratfolk', { spd: .4, dur: -.3 }],
    ['myconid', 'Myconid', { dur: .3, spd: -.4, pow: .3 }], ['slime', 'Slime', { dur: .5, wpn: -.4 }], ['ewok', 'Ewok', { skl: .3, str: -.3 }], ['murloc', 'Murloc', { spd: .3, mas: -.3 }]
  ], [ // uncommon
    ['elf', 'Elf', { spd: .5, mas: .5, str: -.4 }], ['dwarf', 'Dwarf', { dur: .5, wpn: .5, spd: -.4 }], ['orc', 'Orc', { str: .6, dur: .3, mas: -.4 }], ['wolfkin', 'Wolfkin', { spd: .6, str: .2, mas: -.3 }],
    ['catfolk', 'Catfolk', { spd: .6, skl: .3, dur: -.3 }], ['lizardfolk', 'Lizardfolk', { dur: .4, str: .2 }], ['satyr', 'Satyr', { spd: .4, mas: .2 }], ['merfolk', 'Merfolk', { mas: .4, pow: .3 }],
    ['darkelf', 'Dark Elf', { skl: .4, mas: .4, dur: -.3 }], ['fairy', 'Fairy', { spd: .5, pow: .5, str: -.6 }], ['vulcan', 'Vulcan', { skl: .3, mas: .5, str: .2 }], ['klingon', 'Klingon', { skl: .5, str: .4, mas: -.3 }]
  ], [ // rare
    ['vampire', 'Vampire', { spd: .5, mas: .4, dur: -.2 }], ['giant', 'Giant', { str: .7, dur: .6, spd: -.5 }], ['djinn', 'Djinn', { pow: .8, mas: .7, wpn: -.4 }], ['naga', 'Naga', { skl: .5, spd: .2 }],
    ['minotaur', 'Minotaur', { str: .7, dur: .4, mas: -.4 }], ['cyclops', 'Cyclops', { str: .8, dur: .4, skl: -.4 }], ['wookiee', 'Wookiee', { str: .6, wpn: .4, mas: -.4 }], ['gorgon', 'Gorgon', { pow: .6, mas: .5 }],
    ['cyborg', 'Cyborg', { wpn: .6, dur: .4, pow: -.3 }], ['ent', 'Ent', { dur: .8, str: .5, spd: -.6 }]
  ], [ // epic
    ['demon', 'Demon', { str: .3, spd: .4, pow: .3 }], ['angel', 'Angel', { spd: .4, skl: .3, wpn: .3 }], ['dragonborn', 'Dragonborn', { str: .4, dur: .5 }], ['lich', 'Lich', { pow: .8, mas: .7, str: -.4 }],
    ['oni', 'Oni', { str: .7, dur: .4, mas: -.3 }], ['yautja', 'Yautja', { skl: .6, wpn: .6, pow: -.4 }], ['xenomorph', 'Xenomorph', { spd: .7, str: .3, mas: -.3 }], ['namekian', 'Namekian', { dur: .5, mas: .4 }]
  ], [ // legendary
    ['titan', 'Titan', { str: .8, dur: .8, spd: -.3 }], ['seraph', 'Seraph', { spd: .5, mas: .5, pow: .4 }], ['dragon', 'Elder Dragon', { str: .5, pow: .5, dur: .4 }],
    ['saiyan', 'Saiyan', { str: .5, spd: .5, skl: .5 }], ['asgardian', 'Asgardian', { wpn: .6, dur: .4, skl: .3 }], ['cybertronian', 'Cybertronian', { dur: .7, str: .5, mas: -.2 }]
  ], [ // mythic
    ['god', 'Demigod', {}], ['kryptonian', 'Kryptonian', { str: .5, spd: .4, dur: .4, wpn: -.3 }], ['oldone', 'Great Old One', { pow: .5, mas: .4 }], ['primordial', 'Primordial', { pow: .4, dur: .4 }]
  ], [ // supreme
    ['oneabove', 'One Above All', {}]
  ]
].flatMap((l, t) => l.map(([id, name, lean]) => ({ id, name, t, w: TIER_SHARE[t], lean })));
const BEST = 8, BEST_ODDS = .005, SUPREME_ODDS = .1; // the single best slice of each wheel: grade 8, the same chance for every race but the supreme one
const forgeTier = race => race.id === 'dwarf' ? 6 : race.t; // at the enchanting wheel, Dwarves are the equal of the One Above All
const bestOdds = (race, key) => (key === 'enc' || key === 'enc2' ? forgeTier(race) : race.t) === 6 ? SUPREME_ODDS : BEST_ODDS;
const FLOOR = .01; // no other slice is ever thinner than this (the race wheel's own minimum is in TIER_SHARE)
const lift = (p, n, all = 1) => FLOOR + (all - FLOOR * n) * p; // gives each of n slices the floor, then shares out the rest of `all` by p
const STATS = {
  str: ['Feeble', 'Average', 'Strong', 'Mighty', 'Monstrous', 'Colossal', 'Earthshaking', 'World-breaking', 'Infinite'],
  spd: ['Sluggish', 'Steady', 'Quick', 'Swift', 'Blurring', 'Sonic', 'Lightning', 'Light speed', 'Beyond time'],
  dur: ['Paper-thin', 'Sturdy', 'Tough', 'Ironclad', 'Stoneborn', 'Diamond', 'Unbreakable', 'Immortal', 'Invincible'],
  skl: ['Flailing', 'Brawler', 'Trained', 'Seasoned', 'Veteran', 'Master', 'Grandmaster', 'War saint', 'Unrivalled'],
  mas: ['Clueless', 'Novice', 'Apprentice', 'Adept', 'Expert', 'Master', 'Archmage', 'Transcendent', 'Absolute']
};
// [name, grade 0-7, the shape the sprite holds, {a: that shape's settings, n: true for a proper name}]
// Saves store a weapon by its place in this list, so only ever add at the end.
const WEAPONS = [
  ['Bare fists', 0, 'fist'], ['Rusty dagger', 0, 'dagger'], ['Wooden club', 1, 'club'], ['Short sword', 1, 'sword'], ['Iron spear', 2, 'spear'], ['Hunting bow', 2, 'bow'],
  ['Battle axe', 3, 'axe'], ['Warhammer', 3, 'hammer'], ['Moon katana', 4, 'katana'], ['Runed greatsword', 4, 'great'], ['Reaper scythe', 5, 'scythe'], ['Flame sword', 5, 'flame'],
  ['Storm trident', 6, 'trident'], ['Dragonbone axe', 6, 'boneaxe'], ['Lance of dawn', 7, 'lance'], ['Godslayer', 7, 'godslayer', { n: 1 }],
  ['Kitchen knife', 0, 'blade', { a: [8, 3, '#dfe6f0', 0, '#2a2228'] }], ['Frying pan', 0, 'pan'], ['Soup ladle', 0, 'ladle'], ['Broken bottle', 0, 'bottle'], ['Wet fish', 0, 'fish'], ['Garden rake', 0, 'rake'],
  ['Pitchfork', 1, 'trident', { a: ['#8a5a34', '#9aa4b4'] }], ['Slingshot', 1, 'sling'], ['Baseball bat', 1, 'bat'], ['Shovel', 1, 'shovel'], ['Crowbar', 1, 'crowbar'], ['Walking staff', 1, 'staff', { a: ['#8a5a34'] }],
  ['Cutlass', 2, 'katana', { a: [16, '#dfe6f0', '#6a4630', 3] }], ['Bullwhip', 2, 'whip'], ['Nunchaku', 2, 'nunchaku'], ['Throwing stars', 2, 'star'], ['Crossbow', 2, 'xbow'],
  ['Halberd', 3, 'axe'], ['Morning star', 3, 'mace'], ['Rapier', 3, 'blade', { a: [23, 1, '#e6f0ff'] }], ['Flintlock pistol', 3, 'gun', { a: ['#8a5a34', '#9aa4b4', 8] }], ['Chainsaw', 3, 'chainsaw'],
  ['Sting', 4, 'blade', { n: 1, a: [15, 3, '#8fe4ff', '#2a62d8'] }], ['Plasma rifle', 4, 'gun', { a: ['#4a4f66', '#5fe0b0', 15] }], ["Wizard's staff", 4, 'staff', { a: ['#6a4630', '#a878e0'] }], ['Obsidian glaive', 4, 'spear', { a: ['#3a2a34', '#4a3a6a'] }],
  ['Buster Sword', 5, 'buster', { n: 1 }], ['Lightsaber', 5, 'saber'], ['Durandal', 5, 'blade', { n: 1, a: [23, 4, '#f4ecd8', '#a86f12'] }], ['Blades of Chaos', 5, 'chaos', { n: 1 }], ['Kusanagi', 5, 'katana', { n: 1, a: [25, '#b8f0cc', '#2c6067', 5] }],
  ['Frostmourne', 6, 'blade', { n: 1, a: [27, 5, '#9fdcff', '#2a4a9a', '#6a7a9a'] }], ['Andúril', 6, 'blade', { n: 1, a: [27, 3, '#ffffff', '#5a8ad8'] }], ['Elder Wand', 6, 'wand', { n: 1 }], ['Master Sword', 6, 'blade', { n: 1, a: [25, 4, '#e6f0ff', '#2a62d8', '#4a5ad8'] }],
  ['Excalibur', 7, 'blade', { n: 1, a: [30, 5, '#fffbe0', '#c98a1a', '#ffd45a'] }], ['Mjolnir', 7, 'mjolnir', { n: 1 }], ['Infinity Gauntlet', 7, 'gauntlet'], ['Gungnir', 7, 'spear', { n: 1, a: ['#ffd45a', '#fff0a8'] }],
  ['Ultima Weapon', 8, 'ultima', { n: 1 }]
].map(([name, g, k, o = {}]) => ({ name, g, k, a: o.a || [], said: o.n ? name : 'the ' + name.toLowerCase() }));
// What legendary weapons do in a fight. say: the word that pops up, c: its colour, t: the rule as the player reads it.
// Chances are per strike that lands. armor, regen, ward and power work all the time.
const WEAPON_FX = {
  'Sting': { crit: .2, say: 'Weak point', c: '#8fe4ff', t: '20% more likely to land a perfect blow' },
  'Reaper scythe': { execute: 1.8, say: 'Reaped', c: '#cfd6e6', t: 'Hits 80% harder when the enemy is below 40% health' },
  'Flame sword': { burn: .3, say: 'Ablaze', c: '#ff7a2a', t: 'Every hit burns for two turns' },
  'Buster Sword': { crit: .1, critx: 2.3, say: 'Limit break', c: '#8af0ff', t: 'Perfect blows are likelier and hit far harder' },
  'Lightsaber': { pierce: .8, say: 'Cut through', c: '#4aff7a', t: 'Ignores most of the enemy\'s durability' },
  'Durandal': { armor: .9, say: 'Unbroken', c: '#f4ecd8', t: 'You take 10% less damage' },
  'Blades of Chaos': { double: .3, say: 'Double hit', c: '#ff6a2a', t: '30% chance to strike twice' },
  'Kusanagi': { again: .25, say: 'Swift wind', c: '#b8f0cc', t: '25% chance to move again' },
  'Frostmourne': { drain: .4, say: 'Soul stolen', c: '#9fdcff', t: 'Heals you for 40% of the damage' },
  'Andúril': { rage: .8, say: 'Reforged', c: '#ffffff', t: 'Hits up to 80% harder as your health falls' },
  'Elder Wand': { power: 1.35, say: 'Mastered', c: '#a8ffe0', t: 'Your powers hit 35% harder' },
  'Master Sword': { fresh: 1.6, say: 'Sword beam', c: '#8ab8ff', t: 'Hits 60% harder while you are above half health' },
  'Storm trident': { bolt: .5, boltN: 14, say: 'Storm bolt', c: '#8fe4ff', t: '50% chance to call down a bolt for 14 more damage' },
  'Dragonbone axe': { sunder: .4, say: 'Sundered', c: '#ff8a5a', t: 'Each hit breaks 40% of the enemy\'s durability' },
  'Lance of dawn': { shield: .55, say: 'Dawn ward', c: '#fff6d0', t: '55% chance to shield you from the next blow' },
  'Godslayer': { slay: 1.6, say: 'Godslayer', c: '#ff4a7a', t: 'Hits 60% harder against epic races and above' },
  'Excalibur': { regen: .02, ward: true, say: 'Blessed', c: '#ffe07a', t: 'Starts with a shield and heals you a little every turn' },
  'Mjolnir': { stun: .4, say: 'Thunder', c: '#8fb8ff', t: '40% chance to stun with lightning' },
  'Infinity Gauntlet': { snap: .3, say: 'Snap', c: '#ffb02a', t: '30% chance to wipe out half the enemy\'s remaining health' },
  'Gungnir': { sure: true, through: true, pierce: .5, say: 'True aim', c: '#ffd45a', t: 'Never misses, and passes through guards, shields and half of durability' },
  'Ultima Weapon': { pierce: .6, drain: .4, stun: .35, say: 'Ultima', c: '#c8a0ff', t: 'Cuts through armour, heals you for 40% of the damage and can stun' }
};
for (const w of WEAPONS) w.fx = WEAPON_FX[w.name] || null;
// [name, grade 0-7, what it does in a fight, colour]. Saved by place in the list, like weapons: only add at the end.
const POWERS = [
  ['Bubbles', 0, 'none', '#7fd8f0'], ['Candlelight', 0, 'burn', '#ffc860'], ['Breeze', 1, 'none', '#a8e6cf'], ['Healing touch', 1, 'drain', '#6fdc8c'], ['Illusions', 2, 'stun', '#e59af0'], ['Stone skin', 2, 'ward', '#b59a78'],
  ['Fire', 3, 'burn', '#ff6a2a'], ['Ice', 3, 'stun', '#8fe4ff'], ['Shadow', 4, 'drain', '#6b4aa0'], ['Lightning', 4, 'stun', '#ffe94a'], ['Blood magic', 5, 'drain', '#d42646'], ['Gravity', 5, 'stun', '#8a6cff'],
  ['Holy light', 6, 'burn', '#fff0a0'], ['Soul command', 6, 'drain', '#5fe0b0'], ['Time', 7, 'stun', '#4ac8d8'], ['Reality', 7, 'ward', '#ff7ad0'],
  ['Glitter', 0, 'none', '#ffb8f0'], ['Loud sneeze', 0, 'none', '#c8e07a'], ['Squirrel speech', 0, 'none', '#b87a4c'], ['Mild itching', 0, 'burn', '#f08a7a'], ['Warm hands', 0, 'drain', '#ffa07a'],
  ['Vines', 1, 'stun', '#4f9a3a'], ['Sticky webs', 1, 'stun', '#eef0f8'], ['Night vision', 1, 'none', '#7aff6a'], ['Mage hand', 1, 'none', '#6a9af0'], ['Acid spit', 1, 'burn', '#b8e02a'],
  ['Invisibility', 2, 'ward', '#d8ecff'], ['Sonic scream', 2, 'stun', '#ffd0a0'], ['Poison', 2, 'burn', '#8a4ac0'], ['Beast form', 2, 'drain', '#a8703a'], ['Water bending', 2, 'drain', '#3a8af0'],
  ['Magnetism', 3, 'ward', '#c03a5a'], ['Telekinesis', 3, 'stun', '#c08aff'], ['Sand control', 3, 'ward', '#e0c07a'], ['Explosions', 3, 'burn', '#ff8a1a'], ['Chi blast', 3, 'none', '#7af0ff'],
  ['The Force', 4, 'stun', '#5a8aff'], ['Rasengan', 4, 'none', '#4ac0ff'], ['Necromancy', 4, 'drain', '#6aff9a'], ['Regeneration', 4, 'drain', '#ff6a8a'], ['Heat vision', 4, 'burn', '#ff2a2a'],
  ['Kamehameha', 5, 'none', '#8ad8ff'], ['Bankai', 5, 'burn', '#e03a4a'], ['Devil Fruit', 5, 'stun', '#a04ad0'], ['Dragon breath', 5, 'burn', '#ff5a1a'], ['Absolute barrier', 5, 'ward', '#ffe08a'],
  ['Amaterasu', 6, 'burn', '#3a2a4a'], ['Limitless', 6, 'ward', '#4a5aff'], ['Chaos magic', 6, 'stun', '#ff2a6a'], ['Black holes', 6, 'stun', '#2a1a5a'],
  ['Spirit Bomb', 7, 'burn', '#9ae8ff'], ['The Snap', 7, 'drain', '#ffb02a'], ['Death itself', 7, 'drain', '#4a4a5a'], ['Omnipotence', 7, 'ward', '#fffbe0'],
  ["The Author's Will", 8, 'all', '#ffd84a']
].map(([name, g, fx, c]) => ({ name, g, fx, c }));
const FX_TEXT = { none: 'No side effect', burn: 'Burns for two turns', stun: 'May cost the enemy a turn', drain: 'Heals you for part of the damage', ward: 'Shields you from the next blow', all: 'Burns, heals, stuns and shields at once' };

// The abyss: first whether a force answers and how strongly (grade 0 is silence), then which one.
const ABYSS = ['Silence', 'Whisper', 'Flicker', 'Stirring', 'Surging', 'Raging', 'Overwhelming', 'Cataclysmic', 'Bottomless'];
const SILENCE = [.6, .45, .3, .16, .07, .01, .01]; // chance, by race tier, that nothing answers
// [name, grade 0-7 (8: the best), colour, what it does, the rule as the player reads it]. Saved by place: only add at the end.
// hit: damage multiplier. weak/might last all fight. curse: turns added to the enemy's cooldowns. renew: your powers are ready again.
const FORCES = [
  ['Moonlit Whisper', 0, '#c8d4ff', { hit: .7, weak: .1 }, 'Weakens the enemy by 10% for the fight'], ['Starlight Thread', 0, '#f4f0ff', { hit: .7, heal: .1 }, 'Mends 10% of your health'], ['Drifting Veil', 0, '#8a9ad0', { hit: .6, ward: 1 }, 'Shields you from the next blow'],
  ['Tidal Moon', 1, '#6ab0ff', { hit: .8, stun: .35 }, '35% chance to stun'], ['Gravemist', 1, '#8ac0a0', { hit: .8, burn: .3 }, 'Clings and burns for two turns'], ['Echo of the Deep', 1, '#4a7ad0', { hit: .8, again: .5 }, '50% chance to move again'],
  ['Comet Tail', 2, '#8af0ff', { hit: 1, burn: .4 }, 'Burns fiercely for two turns'], ['Dreamweaver', 2, '#d09aff', { hit: .9, stun: .5 }, '50% chance to stun'], ['Lantern of Lost Souls', 2, '#7affc0', { hit: .9, drain: .5 }, 'Heals you for half the damage'],
  ['Aurora Mantle', 3, '#6affd0', { hit: .7, ward: 1, heal: .05 }, 'Shields you and mends 5% of your health'], ['Hollow Star', 3, '#ffb0f0', { hit: 1.2, sunder: .5 }, 'Breaks half of the enemy\'s durability'], ['Raven Omen', 3, '#6a5a9a', { hit: 1.1, curse: 2, weak: .1 }, 'Weakens the enemy by 10% and delays their powers by two turns'],
  ['Eclipse', 4, '#ff9a4a', { hit: 1.05, weak: .25 }, 'Weakens the enemy by 25% for the fight'], ['Serpent of Stars', 4, '#7a8aff', { hit: 1.1, burn: .5 }, 'Venom burns for two turns'], ['Silent Choir', 4, '#e8e0ff', { hit: 1, stun: .5, curse: 1 }, '50% chance to stun, and delays enemy powers'],
  ['Nebula Heart', 5, '#ff6ad0', { hit: 1, heal: .2, renew: 1 }, 'Mends 20% of your health and readies your powers'], ['Void Maw', 5, '#7a2aff', { hit: 1.2, drain: .6 }, 'Heals you for 60% of the damage'], ['Astral Chains', 5, '#a0c0ff', { hit: 1.1, stun: .85 }, '85% chance to stun'],
  ['Supernova', 6, '#ffd86a', { hit: 1.6, burn: .25 }, 'A huge blast that keeps burning'], ['Event Horizon', 6, '#4a2ad0', { hit: 1.8, pierce: 1, through: 1 }, 'A crushing blow that ignores durability, guards and shields'], ['Thousand-Eyed Moon', 6, '#ff8ab0', { hit: 1.2, curse: 3, weak: .2 }, 'Weakens the enemy by 20% and delays their powers by three turns'],
  ['Cosmic Rebirth', 7, '#ffffff', { hit: 1.2, heal: .4, renew: 1, might: .15 }, 'Mends 40% of your health, readies your powers and makes you 15% stronger'], ['Dying Universe', 7, '#ff4a4a', { hit: 2.5, sunder: .6 }, 'The heaviest blow, and it breaks 60% of their durability'], ['Eater of Stars', 7, '#c04aff', { hit: 1.5, drain: .7, might: .2 }, 'Heals you for 70% of the damage and makes you 20% stronger'],
  ['The First Darkness', 8, '#f6eeff', { hit: 2, drain: .5, stun: .6, curse: 2, ward: 1 }, 'Heals, shields, delays enemy powers and is likely to stun']
].map(([name, g, c, fx, t]) => ({ name, g, c, fx, t }));

const raceOf = id => RACES.find(r => r.id === id);
// ---------- variants: legendary races and above, Angels and Demons spin once more for a bloodline ----------
// Six to a race: five ordinary, each rarer and luckier than the last, then the best. Saved by place: only add at the end.
const VAR_GRADE = [1, 3, 4, 6, 7, 8], VAR_SHARE = [36, 27, 19, 11, 7], VAR_LUCK = [0, .2, .4, .65, .9, 1.3];
// [name, the wheels it favours, changes to the sprite's LOOK]
const VARIANTS = Object.fromEntries(Object.entries({
  demon: [['Imp Demon', 'spd', { size: 'm', skin: '#d0603a', horns: 'nub' }], ['Blood Demon', 'str dur', { skin: '#7a0f1a', eye: '#ff3a3a', wingc: '#4a0a14' }], ['Frost Demon', 'pow dur', { skin: '#6aa8d8', eye: '#eafaff', wingc: '#a8dcff', hornc: '#eafaff' }], ['Shadow Demon', 'spd skl', { skin: '#241a34', eye: '#c06aff', wingc: '#5a1a9a' }], ['Archdemon', 'str pow', { skin: '#a81a2a', cape: '#1a0a14', cracks: '#ff9a2a', eye: '#ffffff', hornc: '#ffd45a' }], ['Demon King', 'str mas', { skin: '#3a0a1a', cracks: '#ff3a6a', cape: '#7a0f2a', crown: 1, halo: 3, wingc: '#ff3a4a', hornc: '#ffd45a', glow: 1 }]],
  angel: [['Guardian Angel', 'dur', { suit: '#8ab0d8' }], ['Messenger Angel', 'spd', { suit: '#ffd45a', hairc: '#e8bc50' }], ['Warrior Angel', 'skl wpn', { helm: '#cfd6e6', suit: '#8a94a8', cape: '#c02a34' }], ['Dark Angel', 'str pow', { suit: '#1c1428', legs: '#1c1428', hairc: '#17101f', wings: 'bat', wingc: '#2a1a3c', eye: '#c06aff' }], ['Archangel', 'str skl', { suit: '#ffffff', cape: '#ffd45a', hairc: '#ffe9a0', wings: 'six', halo: 2 }], ['Angel of Death', 'pow skl', { skin: '#dcd8ea', suit: '#0f0a18', legs: '#0f0a18', cape: '#0f0a18', hood: '#17101f', wings: 'six', eye: '#ff3a5a', halo: 3 }]],
  titan: [['Stone Titan', 'dur', { skin: '#8d8a88', cracks: '#d8d4cc' }], ['Frost Titan', 'dur str', { skin: '#7fb4d8', cracks: '#eafaff', hairc: '#ffffff', eye: '#dff6ff' }], ['Storm Titan', 'spd str', { skin: '#56608a', cracks: '#ffe95a', hairc: '#cfd8ff', eye: '#ffe95a' }], ['Magma Titan', 'str pow', { skin: '#4a2a2a', cracks: '#ff6a1a', hairc: '#ff9a2a', eye: '#ffb03a' }], ['Celestial Titan', 'pow mas', { skin: '#33408f', cracks: '#ffffff', stars: 1, halo: 2, eye: '#ffffff' }], ['Titan of Time', 'spd mas', { skin: '#c9a24a', cracks: '#8affea', halo: 3, glow: 1, hairc: '#ffffff' }]],
  seraph: [['Choir Seraph', 'mas', { hairc: '#e8c878' }], ['Dawn Seraph', 'spd', { hairc: '#ff9ab0', suit: '#ffd0a0', eye: '#ff7a9a' }], ['Burning Seraph', 'pow', { hairc: '#ff7a2a', suit: '#d0401a', cape: '#ff9a2a', eye: '#ff5a1a' }], ['Fallen Seraph', 'str skl', { skin: '#b9a8c8', hairc: '#20162c', suit: '#1c1428', wings: 'bat', wingc: '#2a1a3c', halo: 0, horns: 'nub', eye: '#ff3a5a' }], ['Throne Seraph', 'dur mas', { hairc: '#ffffff', suit: '#ffd45a', crown: 1, eye: '#4aa0ff' }], ['Seraph of First Light', 'pow spd', { skin: '#fffaf0', hairc: '#ffffff', suit: '#ffffff', halo: 3, glow: 1 }]],
  dragon: [['Emerald Dragon', 'dur', { skin: '#3a9450', belly: '#d8e8a0' }], ['Frost Dragon', 'pow dur', { skin: '#6ab4e0', belly: '#eafaff', wingc: '#c8f0ff', eye: '#ffffff' }], ['Storm Dragon', 'spd pow', { skin: '#4a50a8', belly: '#a8b8ff', wingc: '#ffe95a', eye: '#ffe95a' }], ['Shadow Dragon', 'spd skl', { skin: '#2a2038', belly: '#6a4a9a', wingc: '#6a2ad0', eye: '#c06aff' }], ['Golden Dragon', 'mas str', { skin: '#e0a82a', belly: '#fff0b0', wingc: '#ffd45a', crown: 1 }], ['Dragon of the Apocalypse', 'str pow', { skin: '#1a1016', cracks: '#ff3a2a', belly: '#4a1a1a', wingc: '#ff4a2a', halo: 3, glow: 1 }]],
  saiyan: [['Low-Class Saiyan', 'dur', { hairc: '#1c1622', eye: '#2a1a2e' }], ['Elite Saiyan', 'skl', { hairc: '#1c1622', eye: '#2a1a2e', suit: '#2a3a8a', cape: '#a02a3a' }], ['Super Saiyan', 'str spd', { hairc: '#ffe04a', eye: '#3ad0a0' }], ['Super Saiyan Blue', 'spd mas', { hairc: '#4ac8ff', eye: '#4ac8ff', halo: 2 }], ['Legendary Super Saiyan', 'str dur', { hairc: '#a8f04a', eye: '#ffffff', glow: 1, size: 'xl' }], ['Ultra Instinct Saiyan', 'spd skl', { hairc: '#eef2ff', eye: '#cfd8ff', glow: 1, halo: 3 }]],
  asgardian: [['Shieldbearer Asgardian', 'dur', { suit: '#6a7a8a' }], ['Hunter Asgardian', 'skl', { cape: '#3a7a4a', suit: '#5a4a34', helm: 0 }], ['Valkyrie Asgardian', 'spd skl', { beard: 0, wings: 'feather', cape: 0, suit: '#cfd6e6' }], ['Berserker Asgardian', 'str', { hairc: '#c0402a', cape: '#6a4a34', helm: 0, horns: 'big', eye: '#ff5a3a' }], ['Thunder Asgardian', 'str pow', { cape: '#d02a34', suit: '#22304f', glow: 1, halo: 2 }], ['All-Father Asgardian', 'mas wpn', { hairc: '#ffffff', helm: '#ffd45a', cape: '#ffd45a', suit: '#8a6a2a', halo: 3, glow: 1 }]],
  cybertronian: [['Scout Cybertronian', 'spd', { helm: '#ffc42a', suit: '#ffc42a', legs: '#3a3a44' }], ['Seeker Cybertronian', 'spd skl', { helm: '#8a94a8', suit: '#5a6a9a', legs: '#8a94a8', wings: 'dragon', wingc: '#b8c0d8', visor: '#ff4a4a' }], ['Wrecker Cybertronian', 'str wpn', { helm: '#3a8a4a', suit: '#2a6a3a', legs: '#3a8a4a' }], ['Combiner Cybertronian', 'str dur', { helm: '#7a3ac0', suit: '#4a9a3a', legs: '#7a3ac0', visor: '#ff4a6a', wide: 5 }], ['Prime Cybertronian', 'skl dur', { helm: '#2f5fd0', suit: '#e02a2a', legs: '#2f5fd0', cape: '#ff6a2a', halo: 2 }], ['First Prime', 'dur mas', { helm: '#ffd45a', suit: '#ffffff', legs: '#ffd45a', cape: '#5fe0ff', halo: 3 }]],
  god: [['Harvest Demigod', 'dur', { cape: '#7aa83a', hairc: '#c8963a', halo: 1 }], ['Sea Demigod', 'pow', { cape: '#2a8ac8', hairc: '#3a6a8a', eye: '#4ad0ff', halo: 1 }], ['War Demigod', 'str wpn', { cape: '#a01a24', suit: '#5a3a34', hairc: '#2a1a1a', eye: '#ff4a3a', halo: 1 }], ['Sun Demigod', 'spd pow', { cape: '#ff9a2a', suit: '#ffd45a', hairc: '#ffc42a' }], ['Death Demigod', 'mas skl', { skin: '#b8b4cc', cape: '#17101f', suit: '#2a1f3a', hairc: '#0f0a18', eye: '#8aff9a', halo: 0, crown: 1 }], ['Ascended Demigod', 'mas pow', { skin: '#ffffff', suit: '#ffffff', wings: 'six', stars: 1 }]],
  kryptonian: [['Kandorian Kryptonian', 'skl', { suit: '#5a6a7a', legs: '#5a6a7a', cape: '#3a4a5a' }], ['Phantom Zone Kryptonian', 'mas', { suit: '#17171f', legs: '#17171f', cape: '#3a3a4a', skin: '#d8dcea', eye: '#c8d0ff' }], ['Warborn Kryptonian', 'str skl', { suit: '#2a2a34', legs: '#2a2a34', cape: '#8a1a24', beard: 1, eye: '#ff4a3a' }], ['Solar Kryptonian', 'pow spd', { suit: '#ff9a2a', legs: '#ff9a2a', cape: '#ffd45a', eye: '#ff5a1a', halo: 2 }], ['Doomsday Kryptonian', 'str dur', { skin: '#8a8a7a', suit: '#3a4a3a', legs: '#3a4a3a', cape: 0, horns: 'big', hornc: '#efe2bc', eye: '#ff2a2a', size: 'xl' }], ['Golden Sun Kryptonian', 'str spd', { skin: '#ffd45a', suit: '#fff0a8', legs: '#fff0a8', cape: '#ffffff', hairc: '#ffffff', glow: 1, halo: 3 }]],
  oldone: [['Star-Spawn Old One', 'dur', { wingc: '#4a8a5a' }], ['Dreaming Old One', 'mas', { skin: '#5a6ab0', suit: '#5a6ab0', legs: '#48569a', wingc: '#3a4a8a', eye: '#d0e0ff' }], ['Yellow-Robed Old One', 'mas skl', { skin: '#8a8a5a', suit: '#e0b82a', legs: '#c89a1a', cape: '#e0b82a', wingc: '#a8841a', eye: '#ffffff', crown: 1 }], ['Thousand-Masked Old One', 'pow skl', { skin: '#1f1a2c', suit: '#1f1a2c', legs: '#17131f', wingc: '#5a1a8a', eye: '#ffe04a', stars: 1 }], ['Gatekeeper Old One', 'spd pow', { skin: '#6a4ab8', suit: '#6a4ab8', legs: '#4f3694', wingc: '#8ae0ff', eye: '#8affea', halo: 2 }], ['Old One at the Center', 'pow mas', { skin: '#120a1c', suit: '#120a1c', legs: '#0c0614', wingc: '#ff3ad0', eye: '#ffffff', halo: 3, stars: 1 }]],
  primordial: [['Stone Primordial', 'dur', { skin: '#6f6a78', cracks: '#d0c8a8', stars: 0, halo: 0 }], ['Tidal Primordial', 'pow spd', { skin: '#1f6fa8', cracks: '#9ff0ff', halo: 1 }], ['Flame Primordial', 'str pow', { skin: '#7a1f1a', cracks: '#ffb03a', halo: 2 }], ['Storm Primordial', 'spd skl', { skin: '#3f4a7a', cracks: '#ffee6a', halo: 2 }], ['Void Primordial', 'pow mas', { skin: '#0f0a1a', cracks: '#c04aff' }], ['Genesis Primordial', 'mas dur', { skin: '#fff6e0', cracks: '#ff8ae4', wings: 'six' }]],
  oneabove: [['Wandering One', 'spd', { suit: '#8a7a68', cape: '#5a4a3c' }], ['Veiled One', 'mas', { suit: '#5a5a8a', cape: '#2a2a4a' }], ['Radiant One', 'pow', { cape: '#ff9ad0', suit: '#fff0f8' }], ['Shadowed One', 'str skl', { skin: '#2a2038', suit: '#17101f', cape: '#6a2ad0', legs: '#17101f' }], ['Infinite One', 'dur mas', { skin: '#3a4ab8', stars: 1, cape: '#8affea' }], ['One Beyond All', 'str spd', { skin: '#ffffff', stars: 1, cape: '#ffffff', crown: 1, wings: 'six' }]]
}).map(([id, l]) => [id, l.map(([name, k, look], i) => ({ name, g: VAR_GRADE[i], luck: VAR_LUCK[i], best: k.split(' '), look }))]));
// ---------- traits: every race has one wheel of its own ----------
// id: [kind (age, size or mark: picks the wheel's look), title, question, unit, nine values from least to best, the wheels it favours]
// Heights are in inches. Saved by place, 0-8.
const TRAIT_SHARE = [12, 19, 22, 18, 12, 8, 5, 4], TRAIT_LUCK = [0, .1, .2, .3, .45, .65, .85, 1.1, 1.6];
const big = n => n >= 1e12 ? n / 1e12 + ' trillion' : n >= 1e9 ? n / 1e9 + ' billion' : n >= 1e6 ? n / 1e6 + ' million' : n.toLocaleString('en-US');
const measure = (n, u) => typeof n === 'string' ? n : u !== 'in' ? n === 1 ? u.replace('#', 1).replace(/s$/, '') : u.replace('#', big(n)) : n < 12 ? `${n}\u2033` : n >= 120 ? `${n / 12} ft` : `${Math.floor(n / 12)}\u2032${n % 12}\u2033`;
const TALL = 'How tall do you stand?', OLD = 'How many years have you seen?', HEFT = 'How much of you is there?';
const TRAITS = Object.fromEntries(Object.entries({
  human: ['size', 'Height', TALL, 'in', [58, 62, 65, 68, 71, 74, 78, 82, 96], 'str skl'], goblin: ['size', 'Height', TALL, 'in', [26, 30, 33, 36, 40, 44, 48, 54, 66], 'str dur'],
  kobold: ['size', 'Height', TALL, 'in', [22, 25, 28, 31, 34, 38, 42, 46, 56], 'str spd'], halfling: ['size', 'Height', TALL, 'in', [28, 31, 34, 36, 39, 42, 45, 48, 56], 'skl str'],
  skeleton: ['age', 'Years in the grave', 'How long did you rest before rising?', '# years', [1, 10, 40, 100, 250, 600, 1200, 3000, 10000], 'mas wpn'], gnome: ['size', 'Height', TALL, 'in', [26, 29, 32, 35, 38, 41, 44, 48, 58], 'mas str'],
  zombie: ['mark', 'Mutation', 'What did the plague make of you?', '', ['Fresh corpse', 'Shambler', 'Runner', 'Bloater', 'Screamer', 'Stalker', 'Brute', 'Juggernaut', 'Patient Zero'], 'dur str'], ratfolk: ['size', 'Height', TALL, 'in', [40, 44, 47, 50, 54, 58, 62, 66, 78], 'spd str'],
  myconid: ['size', 'Cap width', 'How far does your cap spread?', 'in', [8, 14, 20, 26, 34, 44, 58, 80, 144], 'dur pow'], slime: ['size', 'Volume', HEFT, '# gallons', [2, 8, 20, 45, 90, 200, 500, 1500, 10000], 'dur str'],
  ewok: ['size', 'Height', TALL, 'in', [24, 28, 31, 34, 37, 40, 43, 47, 54], 'skl str'], murloc: ['size', 'Height', TALL, 'in', [34, 38, 42, 46, 50, 54, 60, 66, 78], 'spd str'],
  elf: ['age', 'Age', OLD, '# years', [40, 110, 240, 450, 800, 1400, 2600, 5000, 12000], 'mas skl spd'], dwarf: ['mark', 'Beard length', 'How proud is your beard?', 'in', [2, 8, 16, 24, 36, 50, 66, 90, 144], 'dur wpn'],
  orc: ['size', 'Size', HEFT, '# lb', [220, 270, 320, 380, 450, 540, 660, 800, 1200], 'str dur'], wolfkin: ['mark', 'Pack rank', 'Where do you stand in the pack?', '', ['Stray', 'Omega', 'Scout', 'Hunter', 'Warrior', 'Beta', 'Alpha', 'Pack lord', 'Moon-chosen'], 'spd str'],
  catfolk: ['mark', 'Lives left', 'How many have you kept?', '', ['One life', 'Two lives', 'Three lives', 'Four lives', 'Five lives', 'Six lives', 'Seven lives', 'Eight lives', 'All nine lives'], 'spd dur'], lizardfolk: ['size', 'Tail length', 'How long is your tail?', 'in', [20, 30, 40, 50, 62, 76, 92, 112, 180], 'dur str'],
  satyr: ['mark', 'Horn length', 'How grand are your horns?', 'in', [2, 4, 6, 9, 13, 18, 24, 32, 48], 'spd mas'], merfolk: ['mark', 'Home depth', 'How deep were you born?', '# ft', [30, 150, 600, 1500, 3500, 8000, 16000, 27000, 36000], 'mas pow'],
  darkelf: ['age', 'Age', OLD, '# years', [50, 130, 280, 500, 900, 1600, 3000, 6000, 15000], 'skl mas'], fairy: ['mark', 'Wingspan', 'How wide do your wings open?', 'in', [3, 5, 7, 9, 12, 16, 21, 28, 48], 'spd pow'],
  vulcan: ['age', 'Age', OLD, '# years', [24, 45, 70, 95, 120, 150, 180, 210, 300], 'mas skl'], klingon: ['mark', 'Battles won', 'How long is the song of your victories?', '# battles', [1, 5, 12, 30, 75, 150, 400, 1000, 10000], 'skl str'],
  vampire: ['age', 'Age', 'How many centuries have you fed?', '# years', [60, 150, 300, 500, 900, 1600, 3000, 6000, 12000], 'spd mas pow'], giant: ['size', 'Height', TALL, '# ft', [12, 15, 18, 22, 26, 32, 40, 55, 90], 'str dur'],
  djinn: ['age', 'Years in the lamp', 'How long has your power been bottled up?', '# years', [10, 100, 300, 700, 1200, 2500, 4000, 7000, 10000], 'pow mas'], naga: ['size', 'Length', 'How long are your coils?', '# ft', [10, 14, 18, 22, 28, 35, 45, 60, 100], 'skl str'],
  minotaur: ['size', 'Size', HEFT, '# lb', [600, 750, 900, 1100, 1350, 1700, 2200, 3000, 5000], 'str dur'], cyclops: ['size', 'Height', TALL, '# ft', [10, 13, 16, 19, 23, 28, 34, 42, 60], 'str dur'],
  wookiee: ['size', 'Height', TALL, 'in', [76, 80, 84, 88, 92, 97, 102, 108, 120], 'str wpn'], gorgon: ['mark', 'Snakes', 'How many hiss upon your head?', '# snakes', [6, 15, 30, 50, 80, 130, 200, 350, 1000], 'pow mas'],
  cyborg: ['mark', 'Machine parts', 'How much of you is still flesh?', '#% machine', [10, 20, 35, 50, 60, 72, 85, 95, 100], 'wpn dur'], ent: ['age', 'Rings', 'How many rings run through your trunk?', '# rings', [80, 200, 450, 900, 1800, 3500, 7000, 12000, 30000], 'dur str'],
  demon: ['mark', 'Souls claimed', 'How many souls have you taken?', '# souls', [3, 20, 100, 500, 2000, 10000, 50000, 300000, 1e6], 'pow str'], angel: ['mark', 'Wingspan', 'How wide do your wings open?', '# ft', [8, 11, 14, 18, 23, 30, 40, 60, 120], 'spd skl'],
  dragonborn: ['size', 'Height', TALL, 'in', [70, 74, 78, 82, 86, 91, 97, 104, 120], 'str dur'], lich: ['age', 'Years undead', 'How long have you cheated death?', '# years', [100, 300, 700, 1500, 3000, 5000, 9000, 20000, 50000], 'mas pow'],
  oni: ['size', 'Size', HEFT, '# lb', [500, 650, 800, 1000, 1300, 1700, 2300, 3200, 6000], 'str dur'], yautja: ['mark', 'Trophies', 'How many skulls hang on your wall?', '# skulls', [2, 6, 12, 25, 45, 80, 140, 300, 1000], 'skl wpn'],
  xenomorph: ['mark', 'Life stage', 'What have you grown into?', '', ['Hatchling', 'Drone', 'Runner', 'Warrior', 'Spitter', 'Praetorian', 'Crusher', 'Queen', 'Empress'], 'spd str dur'], namekian: ['mark', 'Fusion', 'How many souls live in you?', '', ['Lone soul', 'Two souls', 'Three souls', 'Five souls', 'Ten souls', 'A clan as one', 'A village as one', 'A city as one', 'All Namek as one'], 'dur mas'],
  titan: ['size', 'Height', TALL, '# ft', [80, 120, 170, 230, 320, 450, 700, 1200, 5000], 'str dur'], seraph: ['mark', 'Burning eyes', 'How many eyes watch from your wings?', '# eyes', [4, 12, 40, 100, 250, 600, 1500, 5000, 1e6], 'mas pow'],
  dragon: ['age', 'Age', OLD, '# years', [1000, 2500, 5000, 9000, 16000, 30000, 60000, 120000, 500000], 'pow str dur'], saiyan: ['mark', 'Scouter reading', 'What does the scouter say?', '', ['Reads 800', 'Reads 1,500', 'Reads 3,000', 'Reads 5,000', 'Reads 7,000', 'Reads 8,500', 'Over 9,000', 'Off the scale', 'Scouter explodes'], 'str spd skl'],
  asgardian: ['age', 'Age', OLD, '# years', [150, 400, 800, 1200, 1800, 2600, 3800, 5000, 10000], 'wpn dur'], cybertronian: ['size', 'Height', TALL, '# ft', [10, 14, 18, 23, 29, 36, 48, 75, 300], 'str dur'],
  god: ['mark', 'Worshippers', 'How many pray to you?', '# faithful', [10, 500, 5000, 50000, 300000, 2e6, 2e7, 1e8, 1e9], 'mas pow'], kryptonian: ['age', 'Yellow sunlight', 'How long have you soaked up a yellow sun?', '# years', [1, 5, 12, 20, 33, 60, 150, 500, 10000], 'spd str dur'],
  oldone: ['age', 'Aeons asleep', 'How long have you dreamed?', '# aeons', [1, 3, 8, 20, 50, 120, 300, 1000, 1e6], 'pow mas'], primordial: ['age', 'Age', 'How much of time have you seen?', '# years', [1e9, 2e9, 4e9, 6e9, 8e9, 1e10, 1.2e10, 1.3e10, 'Older than time'], 'dur pow'],
  oneabove: ['mark', 'Universes made', 'How many worlds of worlds are yours?', '# universes', [1, 7, 40, 300, 2000, 1e5, 5e6, 1e9, 1e12], 'mas pow']
}).map(([id, [kind, title, ask, unit, v, fav]]) => [id, { kind, title, ask, best: fav.split(' '), list: v.map(n => measure(n, unit)) }]));
// ---------- unique powers ----------
// Says what a set of effects does, so the text can never drift from the numbers
const pc = n => Math.round(n * 100) + '%', SAYS = {
  edge: n => `strikes hit ${pc(n)} harder`, rage: n => `strikes hit up to ${pc(n)} harder as your health falls`, crit: n => `perfect blows are ${pc(n)} likelier`, pierce: n => n >= 1 ? 'ignores durability' : `strikes ignore ${pc(n)} of durability`, through: () => 'passes guards and shields',
  double: n => `${pc(n)} chance to strike twice`, bolt: n => `${pc(n)} chance of an extra bolt with each strike`, burn: () => 'burns for two turns', drain: n => `heals you for ${pc(n)} of the damage`, heal: n => `mends ${pc(n)} of your health`, sunder: n => `breaks ${pc(n)} of the enemy's durability`,
  shield: n => `${pc(n)} chance that a strike shields you`, stun: n => n >= 1 ? 'stuns' : `${pc(n)} chance to stun`, again: n => n >= 1 ? 'lets you move again' : `${pc(n)} chance to move again`, weak: n => `weakens the enemy by ${pc(n)}`, curse: n => `delays their powers by ${n} turns`, renew: () => 'readies your powers', might: n => `makes you ${pc(n)} stronger`,
  power: n => `powers hit ${pc(n)} harder`, armor: n => `you take ${pc(n)} less damage`, dodge: n => `enemy strikes miss ${pc(n)} more often`, thorns: n => `attackers suffer ${pc(n)} of their own strikes`, regen: n => `you heal ${(n * 100).toFixed(1).replace('.0', '')}% each turn`, life: n => `you rise again once a fight with ${pc(n)} health`, ward: () => 'shields you'
};
const GIFT_SAYS = { ...SAYS, burn: () => 'strikes burn for two turns', drain: n => `strikes heal you for ${pc(n)} of the damage`, sunder: n => `strikes break ${pc(n)} of durability`, stun: n => `strikes have ${/^(8|11|18)/.test(pc(n)) ? 'an' : 'a'} ${pc(n)} chance to stun`, double: n => `strikes have ${/^(8|11|18)/.test(pc(n)) ? 'an' : 'a'} ${pc(n)} chance to land twice`, again: n => `strikes have ${/^(8|11|18)/.test(pc(n)) ? 'an' : 'a'} ${pc(n)} chance to let you move again`, ward: () => 'you start each fight with a shield' };
Object.assign(GIFT_SAYS, { // effects only enchantments have
  combo: n => `each strike you land makes the next ${pc(n)} harder, up to five times, until you miss`, sure: () => 'strikes never miss', opener: n => `your first strike of a fight hits ${pc(n)} harder`, finish: n => `strikes hit ${pc(n)} harder when the enemy is below 40% health`,
  gamble: n => `strikes hit anywhere from ${pc(n / 2)} weaker to ${pc(n)} harder`, swift: n => `the faster you are, the harder strikes hit, up to ${pc(n)}`, bulk: n => `the tougher you are, the harder strikes hit, up to ${pc(n)}`, gut: n => `strikes also tear away ${pc(n)} of the health the enemy has left`,
  chill: n => `each strike weakens the enemy by ${pc(n)}`, hex: n => `strikes have a ${pc(n)} chance to delay their powers by a turn`, ready: n => `strikes have a ${pc(n)} chance to bring your powers a turn closer`, grow: n => `each strike makes you ${pc(n)} stronger for the rest of the fight`,
  echo: n => `${pc(n)} of each strike lands again on their next turn`, star: n => `every third strike calls down a star and hits ${pc(n)} harder`
});
const says = (X, how = SAYS) => { const l = Object.keys(how).filter(k => X[k]).map(k => how[k](X[k])), s = l.length > 1 ? l.slice(0, -1).join(', ') + ' and ' + l.at(-1) : l[0]; return s[0].toUpperCase() + s.slice(1); };
// The three rarest results on a personal wheel (size and height aside) grant a lasting gift, stronger the rarer it is. Dwarves instead get a second spin of the enchanting wheel.
const GIFT_FROM = 6, GIFT_SCALE = [1, 1.3, 1.8], GIFTS = Object.fromEntries(Object.entries({
  skeleton: ['Grave-Cold Blade', { drain: .2, crit: .05 }], zombie: ['Plague Bite', { burn: .25, drain: .1 }], elf: ['Memory of the First Forest', { power: .2, again: .1 }],
  wolfkin: ['Blood Moon Howl', { edge: .15, again: .12 }], catfolk: ['Borrowed Life', { life: .08 }], satyr: ['Wild Music', { stun: .15, dodge: .05 }], merfolk: ['Crushing Tide', { pierce: .3, power: .1 }], darkelf: ['Spider Queen Venom', { burn: .3, crit: .05 }], fairy: ['Glamour Dust', { dodge: .12, power: .1 }],
  vulcan: ['Nerve Pinch', { stun: .2 }], klingon: ['Song of Glory', { edge: .15, crit: .1 }], vampire: ['Elder Blood', { drain: .25, regen: .01 }], djinn: ['Unspent Wishes', { power: .1, ward: 1 }], gorgon: ['Petrifying Gaze', { stun: .22 }], cyborg: ['Overclocked Core', { double: .15, armor: .05 }],
  ent: ['Heartwood', { regen: .015, armor: .08 }], demon: ['Legion Within', { drain: .15, power: .15 }], angel: ['Sheltering Wings', { shield: .25, dodge: .05 }], lich: ['Phylactery', { life: .08, power: .05 }], yautja: ['Plasma Caster', { bolt: .35 }], xenomorph: ['Acid Blood', { thorns: .2, armor: .05 }],
  namekian: ['Regrowth', { regen: .025 }], seraph: ['Gaze of Fire', { burn: .3, pierce: .2 }], dragon: ['Ancient Hoardfire', { burn: .3, armor: .08 }], saiyan: ['Limit Breaker', { rage: .5 }], asgardian: ['Odinforce', { bolt: .25, edge: .1 }], god: ['Chorus of the Faithful', { regen: .015, power: .15 }],
  kryptonian: ['Solar Surge', { edge: .15, armor: .08 }], oldone: ['Maddening Dream', { stun: .15, power: .1 }], primordial: ['Weight of Aeons', { sunder: .2, armor: .1 }], oneabove: ['Let There Be', { power: .2, regen: .01, ward: 1 }]
}).map(([id, g]) => [id, GIFT_SCALE.map((q, i) => { const [name, X] = g, fx = {}; for (const k in X) fx[k] = k === 'ward' ? X[k] : Math.round(X[k] * q * 1000) / 1000; return { name, fx, t: says(fx, GIFT_SAYS) }; })]));
GIFTS.dwarf = [{ name: 'Twin Runes', fx: {}, t: 'Your weapon takes a second enchantment' }, { name: 'Master Runes', fx: {}, t: 'Your weapon takes a second enchantment, with better luck' }, { name: 'Masterwork of the Ancestors', fx: { edge: .2 }, t: 'Your weapon takes a second enchantment, with far better luck, and strikes hit 20% harder' }];
const TWIN_LUCK = [0, .5, 1.2], twin = c => c.race === 'dwarf' && c.trt >= GIFT_FROM;
// Weapon enchantments: [name, grade, colour, effects]. Saved by place: only add at the end. The first sixteen after Unenchanted are runes only Dwarves can carve; everyone else draws from the twenty below them.
const ENCHANTS = [
  ['Unenchanted', 0, '', {}], ['Honed Edge', 1, '#dfe6f0', { edge: .08 }], ['Steady Grip', 1, '#c8a878', { crit: .1 }], ['Ember Kiss', 2, '#ff9a4a', { burn: .18 }], ['Frostbite', 2, '#a8e4ff', { stun: .09 }],
  ['Leeching Mark', 3, '#e05a7a', { drain: .15 }], ['Warding Sigil', 3, '#8ab8ff', { shield: .2 }], ['Rune of Haste', 4, '#b8ffd0', { again: .15, edge: .05 }], ['Piercing Light', 4, '#fff6c0', { pierce: .4, edge: .1 }],
  ['Thunder Brand', 5, '#8fb8ff', { bolt: .4, edge: .08 }], ['Venomous Soul', 5, '#9aff4a', { burn: .28, crit: .05 }], ['Soulreaver', 6, '#c06aff', { drain: .28, edge: .12 }], ['Stoneheart Rune', 6, '#c8b89a', { armor: .1, shield: .25 }],
  ['Phoenix Fire', 7, '#ff6a2a', { burn: .3, regen: .01, edge: .1 }], ['Worldsplitter', 7, '#ff4a6a', { sunder: .4, edge: .28, pierce: .2 }], ['Edge of Eternity', 7, '#8affea', { double: .35, again: .15, crit: .12, edge: .08 }],
  ['Heart of the Abyss', 8, '#f0d0ff', { edge: .3, burn: .25, drain: .25, stun: .15 }],
  ['Moth\'s Blessing', 1, '#d8d0e8', { dodge: .06 }], ['Stubborn Grudge', 1, '#c88a6a', { combo: .06 }],
  ['Whispering Steel', 2, '#cfe0f0', { sure: 1 }], ['Opening Gambit', 2, '#ffd88a', { opener: .4 }], ['Chill of the Grave', 2, '#9ad0e0', { chill: .03 }],
  ['Executioner\'s Oath', 3, '#b04a5a', { finish: .6 }], ['Bramble Vow', 3, '#6ac06a', { thorns: .15 }], ['Gambler\'s Edge', 3, '#ffe04a', { gamble: .7 }],
  ['Windrunner\'s Mark', 4, '#a0ffd8', { swift: .35 }], ['Hexing Script', 4, '#d06aff', { hex: .55, edge: .08 }], ['Bloodbound Pact', 4, '#ff3a4a', { rage: .5 }],
  ['Mountain\'s Weight', 5, '#b8a08a', { bulk: .5 }], ['Mana Spring', 5, '#5a9aff', { ready: .75, power: .16 }], ['Giantsbane', 5, '#ff8a4a', { gut: .11 }],
  ['Growing Hunger', 6, '#ff5aa0', { grow: .18 }], ['Twilight Veil', 6, '#8a7aff', { dodge: .15, shield: .35 }],
  ['Echo of Ages', 7, '#8affd0', { echo: .55 }], ['Starfall Covenant', 7, '#fff0a0', { star: 1.6, edge: .22 }], ['Undying Ember', 7, '#ff9a3a', { life: .08, edge: .15 }],
  ['Crown of the Void', 8, '#e8b8ff', { edge: .3, chill: .04, grow: .06, echo: .3 }]
].map(([name, g, c, fx], i) => ({ dwarf: i > 0 && i < 17, name, g, c, fx, t: g ? says(fx, GIFT_SAYS) : 'A plain weapon, but an honest one' }));
const giftOf = c => GIFTS[c.race]?.[c.trt - GIFT_FROM] || null;
// The three rarest variants of a race bring a move of their own: [name, colour, effects], from the 11% variant to the best
const OWN = {
  titan: [['Eruption', '#ff6a1a', { hit: 1.1, burn: .4 }], ['Falling Constellation', '#c8d4ff', { hit: 1.4, stun: .75 }], ['Stop Time', '#8affea', { hit: 1.5, stun: 1, renew: 1 }]],
  seraph: [['Wings of Ruin', '#8a4ad0', { hit: 1.2, drain: .4 }], ['Judgment Seat', '#ffd45a', { hit: 1.2, ward: 1, weak: .2 }], ['The First Dawn', '#fffaf0', { hit: 1.5, heal: .3, ward: 1 }]],
  dragon: [['Night Breath', '#9a4aff', { hit: 1.2, curse: 2, weak: .1 }], ['Golden Flame', '#ffc42a', { hit: 1.3, burn: .4, heal: .12 }], ['World\'s End', '#ff3a2a', { hit: 2, burn: .4, sunder: .4 }]],
  saiyan: [['Blue Kaioken', '#4ac8ff', { hit: 1.3, might: .1 }], ['Gigantic Meteor', '#a8f04a', { hit: 1.6, sunder: .3 }], ['Silver Reflex', '#eef2ff', { hit: 1.6, again: 1, ward: 1 }]],
  asgardian: [['Berserk Fury', '#ff5a3a', { hit: 1.2, might: .15 }], ['Call the Storm', '#8fb8ff', { hit: 1.3, stun: .65 }], ['All-Father\'s Command', '#ffd45a', { hit: 1.5, heal: .35, renew: 1 }]],
  cybertronian: [['Merge for Battle', '#b06aff', { hit: 1.1, might: .15 }], ['Matrix of Leadership', '#5fe0ff', { hit: 1.25, heal: .18 }], ['Star Saber', '#ffffff', { hit: 2.5, pierce: 1, through: 1 }]],
  god: [['Chariot of the Sun', '#ff9a2a', { hit: 1.2, burn: .4 }], ['Hand of Death', '#8aff9a', { hit: 1.4, drain: .6 }], ['Apotheosis', '#ffffff', { hit: 1.5, heal: .3, might: .2 }]],
  kryptonian: [['Solar Flare', '#ffb03a', { hit: 1.2, burn: .3, weak: .1 }], ['Adaptive Evolution', '#c8c8a8', { hit: 1.2, heal: .15, might: .15 }], ['Heart of the Sun', '#ffe95a', { hit: 1.9, burn: .3, heal: .25 }]],
  oldone: [['A Thousand Faces', '#ffe04a', { hit: 1.1, weak: .2, curse: 2 }], ['The Gate Opens', '#8affea', { hit: 1.2, again: 1 }], ['The Dreamer Wakes', '#ff3ad0', { hit: 1.8, stun: .9, curse: 3, weak: .15 }]],
  primordial: [['First Thunder', '#ffee6a', { hit: 1.2, stun: .5 }], ['Unmake', '#c04aff', { hit: 1.6, pierce: 1 }], ['Rewrite Creation', '#ff8ae4', { hit: 1.5, heal: .4, renew: 1 }]],
  oneabove: [['Eclipse of All', '#8a4ae0', { hit: 1.3, weak: .2 }], ['Infinity', '#8affea', { hit: 1.4, heal: .25, renew: 1 }], ['Beyond All Things', '#ffffff', { hit: 1.9, heal: .3, might: .2, stun: .6 }]],
  demon: [['Devouring Shade', '#a04aff', { hit: 1.2, drain: .4 }], ['Hellgate', '#ff6a2a', { hit: 1.4, burn: .45 }], ['Crown of Hell', '#ff3a6a', { hit: 1.7, burn: .4, might: .2 }]],
  angel: [['Black Halo', '#7a4ad0', { hit: 1.2, weak: .15 }], ['Trumpet of War', '#ffe9a0', { hit: 1.4, might: .1, ward: 1 }], ['Last Breath', '#ff5a7a', { hit: 1.7, drain: .6, curse: 2 }]]
};
for (const id in OWN) OWN[id].forEach(([name, c, fx], i) => { VARIANTS[id][i + 3].own = { name, c, fx, t: says(fx) }; });
const ownOf = c => VARIANTS[c.race]?.[c.var]?.own || null;
// The race as its wheels see it: a trait adds luck to the wheels it favours, and a variant adds its luck to every wheel and .3 more to the ones it favours
function raceFor(c) { let r = raceOf(c.race); if (r && WEAPONS[c.wpn]) r = { ...r, wg: WEAPONS[c.wpn].g, first: c.enc, twin: twin(c) ? TWIN_LUCK[c.trt - GIFT_FROM] : 0 }; const T = r && TRAITS[r.id]; if (T?.list[c.trt]) r = { ...r, lean: { ...r.lean, ...Object.fromEntries(T.best.map(k => [k, (r.lean[k] || 0) + TRAIT_LUCK[c.trt]])) } }; const v = r && VARIANTS[r.id]?.[c.var]; return v ? { ...r, name: v.name, v, luck: v.luck, lean: { ...r.lean, ...Object.fromEntries(v.best.map(k => [k, (r.lean[k] || 0) + .3])) } } : r; }
// Enchanting luck is just over half the race and the rest the weapon's own grade (race.wg)
const muOf = (race, key) => key === 'enc2' ? muOf(race, 'enc') + (race.twin || 0) : key === 'enc' ? TIER_MU[forgeTier(race)] * .55 + (race.wg || 0) * .45 + (race.luck || 0) * .5 : TIER_MU[race.t] + (race.lean[key] || 0) + (race.luck || 0);
// chance of each grade: a bell curve around the race's centre
const gradeOdds = (mu, sd = 1.35) => { const w = Array.from({ length: 8 }, (_, i) => Math.exp(-((i - mu) ** 2) / (2 * sd * sd))), s = w.reduce((a, b) => a + b); return w.map(x => x / s); };
// spreads neighbours apart so that good and bad slices alternate round the wheel
const shuffleOrder = n => { const h = Math.ceil(n / 2), o = []; for (let i = 0; i < h; i++) { o.push(i); if (i + h < n) o.push(i + h); } return o; };

// The slices of one wheel: [{label, p, g, val}], where p sums to 1 and is also the slice's true size
function slices(key, race, taken = []) {
  if (key === 'race') { const s = RACES.reduce((a, r) => a + r.w, 0); return shuffleOrder(RACES.length).map(i => ({ label: RACES[i].name, p: RACES[i].w / s, g: RACES[i].t, val: RACES[i].id })); }
  const top = bestOdds(race, key);
  if (key === 'var') { const l = VARIANTS[race.id] || []; return [0, 3, 1, 4, 2, 5].filter(i => l[i]).map(i => ({ label: l[i].name, p: i < 5 ? VAR_SHARE[i] / 100 * (1 - top) : top, g: l[i].g, val: i })); }
  if (key === 'trt') return [0, 4, 1, 5, 2, 6, 3, 7, 8].map(i => ({ label: TRAITS[race.id].list[i], p: i < 8 ? TRAIT_SHARE[i] / 100 * (1 - top) : top, g: i, val: i }));
  const list = key === 'wpn' ? WEAPONS : key === 'pow' ? POWERS : key === 'frc' ? FORCES : key === 'enc' || key === 'enc2' ? ENCHANTS : null; const enc = key === 'enc' || key === 'enc2', ok = i => !enc || !list[i].g || list[i].dwarf === (race.id === 'dwarf'); // runes are for Dwarves alone
  if (key === 'enc2') taken = [0, race.first]; // the second is always a real one, and never the same again
  if (key === 'abs') { // silence by tier, and the bell curve over whatever is left
    const o = gradeOdds(muOf(race, key)), up = 1 - o[0], q = SILENCE[race.t]; return shuffleOrder(8).map(i => ({ label: ABYSS[i], p: lift(i ? (1 - q) * o[i] / up : q, 8, 1 - top), g: i, val: i })).concat({ label: ABYSS[BEST], p: top, g: BEST, val: BEST });
  }
  if (list) {
    const odds = gradeOdds(muOf(race, key), 1.2), best = list.findIndex((x, i) => x.g === BEST && ok(i)), all = taken.includes(best) && (key === 'pow' || key === 'enc2') ? 1 : 1 - top, byGrade = list.map((_, i) => i).filter(i => i !== best && ok(i)).sort((a, b) => list[a].g - list[b].g || a - b), size = g => byGrade.filter(i => list[i].g === g).length;
    const out = shuffleOrder(byGrade.length).map(n => byGrade[n]).filter(i => key !== 'pow' && key !== 'enc2' || !taken.includes(i)).map(i => ({ label: list[i].name, p: odds[list[i].g] / size(list[i].g), g: list[i].g, val: i })), s = out.reduce((a, x) => a + x.p, 0);
    out.forEach(x => x.p = lift(x.p / s, out.length, all)); if (all < 1) out.push({ label: list[best].name, p: top, g: BEST, val: best }); return out;
  }
  const odds = gradeOdds(muOf(race, key)); return shuffleOrder(8).map(i => ({ label: STATS[key][i], p: lift(odds[i], 8, 1 - top), g: i, val: i })).concat({ label: STATS[key][BEST], p: top, g: BEST, val: BEST });
}
const pick = (sl, r = Math.random()) => { for (let i = 0; i < sl.length; i++) if ((r -= sl[i].p) < 0) return i; return sl.length - 1; };
const powerCount = race => race.t >= 3 ? 2 : 1; // epic races and above get a second power
const steps = (race, d) => ['race', ...(race && VARIANTS[race.id] ? ['var'] : []), 'trt', 'str', 'spd', 'dur', 'skl', 'wpn', 'enc', ...(race && d && twin({ race: race.id, trt: d.trt }) ? ['enc2'] : []), ...Array(race ? powerCount(race) : 1).fill('pow'), 'mas', 'abs', ...(d && d.abs > 0 ? ['frc'] : [])];

const MAX = 125; // what the best slice of a stat wheel is worth; everything else is 5-100
const gradeToValue = (g, r = Math.random()) => g === BEST ? MAX : g * 12 + 5 + Math.floor(r * 12);
const gradeOf = v => v > 100 ? BEST : Math.min(7, Math.max(0, Math.floor((v - 5) / 12)));
const gs = g => g === BEST ? MAX : (g + 1) * 12.5, bestPower = c => Math.max(...c.pow.map(i => POWERS[i].g));
function powerLevel(c) {
  const s = c.str * .2 + c.spd * .16 + c.dur * .2 + c.skl * .14 + c.mas * .09 + gs(WEAPONS[c.wpn].g) * .12 + gs(bestPower(c)) * .09 + (c.abs ? (gs(c.abs) + gs(FORCES[c.frc].g)) * .03 : 0) + (ownOf(c) ? gs(VARIANTS[c.race][c.var].g) * .03 : 0) + (giftOf(c) ? gs(c.trt) * .02 : 0) + (c.enc ? gs(ENCHANTS[c.enc].g) * .03 : 0) + (c.enc2 ? gs(ENCHANTS[c.enc2].g) * .03 : 0);
  return Math.round(100 * 100 ** (s / 100));
}

// ---------- combat ----------
// Long fights must end: past TIRE turns each blow lands harder and healing fades, a little more every turn
const TIRE = 12, weary = f => Math.max(0, f.turns - TIRE);
// What a fighter carries into every blow: the weapon's own effect and any gift, added together
function carried(c) { const w = WEAPONS[c.wpn], W = { armor: 1, power: 1, heals: w.name, ...w.fx }; for (const g of [giftOf(c), c.enc ? ENCHANTS[c.enc] : null, c.enc2 ? ENCHANTS[c.enc2] : null]) if (g) { for (const k in g.fx) { const n = g.fx[k]; if (k === 'armor') W.armor *= 1 - n; else if (k === 'power') W.power *= 1 + n; else if (k === 'ward') W.ward = true; else W[k] = Math.min(k === 'edge' ? 2 : 1, (W[k] || 0) + n); } if (g.fx.regen) W.heals = g.name; if (g.fx.thorns) W.thornsBy = g.name; if (W.bolt) W.boltN ||= 12; if (!w.fx) { W.say = g.name; W.c = g.c || '#ffd98a'; } } return W; }
const fighter = c => ({ c, W: carried(c), life: carried(c).life || 0, hits: 0, combo: 0, echo: 0, vcd: 1, max: Math.round(60 + c.dur * 1.6), hp: Math.round(60 + c.dur * 1.6), cd: c.pow.map(() => 0), guard: false, ward: !!carried(c).ward, burn: 0, burnD: 0, stun: false, dazed: false, sunder: 0, again: false, weak: 0, might: 0, turns: 0, gcd: 0, fcd: 2 }); // an abyss force needs two turns to wake
const clamp = (v, a, b) => Math.min(b, Math.max(a, v));
// One action. Returns events for the screen to play: {who, type, n, text}
function act(a, b, move, rnd = Math.random) {
  const ev = [], A = a.c, B = b.c, w = WEAPONS[A.wpn], W = a.W; a.guard = false; a.turns++; a.gcd = Math.max(0, a.gcd - 1); a.cd = a.cd.map(x => Math.max(0, x - 1)); a.fcd = Math.max(0, a.fcd - 1); a.vcd = Math.max(0, a.vcd - 1);
  const heal = n => { const h = Math.min(a.max - a.hp, Math.round(n * Math.max(0, 1 - weary(a) * .12))); a.hp += h; return h; }, daze = () => { if (b.dazed || b.stun) return false; return b.stun = true; }; // nobody can be stunned twice running
  const hurt = (n, kind, X = {}) => { n *= (1 - B.dur * (1 - b.sunder) * (1 - (X.pierce || 0)) / 300) * (.88 + rnd() * .24) * (1 + a.might) * (1 - a.weak) * (1 + weary(a) * .12) * b.W.armor; if (!X.through) { if (b.ward) { n *= .35; b.ward = false; } if (b.guard) n *= .5; } n = Math.max(1, Math.round(n)); b.hp = Math.max(0, b.hp - n); ev.push({ type: kind, n }); return n; };
  if (move === 'guard') { const h = heal(a.max * .07); a.guard = true; a.gcd = 1; a.cd = a.cd.map(x => Math.max(0, x - 1)); a.fcd = Math.max(0, a.fcd - 1); a.vcd = Math.max(0, a.vcd - 1); ev.push({ type: 'guard', n: h, text: `${A.name} takes guard${h ? ' and catches their breath' : ''}.` }); }
  else if (move === 'strike') {
    if (!W.sure && rnd() > clamp(.9 + (A.skl - B.spd) * .0025, .62, .98) - (b.W.dodge || 0)) { a.combo = 0; ev.push({ type: 'miss', text: `${B.name} slips past ${w.k === 'fist' ? 'the punch' : w.said}.` }); }
    else {
      const crit = rnd() < .04 + A.skl / 450 + (W.crit || 0), low = W.execute && b.hp < b.max * .4, slay = W.slay && raceOf(B.race).t >= 3, fresh = W.fresh && a.hp > a.max * .5, rage = W.rage ? 1 + W.rage * (1 - a.hp / a.max) : 1;
      const star = W.star && a.hits % 3 === 2, end = W.finish && b.hp < b.max * .4, open = W.opener && !a.hits, mark = (star ? 1 + W.star : 1) * (end ? 1 + W.finish : 1) * (open ? 1 + W.opener : 1) * (1 + a.combo * (W.combo || 0)) * (W.gamble ? 1 - W.gamble / 2 + rnd() * W.gamble * 1.5 : 1) * (1 + (W.swift || 0) * Math.min(1, A.spd / 100)) * (1 + (W.bulk || 0) * Math.min(1, A.dur / 100)); a.hits++; if (W.combo) a.combo = Math.min(5, a.combo + 1);
      const base = (8 + (A.str * .45 + gs(w.g) * .25 + A.skl * .3) * .35) * (crit ? W.critx || 1.6 : 1) * (low ? W.execute : 1) * (slay ? W.slay : 1) * (fresh ? W.fresh : 1) * rage * (1 + (W.edge || 0)) * mark;
      let n = hurt(base, crit ? 'crit' : 'hit', W), t = '', on = low || slay || fresh || rage > 1.25 || (crit && W.crit) || W.pierce || W.edge || mark > 1.05; const more = x => { x = Math.min(b.hp, Math.round(x)); b.hp -= x; n += x; on = true; };
      if (star) t += ' A star falls with it.';
      if (W.gut && b.hp > 1) more(b.hp * W.gut);
      if (W.double && b.hp && rnd() < W.double) { n += hurt(base, 'hit', W); ev.pop(); on = true; t += ' The second blade follows.'; }
      if (W.bolt && b.hp && rnd() < W.bolt) { more(W.boltN); t += ' A storm bolt follows.'; }
      if (W.snap && b.hp > 1 && rnd() < W.snap) { more(b.hp / 2); t += ' With a snap, half of what was left is gone.'; }
      if (W.burn && b.hp) { b.burn = 2; b.burnD = Math.max(2, Math.round(n * W.burn)); on = true; t += ' It keeps burning.'; }
      if (W.drain) { const h = heal(n * W.drain); if (h) { on = true; t += ` ${h} health returns.`; } }
      if (W.sunder && b.hp) { b.sunder = Math.min(1, b.sunder + W.sunder); on = true; t += ' Armour cracks.'; }
      if (W.shield && rnd() < W.shield) { a.ward = on = true; t += ' A ward rises.'; }
      if (W.stun && b.hp && rnd() < W.stun && daze()) { on = true; t += ` ${B.name} is stunned.`; }
      if (W.again && b.hp && rnd() < W.again) { a.again = on = true; }
      if (W.chill && b.hp && b.weak < .5) { b.weak = Math.min(.5, b.weak + W.chill); on = true; t += ` ${B.name} weakens.`; }
      if (W.grow && a.might < .6) { a.might = Math.min(.6, a.might + W.grow); on = true; t += ` ${A.name} grows stronger.`; }
      if (W.hex && b.hp && rnd() < W.hex) { b.cd = b.cd.map(x => x + 1); b.fcd++; b.vcd++; on = true; t += ` ${B.name}'s powers slip away.`; }
      if (W.ready && rnd() < W.ready) { a.cd = a.cd.map(x => Math.max(0, x - 1)); a.fcd = Math.max(0, a.fcd - 1); a.vcd = Math.max(0, a.vcd - 1); on = true; t += ' Power wells up.'; }
      if (W.echo && b.hp) { b.echo = Math.max(1, Math.round(n * W.echo)); on = true; t += ' The blow still echoes.'; }
      if (b.W.thorns && a.hp > 1) { const h = Math.min(a.hp - 1, Math.round(n * b.W.thorns)); if (h) { a.hp -= h; t += ` ${A.name} is burned for ${h} by ${b.W.thornsBy}.`; } }
      ev[0].n = n; if (on && W.say) { ev[0].c = W.c; ev[0].say = W.say; }
      ev[0].text = `${A.name} ${crit ? 'lands a perfect blow' : 'strikes'} with ${w.k === 'fist' ? 'bare fists' : w.said} for ${n}.${t}`;
    }
  } else if (move === 'abyss' || move === 'own') { // an abyss force, or a variant's own move
    const own = move === 'own', p = own ? ownOf(A) : FORCES[A.frc], X = p.fx, n = hurt((own ? 14 + (A.str + A.mas) * .17 : 10 + gs(A.abs) * .36) * X.hit, 'power', X); let t = `${A.name} ${own ? 'unleashes' : 'calls on'} ${p.name} for ${n}.`; if (own) a.vcd = 4; else a.fcd = 5; ev[0].c = p.c; ev[0].say = p.name;
    if (X.burn) { b.burn = 2; b.burnD = Math.max(2, Math.round(n * X.burn)); t += ' It keeps burning.'; }
    const h = heal(n * (X.drain || 0) + a.max * (X.heal || 0)); if (h) t += ` ${h} health returns.`;
    if (X.ward) { a.ward = true; t += ' A ward rises.'; }
    if (X.sunder) { b.sunder = Math.min(1, b.sunder + X.sunder); t += ' Armour cracks.'; }
    if (X.weak) { b.weak = Math.min(.5, b.weak + X.weak); t += ` ${B.name} is weakened.`; }
    if (X.curse) { b.cd = b.cd.map(x => x + X.curse); b.fcd += X.curse; b.vcd += X.curse; t += ` ${B.name} loses their grip on their powers.`; }
    if (X.renew) { a.cd = a.cd.map(() => 0); t += ' Every power is ready.'; }
    if (X.might) { a.might = Math.min(.6, a.might + X.might); t += ` ${A.name} grows stronger.`; }
    if (X.stun && rnd() < X.stun && daze()) t += ` ${B.name} is stunned.`;
    if (X.again && rnd() < X.again) a.again = true;
    ev[0].text = t;
  } else {
    const i = +move, p = POWERS[A.pow[i]]; a.cd[i] = 3;
    if (rnd() < clamp((40 - A.mas) / 110, 0, .32)) ev.push({ type: 'fizzle', text: `${A.name} loses control of ${p.name}. It fizzles.` });
    else {
      const n = hurt((14 + (gs(p.g) * .5 + A.mas * .5) * .48) * W.power, 'power'); if (W.power > 1 && W.say) ev[0].say = W.say; let t = `${A.name} unleashes ${p.name} for ${n}.`; ev[0].c = p.c; const has = q => p.fx === q || p.fx === 'all';
      if (has('burn')) { b.burn = 2; b.burnD = Math.max(2, Math.round(n * .2)); t += ' It keeps burning.'; }
      if (has('drain')) { const h = heal(n * .4); if (h) t += ` ${h} health returns.`; }
      if (has('ward')) { a.ward = true; t += ' A ward rises.'; }
      if (has('stun') && rnd() < .2 + A.mas / 300 && daze()) { t += ` ${B.name} is stunned.`; }
      ev[0].text = t;
    }
  }
  if (b.hp <= 0 && rise(b)) ev[0].text += ` ${B.name} rises again with ${b.hp} health.`;
  return ev;
}
const rise = f => { if (!f.life) return false; f.hp = Math.max(1, Math.round(f.max * f.life)); f.life = 0; f.burn = 0; f.echo = 0; return true; };
// Called as a fighter's turn begins; false means the turn is lost
function upkeep(f) {
  const ev = []; if (f.echo) { const n = f.echo; f.echo = 0; f.hp = Math.max(0, f.hp - n); ev.push({ type: 'burn', n, text: `The blow echoes, and ${f.c.name} takes ${n}.${f.hp <= 0 && rise(f) ? ` ${f.c.name} rises again with ${f.hp} health.` : ''}` }); }
  if (f.hp > 0 && f.burn > 0) { f.burn--; f.hp = Math.max(0, f.hp - f.burnD); ev.push({ type: 'burn', n: f.burnD, text: `${f.c.name} burns for ${f.burnD}.${f.hp <= 0 && rise(f) ? ` ${f.c.name} rises again with ${f.hp} health.` : ''}` }); }
  const R = f.W.regen, h = R && f.hp > 0 ? Math.min(f.max - f.hp, Math.round(f.max * R * Math.max(0, 1 - weary(f) * .12))) : 0; if (h) { f.hp += h; ev.push({ type: 'regen', n: h, text: `${f.W.heals} heals ${f.c.name} for ${h}.` }); }
  if (f.hp > 0 && f.stun) { f.stun = false; f.dazed = true; f.guard = false; ev.push({ type: 'stun', text: `${f.c.name} is stunned and loses the turn.` }); return { ev, go: false }; }
  f.dazed = false; return { ev, go: f.hp > 0 };
}
const extraTurn = (a, b, rnd = Math.random) => { if (a.again) { a.again = false; return true; } return rnd() < clamp((a.c.spd - b.c.spd) / 160, 0, .4); };
const foeMove = (a, b, rnd = Math.random) => { if (a.c.abs && !a.fcd && rnd() < .85) return 'abyss'; if (!a.vcd && ownOf(a.c) && rnd() < .85) return 'own'; const r = a.cd.findIndex(x => x === 0); if (r >= 0 && a.c.mas > 14 && rnd() < .75) return r; if (a.hp < a.max * .35 && !a.gcd && rnd() < .3) return 'guard'; return 'strike'; };

// ---------- auto fight ----------
const movesOf = f => ['strike', ...(f.gcd ? [] : ['guard']), ...f.cd.flatMap((x, i) => x ? [] : [i]), ...(f.c.abs && !f.fcd ? ['abyss'] : []), ...(!f.vcd && ownOf(f.c) ? ['own'] : [])];
// Plays a copy of the fight to its end from the moment `me` makes `move`: 1 for a win, 0 for a loss, plus a little for health left
function playOut(me, foe, move) {
  const f = [me, foe].map(x => ({ ...x, cd: [...x.cd] })); let t = 0, m = move;
  for (let n = 0; n < 150; n++) {
    const a = f[t], b = f[1 - t]; if (m !== null || upkeep(a).go) act(a, b, m ?? foeMove(a, b)); m = null;
    if (f[1].hp <= 0) return 1 + f[0].hp / f[0].max * .1; if (f[0].hp <= 0) return -f[1].hp / f[1].max * .1; if (!extraTurn(a, b)) t = 1 - t;
  }
  return .5;
}
// The move that wins most often when every choice is tried out `tries` times
function bestMove(me, foe, tries = 120) {
  let best = 'strike', top = -Infinity; for (const m of movesOf(me)) { let s = 0; for (let i = 0; i < tries; i++) s += playOut(me, foe, m); if (s > top) { top = s; best = m; } } return best;
}

const NAMES = [['Ka', 'Ael', 'Vor', 'Thal', 'Ser', 'Bryn', 'Mor', 'Zeph', 'Ori', 'Gar', 'Lys', 'Eza', 'Dra', 'Isk', 'Cael', 'Nim'], ['a', 'i', 'o', 'e', 'ar', 'en', 'u', 'ith'], ['dor', 'riel', 'gash', 'mir', 'thas', 'nox', 'wyn', 'rak', 'los', 'vane', 'zul', 'bel']];
const newName = (rnd = Math.random) => NAMES.map(l => l[Math.floor(rnd() * l.length)]).join('');
// The rival you meet when nobody has been crowned yet
const GATEKEEPER = { id: 'gate', name: 'Ostiar the Gatekeeper', race: 'human', seed: 7, str: 28, spd: 24, dur: 30, skl: 34, mas: 26, wpn: 4, pow: [3], wins: 0, losses: 0 };
// Saved data is never trusted: returns a well-formed champion or null
function cleanChampion(c) {
  if (!c || typeof c !== 'object' || !raceOf(c.race) || !WEAPONS[c.wpn] || !Array.isArray(c.pow) || !c.pow.length || !c.pow.every(i => POWERS[i])) return null;
  const o = { id: String(c.id), name: String(c.name || 'Nameless').slice(0, 24), race: c.race, seed: c.seed >>> 0, at: +c.at || 0, wpn: +c.wpn, pow: c.pow.slice(0, 2).map(Number), wins: Math.max(0, c.wins | 0), losses: Math.max(0, c.losses | 0), cups: Math.max(0, c.cups | 0) };
  for (const k of ['str', 'spd', 'dur', 'skl', 'mas']) o[k] = clamp(Math.round(+c[k]) || 5, 5, MAX);
  if (Number.isInteger(c.var) && VARIANTS[c.race]?.[c.var]) o.var = c.var; if (Number.isInteger(c.trt) && TRAITS[c.race].list[c.trt]) o.trt = c.trt; // champions from before variants keep their plain race
  if (Number.isInteger(c.enc) && ENCHANTS[c.enc]) o.enc = c.enc; if (twin(o) && c.enc2 > 0 && ENCHANTS[c.enc2]) o.enc2 = c.enc2; // champions from before enchantments: see enchantOld
  o.abs = Number.isInteger(c.abs) && ABYSS[c.abs] && FORCES[c.frc] ? c.abs : 0; if (o.abs) o.frc = +c.frc; // champions from before the abyss simply have none
  if (c.synced) o.synced = true; return /^[\w-]{1,40}$/.test(o.id) ? o : null;
}
// Champions made before the enchanting wheel get their spin of it now, at the same odds as anyone of their race, gifts and weapon.
// The spin is fixed by the champion's id, so reloading can't change it and every device agrees. Returns true if anything was spun.
function enchantOld(c) {
  let did = false;
  for (const k of ['enc', ...(twin(c) ? ['enc2'] : [])]) if (!ENCHANTS[c[k]]) {
    let h = 2166136261; for (const x of c.id + k) h = Math.imul(h ^ x.charCodeAt(0), 16777619); h = Math.imul(h ^ h >>> 15, 0x85ebca6b); h = Math.imul(h ^ h >>> 13, 0xc2b2ae35); h = (h ^ h >>> 16) >>> 0;
    const s = slices(k, raceFor(c)); c[k] = s[pick(s, h / 2 ** 32)].val; did = true;
  }
  return did;
}
// ---------- tournaments ----------
// Spins every wheel at once: used for the challengers who fill a bracket
function rollChampion(id, race) {
  const c = { id, name: newName(), seed: Math.random() * 2 ** 31 | 0, at: 0, pow: [] };
  for (let i = 0, k; (k = steps(raceOf(c.race), c)[i]); i++) { if (k === 'race' && race) { c.race = race; continue; } const s = slices(k, raceFor(c), c.pow), x = s[pick(s)]; if (k === 'pow') c.pow.push(x.val); else c[k] = STATS[k] ? gradeToValue(x.g) : x.val; }
  return cleanChampion(c);
}
const CUP_SIZES = [4, 8, 16, 32];
// Bracket places for seeds 0 to n-1, so the strongest two can only meet in the final
const seedOrder = n => { let o = [0]; while (o.length < n) { const m = o.length * 2; o = o.flatMap(s => [s, m - 1 - s]); } return o; };
// w holds the winners (places in the draw) in the order the matches were played. Returns every round, each a list of places, undefined while undecided.
function cupRounds(size, w) { const r = [[...Array(size).keys()]]; for (let n = size / 2, at = 0; n >= 1; at += n, n /= 2) r.push(Array.from({ length: n }, (_, i) => w[at + i])); return r; }
// The m-th match: {round, i, a, b}, or null when the tournament is over
function cupMatch(size, w, m = w.length) { const r = cupRounds(size, w); for (let k = 0; k < r.length - 1; k++) { const n = r[k].length / 2; if (m < n) return { round: k, i: m, of: n, a: r[k][m * 2], b: r[k][m * 2 + 1] }; m -= n; } return null; }
function cleanCup(o) {
  if (!o || !CUP_SIZES.includes(o.size) || !Array.isArray(o.t) || !Array.isArray(o.w) || o.t.length !== o.size || o.w.length > o.size - 1) return null;
  const t = o.t.map(cleanChampion); if (!t.every(Boolean)) return null;
  for (let m = 0; m < o.w.length; m++) { const x = cupMatch(o.size, o.w, m); if (o.w[m] !== x.a && o.w[m] !== x.b) return null; }
  return { size: o.size, t, w: [...o.w] };
}
// Plays the rest of a fight at once, both sides choosing their best moves. Returns the winning side.
function settleFight(f, t = f[0].c.spd >= f[1].c.spd ? 0 : 1) {
  for (let n = 0; n < 400; n++) { const a = f[t], b = f[1 - t]; if (upkeep(a).go) act(a, b, bestMove(a, b, 40)); if (a.hp <= 0) return 1 - t; if (b.hp <= 0) return t; if (!extraTurn(a, b)) t = 1 - t; }
  return f[0].hp / f[0].max >= f[1].hp / f[1].max ? 0 : 1;
}
if (typeof module !== 'undefined') module.exports = { enchantOld, ENCHANTS, GIFTS, giftOf, ownOf, rollChampion, CUP_SIZES, seedOrder, cupRounds, cupMatch, cleanCup, settleFight, TIERS, RACES, STATS, WEAPONS, POWERS, ABYSS, FORCES, slices, pick, steps, raceOf, raceFor, VARIANTS, TRAITS, gradeToValue, gradeOf, powerLevel, fighter, act, upkeep, extraTurn, foeMove, movesOf, bestMove, cleanChampion, GATEKEEPER, newName };
