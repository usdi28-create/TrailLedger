local _,a=...
-- Keep diagnostics available even if a later module fails to load.
local function dispatch(msg)
 if not a.command or not a.started then
  print("Trail Ledger startup incomplete. "..(a.startError or "Check Lua errors with /console scriptErrors 1 and /reload."))
  return
 end
 a.command(msg or "")
end
local function register()
 local key="TRAILLEDGER"
 if SlashCmdList[key] or _G["SLASH_"..key.."1"] then key="TRAILLEDGERFOREVER" end
 if SlashCmdList[key] or _G["SLASH_"..key.."1"] then return end
 local used={}
 for k,v in pairs(_G) do
  if type(k)=="string" and k:match("^SLASH_.+%d+$") and type(v)=="string" and not (issecretvalue and issecretvalue(v)) then
   used[v:lower()]=true
  end
 end
 local n=0
 for _,alias in ipairs({"/trail","/trailledger"}) do
  if not used[alias] and not (hash_SlashCmdList and hash_SlashCmdList[alias:upper()]) then
   n=n+1
   _G["SLASH_"..key..n]=alias
   a.alias=a.alias or alias
  end
 end
 if n>0 then SlashCmdList[key]=dispatch end
end
register()
a.colors={
 ink={.105,.066,.058}, cedar={.224,.119,.088}, clay={.34,.17,.115},
 ochre={1,.755,.36}, turquoise={.34,.90,.84}, sand={1,.928,.80},
 muted={.86,.756,.65}, teal={.034,.275,.265}, rust={.69,.30,.17}
}
function a.paint(texture,color,alpha)
 texture:SetColorTexture(color[1],color[2],color[3],alpha or 1)
end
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
local names={[171]="Alchemy",[164]="Blacksmithing",[333]="Enchanting",[202]="Engineering",
 [182]="Herbalism",[165]="Leatherworking",[186]="Mining",[393]="Skinning",
 [197]="Tailoring",[185]="Cooking",[129]="First Aid",[356]="Fishing",[633]="Lockpicking"}
function a.skills()
 local out={}
 local function record(name,value,id)
  local rank=tonumber(value)
  if not name or not rank or rank<=0 then return end
  if name=="Herb Gathering" then name="Herbalism" end
  out[name]=math.max(out[name] or 0,rank)
  if id then out[id]=math.max(out[id] or 0,rank) end
 end
 if GetProfessions and GetProfessionInfo then
  local ok,list=pcall(function() return {GetProfessions()} end)
  if ok then
   for _,i in pairs(list) do
    local good,n,_,rank,_,_,_,id=pcall(GetProfessionInfo,i)
    if good then record(n,rank,id) end
   end
  end
 end
 if GetNumSkillLines and GetSkillLineInfo then
  for i=1,GetNumSkillLines() or 0 do
   local n,header,_,rank=GetSkillLineInfo(i)
   if not header then record(n,rank) end
  end
 end
 for id,n in pairs(names) do
  local rank=out[id] or out[n]
  if rank then out[id],out[n]=rank,rank end
 end
 return out
end
function a.money(copper)
 local n=math.floor(copper or 0)
 return ("%dg %02ds %02dc"):format(math.floor(n/10000),math.floor(n/100)%100,n%100)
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
