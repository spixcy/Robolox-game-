local R=game.ReplicatedStorage.Starfall
local Rules=require(R.Rules)
local spirit=require(R.Spirit)
return function()
 local models={}
 local folder=Instance.new("Folder")
 folder.Name="Parade"
 folder.Parent=workspace
 for id in Rules.depth do models[id]=spirit(Rules.hero(id)) end
 game:GetService("RunService").RenderStepped:Connect(function()
  local now=workspace:GetServerTimeNow()
  for id,m in models do
   if (R:GetAttribute("Return"..id) or 0)>now then
    m.Parent=nil
   else
    m:PivotTo(CFrame.new(Rules.position(id,now))*CFrame.Angles(0,math.pi+.3*math.sin(now+id),.075*math.sin(now*4+id)))
    if not m.Parent then m.Parent=folder end
   end
  end
 end)
 return models
end
