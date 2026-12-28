local Rules = {}
Rules.origin = Vector3.new(0,10,2)
Rules.heroes = {
 -- Name, coat, visor, scarf, income per second, tier, silhouette
 {"Pip","ff672c","ffe767","ffe1b5",3,"Meadow","Fox"},
 {"Mallow","f7f0ef","75fbff","f55c8a",5,"Meadow","Hare"},
 {"Reef","1bd5d1","ffef94","2c65cf",10,"Canal","Fin"},
 {"Frost","94bbff","c8ffee","4752ce",15,"Canal","Fox"},
 {"Thorn","c56fff","fbff79","fa4aa4",26,"Summit","Fin"},
 {"Sol","ffbc24","ff74e3","d13a60",42,"Summit","Hare"}
}
Rules.gear={"Scout","Prism","Nova"}
Rules.cost={60,250}
Rules.depth={34,47,59,71,88,104,123,142,165,183,202,219}
function Rules.hero(id)
 return math.ceil(id/2)
end
function Rules.position(id,t)
 local phase=t*(.32+id%4*.07)+id*2.4
 local x=math.sin(phase+.43*math.sin(phase*2))*(id==1 and 7 or 19)
 return Vector3.new(x,3+.23*math.sin(t*3+id),-Rules.depth[id])
end
function Rules.income(id,copies)
 if not copies or copies<1 then return 0 end
 return Rules.heroes[id][5]+(copies-1)*math.ceil(Rules.heroes[id][5]*.25)
end
function Rules.rate(profile)
 local sum=0
 for _,id in profile.slots do sum+=Rules.income(id,profile.counts[id]) end
 return sum
end
function Rules.best(profile)
 local list={}
 for id,n in profile.counts do if n>0 then table.insert(list,id) end end
 table.sort(list,function(a,b)
  return Rules.income(a,profile.counts[a])>Rules.income(b,profile.counts[b])
 end)
 while #list>3 do table.remove(list) end
 profile.slots=list
end
-- Use the same fixed lens and analytic track for both sides. No client hit IDs.
function Rules.trace(ray,t,respawns,level)
 if typeof(ray)~="Vector3" or not (math.abs(ray.Magnitude-1)<.001 and ray.Z<-.4) then return end
 -- Front to back. Intersect the mask, robe and boots at their own depth.
 if ray.Z>-.72 or math.abs(ray.X)>.61 or ray.Y>.14 or ray.Y<-.49 then return end
 for i,z in Rules.depth do
  if (respawns[i] or 0)<=t then
   local delta=Rules.origin+ray*((-z-Rules.origin.Z)/ray.Z)-Rules.position(i,t)
   local width=if delta.Y>1 then 1.78 elseif delta.Y< -1 then 1.22 else 1.93
   if delta.Y>=-2.1 and delta.Y<=3.16 and math.abs(delta.X)<=width then return i end
  end
 end
end
return Rules
