# Starfall Range • Nine biomes

Open [StarfallNineBiomes.rbxl](../StarfallNineBiomes.rbxl) in Studio and press F5. Walk over the gold line to aim. Each character makes one left-to-right pass. The nearest visible character under your reticle takes the shot. Wait for a gap before aiming at a distant lane.

![The finished range](BiomeViews/DeckAfter.jpg)

## Progression

The starter weapon reaches 76 studs. Each hit at the garden training dummy adds 20 studs. After 22 hits the range reaches 516 studs. Gear increases the coin reward. Each district has two original placeholder characters.

| District | First reachable range | Crossings in studs | Cast |
|---|---:|---|---|
| Azure Mesa | 76 | 34, 46, 58, 70 | Mira, Kira |
| Midnight Junction | 96 | 83, 96, 109, 122 | Yuna, Rei |
| Frostline Keep | 136 | 135, 148, 161, 174 | Iona, Eira |
| Emberleaf Village | 196 | 187, 201, 215, 229 | Nami, Aki |
| Overpass City | 256 | 243, 257, 271, 285 | Sora, Tali |
| Rampart Borough | 316 | 299, 313, 327, 341 | Bria, Vela |
| Crimson Ward | 356 | 355, 369, 383, 397 | Rin, Kaede |
| Solar Bazaar | 416 | 411, 425, 439, 453 | Noor, Leila |
| Duskspire Castle | 476 | 467, 481, 495, 509 | Selene, Nyx |

## First four districts

The left column shows the four-district checkpoint. The right column uses the same camera locations in the extended place. The mountain pass now follows the castle. Reduced bloom and saturation keep the floor patterns and silhouettes readable.

| Four-district checkpoint | Nine-district build | Changes |
|---|---|---|
| ![Deck before](BiomeViews/DeckBefore.jpg) | ![Deck after](BiomeViews/DeckAfter.jpg) | The castle marks the end of the longer valley. |
| ![Mesa before](BiomeViews/AzureBefore.jpg) | ![Mesa after](BiomeViews/AzureAfter.jpg) | Separated the observatories, turned their openings toward the deck and narrowed the cascade at ground level. |
| ![Junction before](BiomeViews/JunctionBefore.jpg) | ![Junction after](BiomeViews/JunctionAfter.jpg) | Moved the train and cylindrical sign apart and staggered the eastern towers. |
| ![Keep before](BiomeViews/FrostBefore.jpg) | ![Keep after](BiomeViews/FrostAfter.jpg) | Separated overlapping roofs, offset the firs and added cobalt pennants. |
| ![Village before](BiomeViews/EmberBefore.jpg) | ![Village after](BiomeViews/EmberAfter.jpg) | Turned hillside homes, shifted the council hall and recessed the shop counters for clear shots. |

## Five new districts

The second reference set informed the architecture, skyline rhythm and color contrasts. These districts first appear in the extended build.

| District | Studio view |
|---|---|
| Overpass City has pale concrete apartments, amber road trim and an elevated expressway. | ![Overpass City](BiomeViews/Overpass.jpg) |
| Rampart Borough uses dark timber, red roofs and a clock tower above the wall. | ![Rampart Borough](BiomeViews/Rampart.jpg) |
| Crimson Ward pairs a charcoal road with red lamps, lit storefronts and a rooftop relay. | ![Crimson Ward](BiomeViews/Crimson.jpg) |
| Solar Bazaar has sandstone terraces, striped awnings, turquoise tile bands and golden domes. | ![Solar Bazaar](BiomeViews/Solar.jpg) |
| Duskspire Castle finishes the range with slate spires, rose windows and a sunset mountain pass. | ![Duskspire Castle](BiomeViews/Castle.jpg) |

## Studio checks

- All 25 unit tests passed, including profile migration, contested captures, timing, roster rotation, zoom and range. The server garden simulation moved 32 of 32 fixtures and four training stations passed their simultaneous fixture test.
- Two consecutive builds each produced 8,293 descendants under Biomes with the same archive count. [BiomeSightlines](../Game/Tests/BiomeSightlines.luau) verified 36 gate pairs and 216 clear segments at three heights near the two ends of every lane. This checks scenery independently of moving character occlusion.
- Desktop testing covered walking over the line, firing, Q, automatic display, income and training to 516 on starter gear. A scripted aim ray sent through the normal Fire event captured Selene on lane 36. The 5× view was checked separately.
- In the landscape iPhone 17 Pro simulator, touch controls fired, dismissed the reveal, zoomed and exited. Mira earned 3 coins per second and the last row of the index loaded. Device settings were restored.
- One short 120-frame desktop scope sample averaged 16.6 ms versus 16.7 ms in the original. This is a local snapshot. Physical phones, controllers, concurrent human clients and production persistence remain unverified.

| Original scope | New scope |
|---|---|
| ![Original](BiomeViews/OldRange.jpg) | ![New](BiomeViews/Desktop.jpg) |
| ![Castle zoom](BiomeViews/CastleScope.jpg) | ![Castle capture](BiomeViews/FinalCatch.jpg) |
| ![Phone](BiomeViews/Phone.jpg) | ![Reward](BiomeViews/PhoneReward.jpg) |
| ![Exit](BiomeViews/PhoneExit.jpg) | ![Index](BiomeViews/Index.jpg) |

## Editing

[Biomes](../Game/Modules/Biomes.luau) sets the lane depths, rosters, walk times and ranges. [Rules](../Game/Modules/Rules.luau) keeps permanent character IDs. IDs 1–8 remain reserved for legacy spirits. The older four-district checkpoint uses IDs through 16. Schema 3 extends those inventories through ID 26.

[BiomeRange](../Assets/Environment/BiomeRange.luau) is an Edit-mode builder. Run it on a copy with the matching shared modules installed. It replaces the builder-owned workspace.Starfall.Biomes model, including manual edits inside it. Prior overlapping scenery is parked by source folder in ServerStorage.PreBiomeRange. The Rojo output contains scripts only. Keep the editable place as the world source.

For later character work, see [Spirit](../Assets/Characters/Spirit.luau) and [Parade](../Assets/Animations/Parade.luau). Replacement models use the hero name under ReplicatedStorage.Starfall.HeroModels. Keep the pivot 2.05 studs above the soles and the front facing negative Z. Match the existing Joint attributes on direct child parts.
