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
 local x=math.sin(t*(.42+.06*(id%4))+id*2.4)*(id==1 and 7 or 20)
 return Vector3.new(x,3+.45*math.sin(t*3+id),-Rules.depth[id])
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
 local winner,closest=nil,math.huge
 for i,z in Rules.depth do
  if (respawns[i] or 0)<=t then
   local v=Rules.position(i,t)-Rules.origin
   local along=ray:Dot(v)
   local miss=(v-ray*along).Magnitude
   -- Within each hit volume, pick the closest center on screen.
   if along>0 and miss<=2.9+level*.25+z*.002 and miss/along<closest then
    winner,closest=i,miss/along
   end
  end
 end
 return winner
end
return Rules
