local Players=game:GetService("Players")
local pl=Players.LocalPlayer
local R=game.ReplicatedStorage:WaitForChild("Starfall")
local Rules=require(R:WaitForChild("Rules"))
local cam=workspace.CurrentCamera
local gui=Instance.new("ScreenGui")
gui.Name="StarfallHUD"
gui.DisplayOrder=2
gui.ResetOnSpawn=false
gui.Parent=pl:WaitForChild("PlayerGui")
local ui=require(R:WaitForChild("Interface")).build(gui,Rules,require(R.Spirit))
local parade=require(R.Parade)()
local burst=require(R.Burst)
local play=require(R.Effects)(gui)
local limit=Instance.new("Part")
limit.Name="RangeLimit"
limit.Anchored=true
limit.CanCollide=false
limit.CanTouch=false
limit.CanQuery=false
limit.Size=Vector3.new(53,.16,.7)
limit.Color=Color3.fromHex("ff5067")
limit.Material=Enum.Material.Neon
limit.Transparency=.15
limit.Parent=workspace
local muted=false
local mode="Home"
local zoom=1
local data
local serial=0
local function message(str)
 serial+=1
 local ticket=serial
 ui.message.Text=str
 ui.toast.Visible=true
 task.delay(1.55,function() if serial==ticket then ui.toast.Visible=false end end)
