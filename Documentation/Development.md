> Historical prototype notes. See [current controls, dependencies and test results](RangeUpdate.md) for the firing line update.

# Starfall Range

Open **StarfallRange.rbxl** with Roblox Studio and press **F5** for Play. Use Play instead of Run so Studio creates a player, the HUD and client targets. Stop the test before editing. The file is local and unpublished. No plugin, cloud service, downloader or login cookie is part of the build.

![Plaza](Captures/Plaza.jpg)

## Play

1. Press **F** or select **Aim**. Click a moving spirit inside the lens, or press **R** / **Fire** to assist aim. Zoom cycles through three fields of view. The pink stripe marks the range limit.
2. Tap the capture card to continue, or press **Q** to return to the plaza. Captures earn coins, and equipped spirits generate coins every second. Extra copies improve that spirit's income.
3. Open **Roster** to remove or place a spirit. Manual changes pause automatic placement. **Auto • equip best** resumes it and selects the three highest earners. Turn around at spawn to see the gardens.
4. Select **Train** or approach a bullseye and press **E**. Each successful repetition adds 20 studs, up to 236. The Gear and Roster stalls also support proximity interactions.
5. Spend 60 coins on Prism to catch Canal spirits, then 250 on Nova for Summit. Both range and tier must qualify. The **SFX** toggle mutes the local effects.

[Map](Captures/Overview.jpg) · [Scope](Captures/Scope.jpg) · [Capture](Captures/Catch.jpg) · [Roster](Captures/Roster.jpg) · [Garden](Captures/Garden.jpg)

## Saved Explorer hierarchy and source map

The following lists the game-specific objects and the relevant starter instances. Repeated part groups are collapsed.

```text
Workspace
  Camera, Terrain, SpawnLocation
  Starfall
    Meadow
    LaunchDeck       two practice prompts, GearPrompt, RosterPrompt
    Gardens          Lot1 to Lot4, three stands each
    Arcade0, Arcade2, Arcade4, Arcade6, Arcade8, Arcade10
    Skyline
    Keepers          Artificer, Curator, Starcaster
    Details
Lighting
  Sky, SunRays, Atmosphere, Bloom, DepthOfField
ReplicatedStorage
  Starfall
    Action, State, Menu       RemoteEvents
    Rules, Spirit, Lens, Interface, Effects, Parade, Burst    ModuleScripts
ServerScriptService
  Starfall
    Range                     Script
    Progress                  ModuleScript
  UnitTestRunner              Script, disabled
ServerStorage
  Baseplate
  UnitTest
    RunUnitTest               ModuleScript
    Cases
      Progress_Test           ModuleScript
StarterPlayer
  StarterPlayerScripts
    Player                    LocalScript
```

During Play the client creates Workspace.Parade, RangeLimit, PlayerGui.StarfallHUD, LensMask and input bindings. The server creates occupied display folders in Gardens and equips Starcaster on each avatar.

| File | Responsibility |
|---|---|
| Game/Modules/Rules.luau | Six definitions, costs, motion, shot math and income |
| Game/Systems/Progress.luau | Independent session profiles, economy, slot choices and training |
| Game/Scripts/Range.server.luau | Joins, garden assignment, replicated cooldowns, rate limits, range and gear gates, earnings |
| Game/Scripts/Player.client.luau | Snapshot handling, HUD input, scope, camera and feedback |
| Game/UI/Interface.luau | Scaled HUD, equipment, roster, mask and reward card |
| Assets/Characters/Spirit.luau | Reusable figures, palettes supplied by Rules |
| Assets/Weapons/Lens.luau | Starcaster assembly |
| Assets/Animations/Parade.luau | Client rendering from server time |
| Assets/Sounds/Effects.luau | AudioPlayer and output wiring |
| Assets/VFX/Burst.luau | Confetti tweens |
| Game/Tests/Progress_Test.luau | Eight module checks |
| Game/Tests/RunUnitTest.luau and UnitTestRunner.server.luau | Roblox Studio unit-test skill harness and disabled manual entry point |

## Continue development

The saved place contains the scripts. The source folders are a snapshot with no automatic sync. Edit the matching Explorer script and keep the file alongside it current, or paste edited file contents into that script in Edit mode. Save the place locally with Ctrl+S. Use **Rules** to tune prices, earnings or tracks. The server validates purchases and recomputes shots from a unit ray and the fixed lens origin. It never takes cash, rewards or hit IDs from a client. All requests are asynchronous.

The scenery is editable directly in Workspace. The three additional Luau files are edit-time builders, excluded from runtime. To regenerate on a spare copy of this place, run the full contents in Studio's Command Bar in Edit mode in this order.

1. Assets/Environment/Festival.luau rebuilds Workspace.Starfall. It replaces any manual edits inside that folder.
2. Assets/Environment/Details.luau adds the finishing pass.
3. Assets/NPCs/Keepers.luau adds the merchants using the installed modules.

Keep the local starter backup separate. The user-supplied images remain in screenshots and are ignored by Git. New captures are tracked under Documentation/Captures.

## Test record

Two single-client Studio Play sessions were run. The second included the final target selection fix and updated UI. The Output log had no script errors in the tested paths.

- Spawn and respawn were observed near (0, 6.35, 32). A forced respawn from the reward state retained Nova, 236 range, a 57 coins/s rate and the equipped weapon. Scope exited and the camera returned to 70 degrees.
- Tested Aim, direct mouse aim, assisted Fire, keyboard F/R/Q, zoom, capture dismissal and home navigation. Twelve targets dropped to eleven on capture and returned. An initial overlapping-target problem led to the final closest-screen-center rule. Moving targets can still be missed.
- A shot at 88 studs was rejected at 76. After training, Scout was blocked by the gear requirement. With Prism, Reef was captured. A three-spirit garden paid 18 coins/s. With Nova, 236 range and maximum zoom, Sol was captured and the rate rose to 57.
- Tested insufficient funds, both purchases, duplicate income, manual removal and auto-equip. Walk-up training and Gear prompts were activated with E after placing the test avatar nearby. The Roster menu was tested via HUD. Both audio players reported ready. Loudness and mute behavior were not independently verified.
- Eight of eight server module checks passed, including 120 exact-center ray samples, cooldown expiry, invalid rays, profile isolation, repeat income, slot selection, training cap and purchase boundaries. To repeat, run `require(game.ServerStorage.UnitTest.RunUnitTest)()` in the server Command Bar during Play. The manual runner stays disabled.
- Verified all 13 script sources against the saved binary. Six screenshots came from Studio viewport captures. Overview is an Edit view. Garden uses a positioned camera during Play.

## Boundaries

Progress lasts for the current server visit. There is no persistent account save. Four gardens are visible. Additional players can earn income while waiting for a display to free up. Shared respawn state and plot ownership are implemented but simultaneous clients, high latency and device layouts have not been tested. The range is designed for landscape. A release would need those checks and audio permission verification in its published universe.

[Asset credits and alternatives](../Assets/README.md) · [Reference research](Research.md) · [Image inventory](Inventory.csv)
