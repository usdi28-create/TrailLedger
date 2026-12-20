local frames={}
local noop=function()end
local function frame(_,name,parent)
 local f={scripts={},shown=true,parent=parent}
 function f:SetScript(e,fn) self.scripts[e]=fn end
 function f:IsShown()return self.shown end
 function f:Show() self.shown=true end
 function f:Hide() self.shown=false end
 function f:SetShown(v) self.shown=v end
 function f:GetStringHeight()return 13 end
 function f:GetHeight()return 900 end
 function f:GetWidth()return 1400 end
 function f:GetText()return self.text end
 function f:SetText(s)self.text=s assert(s==nil or type(s)=="string" or type(s)=="number")end
 f.CreateLine=frame f.CreateTexture=frame f.CreateFontString=frame
 setmetatable(f,{__index=function(_,key) if key:match("^[A-Z]") then return noop end end})
 if name then _G[name]=f end
 table.insert(frames,f)
 return f
end
CreateFrame=frame UIParent=frame()
Minimap=frame() GameTooltip=frame()
function Minimap:IsVisible() return self.shown end
function Minimap:GetFrameLevel() return 2 end
function Minimap:GetCenter() return 80,80 end
function Minimap:GetEffectiveScale() return 1 end
function GetCursorPosition() return 160,80 end
local faction=arg[1] or "Horde"
local class=arg[2] or "HUNTER"
local race=arg[3] or "Skyborne"
local level=tonumber(arg[4]) or 18
local names={[1413]="The Barrens",[1411]="Durotar",[1454]="Orgrimmar",[2521]="Zephras Isle",[1434]="Stranglethorn Vale",[1412]="Mulgore",[1420]="Tirisfal Glades",[1458]="Undercity"}
local zones={[17]="The Barrens",[14]="Durotar",[718]="Wailing Caverns"}
function UnitRace()return race,race,race=="Skyborne" and (faction=="Horde" and 96 or 95) or race=="Orc" and 2 or 1 end
function UnitClass()return class,class,({HUNTER=3,MAGE=8,WARRIOR=1,DRUID=11,SHAMAN=7,PALADIN=2,PRIEST=5,ROGUE=4,WARLOCK=9})[class]end
function UnitFactionGroup()return faction end
function UnitLevel()return level end
function GetZoneText()return names[1413]end
function InCombatLockdown()return false end
function GetMoney()return 4321 end
function GetPlayerFacing()return 0 end
function IsInGroup()return false end
function IsInRaid()return false end
function GetInventoryItemLink()return nil end
local function zero()return 0 end
C_Timer={After=function(t,f)f()end}
SlashCmdList={}
local done,active,ready={},{},{}
C_QuestLog={GetNumQuestLogEntries=zero,IsQuestFlaggedCompleted=function(i)return done[i]end,IsOnQuest=function(i)return active[i]end,IsComplete=function(i)return ready[i]end,GetQuestObjectives=function()return {}end}
C_Map={GetAreaInfo=function(i)return zones[i] or ("area"..i)end,GetMapInfo=function(i)return {name=names[i] or "map"..i}end,GetBestMapForUnit=function()return 1413 end,GetPlayerMapPosition=function()return {GetXY=function()return .52,.31 end}end,GetMapWorldSize=function()return 8000,6000 end}
C_Container={GetContainerNumSlots=zero,GetContainerNumFreeSlots=function()return 0,0 end}
C_Item={GetItemInfo=noop,GetItemInfoInstant=noop,GetItemStats=noop}
TrailLedgerDB={index=6,checked={legacy=true}}
local managed=arg[5]=="managed"
local external=function() error("another addon owns this command") end
local hooks,tips,registrations=0,0,0
if managed then
 C_AddOns={IsAddOnLoaded=function(name) return name=="EllesmereUIMinimap" end}
 SLASH_EUI1="/eui"
 SLASH_OTHER1="/trail"
 SlashCmdList.EUI=external
 SlashCmdList.OTHER=external
 TrailLedgerDB.hidden=true
end
Minimap.HookScript=function() error("hooked shared minimap") end
TakeTaxiNode=noop
TaxiNodeName=noop
hooksecurefunc=function() hooks=hooks+1 end
Enum={TooltipDataType={Item=1}}
local post
TooltipDataProcessor={AddTooltipPostCall=function(_,fn) tips=tips+1 post=fn end}
C_ChatInfo={RegisterAddonMessagePrefix=function() registrations=registrations+1 return true end}
local a={}
for l in io.lines("TrailLedger/TrailLedger.toc")do
 if l:match("%.lua$")then assert(loadfile("TrailLedger/"..l:gsub("\\","/")))("TrailLedger",a) end
