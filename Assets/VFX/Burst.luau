local Tween = game:GetService("TweenService")
return function(parent)
	for i = 1, 22 do
		local a = i * math.pi / 11
		local p = Instance.new("Frame")
		p.Size = UDim2.fromOffset(9, 14)
		p.AnchorPoint = Vector2.new(0.5, 0.5)
		p.Position = UDim2.fromScale(0.5, 0.4)
		p.Rotation = i * 36
		p.BorderSizePixel = 0
		p.BackgroundColor3 = Color3.fromHex(({ "fed359", "ff6399", "1feedd", "ebefff" })[i % 4 + 1])
		p.Parent = parent
		local radius = math.random(140, 262)
		Tween:Create(p, TweenInfo.new(0.8, Enum.EasingStyle.Quad), {
			Position = UDim2.new(0.5, radius * math.sin(a), 0.4, radius * math.cos(a)),
			Rotation = i * 36 + 180,
			BackgroundTransparency = 1,
		}):Play()
		game:GetService("Debris"):AddItem(p, 0.82)
	end
end
