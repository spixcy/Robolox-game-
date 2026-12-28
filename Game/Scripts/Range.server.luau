local Players=game:GetService("Players")
local R=game.ReplicatedStorage.Starfall
local Rules=require(R.Rules)
local Progress=require(script.Parent.Progress)
local spirit=require(R.Spirit)
local lens=require(R.Lens)
local world=workspace.Starfall
local plots=world.Gardens
local profiles,owners,respawns={},{},{}
local function send(player,message,hero,coins)
 local p=profiles[player]
 R.State:FireClient(player,p.data,message,hero,coins)
end
local function plot(player)
 local p=profiles[player]
 local i=p.plot
 if not i then return end
 local sign=plots["Lot"..i].Tag.Title
 sign.Text=player.DisplayName.."   •   +"..Rules.rate(p.data).."/s"
 p.display:ClearAllChildren()
 for j,id in p.data.slots do
  local m=spirit(id)
  m:ScaleTo(1.18+math.min(.42,(p.data.counts[id]-1)*.055))
  m:PivotTo(CFrame.new(i*32-80+(j-2)*9,8,56))
  m.Parent=p.display
 end
end
local function assign(player)
 local p=profiles[player]
 for i=1,4 do
  if not owners[i] then
   p.plot=i
   owners[i]=player
   p.display=Instance.new("Folder")
   p.display.Name="Display"..i
   p.display.Parent=plots
   plot(player)
   break
  end
 end
end
local function equip(player)
 local char=player.Character
 if not char then return end
 local torso=char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
 if not torso then return end
 if char:FindFirstChild("Starcaster") then char.Starcaster:Destroy() end
 lens(char,torso.CFrame*CFrame.new(0,0,.94)*CFrame.Angles(0,0,.8),profiles[player].data.level,torso)
end
local function join(player)
 if profiles[player] then return end
 profiles[player]={data=Progress.new(),last=0,fire=0,train=0}
 assign(player)
 local function loaded(char)
  char:WaitForChild("HumanoidRootPart",10)
  task.wait(.25)
  if profiles[player] and player.Character==char then equip(player) end
 end
 player.CharacterAdded:Connect(loaded)
 if player.Character then task.spawn(loaded,player.Character) end
end
Players.PlayerAdded:Connect(join)
for _,pl in Players:GetPlayers() do join(pl) end
Players.PlayerRemoving:Connect(function(player)
 local p=profiles[player]
 profiles[player]=nil
 if p and p.plot then
  owners[p.plot]=nil
  p.display:Destroy()
  plots["Lot"..p.plot].Tag.Title.Text="OPEN  /  0"..p.plot
  for other,v in profiles do if not v.plot then assign(other) break end end
 end
end)
local function active(player)
 local c=player.Character
 local hum=c and c:FindFirstChildOfClass("Humanoid")
 local root=c and c:FindFirstChild("HumanoidRootPart")
 if hum and hum.Health>0 and root and (root.Position-Vector3.new(0,4,32)).Magnitude<95 then return root end
end
local function train(player)
 local p=profiles[player]
 if not p or os.clock()<p.train or not active(player) then return end
 p.train=os.clock()+.55
 send(player,Progress.train(p.data))
end
for _,prompt in world.LaunchDeck:GetDescendants() do
 if prompt:IsA("ProximityPrompt") then
  prompt.Triggered:Connect(function(player)
   local root=active(player)
   if not root or (root.Position-prompt.Parent.Position).Magnitude>13 then return end
   if prompt.Name=="Practice" then train(player)
   else R.Menu:FireClient(player,prompt.Parent.Name=="GearPrompt" and "Gear" or "Roster") end
  end)
 end
end
R.Action.OnServerEvent:Connect(function(player,action,arg)
 local p=profiles[player]
 if not p or os.clock()<p.last then return end
 p.last=os.clock()+.07
 local data=p.data
 if action=="Sync" then send(player) return end
 if not active(player) then return end
 if action=="Train" then train(player)
 elseif action=="Fire" then
  if os.clock()<p.fire then return end
  p.fire=os.clock()+.65
  local now=workspace:GetServerTimeNow()
  local id=Rules.trace(arg,now,respawns,data.level)
  if not id then send(player,"Missed • aim at a spirit") return end
  if Rules.depth[id]>data.range then send(player,"Out of range • train to reach "..Rules.depth[id]) return end
  local required=math.ceil(id/4)
  if required>data.level then send(player,"Upgrade to "..Rules.gear[required].." gear") return end
  respawns[id]=now+4
  R:SetAttribute("Return"..id,respawns[id])
  local hero,coins=Progress.catch(data,id)
  plot(player)
  send(player,"Capture",hero,coins)
 elseif action=="Buy" then
  local old=data.level
  local result=Progress.buy(data)
  if data.level~=old then equip(player) end
  send(player,result)
 elseif action=="Slot" then
  local message=Progress.slot(data,arg)
  plot(player)
  send(player,message)
 elseif action=="Best" then
  Rules.best(data)
  data.auto=true
  plot(player)
  send(player,"Best spirits auto-equipped")
 end
end)
while task.wait(1) do
 for player,p in profiles do
  local rate=Rules.rate(p.data)
  if rate>0 and player.Presence==Enum.PlayerPresence.Connected then
   p.data.cash+=rate
   send(player)
  end
 end
end
