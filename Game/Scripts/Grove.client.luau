-- Shared GLB topology and packed atlas. Keep the native canopy if editable assets are unavailable.
local assets = game:GetService("AssetService")
local codec = game:GetService("EncodingService")
local function unpackData(encoded)
	return codec:DecompressBuffer(codec:Base64Decode(buffer.fromstring(encoded)), Enum.CompressionAlgorithm.Zstd)
end
local function build(kind)
	local data = require(game.ReplicatedStorage:WaitForChild("Starfall"):WaitForChild(kind .. "Atlas"))
	local bytes = unpackData(data[1])
	local mesh = assert(assets:CreateEditableMesh(), "Mesh budget exhausted")
	local vertices, uvs = {}, {}
	for offset = 0, buffer.len(bytes) - 30, 30 do
		local face, tex = {}, {}
		for i = 1, 3 do
			local at = offset + (i - 1) * 10
			local point = Vector3.new(
				buffer.readi16(bytes, at),
				buffer.readi16(bytes, at + 2),
				buffer.readi16(bytes, at + 4)
			) / 4096
			local uv = Vector2.new(buffer.readu16(bytes, at + 6), buffer.readu16(bytes, at + 8)) / 65535
			vertices[point] = vertices[point] or mesh:AddVertex(point)
			uvs[uv] = uvs[uv] or mesh:AddUV(uv)
			face[i] = vertices[point]
			tex[i] = uvs[uv]
		end
		local id = mesh:AddTriangle(face[1], face[2], face[3])
		local normal = mesh:AddNormal()
		mesh:SetFaceNormals(id, { normal, normal, normal })
		mesh:SetFaceUVs(id, tex)
	end
	local size = Vector2.new(768, 256)
	local image = assert(assets:CreateEditableImage({ Size = size }), "Texture budget exhausted")
	image:WritePixelsBuffer(Vector2.zero, size, unpackData(data[2]))
	local p = assets:CreateMeshPartAsync(Content.fromObject(mesh), { CollisionFidelity = Enum.CollisionFidelity.Box })
	p.TextureContent = Content.fromObject(image)
	p.Name = if kind == "Blush" then "BlushCherry" else "SunleafOak"
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Color = Color3.new(1, 1, 1)
	return p
end
local grove = workspace:WaitForChild("Starfall"):WaitForChild("SunleafGrove")
for _, kind in { "Sunleaf", "Blush" } do
	local ok, tree = pcall(build, kind)
	if not ok then
		warn(kind .. " fallback", tree)
		continue
	end
	for i, model in grove:GetChildren() do
		if model.Name ~= kind then
			continue
		end
		local clone = tree:Clone()
		clone.Size = tree.Size * (model:GetAttribute("Height") / tree.Size.Y)
		clone.CFrame = model:GetPivot()
		for _, part in model:GetChildren() do
			part.LocalTransparencyModifier = 1
		end
		clone.Parent = model
		if i % 16 == 0 then
			task.wait()
		end
	end
	tree:Destroy()
end