end
local panel=TrailLedgerPanel
local function event(e,...)panel.scripts.OnEvent(panel,e,...)end
event("PLAYER_LOGIN")
for _,f in ipairs(frames)do if f~=panel and f~=a.launcherWatcher then local i=0 while f.scripts.OnUpdate do f.scripts.OnUpdate(f,.05) i=i+1 assert(i<1000)end end end
print(a.coverage,#a.steps)
assert(a.ready and a.coverage:find("• 0 read errors") and a.db.checked.legacy)
assert(a.leg(1413,"Stranglethorn Vale"))
assert(a.leg(1413,"Orgrimmar"))
assert(a.has(8589934770,8589934592) and not a.has(8589934770,4294967296))
if class=="HUNTER" and race=="Skyborne" then assert(a.byID[94978]) end
local cmd=assert(SlashCmdList.TRAILLEDGER)
assert(a.started and a.db.noLine and a.db.noPins and a.db.noTips)
assert(hooks==0 and tips==0 and registrations==0)
if managed then
 assert(SLASH_TRAILLEDGER1=="/trailledger" and not SLASH_TRAILLEDGER2)
 assert(SlashCmdList.OTHER==external and SlashCmdList.EUI==external)
 assert(a.db.noLauncher and not a.minimapButton and not panel:IsShown())
 cmd("options")
 assert(TrailLedgerJournal:IsShown() and a.journalState()=="options")
 for _,f in ipairs(frames) do
  if f.caption and f.caption.text=="Minimap button     OFF" then f.scripts.OnClick(f) break end
 end
 assert(a.minimapButton and a.minimapButton.parent==UIParent)
 TrailLedgerJournal:Hide()
else
 assert(SLASH_TRAILLEDGER1=="/trail" and SLASH_TRAILLEDGER2=="/trailledger")
end
local function test(v)
 io.write(v.." ") io.flush()
 cmd(v) panel.scripts.OnUpdate(panel,.15)
 local m,pages,i=a.getView()
 if TrailLedgerJournal:IsShown() then m,pages,i=a.journalState() end
 assert(a.current.title)
 for j,p in ipairs(pages)do assert(type(p.title)=="string" and (type(p.body)=="string" or p.starts),v..j.." "..tostring(p.title)) end
 if #pages>1 and not TrailLedgerJournal:IsShown() then cmd("next") cmd("prev") end
end
for _,v in ipairs({"route","smart","log","gear","dungeons wailing","prep","quests","bosses","drops","activities","sweep","find 1486","loot","group","flights","queue","caves","economy","leave","near","ledger","diagram","plan","chain 1486","recipes","prof","shopping","gather","pets","rare","abilities","trainers","class","bis","attune","upgrades","hunt 6469","wish 6469","resume","menu","weights 1 2 3 4 5 6 7","mode balanced"})do test(v)end
print()
for _,r in ipairs(a.catalog)do a.state(r) end
for _,d in ipairs(a.dungeons)do
 assert(d.info and d.instance,d.title)
 for _,m in ipairs({"prep","bosses","drops","quests"})do local list=a.dungeon(d,m) for _,p in ipairs(list) do assert(p.title and p.body,d.title)end end
end
for _,step in ipairs(a.steps)do assert(step.title and step.body and step.level) end
if faction=="Horde" then
 assert(a.byID[844])
 active[844]=true assert(a.finished({id=844,act="accept"}))
 assert(not a.finished({id=844,act="kill"}))
 ready[844]=true assert(a.finished({id=844,act="kill"}))
 assert(not a.finished({id=844,act="turnin"}))
 done[844]=true assert(a.finished({id=844,act="turnin"}))
end
print("PASS",faction,race,class,collectgarbage("count"))
for name in pairs(a.WEIGHTS[class]) do
 assert(a.spec(a.db,name:lower()))
 assert(a.profile(a.db)==name)
end
for i,d in ipairs(a.dungeons) do
 a.db.lastDungeon=i
 local v=a.pages("diagram","",{})
 if v[1] and v[1].diagram then a.drawDungeon(panel,v[1]) end
end
local saved=a.db
if class=="HUNTER" then
 assert(a.byID[94979] and a.missing(a.byID[94979])==94978)
 assert(a.questCard(94979).id==94978)
 assert(a.byID[844]~=nil or faction=="Alliance")
 if faction=="Horde" then
  assert(a.byID[844] and not a.byID[7])
  assert(a.questCard(844).title=="Plainstrider Menace")
  local found=false
  for _,p in ipairs(a.dungeon(a.dungeons[5],"drops")) do if p.item==6469 then found=true end end
  assert(found)
  cmd("route")
  local original=a.current
  cmd("find 1486")
  local _,_,_,q=a.journalState()
  assert(q.id==1486 and q.zone=="The Barrens" and a.current==original)
  local function click(text,last)
   for k=1,#frames do local f=frames[last and (#frames-k+1) or k]
    if f.caption and f.caption.text==text and f.scripts.OnClick and f.shown then f.scripts.OnClick(f) return end
   end
   error("No control "..text)
  end
  click("Track")
  assert(a.current.id==1486 and not TrailLedgerJournal:IsShown())
  cmd("options")
  click("Compact tracker     OFF")
  assert(saved.compact and a.current.id==1486)
  click("Compact tracker     ON")
  click("Equipment",true) assert(a.journalState()=="Gear")
  click("Dungeons") assert(a.journalState()=="Dungeons")
  click("Bosses") assert(a.journalState()=="bosses")
  click("Journey") assert(a.journalState()=="Route")
  assert(a.current.id==1486)
  cmd("journal")
  assert(not TrailLedgerJournal:IsShown())
  cmd("route")
  local manual={title="Manual",body="Saved",zone="The Barrens",x=5,y=20}
  saved.queue={manual}
  saved.noArrow=true
  cmd("")
  assert(not panel:IsShown())
  cmd("dungeons wailing")
  click("Plan run")
  local count=#saved.queue
  assert(not TrailLedgerJournal:IsShown() and panel:IsShown() and a.getView()=="queue")
  assert(a.current==saved.queue[1] and a.current.runName=="Wailing Caverns")
  assert(saved.queue[count]==manual and saved.queue[count-1].title=="Entrance • Wailing Caverns")
  assert(TrailLedgerArrow:IsShown() and saved.noArrow)
  cmd("dungeons wailing")
  click("Plan run")
  assert(#saved.queue==count and saved.queue[count]==manual and saved.activeRun=="Wailing Caverns")
  local first=saved.queue[1]
  local oldPosition=C_Map.GetPlayerMapPosition
  C_Map.GetPlayerMapPosition=function()return {GetXY=function()return first.x/100,first.y/100 end}end
  local oldZone=names[1413]
  names[1413]=first.zone
  panel.scripts.OnUpdate(panel,.2)
  assert(saved.queue[1]~=first and a.current==saved.queue[1])
  names[1413]=oldZone
  C_Map.GetPlayerMapPosition=oldPosition
  saved.noArrow=false
  cmd("options")
  click("Character profiles")
  assert(a.journalState()=="profiles")
 end
end
cmd("clear") cmd("dungeons wailing") cmd("plan") assert(#saved.queue>=1)
saved.queue={{zone="The Barrens",x=52,y=31,title="Test",body="Here"}}
cmd("queue")assert(#saved.queue==0)
saved.queue={{zone="Stranglethorn Vale",x=52,y=31,title="Test",body="There"}}
cmd("queue")assert(#saved.queue==1)
C_Map.GetMapWorldSize=function()return nil end
cmd("queue")
local sent={}
C_ChatInfo={SendAddonMessage=function(k,s,c)sent[#sent+1]={k,s,c}end}
IsInGroup=function()return true end
a.broadcast()assert(#sent==0)
cmd("group on")assert(#sent==1 and sent[1][3]=="PARTY")
function GetTime()return 10 end
for _,f in ipairs(frames)do if f~=panel and f.scripts.OnEvent then f.scripts.OnEvent(f,"CHAT_MSG_ADDON",sent[1][1],sent[1][2],"PARTY","Friend") end end
assert(#a.partyPages()==2)
cmd("group off")a.broadcast()assert(#sent==1)
C_Item.GetItemStats=function(i)return {ITEM_MOD_AGILITY_SHORT=i==123 and 12 or 3} end
C_Item.GetItemInfo=function(i)return "test",i,2,1,1,"","",1,"INVTYPE_2HWEAPON",nil,100 end
C_Item.GetItemInfoInstant=function(i)return i,nil,nil,"INVTYPE_2HWEAPON",nil,2,1 end
GetInventoryItemLink=function(_,slot)if slot==16 or slot==17 then return 987 end end
local note,gain=a.compare(123,"agility")
assert(gain==12,note)
if arg[5]=="deep" then
 for _,r in ipairs(a.catalog)do
  local q=a.questCard(r.id) assert(q.id and q.title and q.body)
  active[r.id]=true local p=a.describe(r) assert(p.body and not p.body:find("Source unavailable"),r.id)
  ready[r.id]=true assert(a.describe(r).body)
  active[r.id]=nil ready[r.id]=nil
 end
end
collectgarbage()
print("Additional checks passed",math.floor(collectgarbage("count")/1024).." MiB after collection")
local launcher=assert(a.minimapButton)
cmd("unlock")
launcher.scripts.OnDragStart()
launcher.scripts.OnUpdate()
launcher.scripts.OnDragStop()
assert(saved.minimapAngle==0 and not launcher.scripts.OnUpdate)
cmd("lock")
launcher.scripts.OnDragStart()
assert(not launcher.scripts.OnUpdate)
cmd("center")
assert(saved.minimapAngle==nil)
cmd("route")
local objective=a.current
cmd("")
assert(not panel:IsShown())
TrailLedgerJournal:Hide()
launcher.scripts.OnClick()
assert(TrailLedgerJournal:IsShown() and a.journalState()=="options")
assert(not panel:IsShown() and objective==a.current)
cmd("gear")
launcher.scripts.OnClick()
assert(a.journalState()=="options")
assert(launcher.parent==UIParent)
GameTooltip.GetOwner=function() return Minimap end
GameTooltip:Show()
launcher.scripts.OnLeave()
assert(GameTooltip:IsShown())
GameTooltip.GetOwner=function() return launcher end
launcher.scripts.OnLeave()
assert(not GameTooltip:IsShown())
Minimap:Hide()
a.launcherWatcher.scripts.OnUpdate(nil,.4)
assert(not launcher:IsShown())
Minimap:Show()
a.launcherWatcher.scripts.OnUpdate(nil,.4)
assert(launcher:IsShown())
assert(tips==0 and hooks==0)
cmd("tips")
assert(tips==1 and post)
a.enableTips(saved)
assert(tips==1)
saved.flightTimer=true
a.configureTravel()
a.configureTravel()
assert(hooks==1)
cmd("terrain")
assert(not saved.directOnly and not saved.noLine and panel:IsShown())
cmd("direct")
assert(saved.directOnly)
cmd("safe")
assert(not panel:IsShown() and not launcher:IsShown() and not saved.share)
assert(saved.noTips and saved.noPins and saved.noLine and not saved.flightTimer)
cmd("options")
assert(a.journalState()=="options" and TrailLedgerJournal:IsShown())
print("Launcher, command isolation, optional hooks and safe mode passed")
-- Sparse profession indices, a localized name, skill lines and unlearning.
function GetProfessions() return 2,nil,nil,6 end
function GetProfessionInfo(i)
 if i==2 then return "Alchimie",nil,62,150,nil,nil,171 end
 return "Fishing",nil,10,75,nil,nil,356
end
function GetNumSkillLines() return 2 end
function GetSkillLineInfo(i)
 if i==1 then return "Enchanting",true,nil,150 end
 return "Herbalism",false,nil,73
end
event("SKILL_LINES_CHANGED")
assert(a.skill.Alchemy==62 and a.skill[182]==73 and a.skill.Fishing==10 and not a.skill.Enchanting)
assert(#a.pages("prof","alchemy",{})>0 and #a.pages("prof","mining",{})==0)
assert(#a.pages("recipes","alchemy",{})>0 and #a.pages("recipes","tailoring",{})==0)
assert(#a.pages("shopping","alchemy",{})>0 and #a.pages("shopping","tailoring",{})==0)
assert(#a.pages("gather","herbalism",{})>0 and #a.pages("gather","mining",{})==0)
assert(not a.serviceKnown("Mining Trainer") and a.serviceKnown("Alchemy Trainer"))
cmd("prof")
assert(#select(2,a.journalState())>0)
function UnitName() return "First" end
function GetRealmName() return "Forever" end
function UnitGUID() return "first" end
saved.style="speed"
event("PLAYER_LOGOUT")
local snapshot=TrailLedgerProfiles.first
assert(snapshot.title=="First – Forever" and snapshot.body:find("Alchemy 62"))
GetProfessions=nil
GetNumSkillLines=nil
event("SKILL_LINES_CHANGED")
assert(not a.skill.Alchemy and #select(2,a.journalState())==0)
function UnitName() return "Second" end
function UnitGUID() return "second" end
saved.style="balanced"
cmd("profiles")
local _,records=a.journalState()
assert(records[1].active and records[1].title:find("Second") and records[1].body:find("balanced"))
assert(snapshot.body:find("speed") and snapshot==TrailLedgerProfiles.first)
assert(a.money(0)=="0g 00s 00c" and a.money(1230405)=="123g 04s 05c")
function GetMoney() return 1230405 end
C_Container.GetContainerNumSlots=function(bag) return bag==0 and 16 or 10 end
C_Container.GetContainerNumFreeSlots=function(bag) return 3,bag==4 and 1 or 0 end
C_Container.GetContainerItemInfo=noop
C_Container.GetContainerItemLink=noop
cmd("options")
event("PLAYER_MONEY")
event("BAG_UPDATE_DELAYED")
local balance,capacity=false,false
for _,f in ipairs(frames) do
 if f.text=="123g 04s 05c" then balance=true end
 if f.text=="Bags  •  15 / 56 slots open\nGeneral  •  12 / 46 open" then capacity=true end
end
assert(balance and capacity)
assert(a.pages("economy","",{})[1].body:find("123g 04s 05c"))
assert(a.dungeon(a.dungeons[5],"prep")[2].body:find("12/46 general slots open"))
print("Learned professions, character settings, money and capacity passed")
