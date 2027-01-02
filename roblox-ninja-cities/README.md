# Ninja Conquest (Roblox)

Eight players, eight ninja cities in a ring. Merge ninjas, march them down your road, take the
two bases on the way and hold the Main City in the middle.

## Play it

1. Open `NinjaConquest.rbxlx` in Roblox Studio and press **Play**. The map is built when the game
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
- Cliffs and mountains close off the field on every side, and nobody can leave it. Anyone who gets out through a glitch is
  put back in their own city within a second.
- Once an hour, five minutes before the hour, a **Blood Moon** rises for a whole night. The moon turns red, everything takes on a
  red tint, and that night's Bonus Cities turn from gold to red and are held by demons, two levels below the best ninja of the strongest player on the
  server. They pay Shadow Shards: 10, plus 1 for every 4 levels of your best
  ninja, for each city you held longest. Bonus Cities come at the same times on every server, so the two start together.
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
- **Rebirth** (in the Upgrades panel) starts you again with no ninjas, gold or upgrades, and you grow back faster for
  good: each one adds +50% gold and +10% spawning speed, with no limit. The first needs a level 22 ninja, each one after
  needs two levels more, and from the tenth on they need level 40. You keep Shadow Shards, boosts, bases, passes, daily
  rewards and your All Players rank. The crown and the This Server list follow the ninjas you have now. It takes two presses,
  and your road is shielded for three minutes while you rebuild. Change it with the `REBIRTH_` numbers in `Config.luau`.
- A badge by your name shows your rebirths: over your head, on both leaderboards and on your city's sign. It has twelve styles,
  richer each time up to 10, then at 15 and 25. The ten players in the world with the most also get a **World #1** to
  **World #10** plate: gold, silver and bronze for the first three, and crimson for the rest. If two have as many, the one who got there first leads. It updates every minute.
- The sky goes through sunrise, day, sunset and night, five minutes each, with lanterns lighting up as it gets dark. Everyone
  sees the same sky at the same time. Change `SKY_PHASE` in `Config.luau` to make it faster or slower.
- Trees are cherries in blossom, green trees, red maples, tall cedars and black pines trimmed into flat clouds. Low Detail draws
  simpler ones.
- Eight waterfalls, one between each pair of cities, come down from the mountains in four drops, drawn like an old Japanese
  woodblock print: flat bands of blue, curling waves and long clouds, with a red bridge over each pool. The rushing water gets
  louder as you walk up to one.
- Sixteen little koi ponds line the ring road, with bridges, stone lanterns and fish that swim.
- Leaving gives up your bases. Gold, Shadow Shards, upgrades, rebirths, boosts and your 20 best ninjas are saved.

## Pace

Reaching level 40 takes about 15 to 20 hours of play, or two to three weeks at an hour a day. Level 10 comes in a few
minutes, level 20 in about half an hour and level 30 in about three and a half hours. `tests/pace.luau` plays it
through for several kinds of player. To make the whole game faster or slower, change `growth` of Starting Level in
`Config.Upgrades`, then run it again.

Up to five rebirths on the way bring level 40 a little sooner, at about 15 to 16 hours. Ten take about 33 hours, and each one after that
gets a little shorter, from about 8 hours to about 4 by the fiftieth.

## Launch checklist

Checked against Roblox's published rules on 2 January 2027. Rules change, and this is not legal advice.

**What the game already does**

- Nothing bought with Robux, or with Shadow Shards, is random, so the
  [paid random item rules](https://create.roblox.com/docs/en-us/production/monetization/paid-random-items) (showing
  odds, blocking some countries) don't apply. Adding anything like a prize wheel or mystery box would change that.
- There is no blood, gambling, trading between players, outside links or text typed by players. Names come from Roblox.
- All music and effects are free for use on Roblox, from Roblox's own partners. Don't assume you may use them outside Roblox, such as in a
  trailer posted elsewhere; the originals in `sounds/` can be used for that.
- It saves only a player's progress, recent purchase numbers, best ninja and rebirths, under their Roblox ID.

**What you need to do**

