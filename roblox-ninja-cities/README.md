# Ninja Cities (Roblox)

Eight players, eight ninja cities in a ring. Merge ninjas, march them down your road, take the
two bases on the way and hold the Main City in the middle.

## Play it

1. Open `NinjaCities.rbxlx` in Roblox Studio and press **Play**. The map is built when the game
   starts, so the editor looks empty until then.
2. To try it with several players, use the **Test** tab and start a local server with 2 or more.
3. To put it online, use **File > Publish to Roblox**, then check that the maximum server size is 8.
   Saving only works once the game is published.

## Rules

- Ninjas appear in your city. Merge two of the same level (tap both, or drag) to get one a level higher.
- On the War Map, choose how many to send, then tap a base. They fight everything in their way.
  "Field" moves the ninjas that are already out.
- To take a base, beat its ninjas and towers, then hold it for 5 seconds.
- Money multiplier: x1, plus 0.5 for each base and 2 for the Main City.
- Roads to other players' bases run through the Main City. Home cities can't be captured.
- **Base Defenses**, in the Upgrades panel, lets you spend gold to fortify any base you own, the Main City included:
  walls, extra archer towers, spike traps and a fire cannon, three steps of each. Strengthen raises the whole base
  to about the level of your best ninja. Prices follow the base's level. You can't build during an attack, and
  everything is destroyed if you lose the base. Bonus Cities can't be fortified.
- New players' two bases are shielded from others for 3 minutes.
- Every 10 minutes, four Bonus Cities appear on the ring road for 2.5 minutes. Whoever holds one
  longest wins its prize: gold (the coin) or three ninjas (+3), scaled to the winner's own level.
  They don't count towards the money multiplier.
- You earn 1 Shadow Shard for each minute you play. Every home city has a Black Market stall. A hooded
  dealer appears there with the Bonus Cities and leaves when they do. Walk up to your own stall to trade: they sell boosts (double money, double spawning, War Drums) and special fighters two or three levels below your best ninja.
  Fighters keep their powers when merged with an ordinary ninja. Merge All only merges two fighters of the same kind.
- **Daily Rewards**: a board in every city, and the **Daily** button, show twelve rewards, one for each 15 minutes of
  your first three hours of play each day. Each hour brings gold, Shadow Shards, more gold and then a fighter: a Ronin,
  an Oni and, at three hours, a Shadow Master one level below your best ninja, with double damage and health. Each reward is worth more than the last. Gold and fighters grow with your level.
  Rewards arrive by themselves, play time adds up over several visits, and the board starts over at midnight UTC.
  Change them in `Config.Daily`.
- **7-Day Bonus**, the second tab of Daily: the first visit of each day gives a prize, and they grow from day to day.
  Day 7 is gold, 100 Shadow Shards and a Shadow Master of the same level as your best ninja, all at once, and is worth
  more than the other six days together. Then the week starts again. Missing one day is forgiven; missing two in a row
  starts over. Change it in `Config.Streak`.
- The **Home** button at the top takes you back to your own city from anywhere, once every 15 seconds.
- Ninjas have 40 levels, each with its own look: armour, weapons and auras build up from a wooden stick to
  a dragon. They are drawn in full detail close to the camera and more simply far away.
- Every five levels ninjas learn a new way to fight, with its own moves, effects and sound: stick, twin slash, lunge,
  shadow spin, fire slam, golden cleave, ice storm, and lightning with a dragon at level 40.
- **Low Detail** hides small decorations, textures, shadows and grass blades to run faster. Phones start with
  it on, and anyone can switch it with the button.
- Each city has its own flag and emblem, raised over every base it captures. The
  player with the strongest single ninja has a gold crown on theirs.
- The **Ranks** button at the top opens two leaderboards, both ranked by each player's strongest single ninja.
  **This Server** shows everyone playing here, live. **All Players** shows the top 50 from every server, by the
  strongest ninja each has ever had, and updates every minute. It works once the game is published, like saving.
- Leaving gives up your bases. Gold, Shadow Shards, upgrades, boosts and your 20 best ninjas are saved.

## Pace

Reaching level 40 takes about 15 to 20 hours of play, or two to three weeks at an hour a day. Level 10 comes in a few
minutes, level 20 in about half an hour and level 30 in about three and a half hours. `tests/pace.luau` plays it
through for several kinds of player. To make the whole game faster or slower, change `growth` of Starting Level in
`Config.Upgrades`, then run it again.

