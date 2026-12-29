-- Native shared surface palette. Keep neon reserved for gameplay cues.
local world = workspace.Starfall
local M = Enum.Material
local palette = {
	Turf = M.Grass,
	Grass = M.Grass,
	Verge = M.Grass,
	Earth = M.Ground,
	Island = M.Ground,
	Paver = M.Sandstone,
	Trunk = M.Wood,
	Bough = M.Wood,
	Counter = M.WoodPlanks,
	Board = M.WoodPlanks,
	Launch = M.DiamondPlate,
	Awning = M.Fabric,
	Valance = M.Fabric,
	Rail = M.Wood,
	Post = M.Wood,
	Cap = M.Wood,
	Crown = M.Wood,
	Shoe = M.Metal,
	Frame = M.Wood,
	Bundle = M.Fabric,
	Tie = M.Leather,
	Coat = M.Fabric,
	Head = M.Fabric,
	Brim = M.Fabric,
	Sash = M.Leather,
	Scarf = M.Fabric,
	Tail = M.Fabric,
	Foot = M.Metal,
	Band = M.Fabric,
	Rim = M.Metal,
}
for _, zone in { world.Meadow, world.LaunchDeck, world.Gardens } do
	for _, p in zone:GetDescendants() do
		if p:IsA("BasePart") then
			if p.Name:match("^Lot%d+$") then
				p.Material = M.Grass
			elseif palette[p.Name] then
				p.Material = palette[p.Name]
			end
		end
	end
end
local lighting = game:GetService("Lighting")
lighting.ClockTime = 16.35
lighting.GeographicLatitude = 26
lighting.GlobalShadows = true
lighting.ShadowSoftness = 0.32
lighting.Brightness = 2.45
lighting.ExposureCompensation = -0.12
lighting.Ambient = Color3.fromRGB(105, 98, 127)
lighting.OutdoorAmbient = Color3.fromRGB(145, 151, 172)
lighting.ColorShift_Top = Color3.fromRGB(24, 12, 2)
local function effect(class, properties)
	local e = lighting:FindFirstChildOfClass(class) or Instance.new(class)
	for k, v in properties do
		e[k] = v
	end
	e.Parent = lighting
end
effect(
	"Atmosphere",
	{ Density = 0.235, Offset = 0.15, Haze = 1.14, Glare = 0.14, Color = Color3.fromRGB(255, 234, 212), Decay = Color3.fromRGB(
		164,
		184,
		217
	) }
)
effect("BloomEffect", { Enabled = true, Intensity = 0.19, Threshold = 1.35, Size = 17 })
effect("SunRaysEffect", { Enabled = true, Intensity = 0.045, Spread = 0.74 })
effect(
	"ColorCorrectionEffect",
	{ Enabled = true, Contrast = 0.058, Brightness = 0.01, Saturation = 0.035, TintColor = Color3.fromRGB(255, 249, 241) }
)
local blur = lighting:FindFirstChildOfClass("DepthOfFieldEffect")
if blur then
	blur.Enabled = false
end
return lighting:GetSunDirection()
