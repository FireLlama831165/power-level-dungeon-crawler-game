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
- New players' two bases are shielded from others for 3 minutes.
- Leaving gives up your bases. Coins, upgrades and your 20 best ninjas are saved.

## Change it

Prices, speeds, strengths and distances are all in `src/shared/Config.luau`.

| File | What it does |
| --- | --- |
| `src/server/Sim.luau` | The rules: merging, money, marching, fighting, capturing |
| `src/server/World.luau` | Builds the map |
| `src/server/Main.server.luau` | Players, saving, and showing the rules in the world |
| `src/client/` | Ninja models, merging controls and the screen |

After editing, rebuild with `rojo build -o NinjaCities.rbxlx`, or use `rojo serve` for live syncing.
Test the rules with `lune run tests/sim.luau` and `lune run tests/match.luau`.
