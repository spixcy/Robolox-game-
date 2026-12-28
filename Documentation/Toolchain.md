> Historical prototype notes. See [current controls, dependencies and test results](RangeUpdate.md) for the firing line update.

# Starfall development tools

The image uses short labels. These are inferred matches by name and avatar. Agent Skills is the least certain because the logo represents Anthropic generally. Each local shallow clone lives under .devtools/sources/OWNER/REPO with its upstream notices intact. See [pinned checkouts](repositories.lock).

1. [Chrrxs/robloxstudio-mcp](https://github.com/Chrrxs/robloxstudio-mcp)
2. [frrazer/roblox-game-boilerplate](https://github.com/frrazer/roblox-game-boilerplate)
3. [MSayib/roblox-dev-skill](https://github.com/MSayib/roblox-dev-skill)
4. [rojo-rbx/rojo](https://github.com/rojo-rbx/rojo)
5. [MadStudioRoblox/ProfileStore](https://github.com/MadStudioRoblox/ProfileStore)
6. [anthropics/skills](https://github.com/anthropics/skills)
7. [TabooHarmony/roblox-brain](https://github.com/TabooHarmony/roblox-brain)
8. [Kampfkarren/selene](https://github.com/Kampfkarren/selene)
9. [JohnnyMorganz/StyLua](https://github.com/JohnnyMorganz/StyLua)
10. [JohnnyMorganz/luau-lsp](https://github.com/JohnnyMorganz/luau-lsp)
11. [dphfox/Fusion](https://github.com/dphfox/Fusion)
12. [UpliftGames/wally](https://github.com/UpliftGames/wally)
13. [rojo-rbx/rokit](https://github.com/rojo-rbx/rokit)
14. [1Axen/Blink](https://github.com/1Axen/Blink)

Run these PowerShell commands from the project root. Local executables are ignored by Git. On another machine with Rokit installed, use rokit install and run the tools by name.

```powershell
.\.devtools\wally.exe install
.\.devtools\rojo.exe sourcemap -o .devtools/map.json
.\.devtools\rojo.exe build -o .devtools/check.rbxl
.\.devtools\selene.exe Game Assets
.\.devtools\stylua.exe --syntax Luau --check Game Assets
```

Keep StarfallRange.rbxl as the playable place. Rojo maps the ten runtime scripts and three events only. The build lacks the baked world, spawn setup and test harness. Back up Studio edits before connecting a sync plugin. No sync server is running from this setup.

Wally installed Fusion 0.3.0 and ProfileStore 1.0.3 for later integration. Neither is mapped into the game. Keep ProfileStore server-only when adding persistence. Blink, Luau LSP and Rokit were version-checked. No editor extensions, extra MCP server or AI skills were activated. The boilerplate is a reference. Review upstream licenses and individual skill instructions before adopting files.
