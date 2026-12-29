-- Apply after the geometry passes. Intended for Edit mode so the editor and playtest match.
local lighting = game:GetService("Lighting")
local rgb = Color3.fromHex
lighting.ClockTime = 13.6
lighting.GeographicLatitude = 12
lighting.GlobalShadows = true
lighting.ShadowSoftness = 0.2
lighting.Brightness = 2.85
lighting.ExposureCompensation = 0
lighting.EnvironmentDiffuseScale = 0.36
lighting.EnvironmentSpecularScale = 0.3
lighting.Ambient = rgb("7777a6")
lighting.OutdoorAmbient = rgb("91a1cf")
lighting.ColorShift_Top = rgb("120c03")
lighting.ColorShift_Bottom = rgb("000514")
local function effect(class, properties)
	local e = lighting:FindFirstChildOfClass(class) or Instance.new(class)
	for k, v in properties do
		e[k] = v
	end
	e.Parent = lighting
end
effect("Atmosphere", {
	Density = 0.29,
	Offset = 0.03,
	Haze = 1.35,
	Glare = 0.15,
	Color = rgb("98e8ff"),
	Decay = rgb("499aff"),
})
effect("BloomEffect", { Enabled = true, Intensity = 0.57, Threshold = 1.58, Size = 24 })
effect("SunRaysEffect", { Enabled = true, Intensity = 0.035, Spread = 0.8 })
effect("ColorCorrectionEffect", {
	Enabled = true,
	Contrast = 0.105,
	Brightness = 0.022,
	Saturation = 0.31,
	TintColor = rgb("fffefe"),
})
local blur = lighting:FindFirstChildOfClass("DepthOfFieldEffect")
if blur then
	blur.Enabled = false
end
return lighting:GetSunDirection()