end
local function refresh()
 if not data then return end
 limit.Position=Vector3.new(0,.18,-data.range)
 ui.cash.Text="◆   "..data.cash
 ui.rate.Text="Garden   +"..Rules.rate(data).." coins/s"
 ui.range.Text="◎   "..data.range.." studs"
 ui.gear.Text=Rules.gear[data.level].."   /   Tier "..data.level
 ui.hint.Text=data.shots==0 and "Aim and catch your first spirit" or
  (data.level<3 and "Next gear   •   "..Rules.cost[data.level].." coins" or "Garden   •   "..#data.slots.." / 3 stands")
 ui.status.Text=string.upper(Rules.gear[data.level]).."   /   "..data.range.." STUDS"
 ui.buy.Text=Rules.cost[data.level] and "Upgrade  •  "..Rules.cost[data.level].." coins" or "All gear unlocked"
 for id,c in ui.cards do
  local count=data.counts[id]
  local unlocked=count>0
  c.port.ImageColor3=Color3.fromHex(unlocked and "ffffff" or "131732")
  c.name.Text=unlocked and Rules.heroes[id][1].."   ×"..count or "???"
  local equipped=table.find(data.slots,id)
  c.slot.BackgroundColor3=Color3.fromHex(equipped and "ffcc44" or "28e0cc")
  c.slot.Text=unlocked and ((equipped and "Remove" or "Place").."  +"..Rules.income(id,count).."/s") or Rules.heroes[id][6]
 end
end
local function setMode(nextMode)
 local old=mode
 mode=nextMode
 ui.toast.Visible=false
 ui.home.Visible=mode=="Home"
 game:GetService("ProximityPromptService").Enabled=mode=="Home"
 ui.mask.Enabled=mode=="Scope"
 ui.scope.Visible=mode=="Scope"
 ui.shade.Visible=mode=="Roster" or mode=="Gear"
 ui.shop.Visible=mode=="Gear"
 ui.roster.Visible=mode=="Roster"
 ui.heading.Text=mode=="Gear" and "STARCASTER   /   GEAR" or "SPIRIT ROSTER"
 ui.reward.Visible=mode=="Reward"
 if mode=="Scope" then
  cam.CameraType=Enum.CameraType.Scriptable
  cam.FieldOfView=({44,26,15})[zoom]
  cam.CFrame=CFrame.lookAt(Rules.origin,Vector3.new(0,3,-({52,104,173})[zoom]))
  cam.Focus=cam.CFrame*CFrame.new(0,0,-65)
  ui.zoom.Text="Zoom   "..zoom.."×"
 elseif (old=="Scope" or old=="Reward") and mode=="Home" then
  cam.FieldOfView=70
  cam.CameraType=Enum.CameraType.Custom
  local root=pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
  if root then cam.CFrame=CFrame.lookAt(root.Position+Vector3.new(0,6,13),root.Position) end
 end
end
local function aim()
 if mode=="Home" then zoom=1 setMode("Scope") end
end
local function leave()
 if mode~="Home" then setMode("Home") end
end
ui.aim.Activated:Connect(aim)
ui.quit.Activated:Connect(leave)
ui.close.Activated:Connect(leave)
ui.dismiss.Activated:Connect(function() setMode("Scope") end)
ui.zoom.Activated:Connect(function() zoom=zoom%3+1 setMode("Scope") end)
ui.mute.Activated:Connect(function()
 muted=not muted
 ui.mute.Text=muted and "SFX   OFF" or "SFX   ON"
end)
for _,name in {"Gear","Roster"} do
 ui[name].Activated:Connect(function() setMode(name) end)
end
for id,c in ui.cards do
 c.slot.Activated:Connect(function() R.Action:FireServer("Slot",id) end)
end
ui.best.Activated:Connect(function() R.Action:FireServer("Best") end)
ui.buy.Activated:Connect(function() R.Action:FireServer("Buy") end)
ui.Train.Activated:Connect(function() R.Action:FireServer("Train") end)
local last=0
local function shoot(ray)
 if mode~="Scope" or os.clock()-last<.7 then return end
 last=os.clock()
 if not muted then play("Pulse") end
 R.Action:FireServer("Fire",ray)
end
ui.tap.Activated:Connect(function(input)
 local pos=input.Position
 local relative=Vector2.new(pos.X,pos.Y)-ui.tap.AbsolutePosition
 if (relative-cam.ViewportSize/2).Magnitude>math.min(cam.ViewportSize.X,cam.ViewportSize.Y)*.5 then return end
 shoot(cam:ViewportPointToRay(relative.X,relative.Y).Direction.Unit)
end)
local function fire()
 if not data or mode~="Scope" then return end
 local best,dir=0,cam.CFrame.LookVector
 for id,m in parade do
  if m.Parent and Rules.depth[id]<=data.range and id<=data.level*4 then
   local delta=(m:GetPivot().Position-Rules.origin).Unit
   local score=delta:Dot(cam.CFrame.LookVector)
   if score>best and score>math.cos(math.rad(cam.FieldOfView*.48)) then
    best=score
    dir=delta
   end
  end
 end
 shoot(dir)
end
ui.fire.Activated:Connect(fire)
local context=Instance.new("InputContext")
context.Name="StarfallControls"
context.Parent=R
for key,callback in {F=aim,Q=leave,R=fire} do
 local action=Instance.new("InputAction")
 action.Name=key
 action.Type=Enum.InputActionType.Bool
 action.Parent=context
 local bind=Instance.new("InputBinding")
 bind.KeyCode=Enum.KeyCode[key]
 bind.Parent=action
 action.Pressed:Connect(callback)
end
R.Menu.OnClientEvent:Connect(function(name)
 if mode=="Home" then setMode(name) end
end)
R.State.OnClientEvent:Connect(function(snapshot,msg,id,amount)
 data=snapshot
 refresh()
 if id then
  if not muted then play("Chime") end
  if mode~="Scope" then message(Rules.heroes[id][1].."   +"..amount.." coins") return end
  setMode("Reward")
  local port=ui.portrait(id)
  ui.winner.Text=Rules.heroes[id][1].."   ×"..data.counts[id]
  ui.prize.Text="+"..amount.." coins   •   +"..Rules.income(id,data.counts[id]).."/s on display"
  port.Rotation=-12
  game:GetService("TweenService"):Create(port,TweenInfo.new(.42,Enum.EasingStyle.Back),{Rotation=0}):Play()
  burst(ui.reward)
 elseif msg then message(msg) end
end)
pl.CharacterRemoving:Connect(leave)
local function orient(char)
 local root=char:WaitForChild("HumanoidRootPart")
 if mode=="Home" then
  cam.CFrame=CFrame.lookAt(root.Position+Vector3.new(0,7,15),root.Position+Vector3.new(0,0,-4))
 end
end
pl.CharacterAdded:Connect(orient)
if pl.Character then task.spawn(orient,pl.Character) end
repeat
 R.Action:FireServer("Sync")
 task.wait(1)
until data
