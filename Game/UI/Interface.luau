local HUD={}
local ink,cloud,aqua,gold,pink,violet="121937","ffffff","27eed1","ffcd44","ff658a","9a86ff"
local rgb=Color3.fromHex
local U=UDim2.new
local function new(kind,parent,props)
 local obj=Instance.new(kind)
 for key,value in props do obj[key]=value end
 obj.Parent=parent
 return obj
end
local function frame(p,name,x,y,color,alpha)
 return new("Frame",p,{Name=name,AnchorPoint=Vector2.new(.5,.5),Position=x,Size=y,BorderSizePixel=0,
  BackgroundColor3=rgb(color or ink),BackgroundTransparency=alpha or 0})
end
local function rounded(o,r,color,t)
 new("UICorner",o,{CornerRadius=UDim.new(0,r)})
 if color then new("UIStroke",o,{Color=rgb(color),Thickness=t or 2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end
 return o
end
local function text(p,name,str,x,y,w,h,size,color)
 return new("TextLabel",p,{Name=name,Text=str,TextColor3=rgb(color or cloud),BackgroundTransparency=1,
  Font=Enum.Font.GothamBold,TextSize=size,Size=U(0,w,0,h),AnchorPoint=Vector2.new(.5,.5),Position=U(.5,x,.5,y)})
end
local function box(p,name,x,y,w,h,color)
 return rounded(frame(p,name,U(.5,x,.5,y),U(0,w,0,h),color or ink),14,"343f68")
end
local function button(p,name,str,x,y,w,h,color)
 local b=new("TextButton",p,{Name=name,Text=str,Font=Enum.Font.GothamBlack,TextSize=17,
  TextColor3=rgb(ink),Size=U(0,w,0,h),Position=U(.5,x,.5,y),AnchorPoint=Vector2.new(.5,.5),
  BackgroundColor3=rgb(color),AutoButtonColor=true})
 rounded(b,13,ink,3)
 new("UIGradient",b,{Rotation=90,Color=ColorSequence.new(rgb("ffffff"),rgb("e4d8fb"))})
 return b
end
local function preview(parent,hero,x,y,w,h)
 local v=new("ViewportFrame",parent,{Name="Portrait",BackgroundTransparency=1,Position=U(.5,x,.5,y),
  Size=U(0,w,0,h),AnchorPoint=Vector2.new(.5,.5),Ambient=rgb("faf4ff"),LightColor=rgb("ffeecc"),LightDirection=Vector3.new(1,-2,1)})
 local cam=new("Camera",v,{CFrame=CFrame.lookAt(Vector3.new(2,2,-12),Vector3.new(0,.85,0)),FieldOfView=34})
 v.CurrentCamera=cam
 hero.Parent=v
 return v
end
function HUD.build(gui,Rules,spirit)
 local ui={cards={}}
 local screen=frame(gui,"Screen",U(.5,0,.5,0),U(1,0,1,0),nil,1)
 local scaler=new("UIScale",screen,{})
 local function resize()
  local size=gui.AbsoluteSize
  local scale=math.clamp(math.min(size.X/1024,size.Y/610),.45,1.33)
  scaler.Scale=scale
  screen.Size=U(1/scale,0,1/scale,0)
 end
 gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
 resize()
 local home=frame(screen,"Home",U(.5,0,.5,0),U(1,0,1,0),nil,1)
 ui.home=home
 local title=box(home,"Title",0,0,326,62)
 title.Position=U(.5,0,0,42)
 text(title,"Logo","◆   STARFALL   /   RANGE",0,-10,300,26,20,gold)
 ui.hint=text(title,"Tip","Catch your first spirit",0,13,318,22,14)
 local left=box(home,"Wallet",0,0,204,78)
 left.Position=U(0,123,1,-60)
 ui.cash=text(left,"Coins","",0,-14,200,33,23,gold)
 ui.rate=text(left,"Rate","",0,14,200,24,15,aqua)
 local right=box(home,"Reach",0,0,204,78)
 right.Position=U(1,-123,1,-60)
 ui.range=text(right,"Range","",0,-14,202,30,21,aqua)
 ui.gear=text(right,"Gear","",0,14,200,23,14)
 ui.prompt=box(home,"Boundary",0,0,306,46)
 ui.prompt.Position=U(.5,0,1,-55)
 text(ui.prompt,"Step","CROSS THE LINE TO SCOPE",0,0,300,40,17,gold)
 ui.prompt.Visible=false
 for i,a in {{"Roster","Roster",aqua},{"Gear","Gear",violet},{"Train","Train  +20",gold}} do
  local b=button(home,a[1],a[2],0,0,131,45,a[3])
  b.Position=U(0,88,.5,(i-2)*56)
  ui[a[1]]=b
 end
 ui.mute=button(home,"Mute","SFX   ON",0,0,91,34,cloud)
 ui.mute.TextSize=13
 ui.mute.Position=U(1,-68,0,33)
 local scope=frame(screen,"Scope",U(.5,0,.5,0),U(1,0,1,0),nil,1)
 ui.scope=scope
 scope.Visible=false
 local mask=new("ScreenGui",gui.Parent,{Name="LensMask",ResetOnSpawn=false,ScreenInsets=Enum.ScreenInsets.None,DisplayOrder=1,Enabled=false})
 ui.mask=mask
 local glass=frame(mask,"Glass",U(.5,0,.5,0),U(1,0,1,0),nil,1)
 new("UIAspectRatioConstraint",glass,{AspectRatio=1})
 for _,s in {-1,1} do
  frame(glass,"Shade",U(.5+s*2,0,.5,0),U(3,0,1,0),ink,0)
  frame(glass,"Shade",U(.5,0,.5+s*2,0),U(4,0,3,0),ink,0)
  for i=0,159 do
   local y=(i+.5)/160
   local r=math.sqrt(y*(1-y))
   frame(glass,"Edge",U(.5+s*(.25+r/2),0,y,0),U(.5-r,1,1/160,1),ink,0)
  end
 end
 rounded(frame(glass,"Rim",U(.5,0,.5,0),U(.995,0,.995,0),nil,1),5000,aqua,4)
 for _,s in {-1,1} do
  frame(glass,"Hair",U(.5+s*.3,0,.5,0),U(.4,0,0,2))
  frame(glass,"Hair",U(.5,0,.5+s*.3,0),U(0,2,.4,0))
  for i=1,7 do
   frame(glass,"Tick",U(.5+s*(.1+.04*i),0,.5,0),U(0,2,0,i%2==0 and 14 or 8))
  end
 end
 rounded(frame(glass,"Reticle",U(.5,0,.5,0),U(0,24,0,24),nil,1),50,ink,2)
 rounded(frame(glass,"Dot",U(.5,0,.5,0),U(0,6,0,6),pink),50,cloud,1)
 ui.tap=new("TextButton",mask,{Name="Sight",BackgroundTransparency=1,Text="",Size=U(1,0,1,0)})
 ui.quit=button(scope,"Exit","Exit   [Q]",0,0,126,45,cloud)
 ui.quit.Position=U(0,93,1,-52)
 ui.fire=button(scope,"Fire","FIRE",0,0,134,68,pink)
 ui.fire.TextSize=25
 ui.fire.Position=U(1,-106,1,-77)
 ui.zoom=button(scope,"Zoom","Zoom   1×",0,0,124,46,aqua)
 ui.zoom.Position=U(0,93,.5,0)
 ui.readout=box(scope,"Readout",0,0,312,49)
 ui.readout.Position=U(.5,0,0,32)
 ui.status=text(ui.readout,"Info","",0,-9,310,20,16,aqua)
 text(ui.readout,"Help","Click to fire   •   Shift to steady",0,11,310,20,12)
 ui.feedback=box(scope,"Telemetry",0,0,270,38)
 ui.feedback.Position=U(.5,0,1,-40)
 ui.telemetry=text(ui.feedback,"Readout","",0,0,265,34,15,aqua)
 ui.hit=text(glass,"Hit","×",0,0,52,52,42,gold)
 ui.hit.Visible=false
 local shade=frame(screen,"Overlay",U(.5,0,.5,0),U(1,0,1,0),ink,.38)
 shade.Visible=false
 shade.Active=true
 ui.shade=shade
 local panel=box(shade,"Window",0,0,600,464)
 ui.heading=text(panel,"Header","",0,-194,480,38,24,gold)
 ui.close=button(panel,"Close","×",258,-194,44,40,pink)
 ui.roster=frame(panel,"Collection",U(.5,0,.5,0),U(1,0,1,0),nil,1)
 for id,h in Rules.heroes do
  local card=box(ui.roster,h[1],(id-1)%3*186-186,math.floor((id-1)/3)*159-81,170,146,"28345b")
  local port=preview(card,spirit(id),0,-31,90,80)
  local name=text(card,"Hero",h[1],0,16,170,22,15)
  local slot=button(card,"Equip","",0,46,145,31,aqua)
  slot.TextSize=13
  ui.cards[id]={name=name,port=port,slot=slot}
 end
 ui.best=button(ui.roster,"Best","Auto • equip best",0,191,280,46,gold)
 ui.shop=frame(panel,"Equipment",U(.5,0,.5,0),U(1,0,1,0),nil,1)
 for i,name in Rules.gear do
  local row=box(ui.shop,"Tier"..i,0,-114+(i-1)*99,528,84,"28345b")
  text(row,"Name","0"..i.."    "..name,-158,-6,185,36,22,({aqua,pink,gold})[i])
  text(row,"Area",({"Meadow   /   34–71","Canal   /   88–142","Summit   /   165–219"})[i],88,-12,278,26,17)
  text(row,"Perk",i.."× catch coins    •    "..(Rules.cost[i-1] or 0).." coins",88,13,278,25,14,aqua)
 end
 text(ui.shop,"Hint","Train range and upgrade gear to reach new spirits.",0,144,550,28,16)
 ui.buy=button(ui.shop,"Upgrade","",0,191,325,49,gold)
 local reward=box(screen,"Reward",0,0,318,354)
 reward.Visible=false
 ui.reward=reward
 text(reward,"Label","◆   SPIRIT CAUGHT   ◆",0,-145,300,30,19,gold)
 ui.winner=text(reward,"Result","",0,81,300,39,24)
 ui.prize=text(reward,"Value","",0,119,300,28,16,aqua)
 text(reward,"Hint","Tap to continue",0,149,300,24,13)
 ui.dismiss=new("TextButton",reward,{Name="Dismiss",BackgroundTransparency=1,Text="",Size=U(1,0,1,0),ZIndex=4})
 function ui.portrait(id)
  local old=reward:FindFirstChild("Portrait")
  if old then old:Destroy() end
  return preview(reward,spirit(id),0,-31,210,180)
 end
 ui.toast=box(screen,"Tip",0,0,354,44)
 ui.toast.Position=U(.5,0,.79,0)
 ui.message=text(ui.toast,"Message","",0,0,350,42,16,gold)
 ui.toast.Visible=false
 return ui
end
return HUD
