> Historical prototype notes. See [current controls, dependencies and test results](../Documentation/RangeUpdate.md) for the firing line update.

# Starfall art and sound register

## In the playable place

- Characters/Spirit builds six original figures with Roblox parts. The same factory supplies the roster portraits, shared parade, NPCs and garden displays.
- NPCs/Keepers places the Curator and Artificer at the market. Weapons/Lens makes the Starcaster and its tier accents.
- Environment/Festival builds the plaza, training stands, market, gardens, street and skyline. Environment/Details adds flowers, pavilion trim and lighting adjustments. Studio's starter sky, lighting objects and spawn are reused. The baseplate is kept in ServerStorage.
- Animations/Parade moves each spirit using synchronized time. VFX/Burst draws the reward confetti. The overlay and scope use native GUI shapes, fonts and tweens.
- Sounds/Effects references [Laser Zap by DailySoundsFX](https://create.roblox.com/store/asset/115842676995967) and [Retro coin pickup by Greengem353](https://create.roblox.com/store/asset/93529351909119). Both were free Creator Store audio listings. Each was ready on the Studio client. Use is subject to Roblox asset permissions and applicable Creator Store terms. Audio is streamed by ID. No audio files are redistributed or claimed as public domain.

All project-specific geometry, motion and effects above were authored here. No external model scripts, reference assets, third-party character meshes, texture sheets or animation tracks were inserted. The local folders for unused categories are reserved for future work.

## Search record

Free Creator Store searches used during development. The first example is included to show what the search actually returned, even for weak matches. Search results do not establish provenance or grant permission to use third-party characters.

| Query | Example | Decision |
|---|---|---|
| laser zap | [Laser Zap - Daily Sounds](https://create.roblox.com/store/asset/115842676995967) by DailySoundsFX | Referenced as audio |
| coin pickup | [retro coin pickup sound effect powerup](https://create.roblox.com/store/asset/93529351909119) by Greengem353 | Referenced as audio |
| anime rig | Results included recognizable franchise characters. Excluded. | Search only |
| animal rig | [Rigged, Studded and Animated Animals](https://create.roblox.com/store/asset/93354762307995) by Busterandfang | Search only |
| merchant npc | [Desert Merchant Islands/BedWars NPC](https://create.roblox.com/store/asset/12807972734) by steve1v23 | Search only |
| monster | [Monster Noob](https://create.roblox.com/store/asset/15001916987) by Dummed_Gamer | Search only |
| crystal | [Crystal](https://create.roblox.com/store/asset/1059108490) by Cobleth | Search only |
| tile | [pink tiles](https://create.roblox.com/store/asset/5164241105) by Ayzria | Search only |
| walk animation | [[🚶] Best Walk Animation R6](https://create.roblox.com/store/asset/127964771902906) by wifonn3 | Search only |
| sparkles vfx | [Aura Animation VFX Sparkle Glow Effects Animate](https://create.roblox.com/store/asset/112906128666900) by XxAriaDriftxX26 | Search only |
| blaster | [scp blast door](https://create.roblox.com/store/asset/6731282114) by mati200950 | Search only |
| pine tree | [Realistic Pine Tree](https://create.roblox.com/store/asset/5392132809) by GabeQZ | Search only |
| market stall | [market stall](https://create.roblox.com/store/asset/15147571772) by Quantaily | Search only |
| city map | [City Map](https://create.roblox.com/store/asset/2701703521) by turbo game productions | Search only |

Additional options reviewed include Quaternius' [Ultimate Monsters](https://quaternius.com/packs/ultimatemonsters.html) and [Medieval Village MegaKit](https://quaternius.com/packs/medievalvillagemegakit.html). These list CC0 terms. The village kit offers a free subset. No pack was downloaded or needed. For later imports, retain the exact pack license, choose one source file per asset and use Studio's 3D Importer with authorized files.

## Downloader audit

A full public Git clone of [jmchan-2011/rblx_game_asset_downloader](https://github.com/jmchan-2011/rblx_game_asset_downloader/tree/34ef353) had one branch, no tags, and only README.md in the tree and reachable history. The README advertises game_asset_downloader.py, but it was absent. No install or execution took place. The [linked Electron app](https://github.com/clay-rip/robloxAssetDownloader/tree/7a87935) has a different asset-ID workflow, a Commons Clause condition in LICENSE and optional credential-dependent features. It was inspected as source only. Neither app was used for extraction. No cookies were used. There was no supplied authorized reference place file.
