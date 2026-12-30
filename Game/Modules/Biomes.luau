-- Depth is measured from the gold line toward -Z. The edit-time builder
-- and both sides of the crossing simulation consume these same rows.
local Biomes = {
	{
		name = "Azure Mesa",
		startDepth = 28,
		endDepth = 76,
		depths = { 34, 46, 58, 70 },
		roster = { 9, 10 },
		seconds = 8,
	},
	{
		name = "Midnight Junction",
		startDepth = 76,
		endDepth = 128,
		depths = { 83, 96, 109, 122 },
		roster = { 11, 12 },
		seconds = 7,
	},
	{
		name = "Frostline Keep",
		startDepth = 128,
		endDepth = 180,
		depths = { 135, 148, 161, 174 },
		roster = { 13, 14 },
		seconds = 6,
	},
	{
		name = "Emberleaf Village",
		startDepth = 180,
		endDepth = 236,
		depths = { 187, 201, 215, 229 },
		roster = { 15, 16 },
		seconds = 5.5,
	},
	{
		name = "Overpass City",
		startDepth = 236,
		endDepth = 292,
		depths = { 243, 257, 271, 285 },
		roster = { 17, 18 },
		seconds = 5.4,
	},
	{
		name = "Rampart Borough",
		startDepth = 292,
		endDepth = 348,
		depths = { 299, 313, 327, 341 },
		roster = { 19, 20 },
		seconds = 5.3,
	},
	{
		name = "Crimson Ward",
		startDepth = 348,
		endDepth = 404,
		depths = { 355, 369, 383, 397 },
		roster = { 21, 22 },
		seconds = 5.2,
	},
	{
		name = "Solar Bazaar",
		startDepth = 404,
		endDepth = 460,
		depths = { 411, 425, 439, 453 },
		roster = { 23, 24 },
		seconds = 5.1,
	},
	{
		name = "Duskspire Castle",
		startDepth = 460,
		endDepth = 516,
		depths = { 467, 481, 495, 509 },
		roster = { 25, 26 },
		seconds = 5,
	},
}
Biomes.wallX = 22
Biomes.recess = 3
Biomes.startRange = Biomes[1].endDepth
Biomes.maxRange = Biomes[#Biomes].endDepth
Biomes.rangeStep = 20
return Biomes
