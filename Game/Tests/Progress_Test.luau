return function(t)
 local P=require(game.ServerScriptService.Starfall.Progress)
 local R=require(game.ReplicatedStorage.Starfall.Rules)
 local e=t.expect
 local platform=require(game.ServerScriptService.Starfall.Platform)
 t.test("eligibility excludes lobby and edges",function()
  e.truthy(platform.inside(Vector3.new(15,9,5)))
  e.falsy(platform.inside(Vector3.new(31,6,4)))
  e.falsy(platform.inside(Vector3.new(0,6,12)))
  e.falsy(platform.inside(Vector3.new(0,6,-2)))
 end)
 t.test("clear sky misses without assist",function()
  e.falsy(R.trace(Vector3.zAxis*-1,2,{},3))
 end)
 t.test("new profiles share no slots or currency",function()
  local a,b=P.new(),P.new()
  P.catch(a,1)
  e.equal(b.cash,0)
  e.equal(#b.slots,0)
  e.equal(b.counts[1],0)
 end)
 t.test("duplicate increases rate but uses one stand",function()
  local a=P.new()
  P.catch(a,1)
  P.catch(a,2)
  e.equal(#a.slots,1)
  e.equal(R.rate(a),4)
 end)
 t.test("auto selects top three and cannot place a locked spirit",function()
  local a=P.new()
  for i=1,7,2 do P.catch(a,i) end
  e.equal(R.rate(a),30)
  P.slot(a,2)
  P.slot(a,6)
  e.equal(#a.slots,2)
 end)
 t.test("purchase exact balance, no overdraft and no fourth tier",function()
  local a=P.new()
  a.cash=59
  P.buy(a)
  e.equal(a.cash,59)
  e.equal(a.level,1)
  a.cash=310
  P.buy(a)
  P.buy(a)
  P.buy(a)
  e.equal(a.level,3)
  e.equal(a.cash,0)
 end)
 t.test("training caps at 236",function()
  local a=P.new()
  for _=1,20 do P.train(a) end
  e.equal(a.range,236)
 end)
 t.test("invalid and backwards rays are rejected",function()
  for _,r in {true,{},Vector3.zero,Vector3.zAxis,Vector3.new(0/0,0,-1)} do
   e.falsy(R.trace(r,0,{},1))
  end
 end)
 t.test("center rays hit a visible surface",function()
  for i in R.depth do
   for time=1,10 do
    local dir=(R.position(i,time)-R.origin).Unit
    local hit=R.trace(dir,time,{},3)
    e.truthy(hit and hit<=i)
   end
  end
 end)
 t.test("shared cooldown blocks the captured target until expiry",function()
  local dir=(R.position(1,3)-R.origin).Unit
  e.truthy(R.trace(dir,3,{4},1)~=1)
  e.equal(R.trace(dir,3,{3},1),1)
 end)
end
