local _,a=...
local graph,maps,cache={},{},{}
local function edge(src,dest,x,y,kind)
 if not src or not dest or src==dest then return end
 local zone=a.mapName(dest)
 local from=a.mapName(src)
 if not from or not zone then return end
 maps[zone],maps[from]=dest,src
 graph[src]=graph[src] or {}
 table.insert(graph[src],{dest=dest,x=x,y=y,via=kind.." → "..zone})
end
function a.network()
 graph,maps,cache={},{},{}
 for _,r in ipairs(a.ZONE_TRANSITIONS) do edge(r[1],r[4],r[2],r[3],"Road") end
 for _,kind in ipairs({"ship","air","zeppelin","tram"}) do
  for _,r in ipairs(a.MAP_LANDMARKS[kind]) do
   local fixed=kind=="zeppelin" or kind=="tram"
   if (fixed and a.side==(kind=="tram" and "A" or "H")) or (not fixed and r[4]:find(a.side)) then
    for j=fixed and 4 or 5,#r do
     local route=a.TRANSPORT_TIMES.at[r[1]..":"..r[j]]
     if route then edge(r[1],route.map,r[2],r[3],kind) end
    end
   end
  end
 end
 for _,r in ipairs({{1411,45.5,12.5,1454},{1454,52,86,1411},{1420,62,65,1458},{1458,66,1,1420},{1429,32,49,1453},{1453,73,90,1429},{1426,53,35,1455},{1455,16,84,1426}}) do edge(r[1],r[4],r[2],r[3],"Gate") end
 local nodes=a.db.recorded
 for _,id in ipairs({1411,1412,1413,1416,1420,1429,1434,1453,1454,1455,1456,1457,1458,2521,2548}) do local s=a.mapName(id) if s then maps[s]=id end end
 for id,r in pairs(nodes) do
  for dest in pairs(a.FLIGHT_PATHS[id] or {}) do
   if nodes[dest] then edge(r.map,nodes[dest].map,r.x,r.y,"Fly "..nodes[dest].name) end
  end
 end
