-- Decode only the supplied sheet regions. No network asset dependencies.
local source = script.Parent:WaitForChild("HudSprites")
local layout = require(source:WaitForChild("Layout"))
local codec = game:GetService("EncodingService")
local success, rgba = pcall(function()
	local chunks = {}
	for i = 0, layout.parts - 1 do
		chunks[i + 1] = require(source:WaitForChild("Pixels" .. i))
	end
	return codec:DecompressBuffer(
		codec:Base64Decode(buffer.fromstring(table.concat(chunks))),
		Enum.CompressionAlgorithm.Zstd
	)
end)
if not success then
	warn(rgba)
end
local cache = {}
local function content(key)
	if cache[key] then
		return cache[key]
	end
	if not success then
		return
	end
	local w, h, offset = table.unpack(layout[key])
	local size = Vector2.new(w, h)
	local image = game.AssetService:CreateEditableImage({ Size = size })
	if not image then
		return
	end
	local pixels = buffer.create(w * h * 4)
	buffer.copy(pixels, 0, rgba, offset, w * h * 4)
	image:WritePixelsBuffer(Vector2.zero, size, pixels)
	cache[key] = Content.fromObject(image)
	return cache[key]
end
return function(parent, key, name, pos, w, h, decor)
	local b = Instance.new(if decor then "ImageLabel" else "ImageButton")
	b.Name = name
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.Position = pos
	b.Size = UDim2.fromOffset(w, h)
	b.BackgroundTransparency = 1
	local ok, c = pcall(content, key)
	if ok and c then
		b.ImageContent = c
	else
		local t = Instance.new("TextLabel")
		t.Text = key
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundColor3 = Color3.fromHex("232945")
		t.TextColor3 = Color3.new(1, 1, 1)
		t.Font = Enum.Font.GothamBold
		t.TextScaled = true
		t.Parent = b
	end
	if not decor then
		local scale = Instance.new("UIScale")
		scale.Parent = b
		b.MouseEnter:Connect(function()
			scale.Scale = 1.045
		end)
		b.MouseLeave:Connect(function()
			scale.Scale = 1
		end)
	end
	b.Parent = parent
	return b
end
