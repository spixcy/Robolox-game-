local Rules=require(script.Parent.Rules)
local C,A=CFrame.new,CFrame.Angles
return function(id)
 local name,coat,lens,scarf,_,_,typeName=table.unpack(Rules.heroes[id])
 local m=Instance.new("Model")
 m.Name=name
 local function block(label,x,y,z,w,h,d,c,tilt,lit)
  local p=Instance.new("Part")
  p.Name=label
  p.Size=Vector3.new(w,h,d)
  p.CFrame=C(x,y,z)*A(0,0,tilt or 0)
  p.Anchored=true
  p.CanQuery=false
  p.CanTouch=false
  p.CanCollide=false
  p.Material=lit and Enum.Material.Neon or Enum.Material.SmoothPlastic
  p.Color=Color3.fromHex(c)
  p.Parent=m
  return p
 end
 local ink="171931"
 local gilt="ffb545"
 m.PrimaryPart=block("Robe",0,0,0,2.25,2.1,1.65,coat)
 block("Sash",0,-.48,0,2.4,.42,1.8,ink)
 block("Clasp",0,-.47,-.93,.54,.54,.25,gilt,.78)
 block("Hood",0,1.87,0,3.35,2.44,2.43,coat)
 block("Mask",0,1.77,-1.13,2.93,1.52,.43,ink)
 block("Gem",0,2.73,-1.31,.59,.59,.2,scarf,.78)
 block("Cowl",0,.75,-.1,2.79,.49,2.32,scarf,-.08)
 block("Ribbon",1.5,.1,.99,2.65,.58,.3,scarf,-.45)
 for _,s in {-1,1} do
  block("Boot",.66*s,-1.48,0,.97,1.05,1.34,ink,.11*s)
  block("Sock",.66*s,-1.21,0,.99,.27,1.39,scarf,.11*s)
  block("Sleeve",1.45*s,-.09,0,.86,1.55,1.52,coat,.24*s)
  block("Cuff",1.57*s,-.61,-.04,.95,.33,1.56,gilt,.24*s)
  block("Glove",1.68*s,-.98,0,.73,.62,1.08,ink,.24*s)
  block("Eye",.68*s,1.85,-1.38,.37,.67,.12,lens,-.08*s,true)
  block("Cheek",1.1*s,1.34,-1.38,.35,.13,.14,scarf)
  if typeName=="Fin" then
   for k=0,2 do block("Scale",s*(1.9-.18*k),1.7+.53*k,0,1,.62,1,scarf,.45*s) end
  else
   local h=typeName=="Hare" and 2.25 or 1.27
   block("Ear",s*1.14,2.8+h*.36,0,.86,h,1,coat,-s*.28)
   block("Lining",s*1.14,2.8+h*.36,-.53,.43,h*.71,.12,scarf,-s*.28)
  end
 end
 return m
end
