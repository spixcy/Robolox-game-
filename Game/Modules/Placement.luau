-- Client-only garden view. The server rechecks ownership, floor and clearance.
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local R = script.Parent
local spirit = require(R.Spirit)
local player = Players.LocalPlayer
local clear = Color3.fromHex("48ffb5")
local blocked = Color3.fromHex("ff5072")

local function myLot()
	local world = workspace:FindFirstChild("Starfall")
	local gardens = world and world:FindFirstChild("Gardens")
	if gardens then
		for _, lot in gardens:GetChildren() do
			if lot:IsA("BasePart") and lot.Name:match("^Lot%d+$") and lot:GetAttribute("OwnerId") == player.UserId then
				return lot
			end
		end
	end
end

local function reason(view)
	local point = view.point
	if not point then
		return "Choose a spot on the garden floor"
	end
	local lot = view.lot
	local pos = lot.CFrame:PointToObjectSpace(point)
	if math.abs(pos.X) > lot.Size.X / 2 - 4.5 or math.abs(pos.Z) > lot.Size.Z / 2 - 4.5 then
		return "Move farther from the fence"
	end
	local display = lot.Parent:FindFirstChild("Display" .. lot.Name:sub(4))
	if display then
		for _, other in display:GetChildren() do
			if other:IsA("Model") and other:GetAttribute("SpiritId") ~= view.id then
				local delta = other:GetPivot().Position - point
				if delta.X ^ 2 + delta.Z ^ 2 < 49 then
					return "Leave space for the other characters"
				end
			end
		end
	end
end

return function(ui, setMode, message)
	local camera = workspace.CurrentCamera
	local view
	local function finish()
		if not view then
			return
		end
		view.update:Disconnect()
		view.ghost:Destroy()
		ui.placement.Visible = false
		camera.CFrame = view.frame
		camera.Focus = view.focus
		camera.FieldOfView = view.fov
		camera.CameraType = view.kind
		view = nil
	end
	local function update()
		if not view.lot.Parent or view.lot:GetAttribute("OwnerId") ~= player.UserId then
			setMode("Home")
			return
		end
		local warning = reason(view)
		local color = warning and blocked or clear
		ui.hint.Text = warning or "Tap the grass to place your character"
		ui.hint.TextColor3 = color
		ui.confirm.BackgroundColor3 = color
		view.outline.OutlineColor = color
		view.outline.FillColor = color
	end
	local function draw()
		if view.point then
			view.ghost:PivotTo(
				CFrame.new(view.point + Vector3.yAxis * (2.05 * view.scale)) * CFrame.Angles(0, view.yaw, 0)
			)
			view.ghost.Parent = workspace
		else
			view.ghost.Parent = nil
		end
		update()
	end
	local function rotate()
		if view then
			view.yaw = (view.yaw + math.pi / 4) % (math.pi * 2)
			draw()
		end
	end
	local function confirm()
		if view and view.lot.Parent and not reason(view) and os.clock() >= view.pending then
			view.pending = os.clock() + 0.6
			R.Action:FireServer("Place", { id = view.id, position = view.point, yaw = view.yaw })
		end
	end
	ui.cancel.Activated:Connect(function()
		setMode("Roster")
	end)
	ui.rotate.Activated:Connect(rotate)
	ui.confirm.Activated:Connect(confirm)
	ui.remove.Activated:Connect(function()
		if view and ui.remove.Visible and os.clock() >= view.pending then
			R.Action:FireServer("Slot", view.id)
			setMode("Roster")
		end
	end)
	Input.InputBegan:Connect(function(input, processed)
		if not view or processed then
			return
		end
		local kind = input.UserInputType
		if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
			local ray = camera:ViewportPointToRay(input.Position.X, input.Position.Y)
			local hit = workspace:Raycast(ray.Origin, ray.Direction * 500, view.params)
			view.point = hit and hit.Position
			draw()
		elseif input.KeyCode == Enum.KeyCode.R then
			rotate()
		elseif input.KeyCode == Enum.KeyCode.Return then
			confirm()
		end
	end)
	local function begin(id, data)
		local lot = myLot()
		if not lot then
			message("Waiting for an available garden")
			return
		end
		local equipped = table.find(data.slots, id) ~= nil
		if not equipped and #data.slots >= data.capacity then
			message("Garden full • remove a character first")
			return
		end
		setMode("Placement")
		local ghost = spirit(id)
		local scale = 0.72 + 0.045 * (data.sizes[id] - 1)
		ghost:ScaleTo(scale)
		local outline = Instance.new("Highlight")
		outline.FillTransparency = 0.65
		outline.Parent = ghost
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { lot }
		local center = lot.Position + Vector3.yAxis * (lot.Size.Y / 2)
		view = {
			lot = lot,
			id = id,
			params = params,
			ghost = ghost,
			outline = outline,
			scale = scale,
			point = center,
			yaw = 0,
			pending = 0,
			frame = camera.CFrame,
			focus = camera.Focus,
			kind = camera.CameraType,
			fov = camera.FieldOfView,
		}
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfView = 55
		local size = camera.ViewportSize
		camera.Focus = CFrame.new(center)
		camera.CFrame = CFrame.lookAt(center + Vector3.new(0, 47, -26) * math.max(1, 1.25 * size.Y / size.X), center)
		ui.placement.Visible = true
		ui.remove.Visible = equipped
		ui.confirm.Text = equipped and "Move" or "Place"
		view.update = Run.Heartbeat:Connect(update)
		draw()
	end
	return begin, finish
end
