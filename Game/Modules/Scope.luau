local Run = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local GS = game:GetService("GuiService")
local R = game.ReplicatedStorage.Starfall
local Rules = require(R.Rules)
local V = Vector3.new
local K = Enum.KeyCode
local mouse = Enum.PreferredInput.KeyboardAndMouse

local function eject(gun)
	local bolt = gun and gun:FindFirstChild("Bolt")
	if not bolt then
		return
	end
	local shell = Instance.new("Part")
	shell.Name = "SpentStar"
	shell.Shape = Enum.PartType.Cylinder
	shell.Size = V(0.47, 0.19, 0.19)
	shell.Color = Color3.fromHex("ffae15")
	shell.Material = Enum.Material.Neon
	shell.CanTouch = false
	shell.CanCollide = false
	shell.CanQuery = false
	shell.CastShadow = false
	shell.CFrame = bolt.CFrame * CFrame.new(0, 0.45, 0.45)
	shell.Parent = workspace
	shell.AssemblyLinearVelocity = V(9, 13, -2)
	shell.AssemblyAngularVelocity = V(8, 12, 18)
	game:GetService("Debris"):AddItem(shell, 0.45)
end

local function letterbox(parent)
	local overlay = Instance.new("ScreenGui")
	overlay.Name = "StarcasterDraw"
	overlay.ResetOnSpawn = false
	overlay.ScreenInsets = Enum.ScreenInsets.None
	overlay.DisplayOrder = 3
	overlay.Enabled = false
	local bars = {}
	for i = 0, 1 do
		local bar = Instance.new("Frame")
		bar.AnchorPoint = Vector2.new(0, i)
		bar.Position = UDim2.fromScale(0, i)
		bar.BorderSizePixel = 0
		bar.BackgroundColor3 = Color3.fromHex("080b18")
		bar.Parent = overlay
		table.insert(bars, bar)
	end
	local banner = Instance.new("TextLabel")
	banner.Name = "Charged"
	banner.AnchorPoint = Vector2.new(0.5, 0.5)
	banner.BackgroundColor3 = Color3.fromHex("151324")
	banner.BackgroundTransparency = 0.12
	banner.BorderSizePixel = 0
	banner.Text = "STARCASTER READY!"
	banner.Font = Enum.Font.FredokaOne
	banner.TextScaled = true
	banner.TextColor3 = Color3.fromHex("ffdb43")
	banner.Size = UDim2.fromScale(0.68, 0.085)
	banner.Rotation = -4
	banner.Parent = overlay
	local max = Instance.new("UISizeConstraint")
	max.MaxSize = Vector2.new(364, 48)
	max.Parent = banner
	local trim = Instance.new("UIStroke")
	trim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	trim.Color = banner.TextColor3
	trim.Thickness = 3
	trim.Parent = banner
	local scale = Instance.new("UIScale")
	scale.Parent = banner
	local fade = Instance.new("Frame")
	fade.BorderSizePixel = 0
	fade.Size = UDim2.fromScale(1, 1)
	fade.ZIndex = 2
	fade.Parent = overlay
	overlay.Parent = parent
	return function(t)
		overlay.Enabled = t ~= nil
		if not t then
			return
		end
		local remaining = Rules.readyTime - t
		for _, bar in bars do
			bar.Size = UDim2.fromScale(1, 0.093 * math.clamp(remaining / 0.22, 0, 1))
		end
		local pop = math.clamp((t - Rules.rackTime - 0.08) / 0.23, 0, 1)
		banner.Visible = pop > 0
		banner.Position = UDim2.fromScale(0.5 + math.max(0, 0.23 - remaining) ^ 2 * 18, 0.775)
		scale.Scale = 1 - (1 - pop) ^ 2 * (1 - 3.3 * pop)
		fade.BackgroundColor3 = if t < 0.2 then Color3.new() else Color3.new(1, 0.98, 0.87)
		fade.BackgroundTransparency =
			math.clamp(math.min(t / 0.15, 0.24 + math.abs(remaining - 0.12) / 0.13), 0, 1)
	end
end