end
function a.leg(map,zone)
 local dest=maps[zone]
 if not dest or dest==map then return end
 if cache[map] then return cache[map][dest] end
 local first,queue={[map]=true},{map}
 local i=1
 while i<=#queue do
  local id=queue[i] i=i+1
  for _,e in ipairs(graph[id] or {}) do
   if not first[e.dest] then
    first[e.dest]=id==map and e or first[id]
    queue[#queue+1]=e.dest
   end
  end
 end
 cache[map]=first
 return first[dest]
end
local function taxi()
 if not NumTaxiNodes or not TaxiNodeGetType or not TaxiNodeName then return end
 local m=C_Map.GetBestMapForUnit("player")
 local pos=m and C_Map.GetPlayerMapPosition(m,"player")
 if not pos then return end
 local x,y=pos:GetXY()
 x,y=x*100,y*100
 for _,p in ipairs(a.MAP_LANDMARKS.flight) do
  if m==p[1] and (p[2]-x)^2+(p[3]-y)^2<4 then a.db.flights[a.flightKey(p)]=true end
 end
 for j=1,NumTaxiNodes() do
  if TaxiNodeGetType(j)=="CURRENT" then
   local name=TaxiNodeName(j)
   local id=a.FLIGHT_NODES[name]
   if id then a.origin=id a.db.recorded[id]={name=name,map=m,x=x,y=y} a.network() end
   break
  end
 end
end
local hooked=false
local function configureFlight()
 if not a.db.flightTimer then a.arrival=nil return end
 if hooked or not hooksecurefunc or not TakeTaxiNode or not TaxiNodeName then return end
 hooked=pcall(hooksecurefunc,"TakeTaxiNode",function(i)
  if not a.db.flightTimer or not a.origin then return end
  local id=a.FLIGHT_NODES[TaxiNodeName(i)]
  local dist=(a.FLIGHT_PATHS[a.origin] or {})[id]
  if dist then
   local duration=type(dist)=="number" and dist/32 or dist[1]/32+dist[2]/1000
   a.arrival=GetTime()+duration
  end
 end)
end
local peers={}
local prefix="TrailLedger3"
local function party()
 return a.db and a.db.share and IsInGroup() and not IsInRaid() and C_ChatInfo
end
function a.broadcast()
 if not party() then return end
 local ids={}
 for i=1,C_QuestLog.GetNumQuestLogEntries() do
  local r=C_QuestLog.GetInfo(i)
  if r and r.questID and not r.isHeader and #ids<25 then ids[#ids+1]=r.questID end
 end
 local p=a.current or {}
 local dungeon=a.dungeons[a.db.lastDungeon]
 local missing,goals={},{}
 if dungeon and dungeon.info then
  for _,q in ipairs(dungeon.info.quests or {}) do
   local row=a.byID[q.id]
   if row and not C_QuestLog.IsOnQuest(q.id) and not C_QuestLog.IsQuestFlaggedCompleted(q.id) and #missing<4 then
    missing[#missing+1]=a.missing(row) or q.id
   end
  end
 end
 for id in pairs(a.db.goals) do if #goals<3 then goals[#goals+1]=id end end
 local msg=table.concat({UnitLevel("player"),a.db.index or 0,p.id or 0,a.db.lastDungeon or 0,table.concat(missing,","),table.concat(goals,","),table.concat(ids,",")},";")
 if #msg<=250 then C_ChatInfo.SendAddonMessage(prefix,msg,"PARTY") end
end
function a.partyPages()
 local out={{title="Party progress",body=a.db.share and "Enabled for parties • level, route, dungeon, missing quests, visible quests and up to three wishlist IDs" or "Sharing is off. All participating players must enable /trail group on.",note="/trail group off to stop sharing"}}
 if party() then
  for who,p in pairs(peers) do
   if GetTime()-p.at<90 then
    local lines={}
    for id in p.missing:gmatch("%d+") do
     local r=a.records.Quest[tonumber(id)]
     if r then lines[#lines+1]="Needs: "..r[1] end
    end
    for id in p.goals:gmatch("%d+") do
     local r=a.records.Item[tonumber(id)]
     if r then lines[#lines+1]="Wants: "..r[1] end
    end
    for id in p.ids:gmatch("%d+") do
     id=tonumber(id)
     if a.byID[id] then
      local s=a.state(a.byID[id])
      if #lines<12 and (s=="Active" or s=="Available" or s=="Turn in") then lines[#lines+1]=(s=="Available" and "Ask to share: " or "Shared: ")..a.byID[id].title end
     end
    end
    local target=a.byID[p.quest]
    local dest=target and a.questCard(p.quest) or {}
    out[#out+1]={zone=dest.zone,x=dest.x,y=dest.y,title=who.." • Lv "..p.level,body=(target and target.title or "Step "..p.step).."\n"..table.concat(lines,"\n"),note=(a.dungeons[p.d] or {}).title or "No dungeon selected"}
   end
  end
 end
 return out
end
local f=CreateFrame("Frame")
for _,event in ipairs({"TAXIMAP_OPENED","ENCOUNTER_END","SKILL_LINES_CHANGED","PLAYER_CONTROL_GAINED"}) do pcall(f.RegisterEvent,f,event) end
f:SetScript("OnEvent",function(_,event,x,y,z,w,result)
 if not a.db then return end
 if event=="TAXIMAP_OPENED" then taxi()
 elseif event=="PLAYER_CONTROL_GAINED" then a.arrival=nil
 elseif event=="GROUP_ROSTER_UPDATE" then peers={}
 elseif event=="ENCOUNTER_END" and result==1 and y then a.db.bosses[y]=true
 elseif event=="SKILL_LINES_CHANGED" then a.skill=a.skills()
 elseif event=="CHAT_MSG_ADDON" and x==prefix and z=="PARTY" and party() and type(y)=="string" and #y<=250 and w then
  if UnitName and w==UnitName("player") then return end
  local lvl,step,id,d,missing,goals,ids=y:match("^(%d+);(%d+);(%d+);(%d+);([%d,]*);([%d,]*);([%d,]*)$")
  if lvl then peers[w]={missing=missing,goals=goals,at=GetTime(),level=lvl,step=step,quest=tonumber(id),d=tonumber(d),ids=ids} end
 end
end)
local ticker,registered
function a.configureTravel()
 configureFlight()
 if not a.db.share then
  if ticker then ticker:Cancel() ticker=nil end
  f:UnregisterEvent("CHAT_MSG_ADDON")
  f:UnregisterEvent("GROUP_ROSTER_UPDATE")
  peers={}
  return
 end
 if not C_ChatInfo or not C_ChatInfo.SendAddonMessage then a.db.share=false return end
 if not registered and C_ChatInfo.RegisterAddonMessagePrefix then
  registered=C_ChatInfo.RegisterAddonMessagePrefix(prefix)
  if registered==false then a.db.share=false return end
 end
 f:RegisterEvent("CHAT_MSG_ADDON")
 f:RegisterEvent("GROUP_ROSTER_UPDATE")
 if not ticker and C_Timer and C_Timer.NewTicker then ticker=C_Timer.NewTicker(20,a.broadcast) end
end

local pins={}
function a.mark(p)
 for _,pin in ipairs(pins) do pin:Hide() end
 if a.db.noPins or not p or not p.x or not p.y or not WorldMapFrame or not WorldMapFrame.GetMapID or not WorldMapFrame.GetCanvas or not WorldMapFrame:IsShown() or WorldMapFrame:GetMapID()~=C_Map.GetBestMapForUnit("player") or p.zone~=a.zone() then return end
 local canvas=WorldMapFrame:GetCanvas()
 if not canvas then return end
 local function place(i,x,y)
  if not pins[i] then pins[i]=canvas:CreateTexture(nil,"OVERLAY") end
  local pin=pins[i]
  a.paint(pin,a.colors.ochre,i==1 and 1 or .45)
  pin:SetSize(i==1 and 10 or 5,i==1 and 10 or 5)
  pin:ClearAllPoints()
  pin:SetPoint("CENTER",canvas,"TOPLEFT",x*canvas:GetWidth()/100,-y*canvas:GetHeight()/100)
  pin:Show()
 end
 place(1,p.x,p.y)
 for i,v in ipairs(p.points or {}) do place(i+1,v[1],v[2]) end
end
