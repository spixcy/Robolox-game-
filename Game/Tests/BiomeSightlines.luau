-- Run in Studio Edit mode after building the range. No changes to the place.
local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio Edit mode")
local Rules = require(game.ReplicatedStorage.Starfall.Rules)
local Biomes = Rules.biomes
local root = workspace.Starfall.Biomes
assert(root:IsA("Model") and #Biomes == 9, "Expected nine districts")

local districts = 0
for _, child in root:GetChildren() do
	if child:IsA("Model") and child.Name ~= "Approach" then
		districts += 1
	end
end
assert(districts == #Biomes, "Unexpected district count")

local gates = 0
local scenery = {}
for _, obj in root:GetDescendants() do
	if obj:IsA("Model") and (obj.Name:match("^Entry %d+$") or obj.Name:match("^Exit %d+$")) then
		gates += 1
	elseif obj:IsA("BasePart") and math.abs(obj.Position.X) < 32 and obj.Position.Y < 18 then
		-- Include non-queryable decoration that a Workspace raycast would skip.
		local frame = obj.CFrame
		table.insert(scenery, {
			part = obj,
			frame = frame,
			origin = frame:PointToObjectSpace(Rules.origin),
			half = obj.Size * 0.5,
		})
	end
end
assert(gates == 72, "Expected exactly 36 entry and exit pairs")

-- Intersect the finite shot segment with each slab of an oriented box.
local axes = { "X", "Y", "Z" }
local function intersects(box, direction)
	local delta = box.frame:VectorToObjectSpace(direction)
	local first, last = 0, 1
	for _, axis in axes do
		local start, change, radius = box.origin[axis], delta[axis], box.half[axis]
		if math.abs(change) < 1e-7 then
			if math.abs(start) > radius then
				return false
			end
		else
			local a, b = (-radius - start) / change, (radius - start) / change
			first = math.max(first, math.min(a, b))
			last = math.min(last, math.max(a, b))
			if first > last then
				return false
			end
		end
	end
	return true
end

local rays = 0
for _, district in ipairs(Biomes) do
	local model = root[district.name]
	assert(model:IsA("Model") and #district.depths == 4, district.name)
	for _, depth in ipairs(district.depths) do
		assert(model.West["Entry " .. depth]:IsA("Model"), "Missing entry " .. depth)
		assert(model.East["Exit " .. depth]:IsA("Model"), "Missing exit " .. depth)
		for _, side in { -1, 1 } do
			for _, height in { 0.5, 3, 5.6 } do
				local target = Vector3.new(side * (Biomes.wallX - 0.02), height, -depth)
				local direction = target - Rules.origin
				for _, box in scenery do
					if intersects(box, direction) then
						error(box.part:GetFullName() .. " blocks shot to " .. tostring(target))
					end
				end
				rays += 1
			end
		end
	end
end
return string.format("%d districts, %d gate pairs, %d clear sightlines", districts, gates / 2, rays)