return function(ui, player, getMode, setMode, sound, settings, getRange)
	local cam = workspace.CurrentCamera
	local zoom, yaw, pitch, kick, held, stamina, stick = 1, 0, -0.135, 0, false, 1, Vector2.zero
	local saved, deadline, last, focused = nil, 0, 0, true
	local drawOverlay = letterbox(ui.mask.Parent)
	local function drawCamera(root, remaining)
		local t = Rules.readyTime - remaining
		drawOverlay(t)
		if t >= Rules.rackTime and not saved.loaded then
			saved.loaded = true
			sound("Reload")
			eject(root.Parent:FindFirstChild("Starcaster"))
		end
		local pos = root.Position
		-- Cut around the shooter instead of flying through their head or the edge pylons.
		if remaining > 0.47 then
			local push = 1 - (1 - t / Rules.readyTime) ^ 3
			local focus = pos + V(0.22, 0.58 + 0.14 * push, -0.93)
			cam.Focus = CFrame.new(focus)
			cam.CFrame = CFrame.lookAt(pos + V(3.6 + push, 1.02 + push * 0.58, -8.3 + push * 1.65), focus)
			cam.FieldOfView = 51 - 6 * push
		elseif remaining > 0.12 then
			local look = pos + V(0, 0.65, -10)
			local side = if pos.X > 22 then -1 else 1
			cam.Focus = CFrame.new(look)
			cam.CFrame = CFrame.lookAt(pos + V(side * 1.65, 2, 1.6 + remaining * 5), look)
			cam.FieldOfView = 49 + remaining * 20
		else
			cam.CFrame = CFrame.new(Rules.origin) * CFrame.fromOrientation(pitch, yaw, 0)
			cam.Focus = cam.CFrame * CFrame.new(0, 0, -80)
			cam.FieldOfView = 44 + remaining * 60
		end
	end
	local function scoped()
		return getMode() == "Scope"
	end
	local function available()
		return focused and not GS.MenuIsOpen and not UIS:GetFocusedTextBox()
	end
	local function live()
		return scoped() and os.clock() > deadline and available()
	end
	local function magnify(i)
		zoom = math.clamp(i, 1, Rules.maxZoom)
		ui.zoom.Text = "Zoom " .. zoom .. "×"
		if ui.zoomThumb then
			local pct = (zoom - 1) / (Rules.maxZoom - 1)
			ui.zoomThumb.Position = UDim2.fromScale(0.5, 1 - pct)
		end
	end
	local zoomDrag
	local function dragZoom(y)
		local target = ui.zoomTarget
		if live() and target.AbsoluteSize.Y > 0 then
			local fraction = 1 - (y - target.AbsolutePosition.Y) / target.AbsoluteSize.Y
			magnify(1 + math.round(fraction * (Rules.maxZoom - 1)))
		end
	end
	local function move(dx, dy)
		if not live() then
			return
		end
		local speed = 0.00245 * (cam.FieldOfView / 44) * settings()
		yaw = math.clamp(yaw - dx * speed, -Rules.maxYaw, Rules.maxYaw)
		pitch = math.clamp(pitch - dy * speed, -0.45, 0.12)
	end
	local function release()
		if not saved then
			return
		end
		UIS.MouseBehavior = saved.mouse
		UIS.MouseIconEnabled = saved.icon
	end
	local function update(dt)
		if not saved then
			return
		end
		if not scoped() then
			release()
			return
		end
		local now = os.clock()
		local remaining = deadline - now
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local desktop = UIS.PreferredInput == mouse and not UIS.TouchEnabled
		ui.fire.Visible = not desktop or UIS.TouchEnabled
		ui.zoom.Visible = true
		if ui.zoomBar then
			ui.zoomBar.Visible = true
		end
		ui.quit.Visible = true
		ui.readout.Help.Text = desktop
				and "LMB Fire   •   Wheel Zoom   •   Shift Steady   •   Q Leave"
			or UIS.PreferredInput == Enum.PreferredInput.Gamepad and "R2 Fire   •   L1/R1 Zoom   •   L3 Steady   •   B Leave"
			or "Drag to aim   •   Tap Fire   •   Use slider to zoom"
		if available() and desktop then
			UIS.MouseBehavior = Enum.MouseBehavior.LockCenter
			UIS.MouseIconEnabled = false
		else
			release()
		end
		if remaining > 0 and root then
			ui.mask.Enabled = false
			ui.scope.Visible = false
			drawCamera(root, remaining)
			return
		end
		if not saved.ready then
			drawOverlay(nil)
			saved.ready = true
		end
		ui.mask.Enabled = true
		ui.scope.Visible = true
		if desktop and available() then
			local delta = UIS:GetMouseDelta()
			move(delta.X, delta.Y)
		end
		local function down(k)
			return UIS:IsKeyDown(k) and 1 or 0
		end
		move((down(K.Right) - down(K.Left)) * dt * 185, (down(K.Down) - down(K.Up)) * dt * 185)
		if stick.Magnitude > 0.15 then
			move(stick.X * dt * 680, -stick.Y * dt * 680)
		end
		local steady = held and stamina > 0
		stamina = math.clamp(stamina + (steady and -0.28 or 0.18) * dt, 0, 1)
		if stamina <= 0 then
			held = false
		end
		kick *= math.exp(-12 * dt)
		local sway = steady and 0 or math.sin(now * 2) * 0.0016 * math.min(1, Rules.zoomFov[zoom] / 15)
		cam.FieldOfView += (Rules.zoomFov[zoom] - cam.FieldOfView) * (1 - math.exp(-18 * dt))
		cam.CFrame = CFrame.new(Rules.origin) * CFrame.fromOrientation(pitch + sway + kick, yaw, 0)
		local id = Rules.trace(cam.CFrame.LookVector, workspace:GetServerTimeNow(), Rules.captured)
		local focus = id and Rules.depth[id] or math.min(Rules.biomes.maxRange, 80 * 44 / cam.FieldOfView)
		cam.Focus = cam.CFrame * CFrame.new(0, 0, -focus)
		local status = now - last < 0.72 and "RELOADING"
			or id and Rules.depth[id] > getRange() and "OUT OF RANGE"
			or steady and ("STEADY  " .. math.ceil(stamina * 100) .. "%")
			or "READY"
		ui.telemetry.Text = zoom
			.. "×    /    "
			.. (id and Rules.depth[id] .. " studs" or "—")
			.. "    /    "
			.. status
	end
	local function modeChanged(mode)
		zoomDrag = nil
		if mode == "Scope" and not saved then
			saved = {
				fov = cam.FieldOfView,
				mouse = UIS.MouseBehavior,
				icon = UIS.MouseIconEnabled,
				cf = cam.CFrame,
				kind = cam.CameraType,
			}
			yaw, pitch, kick, held, stamina = 0, -0.135, 0, false, 1
			magnify(1)
			cam.CameraType = Enum.CameraType.Scriptable
			deadline = os.clock() + Rules.readyTime
			drawOverlay(0)
			ui.mask.Enabled = false
			ui.scope.Visible = false
			Run:BindToRenderStep("RangeCamera", Enum.RenderPriority.Camera.Value + 2, update)
		elseif mode == "Home" and saved then
			Run:UnbindFromRenderStep("RangeCamera")
			drawOverlay(nil)
			release()
			cam.FieldOfView = saved.fov
			cam.CFrame = saved.cf
			cam.CameraType = saved.kind
			saved = nil
		elseif mode == "Reward" then
			release()
		end
	end
	local function leave()
		if saved then
			R.Action:FireServer("Exit")
		end
		if getMode() ~= "Home" then
			setMode("Home")
		end
	end
	local function shoot()
		if not live() or not ui.scope.Visible or os.clock() - last < 0.73 then
			return
		end
		last = os.clock()
		R.Action:FireServer("Fire", cam.CFrame.LookVector, workspace:GetServerTimeNow())
		sound("Pulse")
		kick = 0.032 / zoom
		task.delay(0.18, function()
			if saved then
				sound("Reload")
			end
		end)
		local flash = Instance.new("Part")
		flash.Size = V(0.45, 0.45, 4)
		flash.Material = Enum.Material.Neon
		flash.Color = Color3.fromHex("ffbb3a")
		flash.Anchored = true
		flash.CanCollide = false
		flash.CanQuery = false
		flash.CFrame = cam.CFrame * CFrame.new(0.5, -0.3, -8)
		flash.Parent = workspace
		game:GetService("Debris"):AddItem(flash, 0.07)
	end
	local function advance()
		if getMode() == "Reward" then
			setMode("Scope")
		end
	end
	local function toggleZoom()
		if live() then
			magnify(zoom % Rules.maxZoom + 1)
		end
	end
	ui.quit.Activated:Connect(leave)
	ui.close.Activated:Connect(function()
		if getMode() == "Scope" then
			leave()
		else
			setMode("Home")
		end
	end)
	ui.fire.Activated:Connect(shoot)
	ui.dismiss.Activated:Connect(advance)
	ui.zoom.Activated:Connect(toggleZoom)
	ui.zoomTarget.InputBegan:Connect(function(input)
		local kind = input.UserInputType
		if live() and (kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1) then
			zoomDrag = input
			dragZoom(input.Position.Y)
		end
	end)
	UIS.InputEnded:Connect(function(input)
		if input == zoomDrag then
			zoomDrag = nil
		end
	end)
	local function zoomIn()
		if live() then
			magnify(zoom + 1)
		end
	end
	local function zoomOut()
		if live() then
			magnify(zoom - 1)
		end
	end
	ui.zoomUp.Activated:Connect(zoomIn)
	ui.zoomDown.Activated:Connect(zoomOut)
	ui.tap.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 and not UIS.TouchEnabled then
			shoot()
		end
	end)
	local context = Instance.new("InputContext")
	context.Name = "StarfallControls"
	context.Parent = R
	local function action(name, keys, fn, up)
		local input = Instance.new("InputAction")
		input.Name = name
		input.Type = Enum.InputActionType.Bool
		input.Parent = context
		for _, key in keys do
			local bind = Instance.new("InputBinding")
			bind.KeyCode = key
			bind.Parent = input
		end
		input.Pressed:Connect(fn)
		if up then
			input.Released:Connect(up)
		end
	end
	action("Leave", { K.Q, K.ButtonB }, leave)
	local function precision()
		if live() then
			magnify(zoom == Rules.maxZoom and 1 or Rules.maxZoom)
		end
	end
	action("Precision", { K.ButtonL2 }, precision)
	action("ZoomIn", { K.ButtonR1 }, zoomIn)
	action("ZoomOut", { K.ButtonL1 }, zoomOut)
	ui.tap.MouseButton2Down:Connect(precision)
	action("Trigger", { K.ButtonR2 }, shoot)
	action("Continue", { K.ButtonA, K.Return }, advance)
	action("Steady", { K.LeftShift, K.ButtonL3 }, function()
		held = live()
	end, function()
		held = false
	end)
	UIS.InputChanged:Connect(function(i)
		if
			i == zoomDrag
			or (
				zoomDrag
				and zoomDrag.UserInputType == Enum.UserInputType.MouseButton1
				and i.UserInputType == Enum.UserInputType.MouseMovement
			)
		then
			dragZoom(i.Position.Y)
		elseif i.UserInputType == Enum.UserInputType.MouseWheel and live() then
			magnify(zoom + math.sign(i.Position.Z))
		elseif i.KeyCode == K.Thumbstick2 then
			stick = Vector2.new(i.Position.X, i.Position.Y)
		elseif i.UserInputType == Enum.UserInputType.Touch then
			move(i.Delta.X * 1.5, i.Delta.Y * 1.5)
		end
	end)
	-- A fresh touch can resume a suspended viewport before WindowFocused fires.
	UIS.TouchStarted:Connect(function()
		focused = true
	end)
	UIS.WindowFocusReleased:Connect(function()
		zoomDrag = nil
		focused = false
		held = false
		release()
	end)
	UIS.WindowFocused:Connect(function()
		focused = true
	end)
	GS.MenuOpened:Connect(function()
		held = false
		release()
	end)
	player.CharacterRemoving:Connect(leave)
	return modeChanged
end
