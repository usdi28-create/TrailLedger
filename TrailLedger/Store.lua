local _,a=...
a.records={Quest={},Npc={},Item={},Object={}}
a.plans,a.chapters,a.loadouts={},{},{}
function a.AddQuestPlan(key,list) a.plans[key]=list end
function a.AddSteps(list) for _,v in ipairs(list) do table.insert(a.chapters,v) end end
function a.AddGear(class,spec,list)
 a.loadouts[class]=a.loadouts[class] or {}
 a.loadouts[class][spec]=list
end
a.L=setmetatable({},{__index=function(_,k)return k end})
a.DUNGEON_REGISTRY={}
a.rewards,a.unlocks,a.services,a.hunts={},{},{},{}
function a.mapName(id)
 local m=id and C_Map.GetMapInfo(id)
 return m and m.name
end
function a.zone() return a.mapName(C_Map.GetBestMapForUnit("player")) or GetZoneText() or "" end
function a.item(id) return (a.records.Item[id] or {})[1] or C_Item.GetItemInfo(id) or ("Item #"..tostring(id)) end
function a.has(mask,flag) return not mask or mask==0 or not flag or math.floor(mask/flag)%2==1 end
function a.dataset()
 local db={Enum={raceMaskById={[95]=2^32,[96]=2^33}}}
 for i=1,26 do db.Enum.raceMaskById[i]=2^(i-1) end
 for kind,fields in pairs({
  Quest={name=1,startedBy=2,finishedBy=3,requiredLevel=4,questLevel=5,requiredRaces=6,requiredClasses=7,objectives=10,preQuestGroup=12,preQuestSingle=13,exclusiveTo=16,zoneOrSort=17},
  Npc={name=1,spawns=7},Object={name=1,spawns=4},Item={name=1,npcDrops=2,objectDrops=3}
 }) do
  local records=a.records[kind]
  local t={}
  for key,index in pairs(fields) do
   t[key]=function(id) local r=records[id] if r then return r[index] end end
  end
  t.GetAllIds=function() local ids={} for id in pairs(records) do ids[#ids+1]=id end table.sort(ids) return ids end
  db[kind]=t
 end
 return db
end
function a.skills()
 local out={}
 if GetProfessions and GetProfessionInfo then
  for _,i in pairs({GetProfessions()}) do
   local n,_,v,_,_,_,k=GetProfessionInfo(i)
   if n then out[n]=v if k then out[k]=v end end
  end
 end
 if GetNumSkillLines and GetSkillLineInfo then
  for i=1,GetNumSkillLines() do
   local n,h,_,v=GetSkillLineInfo(i)
   if n and not h then out[n]=v end
  end
 end
 for id,n in pairs({[171]="Alchemy",[164]="Blacksmithing",[333]="Enchanting",[202]="Engineering",[182]="Herbalism",[165]="Leatherworking",[186]="Mining",[393]="Skinning",[197]="Tailoring",[185]="Cooking",[129]="First Aid",[356]="Fishing"}) do out[id]=out[id] or out[n] end
 return out
end
function a.known(id)
 if IsPlayerSpell and IsPlayerSpell(id) then return true end
 if IsSpellKnown then return IsSpellKnown(id) end
end
-- Multi-spawn clusters stay packed until a location is actually requested.
local clusters=setmetatable({},{__mode="v"})
function a.unpackPoints(raw)
 if type(raw)~="string" then return raw end
 if clusters[raw] then return clusters[raw] end
 local pts={}
 for x,y in raw:gmatch("([%d.-]+),([%d.-]+)") do pts[#pts+1]={tonumber(x),tonumber(y)} end
 clusters[raw]=pts
 return pts
end