## Xbox and PlayStation

Everything can be done with a controller, on a console or plugged into a computer or phone. The screen shows Roblox's
pictures of the buttons, which match the controller being used, and switches by itself when a player changes to a
mouse or touch.

| Xbox | PlayStation | While playing | In a menu |
| --- | --- | --- | --- |
| Left stick | Left stick | Walk | Move around |
| A | Cross | Jump | Choose |
| B | Circle | Let go of the ninja you picked | Back |
| X | Square | Trade with the dealer, look at the Daily board | |
| Y | Triangle | Merge All | |
| RT | R2 | Pick up the nearest ninja, then merge it with the nearest match | |
| LB | L1 | Upgrades, Base Defenses and sound switches | Previous tab, base or number of ninjas |
| RB | R1 | War Map | Next tab, base or number of ninjas |
| D-pad | D-pad | Up Ranks, left Daily, right Store, down Home | Move around |
| Right stick | Right stick | Look | Scroll the ranks |

On a TV everything is larger and stays clear of the edges. The chat window is hidden on consoles, as Roblox asks.
The controls are in `src/client/Pad.luau`.

Before release:

1. Fill in the [content rating questionnaire](https://create.roblox.com/docs/en-us/production/promotion/content-ratings).
   Roblox requires it for console games.
2. Make sure Console is among the devices the game can be played on, in its settings.
3. In Studio, play with the [Controller Emulator](https://create.roblox.com/docs/en-us/studio/controller-emulator) set to
   Xbox and then PS5, together with the Device Simulator set to a TV. Then try it on a real console if you can.

## Robux store

The **Store** button sells three passes that are kept for good (Double Gold, Swift Spawning, Auto Merge) and four
packs that can be bought again (two sizes of gold, and 15 or 60 Shadow Shards).
Gold packs grow with the level of the buyer's best ninja. Nothing is random. To put them on sale:

1. Publish the game, then open it on the [Creator Dashboard](https://create.roblox.com/dashboard/creations).
2. Make each item there: the passes under **Passes**, the packs under **Developer Products**. Use the prices below.
3. Paste each ID into `Config.Store` in `src/shared/Config.luau` (in Studio: ReplicatedStorage > Shared > Config)
   as `storeId`, then publish again.

| Item | Robux | Time it saved in a simulated game |
| --- | --- | --- |
| Double Gold | 499 | about 15% of the time to reach level 40 |
| Swift Spawning | 399 | about 14% of the time to reach level 40 |
| Auto Merge | 99 | none for a player who merges often |
| Gold Pouch | 49 | 2 to 9 minutes |
| Gold Chest | 249 | 7 minutes early on, about an hour at level 30 |
| Shard Pouch | 35 | a few minutes |
| Shard Chest | 125 | up to about 12 minutes, if spent on Double Money |

Items with no ID are hidden from players; in Studio they show with a grey border. Purchases made while testing in
Studio are free. A purchase is confirmed to Roblox only after it is saved, and is never given twice.

## Sound

Music and effects come from Roblox's free library and need no setup. They are listed in
`Config.Sounds`; swap any of them for another ID from the Creator Store.

`sounds/` holds original music and effects made for this game (by `make_sounds.py`) as
alternatives. To use one, import the `.ogg` with Studio's **Asset Manager** and put its ID in
`Config.Sounds`.

## Change it

Prices, speeds, strengths and distances are all in `src/shared/Config.luau`.

| File | What it does |
| --- | --- |
| `src/server/Sim.luau` | The rules: merging, money, marching, fighting, capturing |
| `src/server/World.luau` | Builds the map |
| `src/server/Flags.luau` | The eight city flags and emblems |
| `src/server/Ranks.luau` | The leaderboard of all players |
| `src/server/Store.luau` | Robux purchases |
| `src/server/Main.server.luau` | Players, saving, and showing the rules in the world |
| `src/client/` | Ninja models, merging controls and the screen |

After editing, rebuild with `rojo build -o NinjaCities.rbxlx`, or use `rojo serve` for live syncing.
Test the rules with `lune run tests/sim.luau`, `lune run tests/match.luau` and `lune run tests/pace.luau`.
