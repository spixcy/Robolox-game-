-- Run on the Studio server in a solo Play session. Restore the owners and signs after the checks.
assert(game:GetService("RunService"):IsStudio(), "Studio only")
local g = workspace.Starfall.Gardens
local systems = game.ServerScriptService.Starfall
local Garden = require(systems.Garden)
local Progress = require(systems.Progress)
local V = Vector3.new
local moves = 0
for i = 1, 4 do
	local lot = g["Lot" .. i]
	local previous = lot:GetAttribute("OwnerId")
	local text = lot.Tag.Title.Text
	local owner = { UserId = previous or -100 - i, DisplayName = "Fixture" }
	local p = { plot = i, display = Instance.new("Folder"), data = Progress.new() }
	p.display.Parent = g
	lot:SetAttribute("OwnerId", owner.UserId)
	local ok, err = pcall(function()
		Garden.refresh(owner, p)
		local function place(id, x, z)
			return Garden.place(owner, p, { id = id, yaw = 0.6, position = lot.Position + V(x, 0.5, z) })
				== "Spirit placed"
		end
		assert(not place(1, 0, 0), "Locked spirit placed")
		p.data.capacity = 8
		for id = 1, 8 do
			p.data.counts[id] = 1
		end
		assert(not place(1, 23, 0) and not place(1, 56, 0), "Accepted fence or adjacent plot")
		assert(
			Garden.place({ UserId = -500 }, p, { id = 1, yaw = 0, position = lot.Position + V(0, 0.5, 0) })
				== "Wait for your garden",
			"Wrong owner accepted"
		)
		local rock = Instance.new("Part")
		rock.Anchored = true
		rock.Position = lot.Position + V(0, 2, 0)
		rock.Parent = p.display
		local blocked = not place(1, 0, 0)
		rock:Destroy()
		assert(blocked, "Obstacle ignored")
		for id = 1, 8 do
			assert(place(id, ((id - 1) % 4 - 1.5) * 11.1, id <= 4 and 11 or -11), "Valid spot rejected")
		end
		assert(not place(2, -16.65, 11), "Overlap accepted")
		local initial = {}
		for id, u in p.units do
			initial[id] = u.point
		end
		for _ = 1, 600 do
			Garden.step(p, 0.05)
			for id, u in p.units do
				local offset = u.point - lot.Position
				assert(math.abs(offset.X) <= 19.51 and math.abs(offset.Z) <= 15.51, "Boundary crossed")
				for j, v in p.units do
					if j ~= id then
						assert((u.point - v.point).Magnitude >= 6.99, "Spirits collided")
					end
				end
			end
		end
		for id, u in p.units do
			if (initial[id] - u.point).Magnitude > 0.1 then
				moves += 1
			end
		end
		p.display:ClearAllChildren()
		p.lot = nil
		Garden.refresh(owner, p)
		for id, u in p.units do
			assert((initial[id] - u.point).Magnitude < 0.05, "Restore mismatch")
		end
		assert(#p.display:GetChildren() == 8, "Missing spirit")
	end)
	p.display:Destroy()
	lot:SetAttribute("OwnerId", previous)
	lot.Tag.Title.Text = text
	assert(ok, err)
end
return moves .. " of 32 spirits moved, 30 simulated seconds per lot"
