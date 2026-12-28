-- Static stowed blaster. Anchor the same assembly for display in the gear shop.
return function(parent,base,level,joint)
 local model=Instance.new("Model")
 model.Name="Starcaster"
 local accent=({"16fadd","ff67bc","ffd632"})[level]
 local function add(x,y,w,h,d,color,tilt)
  local p=Instance.new("Part")
  p.Name="Casing"
  p.Color=Color3.fromHex(color)
  p.Material=color==accent and Enum.Material.Neon or Enum.Material.SmoothPlastic
  p.Size=Vector3.new(w,h,d)
  p.CFrame=base*CFrame.new(x,y,0)*CFrame.Angles(0,0,tilt or 0)
  p.Massless=true
  p.CanCollide=false
  p.CanTouch=false
  p.CanQuery=false
  p.Anchored=joint==nil
  p.Parent=model
  if joint then
   local weld=Instance.new("WeldConstraint")
   weld.Part0=joint
   weld.Part1=p
   weld.Parent=p
  end
 end
 local dark="182244"
 add(0,0,3,.55,.52,dark)
 add(.1,.07,1.84,.55,.58,"f5f9ff")
 add(-1.65,0,.76,.72,.55,dark)
 add(-1.87,0,.18,.73,.57,accent)
 add(1.8,.04,1.7,.25,.26,dark)
 add(2.57,.04,.5,.49,.5,accent)
 add(-.68,-.53,.4,.93,.4,dark,-.24)
 add(0,.48,.32,.35,.4,dark)
 add(0,.7,1.27,.37,.36,dark)
 add(.59,.7,.22,.51,.5,accent)
 for i=1,level do add(i*.27-.35,0,.15,.4,.61,accent,.25) end
 model.Parent=parent
 return model
end
