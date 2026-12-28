# Starfall Range • firing line update

Open StarfallRange.rbxl in Studio and use F5. Walk forward across the gold stripe. The server anchors the character on the platform. A short weapon cut-in leads into the scope. There is no Aim button, F shortcut or assisted targeting.

| Control | Action |
|---|---|
| Mouse or arrows | Pan the camera under the fixed reticle |
| Left click | Fire through the center |
| Wheel / right click | Step zoom / toggle precision zoom |
| Left Shift | Steady aim for a limited time |
| Q | Leave the range and return to the lobby side |
| Enter or tap the reveal | Return to the scope |
| Touch | Drag to aim. Use Fire, Zoom and Exit on a landscape device |
| Controller | Right stick, R2, L2, L3, B and A for aim, fire, zoom, steady, exit and continue |

Use Speed to cycle aim sensitivity. Train adds 20 studs up to 236. Prism costs 60 and Nova costs 250. Every capture adds a gem. Inventory manages the best earners or manual placement. Index shows discoveries and attempt counts. Upgrades levels individual spirits and unlocks the last two stands for 3 and 6 gems. Six are available immediately. Copies and the largest size retained increase income. Rarity labels are assigned by species. Rarer targets have longer cooldowns. There is no paid roll.

[Spawn](Captures/Arrival.jpg) · [Deck](Captures/RangeDeck.jpg) · [Scope](Captures/Lens.jpg) · [Prize](Captures/Prize.jpg) · [Garden](Captures/GardenV2.jpg) · [Upgrades](Captures/Stands.jpg) · [Phone](Captures/MobileTest.jpg) · [Mobile lens](Captures/MobileLens.jpg)

## Footage reviewed

The supplied folder's Recording 2026-12-29 003334.mp4 was zero bytes. The local Windows Screen Recordings file ending 003330.mp4 contained 101 seconds of the matching reference experience. Key scenes were dummy practice at 0:09, gear browsing at 0:27–0:36, selling at 0:54, the yellow line and weapon cut-in at 0:59–1:04, the distance boundary at 1:07–1:12, a side-on shot and rotating effects at 1:14–1:21, and the reveal and garden at 1:30–1:40. Only visual frames were reviewed. This version combines those cues with the requested circular scope and a shorter reveal.

## Explorer additions

The [original hierarchy](Development.md) still applies with the following additions. Run Deck then Districts after the three original edit-time builders if regenerating scenery on a copy. StarterGui is set to LandscapeSensor. The Rojo project covers gameplay code and events only. Save Studio edits independently.

- Workspace.Starfall.FiringLine and Districts contain the threshold, chevrons, beacons, sign, six street accents, elevated walks, paths and stands.
- ReplicatedStorage.Starfall.Scope handles input and camera state. Rules computes synchronized tracks and front-to-back approximate hit volumes. Parade draws 16 actors from eight spirit designs.
- ServerScriptService.Starfall.Platform checks the zone and controls entry, anchoring and release. Range gates firing by eligibility, bounded shot time, direction, gear and range. The server rebuilds each capture independently.
- ServerScriptService.Starfall.Profiles opens a session via the server-only ProfileStore module. Progress holds the schema, wallet, gear tier, counters, levels, size records, slots, settings and expansion. Inventory counts double as discovery records. The highest tier is equipped automatically.
- Vendor/ProfileStore.luau is based on the Wally copy of lm-loleris/profilestore 1.0.3 under Apache 2.0. The Studio live write probe is disabled, and two empty-string guards use direct comparison. See Vendor/ProfileStore.LICENSE. Studio uses Mock and resets between Play sessions. The live path uses Starfall_v1 with user keys, reconciliation, session locking, session end handling and library autosave/shutdown. No production data or access settings were changed.
- The reload cue is [Pistol Reload (Tactical) by SuperNoobProGamer](https://create.roblox.com/store/asset/138248399002834) from the free Creator Store results, streamed by ID under Roblox asset permissions. The two earlier effects remain. No reference footage or game assets are embedded.

## Verification and limitations

12 server module tests passed. Rojo build, StyLua check at 108 columns, Selene and Luau LSP analysis completed without source diagnostics. LSP reported file watching unavailable for the CLI run. Compared all 17 saved script bodies against local sources. Studio Play covered line entry, character restraint, zoom, centered misses and catches, exit, re-entry, scoped respawn, upgrade spending, roster income, sensitivity and mute UI. The iPhone 17 Pro simulator showed the landscape layout and accepted Zoom, Fire and Exit at the correct safe-area offsets. A mock session saved and reopened a value of 23 in one Studio server.

The demonstration uses keyboard fine aim and timed mouse clicks. Native cursor locking and hiding were observed. Synthetic absolute cursor moves yielded zero relative motion, so physical mouse tracking and feel remain unverified. Physical touch dragging, controller input, simultaneous clients, production persistence, latency and sustained frame rate need further testing. Touch-capable devices use the touch layout. The cinematic uses an IK pose on R15, recoil, muzzle flash, hit trail, a reload cue and a rotating portrait. Full bespoke weapon animation, shell ejection, a sell shop, separate streamed worlds and avatar thumbnails remain outside this build. Existing four plots and three gear gates are retained. Fusion and Blink are available locally but not used by the running game.