1. Check your age on your Roblox account. Without more, a game is open to players aged 16 and over, and Trusted Friends.
2. To reach younger players, meet the rules for
   [Roblox Kids and Select](https://create.roblox.com/docs/en-us/production/publishing/kids-and-select): verify your
   account (government ID if you are 18 or over), turn on 2-Step Verification, pay the refundable fee or have had Plus or Premium for
   two months, fill in the whole content questionnaire, and get 100 plays from highly engaged players aged 16 and over within 60 days.
3. Fill in the [content questionnaire](https://create.roblox.com/docs/en-us/production/promotion/content-ratings)
   truthfully. The game has: frequent fantasy fighting between ninjas with swords, fire, ice and lightning; no blood
   or gore (beaten ninjas vanish in a puff of smoke); mildly spooky demon-masked fighters and a hooded dealer; no gambling;
   in-game purchases. Answer again after any update that changes this.
4. Set up [deletion of player data](https://create.roblox.com/docs/en-us/cloud-services/data-stores/right-to-be-forgotten).
   Privacy laws require it when a player asks. On the Creator Dashboard, open the game, then **Configurations > Data
   stores manager > RTBF Deletion > Create Template**, and add these three exactly:

   | Type | Data store | Key pattern | Scope |
   | --- | --- | --- | --- |
   | Standard Key | `NinjaCities_v1` | `player_{UserId}` | `global` |
   | Ordered Key | `NinjaCities_Power_v1` | `player_{UserId}` | `global` |
   | Ordered Key | `NinjaCities_Rebirths_v1` | `player_{UserId}` | `global` |

   (These keep the game's earlier name on purpose: changing them would leave every saved game behind.)
   Roblox also messages you each time. Read those messages and check that the data is gone.
5. Give the game a name, description, genre, icon and thumbnail. They must show what the game is really like.
   `icon.png` (512 x 512) and `thumbnail.png` (1920 x 1080) are ready to use. In the Creator Dashboard, open your game, then
   **Configurations > Places**, choose the start place, and upload them under **Icon** and **Thumbnails**.
   More thumbnails are in `pictures/`, numbered in order.
   For example: "Conquer every road to the throne! Merge ninjas into stronger fighters, capture enemy bases and battle up to
   seven other players to become King of the Main City."
6. Set the maximum server size to 8, and make the Robux items (see below).
7. Play the published game yourself with a second account: leave and come back to check that it saved, buy the cheapest item,
   and listen to the sounds. None of this can be tested outside Roblox.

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

1. Fill in the [content rating questionnaire](https://create.roblox.com/docs/en-us/production/promotion/content-ratings). The game has
   fantasy fighting without blood, and demons and a red moon at the Blood Moon, so answer about those truthfully.
   Roblox requires it for console games.
2. Make sure Console is among the devices the game can be played on, in its settings.
3. In Studio, play with the [Controller Emulator](https://create.roblox.com/docs/en-us/studio/controller-emulator) set to
   Xbox and then PS5, together with the Device Simulator set to a TV. Then try it on a real console if you can.

## Robux store

The **Store** button sells three passes that are kept for good (Double Gold, Swift Spawning, Auto Merge) and four
packs that can be bought again (two sizes of gold, and 15 or 60 Shadow Shards).
Gold packs grow with the level of the buyer's best ninja. Nothing is random. All seven are set up on Roblox and their IDs are in the
game. If you ever move to a new game, make them again there:

1. Publish the game, then open it on the [Creator Dashboard](https://create.roblox.com/dashboard/creations).
2. Make each item there: the passes under **Passes**, the packs under **Developer Products**. Use the prices below.
   Each one has an icon in `pictures/`, such as `item-gold-chest.png`.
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
| `src/shared/Config.luau` | Every price, speed, strength, distance and sound |
| `src/server/Main.server.luau` | Runs the server: players, saving, and showing the rules in the world |
| `src/server/Sim.luau` | The rules: merging, money, marching, fighting, capturing |
| `src/server/World.luau` | Lays out the map: cities, bases, roads, towers and defenses |
| `src/server/Shapes.luau` | The colors and basic shapes everything on the map is made from |
| `src/server/Props.luau` | Pagodas, roofs, lanterns, crates, tents and other props |
| `src/server/Nature.luau` | Trees, flowers, ponds, waterfalls, cliffs and mountains |
| `src/server/Stall.luau` | The Black Market stall and its dealer |
| `src/server/Board.luau` | The Daily Rewards board in each city |
| `src/server/Flags.luau` | The eight city flags and emblems |
| `src/server/Saves.luau` | Loading and saving. Each player's save is held by one server at a time |
| `src/server/Ranks.luau` | The leaderboard of all players, and the world's top ten for rebirths |
| `src/server/Store.luau` | Robux purchases |
| `src/client/Main.client.luau` | Runs the player's side: merging, orders, the camera and updates from the server |
| `src/client/Hud.luau` | Everything on the screen |
| `src/client/Widgets.luau` | The buttons, text, icons and cards the screen is made from |
| `src/client/Pictures.luau` | The pictures on shop items and rewards |
| `src/client/NinjaModel.luau` | The ninja for each level, and the special fighters |
| `src/client/Strikes.luau` | Attack animations and effects |
| `src/client/Badge.luau` | Rebirth badges, the gold World plate and name tags |
| `src/client/Pad.luau` | Xbox and PlayStation controllers |
| `src/client/Audio.luau` | Music and sound effects |
| `src/client/Detail.luau` | Low Detail mode, and the swaying grass |
| `src/client/Sky.luau` | The day and night cycle, and the Blood Moon |
| `src/client/Koi.luau` | Makes the koi swim |
| `src/client/Falls.luau` | Makes the waterfalls flow and roar |

After editing, rebuild with `rojo build -o NinjaConquest.rbxlx`, or use `rojo serve` for live syncing.
Test the rules with `lune run tests/sim.luau`, `lune run tests/match.luau` and `lune run tests/pace.luau`, and saving
with `lune run tests/saves.luau`.
