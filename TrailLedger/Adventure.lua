local _,a=...
local Q=C_QuestLog
local function keys(t)
 local out={}
 for k in pairs(t or {}) do out[#out+1]=k end
 table.sort(out)
 return out
end
local function tally(t)
 local n=0
 for _,x in pairs(t) do if x then n=n+1 end end
 return n
end
local function flight(p) return p[1].."/"..p[5] end
a.flightKey=flight
local function petPages(add,mode,t,level)
 local seen={}
 local function tame(r,family,tag)
  if not r or not r.name or seen[r.name] then return end
  local lo=tonumber(tostring(r.level):match("%d+")) or 0
  local body=(family or r.family or "").." • "..(r.zone or "").." • "..tostring(r.level or "?").."\n"..(tag or r.why or "")
  if a.match(r.name.." "..body,t) and (t~="" or lo<=level) then
   seen[r.name]=true
   add({title=r.name,level=lo,body=body,zone=r.x and r.zone,x=r.x,y=r.y,note=lo>level and "Future tame" or "Check actual beast level before taming"})
  end
 end
 if mode=="abilities" then
  local known={}
  for id,p in pairs(a.PET_TEACH_SPELLS) do if a.known(id) then known[p[1]]=math.max(known[p[1]] or 0,p[2]) end end
  for _,v in ipairs(a.PET_ABILITIES) do
   if a.match(v.name,t) then
    for _,r in ipairs(v.ranks or {}) do
     if (r.level or 0)<=level and (known[v.name] or 0)<r.rank then
      local tag=v.name.." "..r.rank
      add({title=tag,level=r.level,body=(r.desc or v.effect).."\n"..table.concat(v.families or {},", "),note="Rank not detected • "..(v.source or "Check Beast Training")})
      seen={}
      for _,b in ipairs(r.learnFrom or {}) do tame(b,nil,tag) end
      for _,b in ipairs((a.PET_TEACHERS_EXTRA[v.name] or {})[r.rank] or {}) do tame(b,nil,tag) end
     end
    end
   end
  end
 elseif mode=="rare" then for _,r in ipairs(a.PET_RARES) do tame(r) end
 else
  for _,v in ipairs(a.PET_FAMILIES) do
   local tag=v.role.." • damage "..((v.modifiers or {}).damage or "?").." • armor "..((v.modifiers or {}).armor or "?").."\nFood: "..table.concat(v.diet,", ").."\n"..table.concat(v.abilities,", ")
   if a.match(v.name.." "..tag,t) then add({title=v.name,body=tag,note="/trail abilities or /trail rare"}) end
   for _,r in ipairs(v.tames or {}) do tame(r,v.name,tag) end
   for _,r in ipairs(a.PET_TAMES_EXTRA[v.name] or {}) do tame(r,v.name,tag) end
  end
 end
end
local function economy(add)
 local repair=GetRepairAllCost and GetRepairAllCost() or 0
 local money=GetMoney()
 local goal=a.db.budget*10000
 local ammo=0
 local items={}
 local need={}
 for _,r in ipairs(a.catalog) do
  if not Q.IsQuestFlaggedCompleted(r.id) then
   local q=a.records.Quest[r.id]
   for _,i in ipairs((q[10] or {})[3] or {}) do need[type(i)=="table" and i[1] or i]=r.title end
  end
 end
 for b=0,4 do
  for i=1,C_Container.GetContainerNumSlots(b) do
   local v=C_Container.GetContainerItemInfo(b,i)
   if v and v.itemID then
    local id=v.itemID
    local name,_,quality,_,_,_,_,_,_,_,price,class=C_Item.GetItemInfo(id)
    if class==6 then ammo=ammo+v.stackCount end
    if name then
     local msg=need[id] and "Quest material • "..need[id] or (class==7 and "Trade material • check recipes" or quality==0 and "Vendor candidate" or "Review before selling")
     local auction=Auctionator and Auctionator.API and Auctionator.API.v1
     local market
     if auction and auction.GetAuctionPriceByItemID then
      local ok,p=pcall(auction.GetAuctionPriceByItemID,"TrailLedger",id)
      if ok and type(p)=="number" then market=p end
     end
     items[#items+1]={title=name.." × "..v.stackCount,body=msg,note=("Vendor %.2fs per unit"):format((price or 0)/100)..(market and (" • AH %.2fs"):format(market/100) or "")}
    end
   end
  end
 end
 add({title="Travel and training fund",body=("Saved %.2fg / %dg\nRepairs quoted %.2fg • remaining %.2fg\nBind: %s"):format(money/10000,a.db.budget,repair/10000,math.max(0,goal+repair-money)/10000,GetBindLocation and GetBindLocation() or "Unknown"),note=a.class=="HUNTER" and ("Ammo in bags: "..ammo..(ammo<200 and " • restock" or "")) or "/trail budget <gold>"})
 for _,p in ipairs(items) do add(p) end
end
function a.pages(mode,t,entries)
 local out={}
 local function add(p) out[#out+1]=p end
 local db=a.db
 local z=a.zone()
 local level=UnitLevel("player")
 local function card(title,body,note) add({title=title,body=body,note=note}) end
 if mode=="chain" then
  local seen={}
  local function visit(id)
   if not id or seen[id] then return end
   seen[id]=true
   local q=a.records.Quest[id]
   if not q then return end
   for _,k in ipairs({12,13}) do for _,pre in ipairs(q[k] or {}) do if a.byID[pre] then visit(pre) end end end
   if a.byID[id] then add(a.describe(a.byID[id])) end
  end
  visit(tonumber(t))
 elseif mode=="diagram" then
  local d=a.dungeons[db.lastDungeon or 1]
  if d.mapData then add({title=d.title,diagram=d.mapData,paths=d.paths,body="Gold numbers follow the boss list. Teal marks the main path where mapped."}) end
  for _,r in ipairs(a.dungeon(d,"bosses")) do add(r) end
 elseif mode=="plan" then
  local d=a.dungeons[db.lastDungeon or 1]
  local unique={}
  for _,r in ipairs(a.dungeon(d,"prep")) do
   if r.id and r.x and not Q.IsOnQuest(r.id) and a.byID[r.id] and a.state(a.byID[r.id])=="Available" then
    local key=r.zone..r.x..r.y
    if not unique[key] then add({title=r.title,body=r.body,zone=r.zone,x=r.x,y=r.y}) unique[key]=true end
   end
  end
  add({title=d.title,body=d.body,zone=d.zone,x=d.x,y=d.y})
 elseif mode=="recipes" then
  for _,prof in ipairs(keys(a.PROFESSION_RECIPES)) do
   for _,r in ipairs(a.PROFESSION_RECIPES[prof]) do
    if a.match(prof.." "..r.n,t) then
     local mats={}
     for _,m in ipairs(r.r or {}) do
      local n=a.count(m[1])
      mats[#mats+1]=(m[3] or a.item(m[1])).." "..n.."/"..m[2]
     end
     local f=a.PROFESSION_FEES[prof]
     local fee=f and f.fees and f.fees[r.s]
     local msg=r.rn or (fee and ("Trainer • "..(fee[1]/100).."s")) or (r.start and "Starting recipe" or "Check recipe source")
     local item=r.ri and a.hunt(r.ri)
     add({title=r.n,body=prof.." • "..(r.req or "?").."\n"..table.concat(mats,", ").."\n"..msg..(item and item.body or ""),item=r.i,
      zone=item and item.zone,x=item and item.x,y=item and item.y,note="Owned / needed for one craft"})
    end
   end
  end
 elseif mode=="upgrades" then return a.upgrades(t)
 elseif mode=="wish" then
  for _,id in ipairs(keys(db.goals)) do add(a.hunt(id,"Wishlist")) end
 elseif mode=="hunt" then
  if tonumber(t) then add(a.hunt(tonumber(t))) elseif t~="" then
   for _,id in ipairs(keys(a.records.Item)) do if a.match(a.records.Item[id][1],t) then add(a.hunt(id)) end end
  end
 elseif mode=="pets" or mode=="rare" or mode=="abilities" then petPages(add,mode,t,level)
 elseif mode=="economy" then economy(add)
 elseif mode=="resume" then
  local p=a.previous or db.last
  if p then add(p) end
  card("Your next steps",#entries.." visible quests • "..tally(db.goals).." equipment goals\n"..(a.steps[db.index] or {}).title,"/trail smart for live suggestions • /trail class for training")
  for _,r in ipairs(entries) do if a.byID[r.questID] then add(a.questCard(r.questID)) end end
 elseif mode=="ledger" or mode=="leave" or mode=="near" then
  local counts,localList={},{}
  local finished,total=0,0
  for _,r in ipairs(a.catalog) do
   if r.starts[z] or r.area==z then
    local state=a.state(r)
    counts[state]=(counts[state] or 0)+1
    if state~="Repeatable" and not state:find("Exclusive") and state~="Superseded" then
     total=total+1
     if state=="Completed" then finished=finished+1 end
    end
    if state=="Available" or state=="Active" or state=="Turn in" then localList[#localList+1]=r end
   end
  end
  card((mode=="leave" and "Before leaving " or "")..z,("%d/%d indexed one-time quests\n%d pickups • %d active • %d turn-ins\n%d skipped • %d repeatable"):format(finished,total,counts.Available or 0,counts.Active or 0,counts["Turn in"] or 0,counts.Skipped or 0,counts.Repeatable or 0),"Estimates exclude known alternatives • /trail sweep")
  if mode=="ledger" then
   card("Character history",("%d zones visited • %d flight masters recorded\n%d dungeon entries marked • %d bosses defeated\n%d wishlist items • %d quests skipped"):format(tally(db.visited),tally(db.flights),tally(db.runs),tally(db.bosses),tally(db.goals),tally(db.skips)),"/trail attune • /trail class • /trail prof")
   local cls,clsDone,instances,instanceDone=0,0,0,0
   for _,q in ipairs(a.catalog) do
    local done=Q.IsQuestFlaggedCompleted(q.id)
    if a.records.Quest[q.id][7] then cls=cls+1 if done then clsDone=clsDone+1 end end
    if a.instanceFor[q.id] then instances=instances+1 if done then instanceDone=instanceDone+1 end end
   end
   local earned=0
   for id in pairs(db.goals) do if a.count(id)>0 then earned=earned+1 end end
   card("Indexed milestones",("Class quests %d/%d • Dungeon quests %d/%d\nWishlist owned %d/%d"):format(clsDone,cls,instanceDone,instances,earned,tally(db.goals)),"Raw records can include alternative chains.")
   for _,name in ipairs(keys(db.runs)) do card(name,db.runs[name].." recorded runs") end
   for _,name in ipairs(keys(a.PROFESSIONS)) do if a.skill[name] then card(name,"Skill "..a.skill[name]) end end
   local reps={}
   for _,r in ipairs(a.catalog) do for _,f in ipairs(a.records.Quest[r.id][26] or {}) do reps[f[1]]=true end end
   for _,id in ipairs(keys(reps)) do
    local f=C_Reputation and C_Reputation.GetFactionDataByID and C_Reputation.GetFactionDataByID(id)
    if f and f.name then card(f.name,"Reputation "..tostring(f.currentStanding)) end
   end
  else
   local tips=a.opportunities(z)
   if #tips>0 then card("While you're here",table.concat(tips,"\n")) end
   for _,p in ipairs(a.localGear(z)) do add(p) end
   for _,d in ipairs(a.dungeons) do if d.zone==z and not db.checked[d.title] then add(d) end end
   for _,p in ipairs(a.MAP_LANDMARKS.flight) do
    if p[4]:find(a.side) and a.mapName(p[1])==z and not db.flights[flight(p)] then add(a.point({title=p[5],body="Flight master • not recorded",note="/trail learned after visiting",flight=flight(p)},p)) end
   end
   for _,s in ipairs(a.services[z] or {}) do if a.match(s.title.." "..s.body,t) then add(s) end end
   for _,r in ipairs(localList) do if a.match(r.title,t) then add(a.questCard(r.id)) end end
  end
 elseif mode=="class" then
  local upcoming={}
  for _,r in ipairs(a.TRAINER_SPELLS[a.classID] or {}) do
   if r[1]>=level and r[1]<=level+3 and a.has(r[5],a.mask) and not a.known(r[2]) and #upcoming<6 then upcoming[#upcoming+1]=r[1].." • "..r[3].." "..r[4] end
  end
  if #upcoming>0 then card("Training soon",table.concat(upcoming,"\n"),"/trail trainers "..a.class:lower()) end
  for _,name in ipairs(keys(a.SPECGUIDES[a.class])) do
   local v=a.SPECGUIDES[a.class][name]
   card(name,v.summary.."\n"..v.stats,"/trail spec "..name)
  end
  for _,c in ipairs(a.chapters) do
   if c.kind=="class" and a.accept(c) then
    local p=a.point({title=c.title,body=c.text,level=c.min},c.wp and c.wp[1])
    add(p)
    for _,q in ipairs(c.quests or {}) do if a.byID[q[2]] then add(a.questCard(q[2])) end end
   end
  end
  for _,r in ipairs(a.TRAINER_SPELLS[a.classID] or {}) do
   if a.has(r[5],a.mask) and not a.known(r[2]) and a.match(r[3],t) then
    add({title=r[3].." "..r[4],level=r[1],body=r[8] or (r[6] and "Talent chain" or "Check your class trainer"),note=r[1]<=level and "Rank not detected" or "Upcoming training"})
   end
  end
 elseif mode=="trainers" then
  for _,group in ipairs({a.WEAPON_TRAINERS,a.PET_TRAINERS}) do
   for _,v in ipairs(group) do
    if v.side==a.side then
     local skills={}
     for _,id in ipairs(v.skills or {}) do skills[#skills+1]=a.WEAPON_SKILL_NAME[id] end
     add(a.point({title=v.name,body=v.skills and table.concat(skills,", ") or "Pet trainer"},{v.map,v.x,v.y}))
    end
   end
  end
  for _,zone in ipairs(keys(a.services)) do for _,r in ipairs(a.services[zone]) do if a.match(r.body,t~="" and t or "trainer") then add(r) end end end
 elseif mode=="bis" then
  for _,s in ipairs(keys(a.loadouts[a.class])) do
   if not db.spec or s==db.spec then
    for _,v in ipairs(a.loadouts[a.class][s]) do if a.match(v.slot,t) then add({title=v.item,item=v.id,body=s.." • "..v.slot.." • "..v.phase.."\n"..v.source}) end end
   end
  end
 elseif mode=="prof" or mode=="shopping" then
  for _,name in ipairs(keys(a.PROFESSIONS)) do
   local v=a.PROFESSIONS[name]
   local skill=a.skill[name] or 0
   if a.match(name,t) then
    if mode=="prof" then
     card(name.." • "..skill,v.summary,"/trail prof "..name.." • /trail shopping "..name)
     for _,r in ipairs((a.PROFESSION_FEES[name] or {}).ranks or {}) do
      if r[3]>skill then card(name.." • "..r[1],("Requires skill %d and level %d • %.2fs listed fee"):format(r[5],r[6],r[4]/100),"/trail recipes "..name) break end
     end
     for _,text in ipairs(v.gather or {}) do card(name,text) end
     for _,r in ipairs(a.PROFESSION_TRAINERS[name] or {}) do if r[4]:find(a.side) then add(a.point({title=r[2],body=r[3]},{r[5],r[6],r[7]})) end end
    end
    for _,r in ipairs(v.steps or {}) do
     if r.to>skill then card(name.." • "..r.from.."–"..r.to,(r.count or "?").." × "..r.craft.."\n"..(r.mats or ""),r.note) end
    end
    if mode=="prof" then for _,s in ipairs(v.recipes or {}) do card(name.." recipes",s) end end
   end
  end
 elseif mode=="gather" then
  for _,name in ipairs(a.GATHER_PROFS) do
   local v=a.GATHER_GUIDE[name]
   if v and a.match(name,t) then
    for _,r in ipairs(v.steps or {}) do
     local names={}
     for _,id in ipairs(r.items or {}) do names[#names+1]=a.item(id) end
     card(name.." • "..r[1].."–"..r[2],table.concat(r[a.side] or r.B or {},", ").."\n"..table.concat(names,", ").."\n"..(r.note or v.rule or ""))
    end
   end
  end
 elseif mode=="attune" then
  for _,v in ipairs(a.ATTUNEMENTS) do
   if (not v.faction or v.faction==a.faction) and a.match(v.title,t) then
    card(v.title,v.summary,v.status)
    for _,r in ipairs(v.steps or {}) do
     local q=r.quests and r.quests[1]
     local p=q and q[2] and a.questCard(q[2]) or a.point({title=v.title},r.wp)
     p.body=r.text.."\n"..(p.body or "") add(p)
    end
   end
  end
 elseif mode=="quests" or mode=="prep" or mode=="bosses" or mode=="drops" then return a.dungeon(a.dungeons[db.lastDungeon or 1] or a.dungeons[1],mode)
 elseif mode=="group" then return a.partyPages()
 elseif mode=="queue" then return db.queue
 elseif mode=="flights" then
  for _,v in ipairs(a.MAP_LANDMARKS.flight) do
   if v[4]:find(a.side) and a.match(v[5].." "..(a.mapName(v[1]) or ""),t) then
    add(a.point({title=v[5],flight=flight(v),body=db.flights[flight(v)] and "Recorded" or "Visit and use /trail learned"},v))
   end
  end
 elseif mode=="caves" then
  local sub=GetSubZoneText and GetSubZoneText()
  for _,id in ipairs(keys(a.CaveMapData)) do
   local v=a.CaveMapData[id]
   if a.match(v[1],t) then
    local x,y=a.cavePosition(v)
    local page={title=v[1],cave=v,body="Local cave sheet • /trail caves <name>"}
    if sub==v[1] or x then table.insert(out,1,page) else add(page) end
   end
  end
 else return nil end
 return out
end

local tabs={
 {"Quest log","Log"},{"Zone sweep","Sweep"},{"Nearby","near"},{"Before leaving","leave"},
 {"Resume","resume"},{"Ledger","ledger"},{"Attunements","attune"},{"Class","class"},
 {"Upgrades","upgrades"},{"Wishlist","wish"},{"Best in slot","bis"},{"Local loot","Loot"},
 {"Professions","prof"},{"Materials","shopping"},{"Gathering","gather"},{"Economy","economy"},
 {"Trainers","trainers"},{"Tames","pets"},{"Rare pets","rare"},{"Pet skills","abilities"},
 {"Flights","flights"},{"Waypoints","queue"},{"Caves","caves"},{"Party","group"},
 {"Prepare","prep"},{"Quests","quests"},{"Bosses","bosses"},{"Drops","drops"}}
a.views={hunt=true,recipes=true,diagram=true,chain=true,plan=true}
for _,t in ipairs(tabs) do a.views[t[2]]=true end
local menu,sheet
function a.menu(panel,switch)
 if menu then menu:SetShown(not menu:IsShown()) return end
 menu=CreateFrame("Frame",nil,panel)
 menu:SetSize(372,363)
 menu:SetPoint("CENTER",panel,"CENTER")
 menu:SetFrameStrata("DIALOG")
 menu:SetClampedToScreen(true)
 menu:EnableMouse(true)
 local bg=menu:CreateTexture(nil,"BACKGROUND")
 bg:SetAllPoints() bg:SetColorTexture(.025,.055,.075,.99)
 local function button(name,i,y,click)
  local b=CreateFrame("Button",nil,menu,"UIPanelButtonTemplate")
  b:SetPoint("TOPLEFT",7+(i%4)*90,-y)
  b:SetSize(88,26) b:SetText(name)
  b:SetScript("OnClick",function() menu:Hide() click() end)
 end
 for i,t in ipairs(tabs) do button(t[1],i-1,9+math.floor((i-1)/4)*29,function() switch(t[2]) end) end
 local text=menu:CreateFontString(nil,"OVERLAY","GameFontNormal")
 text:SetPoint("TOP",0,-222) text:SetText("Smart guide priorities")
 for i,v in ipairs({"Balanced","Speed","Equipment","Dungeon","Economic","Exploration","Completionist","Custom"}) do
  button(v,i-1,245+math.floor((i-1)/4)*29,function() a.db.style=v:lower() switch("Smart") end)
 end
 button("Close",3,320,function() end)
 button("Help",0,320,function() SlashCmdList.TRAILLEDGER("help") end)
 button("Add stop",1,320,function() SlashCmdList.TRAILLEDGER("add") end)
 button("Skip quest",2,320,function() SlashCmdList.TRAILLEDGER("skip") end)
end
function a.sheet(panel,p)
 if sheet then sheet:Hide() end
 if a.board then a.board:Hide() end
 if p.diagram then return a.drawDungeon(panel,p) end
 if not p.cave then return 0 end
 if not sheet then
  sheet=CreateFrame("Frame",nil,panel)
  sheet:SetSize(320,240) sheet:SetPoint("BOTTOM",0,79)
  sheet.tiles={}
  for i=0,11 do
   local v=sheet:CreateTexture(nil,"ARTWORK")
   v:SetSize(80,80) v:SetPoint("TOPLEFT",80*(i%4),-80*math.floor(i/4))
   sheet.tiles[i+1]=v
  end
 end
 for i,v in ipairs(sheet.tiles) do v:SetTexture(p.cave[11][i]) end
 if not sheet.dot then sheet.dot=sheet:CreateTexture(nil,"OVERLAY") sheet.dot:SetSize(9,9) sheet.dot:SetColorTexture(1,.8,.1,1) end
 local x,y=a.cavePosition(p.cave)
 sheet.dot:Hide()
 if x then sheet.dot:ClearAllPoints() sheet.dot:SetPoint("CENTER",sheet,"TOPLEFT",320*x,-240*y) sheet.dot:Show() end
 sheet:Show()
 return 252
end

function a.cavePosition(v)
 if not UnitPosition or InCombatLockdown() then return end
 local n,w,_,map=UnitPosition("player")
 if not n or not w or map~=v[2] then return end
 local x,y=(v[6]-w)/(v[6]-v[4]),(v[5]-n)/(v[5]-v[3])
 if x>=0 and x<=1 and y>=0 and y<=1 then return x,y end
end
function a.drawDungeon(panel,p)
 if not a.board then
  a.board=CreateFrame("Frame",nil,panel)
  a.board:SetSize(320,220)
  a.board:SetPoint("BOTTOM",0,80)
  a.board.lines,a.board.labels={},{}
 end
 local b,m=a.board,p.diagram
 for _,l in ipairs(b.lines) do l:Hide() end
 for _,l in ipairs(b.labels) do l:Hide() end
 local x,y,u,v=unpack(m.bounds)
 local scale=math.min(306/(u-x),206/(v-y))
 local function pt(i,j)return (i-(u+x)/2)*scale,((v+y)/2-j)*scale end
 local index=0
 for _,path in ipairs(p.paths or {}) do
  local stride=math.max(1,math.ceil(#path/100))*2
  for i=2,#path-3,stride do
   local j=math.min(i+stride,#path-1)
   index=index+1
   if not b.lines[index] then b.lines[index]=b:CreateLine(nil,"ARTWORK") end
   local l=b.lines[index]
   l:SetThickness(2) l:SetColorTexture(.24,.84,.73,path[1]==1 and .95 or .4)
   l:SetStartPoint("CENTER",b,pt(path[i],path[i+1]))
   l:SetEndPoint("CENTER",b,pt(path[j],path[j+1]))
   l:Show()
  end
 end
 local d=a.dungeons[a.db.lastDungeon or 1]
 for i,r in ipairs(m.bosses or {}) do
  local label=b.labels[i] or b:CreateFontString(nil,"OVERLAY","GameFontNormal")
  b.labels[i]=label
  label:ClearAllPoints() label:SetPoint("CENTER",b,"CENTER",pt(r[2],r[3]))
  local marker="•"
  for j,boss in ipairs(d.info.bosses or {}) do if boss.name==r[1] then marker=tostring(j) break end end
  label:SetText(marker) label:Show()
 end
 b:Show()
 return 230
end
