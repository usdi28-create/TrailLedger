local _,a=...
local Q=C_QuestLog
local function has(list,key)
 if not list then return true end
 for _,s in ipairs(list) do if s==key then return true end end
 return false
end
function a.match(s,t) return t=="" or (s and s:lower():find(t,1,true)) end
function a.inZone(r,t)
 for z in pairs(r.starts) do if a.match(z,t) then return true end end
end
function a.point(p,w)
 if w and w[1] and w[2] and w[3] then p.zone,p.x,p.y=a.mapName(w[1]),w[2],w[3] end
 return p
end
function a.init(db,race,sky,class)
 a.db,a.class,a.faction=db,class,UnitFactionGroup("player")
 a.side=a.faction:sub(1,1)
 a.skill=a.skills()
 local _,_,rid=UnitRace("player")
 a.mask=a.dataset().Enum.raceMaskById[rid]
 a.classID=select(3,UnitClass("player"))
 for _,k in ipairs({"skips","goals","visited","flights","queue","runs","notes","pets","bosses","recorded","custom"}) do db[k]=db[k] or {} end
 db.style=db.style or "balanced"
 db.budget=db.budget or 100
 db.visited[a.zone()]=true
 a.previous=db.last
 if db.version~=3 then db.index=nil db.version=3 end
 local steps={}
 local function accept(r)
  return (not r.faction or r.faction==a.faction or r.faction=="Both") and has(r.classes,class) and has(r.races,sky and "Skyborne" or race)
 end
 a.accept=accept
 for _,c in ipairs(a.chapters) do
  if accept(c) then
   local list=a.plans[c.id]
   if list then
    for i,r in ipairs(list) do
     if accept(r) then
      local q=r.quest
      local p={key=c.id.."/"..i,level=c.min,act=r.act,title=(q and q[1]) or c.title,
       body=r.text or r.npc or c.title,id=q and q[2],objective=r.act~="accept",chapter=c.title,order=#steps+1}
      steps[#steps+1]=a.point(p,r.wp)
     end
    end
   elseif c.kind=="class" or c.kind=="zone" then
    local q=c.quests and c.quests[1]
    steps[#steps+1]=a.point({key=c.id,level=c.min,title=c.title,body=c.text,id=q and q[2],order=#steps+1},c.wp and c.wp[1])
   end
  end
 end
 local old=a.route(a.side=="H",race,sky,class)
 local seen={}
 for _,r in ipairs(steps) do if r.id then seen[r.id]=true end end
 for _,r in ipairs(old) do
  if not r.id or not seen[r.id] then
   r.order=#steps+1 r.key="guide/"..r.order steps[#steps+1]=r
  end
 end
 table.sort(steps,function(x,y) if x.level==y.level then return x.order<y.order end return x.level<y.level end)
 a.steps=steps
 a.prepare()
 a.network()
 return steps
end
function a.finished(p)
 if not p then return false end
 if p.id then
  if Q.IsQuestFlaggedCompleted(p.id) or a.db.skips[p.id] then return true end
  if Q.IsOnQuest(p.id) then
   return p.act=="accept" or (p.act and p.act~="turnin" and Q.IsComplete(p.id))
  end
 elseif p.act=="go" and p.zone==a.zone() and p.x then
  local m=C_Map.GetBestMapForUnit("player")
  local pos=m and C_Map.GetPlayerMapPosition(m,"player")
  if pos then local x,y=pos:GetXY() return (100*x-p.x)^2+(100*y-p.y)^2<0.25 end
 end
 return false
end
-- XP, equipment, unlocks, group content, value, exploration, proximity.
a.styles={
 balanced={1,2,2,1,1,1,1},speed={4,0,1,-2,0,0,2},completionist={0,0,4,1,0,0,.4},
 equipment={0,7,1,2,0,0,.8},dungeon={0,1,2,9,0,0,.5},economic={0,0,0,0,8,0,1},
 exploration={0,0,0,0,0,9,.1},custom={1,1,1,1,1,1,1}}
function a.rate(p,active,ready)
 local db=a.db
 local w=db.style=="custom" and db.custom or a.styles[db.style]
 if not w or #w~=7 then w=a.styles.balanced end
 local id=p.id
 local xp=(a.QUEST_XP[id] or {})[2] or 0
 local cash,gear=0,0
 local prizes={}
 for _,item in ipairs(a.rewards[id] or {}) do
  local r=a.records.Item[item] or {}
  if db.goals[item] then gear=5 end
  if #prizes<3 then prizes[#prizes+1]=a.item(item) end
  local name,_,_,_,_,_,_,_,_,_,value=C_Item.GetItemInfo(item)
  cash=math.max(cash,value or 0)
  if name and (r[12]==2 or r[12]==4) then
   local _,gain=a.compare(item,a.profile(db))
   if gain>0 then gear=math.max(gear,2) end
  end
 end
 local level=UnitLevel("player")
 local unlock=math.min(3,a.unlocks[id] or 0)
 local group=a.instanceFor[id]
 local grouped=IsInGroup and IsInGroup()
 local diff=math.max(0,(p.level or level)-level-(grouped and 3 or 1))
 local distance=p.distance or 10000
 if distance>=100000 then distance=4200 else distance=math.min(distance,6000) end
 local bonus=w[1]*math.min(4,xp/(level*50))+w[2]*gear+w[3]*unlock+w[4]*(group and (grouped and 2 or 1) or 0)+w[5]*math.min(4,cash/1000)+w[6]*(p.zone and not db.visited[p.zone] and 2 or 0)
 p.rank=distance*w[7]+diff*450-bonus*110-(ready and 450 or active and 120 or 0)
 local reason={db.style,xp.." base XP"}
 if unlock>0 then reason[#reason+1]="chain opener" end
 if group then reason[#reason+1]=group end
 if gear>0 then reason[#reason+1]=gear==5 and "wishlist" or "possible upgrade" end
 if cash>0 then reason[#reason+1]=a.money(cash).." best sale" end
 if diff>0 then reason[#reason+1]="high level" end
 p.note=p.note.."\n"..table.concat(reason," • ")
 if #prizes>0 then p.body=p.body.."\nRewards: "..table.concat(prizes,", ") end
end
function a.questCard(id)
 local row=a.byID[id]
 if not row then return {title=(a.records.Quest[id] or {})[1] or ("Quest #"..id),body="Not indexed for this character.",note="Check class, race and database status."} end
 local p=a.detail(row)
 local text=(a.records.Quest[p.id] or {})[8]
 if text and text[1] and not Q.IsOnQuest(p.id) then p.body=p.body.."\n"..text[1] end
 return p
end
function a.count(id)
 if C_Item.GetItemCount then return C_Item.GetItemCount(id) or 0 end
 return GetItemCount and GetItemCount(id) or 0
end
local aliases={["Excavation Site"]="Excavation Site: Wetlands",["Sunken Temple"]="The Temple of Atal'Hakkar",
 ["Stratholme • Main Gate"]="Stratholme: Living",["Stratholme • Service Gate"]="Stratholme: Undead"}
function a.prepare()
 a.instanceFor={}
 for _,d in ipairs(a.dungeons) do
  local key=aliases[d.title] or d.title:gsub(" • ",": ")
  d.info=a.DUNGEON_REGISTRY[key]
  d.mapData=a.DUNGEON_MAPS[key]
  d.paths=a.DUNGEON_ROUTES[key]
  d.instance=d.mapData and d.mapData.map
  if not d.instance then
   for id,v in pairs(a.instances) do if key:find(v.name,1,true) then d.instance=id break end end
  end
  for _,q in ipairs(d.info and d.info.quests or {}) do if q.id then a.instanceFor[q.id]=d.title end end
 end
 for id,v in pairs(a.curated) do
  local r=a.data[id] or {}
  for k,x in pairs(v) do r[k]=x end
  a.data[id]=r
 end
 for id,n in pairs(a.records.Npc) do
  local tag=n[14] or ""
  if n[7] and (not n[13] or n[13]:find(a.side,1,true)) and (tag:find("Trainer") or tag:find("Stable Master") or tag:find("Merchant") or tag:find("Supplies") or tag:find("Innkeeper") or n[6]==2 or n[6]==4) then
   for area,pts in pairs(n[7]) do
    pts=a.unpackPoints(pts)
    local z=a.area(area)
    if z~="" and pts[1] and pts[1][1]>0 then
     a.services[z]=a.services[z] or {}
     table.insert(a.services[z],{title=n[1],body=(n[6]==2 or n[6]==4) and "Rare • "..tag or tag,zone=z,x=pts[1][1],y=pts[1][2],level=n[4]})
    end
   end
  end
 end
end
function a.dungeon(d,mode)
 local list={}
 local info=d.info or {}
 local function add(p) list[#list+1]=p end
 local done,total,held=0,0,0
 local seen={}
 for _,q in ipairs(info.quests or {}) do
  if q.id and a.byID[q.id] and (not q.faction or q.faction=="Both" or q.faction==a.faction) then
   total=total+1
   if Q.IsQuestFlaggedCompleted(q.id) then done=done+1 elseif Q.IsOnQuest(q.id) then held=held+1 end
   if mode=="quests" or (mode=="prep" and not Q.IsQuestFlaggedCompleted(q.id)) then
    local p=a.questCard(q.id)
    local r=a.data[q.id]
    if p.id==q.id and not Q.IsOnQuest(q.id) and r and r.map and r.x and r.y then a.point(p,{r.map,r.x,r.y}) end
    if not seen[p.id or q.id] then
     p.body=p.body.."\n"..(q.pickup or "").." • "..(q.turnin or "")
     add(p) seen[p.id or q.id]=true
    end
   end
  end
 end
 if mode=="prep" then
  table.sort(list,function(x,y) return (x.rank or 1e6)<(y.rank or 1e6) end)
  for _,r in ipairs(a.access[d.instance] or {}) do
   local id=type(r.quest)=="table" and r.quest[a.faction] or r.quest
   local ok=r.item and a.count(r.item)>0
   local p=type(id)=="number" and not ok and a.questCard(id) or {}
   p.title=r.title or (r.item and a.item(r.item)) or r.kind
   p.body=r.text.."\n"..(p.body or "")
   p.note=ok and "In bags" or (r.kind.." • "..(p.note or r.drop or "Check access"))
   table.insert(list,1,p)
  end
  local free,ammo,total=a.supplies()
  local role={}
  if UnitGroupRolesAssigned and IsInGroup() then
   for _,u in ipairs({"player","party1","party2","party3","party4"}) do local x=UnitGroupRolesAssigned(u) if x and x~="NONE" then role[x]=(role[x] or 0)+1 end end
  end
  local supply=free.."/"..total.." general slots open"..(a.class=="HUNTER" and " • "..ammo.." ammunition" or "")
  if next(role) then supply=supply.."\n"..(role.TANK or 0).." tanks • "..(role.HEALER or 0).." healers • "..(role.DAMAGER or 0).." damage" end
  table.insert(list,1,{title="Readiness",body=supply.."\n"..(GetBindLocation and ("Hearthstone: "..GetBindLocation()) or ""),note="Check keys and prerequisites on the next pages."})
  table.insert(list,1,{title=d.title,body=d.body.."\n"..(info.description or ""),note=("%s suggested • %d/%d done • %d active • %d recorded runs"):format(info.level or d.level,done,total,held,a.db.runs[d.title] or 0)})
  add({title="Route and loot",body="Use /trail plan to queue available pickups and the entrance. /trail diagram shows the boss route. /trail drops lists loot."})
  add({title="Entrance • "..d.title,zone=d.zone,x=d.x,y=d.y,body="Check supplies, party readiness and open bag space. After the run revisit /trail quests for turn-ins."})
 end
 if mode=="drops" or mode=="bosses" then
  for bi,b in ipairs(info.bosses or {}) do
   if mode=="drops" then
    for _,id in ipairs(a.RECIPE_BOSS_DROPS[b.npcID] or {}) do add({title=a.item(id),item=id,body=b.name.." • Profession recipe",zone=d.zone,x=d.x,y=d.y}) end
    for _,r in ipairs(b.loot or {}) do add({title=r[2],item=r[1],body=b.name.." • "..(r[3] or ""),zone=d.zone,x=d.x,y=d.y}) end
   else
    local lines={}
    local m=d.mapData
    for _,pt in ipairs(m and m.bosses or {}) do
     if pt[1]==b.name and m.bounds then
      local x,y,u,v=unpack(m.bounds)
      lines[#lines+1]=("Dungeon diagram %.0f, %.0f"):format(100*(pt[2]-x)/(u-x),100*(pt[3]-y)/(v-y))
     end
    end
    for _,t in ipairs(a.tactics[d.instance] or {}) do if t.boss==b.name then lines[#lines+1]=t.summary end end
    for _,s in ipairs((a.BOSS_ABILITIES[d.title] or {})[b.name] or {}) do lines[#lines+1]=s[2] end
    if #lines==0 then lines[1]=d.body end
    add({title=bi..". "..b.name,body=table.concat(lines,"\n"),note=a.db.bosses[b.name] and "Defeated" or "Check /trail drops for loot"})
   end
  end
 end
 return list
end

function a.supplies(slotsOnly)
 local free,ammo,total,specialFree,specialTotal=0,0,0,0,0
 for bag=0,4 do
  local slots=C_Container.GetContainerNumSlots(bag) or 0
  local n,kind=C_Container.GetContainerNumFreeSlots(bag)
  if not kind or kind==0 then
   total=total+slots
   free=free+(n or 0)
  else
   specialTotal=specialTotal+slots
   specialFree=specialFree+(n or 0)
  end
  if not slotsOnly and a.class=="HUNTER" then
   for slot=1,slots do
    local item=C_Container.GetContainerItemInfo(bag,slot)
    if item then
     local _,_,_,_,_,class=C_Item.GetItemInfoInstant(item.itemID)
     if class==6 then ammo=ammo+(item.stackCount or 1) end
    end
   end
  end
 end
 return free,ammo,total,specialFree,specialTotal
end
function a.opportunities(zone)
 local out={}
 local free,ammo=a.supplies()
 if free<4 then out[#out+1]="Visit a vendor before collecting more items" end
 if a.class=="HUNTER" and UnitLevel("player")>=10 and ammo<200 then out[#out+1]="Check ammunition • "..ammo.." in bags" end
 for _,r in ipairs(a.dungeons) do
  if r.zone==zone and not a.db.checked[r.title] and math.abs(r.level-UnitLevel("player"))<=4 then out[#out+1]=r.title.." • /trail dungeons "..r.title end
 end
 for name,v in pairs(a.GATHER_GUIDE) do
  local skill=a.skill[name]
  if skill then
   for _,r in ipairs(v.steps or {}) do
    if r[1]<=skill and r[2]>skill then
     for _,s in ipairs(r[a.side] or r.B or {}) do if s==zone then out[#out+1]=name.." "..skill.." • /trail gather "..name end end
    end
   end
  end
 end
 for _,f in ipairs(a.MAP_LANDMARKS.flight) do
  if f[4]:find(a.side) and zone==a.mapName(f[1]) and not a.db.flights[a.flightKey(f)] then
   out[#out+1]="Check flight path • "..f[5]
   break
  end
 end
 return out
end
function a.localGear(z)
 local result,seen={},{}
 for _,packed in ipairs(a.drops[z] or {}) do
  local id,npc=math.floor(packed/1000000),packed%1000000
  local r=a.records.Item[id]
  local level=r[10] or 0
  if not seen[id] and (r[12]==2 or r[12]==4) and level<=UnitLevel("player")+2 and level>=UnitLevel("player")-5 then
   seen[id]=true
   local gain=0
   if C_Item.IsItemDataCachedByID and C_Item.IsItemDataCachedByID(id) then local _,v=a.compare(id,a.profile(a.db)) gain=v end
   if gain>0 or a.db.goals[id] then
    local n=a.records.Npc[npc]
    local row={item=id,title=r[1],body="Local drop • "..n[1],level=level}
    for k,pts in pairs(n[7] or {}) do
     if a.area(k)==z then local p=a.unpackPoints(pts)[1] if p and p[1]>0 then row.zone,row.x,row.y=z,p[1],p[2] end end
    end
    result[#result+1]=row
   end
  end
 end
 return result
end
