local Rules=require(game.ReplicatedStorage.Starfall.Rules)
local Progress={}
function Progress.new()
 return {cash=0,level=1,range=76,counts={0,0,0,0,0,0},slots={},shots=0,auto=true}
end
function Progress.train(p)
 if p.range>=236 then return "Range mastered" end
 p.range+=20
 return "Range  +20  •  "..p.range.." studs"
end
function Progress.buy(p)
 local cost=Rules.cost[p.level]
 if not cost then return "Gear mastered" end
 if p.cash<cost then return "Earn "..(cost-p.cash).." more coins" end
 p.cash-=cost
 p.level+=1
 return Rules.gear[p.level].." equipped!"
end
function Progress.slot(p,id)
 if type(id)~="number" or not p.counts[id] or p.counts[id]==0 then return "Catch this spirit first" end
 local i=table.find(p.slots,id)
 if i then table.remove(p.slots,i)
 elseif #p.slots<3 then table.insert(p.slots,id)
 else return "Remove a spirit to free a stand" end
 p.auto=false
 return "Garden updated"
end
function Progress.catch(p,id)
 local hero=Rules.hero(id)
 local reward=math.floor(Rules.depth[id]/3)*p.level
 p.cash+=reward
 p.counts[hero]+=1
 p.shots+=1
 if p.auto then Rules.best(p) end
 return hero,reward
end
return Progress
