local _,a=...
local colors=a.colors
local ink,sea,tile,gold=colors.ink,colors.cedar,colors.clay,colors.ochre
local mint,pale,muted,green=colors.turquoise,colors.sand,colors.muted,colors.teal
local function at(f,x,y,w,h)
 f:SetPoint("TOPLEFT",x,-y)
 f:SetSize(w,h)
 return f
end
local function rect(f,x,y,w,h,c,alpha,layer)
 local v=at(f:CreateTexture(nil,layer or "BACKGROUND"),x,y,w,h)
 v:SetColorTexture(c[1],c[2],c[3],alpha or 1)
 return v
end
local function label(f,x,y,w,font,c)
 local v=f:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight")
 v:SetPoint("TOPLEFT",x,-y)
 v:SetWidth(w)
 v:SetJustifyH("LEFT")
 v:SetTextColor(unpack(c or pale))
 return v
end
local function button(f,x,y,w,h,name,fn)
 local b=at(CreateFrame("Button",nil,f),x,y,w,h)
 local fill=rect(b,0,0,w,h,tile)
 local accent=rect(b,0,h-2,w,2,gold,1,"ARTWORK")
 local text=label(b,6,0,w-12,"GameFontNormal",pale)
 text:SetHeight(h)
 text:SetJustifyH("CENTER")
 text:SetMaxLines(1)
 text:SetText(name)
 b.caption=text
 function b:paint(active)
  self.selected=active
  accent:SetShown(active)
  fill:SetColorTexture(unpack(active and green or tile))
  text:SetTextColor(unpack(active and gold or pale))
 end
 b:paint(false)
 b:SetScript("OnEnter",function() a.paint(fill,colors.rust) end)
 b:SetScript("OnLeave",function() b:paint(b.selected) end)
 b:SetScript("OnClick",fn)
 return b
end
-- Compass rose and layered ridgelines use native UI primitives at any scale.
local function line(f,x,y,u,v,c,size)
 local l=f:CreateLine(nil,"ARTWORK")
 l:SetStartPoint("TOPLEFT",f,x,-y)
 l:SetEndPoint("TOPLEFT",f,u,-v)
 l:SetThickness(size or 1)
 l:SetColorTexture(unpack(c))
end
local function compass(f,x,y,r)
 for i=0,15 do
  local t=i*math.pi/8
  local s=i%4==0 and r or (i%2==0 and r*.61 or r*.27)
  local u=i==15 and r or (i%2==0 and r*.27 or ((i+1)%4==0 and r or r*.61))
  line(f,x+s*math.sin(t),y-s*math.cos(t),x+u*math.sin(t+math.pi/8),y-u*math.cos(t+math.pi/8),i<4 and mint or gold,1.6)
 end
end
a.ui={button=button,rect=rect,compass=compass,ink=ink,sea=sea,gold=gold,mint=mint}
local groups={
 {"Journey",{"Route","Route"},{"Smart","Smart"},{"Quest log","Log"},{"Quest search","Find"},{"Zone sweep","Sweep"},{"Chain","chain"},{"Nearby","near"},{"Leaving","leave"}},
 {"Dungeons",{"Directory","Dungeons"},{"Prepare","prep"},{"Quests","quests"},{"Bosses","bosses"},{"Drops","drops"},{"Diagram","diagram"},{"Attunements","attune"}},
 {"Equipment",{"Bags","Gear"},{"Upgrades","upgrades"},{"Find item","hunt"},{"Wishlist","wish"},{"Best in slot","bis"},{"Local loot","Loot"}},
 {"Character",{"Ledger","ledger"},{"Class","class"},{"Trainers","trainers"},{"Pets","pets"},{"Rare pets","rare"},{"Pet skills","abilities"},{"Activities","Activities"}},
 {"Trades",{"Professions","prof"},{"Recipes","recipes"},{"Materials","shopping"},{"Gathering","gather"},{"Economy","economy"}},
 {"Travel",{"Flights","flights"},{"Waypoints","queue"},{"Caves","caves"},{"Party","group"},{"Resume","resume"}},
 {"Options",{"Display","options"},{"Profiles","profiles"}}
}
local W,H=960,610
local win=CreateFrame("Frame","TrailLedgerJournal",UIParent)
win:Hide()
win:SetSize(W,H)
win:SetPoint("CENTER")
win:SetFrameStrata("HIGH")
win:SetClampedToScreen(true)
win:SetMovable(true)
win:EnableMouse(true)
win:RegisterForDrag("LeftButton")
win:SetScript("OnDragStart",function() if not a.db.locked then win:StartMoving() end end)
win:SetScript("OnDragStop",function()
 win:StopMovingOrSizing()
 local x,y=win:GetCenter()
 local u,v=UIParent:GetCenter()
 if x and u then
  local scale=win:GetEffectiveScale()/UIParent:GetEffectiveScale()
  a.db.journalPosition={x=x*scale-u,y=y*scale-v}
 end
end)
if UISpecialFrames then table.insert(UISpecialFrames,"TrailLedgerJournal") end
rect(win,0,0,W,H,ink,.99)
rect(win,1,1,W-2,70,sea,1,"BORDER")
rect(win,0,0,W,2,gold,1,"ARTWORK")
rect(win,0,H-2,W,2,green,1,"ARTWORK")
compass(win,44,36,25)
for j,points in ipairs({{280,63,365,30,405,47,495,11,570,50,607,32,700,69},{340,69,414,46,445,58,514,29,552,49,575,44,630,69}}) do
 for i=1,#points-2,2 do line(win,points[i],points[i+1],points[i+2],points[i+3],j==1 and colors.rust or mint,2) end
end
label(win,81,14,230,"GameFontNormalLarge",gold):SetText("TRAIL LEDGER")
local subtitle=label(win,81,40,300,"GameFontHighlightSmall",muted)
local stats=label(win,626,12,259,"GameFontHighlight",mint)
local space=label(win,626,34,259,"GameFontHighlightSmall",pale)
space:SetJustifyH("RIGHT")
function a.refreshStats()
 if not win:IsShown() then return end
 local free,_,total,specialFree,specialTotal=a.supplies(true)
 stats:SetText(a.money(GetMoney()))
 local bags=("Bags  •  %d / %d slots open"):format(free+specialFree,total+specialTotal)
 if specialTotal>0 then bags=bags..("\nGeneral  •  %d / %d open"):format(free,total) end
 space:SetText(bags)
end
stats:SetJustifyH("RIGHT")
button(win,902,18,38,34,"X",function() win:Hide() end)
local browse=at(CreateFrame("Frame",nil,win),0,120,W,488)
local options=at(CreateFrame("Frame",nil,win),0,120,W,488)
options:Hide()
rect(browse,18,49,312,426,sea)
rect(browse,342,49,600,426,sea)
local header=label(browse,364,70,550,"GameFontNormal",mint)
local heading=label(browse,364,97,550,"GameFontNormalLarge",gold)
heading:SetMaxLines(2)
rect(browse,364,146,554,1,green,1,"BORDER")
local scroll=at(CreateFrame("ScrollFrame",nil,browse),364,162,551,240)
local page=CreateFrame("Frame",nil,scroll)
page:SetSize(540,240)
scroll:SetScrollChild(page)
local body=label(page,0,0,536,"GameFontHighlight",pale)
body:SetSpacing(5)
local note=label(page,0,0,536,"GameFontHighlight",mint)
note:SetSpacing(4)
local offset,maxOffset=0,0
local function pan(d)
 offset=math.max(0,math.min(maxOffset,offset+d))
 scroll:SetVerticalScroll(offset)
end
scroll:EnableMouseWheel(true)
scroll:SetScript("OnMouseWheel",function(_,d) pan(-d*40) end)
local up=button(browse,913,161,24,25,"+",function() pan(-100) end)
local down=button(browse,913,375,24,25,"-",function() pan(100) end)
local search=at(CreateFrame("EditBox",nil,browse,"InputBoxTemplate"),35,63,206,28)
search:SetAutoFocus(false)
search:SetMaxLetters(80)
search:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
win:SetScript("OnHide",function() search:ClearFocus() end)
local hint=label(browse,32,100,290,"GameFontHighlightSmall",muted)
local count=label(browse,98,440,154,"GameFontNormal",gold)
count:SetJustifyH("CENTER")
local rows,tabs,sub,settings={},{},{},{}
local group,view,query,items,pos,first,detail=1,"Route","",{},1,1
local api,loadView,draw,selectRow
local function setPage(n)
 first=math.max(1,math.min(math.max(1,#items-8),n))
 for i,b in ipairs(rows) do
  local k=i+first-1
  local r=items[k]
  b:SetShown(r~=nil)
  if r then
   b.caption:SetText((r.level and r.level>0 and ("|cff8ad6bd"..r.level.."|r   ") or "")..(r.title or "Untitled"))
   b:paint(k==pos)
  end
 end
 count:SetText(#items>0 and (first.."–"..math.min(first+8,#items).." / "..#items) or "No matches")
end
for i=1,9 do
 local b=button(browse,25,120+(i-1)*34,298,32,"",function() selectRow(first+i-1) end)
 b.caption:SetJustifyH("LEFT")
 rows[i]=b
end
local function wheel(_,d) setPage(first-d*3) end
for _,b in ipairs(rows) do b:EnableMouseWheel(true) b:SetScript("OnMouseWheel",wheel) end
button(browse,26,431,61,29,"Prev",function() setPage(first-9) end)
button(browse,258,431,61,29,"Next",function() setPage(first+9) end)
local function find()
 search:ClearFocus()
 loadView(view,(search:GetText() or ""):lower():match("^%s*(.-)%s*$"))
end
search:SetScript("OnEnterPressed",find)
button(browse,252,62,67,29,"Search",find)
local track=button(browse,364,421,132,36,"Track",function()
 if detail then api.track(view,items[pos],detail) win:Hide() end
end)
track:paint(true)
local extra=button(browse,506,421,150,36,"",function()
 if not detail then return end
 local db=a.db
 if view=="Dungeons" or view=="Activities" then
  db.checked[detail.title]=not db.checked[detail.title]
  if view=="Dungeons" and db.checked[detail.title] then db.runs[detail.title]=(db.runs[detail.title] or 0)+1 end
 elseif detail.item then db.goals[detail.item]=not db.goals[detail.item] or nil
 elseif detail.flight then db.flights[detail.flight]=true
 elseif detail.id then db.skips[detail.id]=not db.skips[detail.id] or nil end
 draw()
end)
local queue=button(browse,666,421,128,36,"Add stop",function()
 if detail and detail.x then
  table.insert(a.db.queue,{zone=detail.zone,x=detail.x,y=detail.y,title=detail.title,body=detail.body})
  print("Trail Ledger • Added "..detail.title)
 end
end)
local plan=button(browse,804,421,116,36,"Plan run",function() api.plan() end)
local function where(p)
 if p.zone and p.x and p.y then return string.format("%s   %.1f, %.1f",p.zone,p.x,p.y) end
 return p.zone or ""
end
draw=function()
 local r=items[pos]
 local db=a.db
 if view=="Dungeons" and r then
  for i,v in ipairs(a.dungeons) do if v==r then db.lastDungeon=i break end end
 end
 detail=r and (view=="Route" and a.routeTarget(r) or a.detail(r)) or nil
 local p=detail or {}
 local dungeon=group==2 and a.dungeons[db.lastDungeon or 1]
 header:SetText((dungeon and dungeon.title or groups[group][1]).."   /   "..where(p))
 header:SetMaxLines(1)
 heading:SetText(p.title or "No entries")
 local text=p.body or (r and "" or "Try another search or select a different section.")
 if not r and (view=="prof" or view=="recipes" or view=="shopping" or view=="gather") then
  text=a.professionList().."\nOnly learned professions are shown. No matching entries in this section."
 end
 if not r and (view=="hunt" or view=="chain") then text=view=="hunt" and "Enter an item name or ID." or "Enter a quest ID." end
 if p.id and C_QuestLog.IsOnQuest(p.id) then
  for _,obj in ipairs(C_QuestLog.GetQuestObjectives(p.id) or {}) do
   if obj.text and not text:find(obj.text,1,true) then text=text.."\n"..(obj.finished and "|cff76e7b5Done  |r" or "•  ")..obj.text end
  end
 end
 local info=p.note or ""
 if p.item then
  if C_Item.GetItemInfo(p.item) then info=info.."\n"..a.compare(p.item,a.profile(db))
  elseif C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(p.item) end
 end
 if p.id and a.byID[p.id] then info=info.."\n#"..p.id.."   •   "..a.state(a.byID[p.id]) end
 if view=="Sweep" then info=info.."\n"..(a.sweep or "") end
 body:SetText(text)
 local y=body:GetStringHeight()+18
 note:ClearAllPoints() note:SetPoint("TOPLEFT",0,-y) note:SetText(info)
 local height=y+note:GetStringHeight()+10
 local mapHeight=a.sheet(page,p)
 page:SetHeight(math.max(240,height+(mapHeight>0 and mapHeight+82 or 0)))
 maxOffset=math.max(0,height+mapHeight-240)
 offset=0 pan(0)
 up:SetShown(maxOffset>0) down:SetShown(maxOffset>0)
 track:SetShown(r~=nil and (p.id or p.x or view=="Route" or view=="Smart") and true or false)
 local caption
 if view=="Dungeons" or view=="Activities" then caption=db.checked[p.title] and "Undo" or "Mark done"
 elseif p.item then caption=db.goals[p.item] and "Remove wish" or "Wishlist"
 elseif p.flight then caption=db.flights[p.flight] and "Learned" or "Mark learned"
 elseif p.id then caption=db.skips[p.id] and "Restore" or "Skip quest" end
 extra:SetShown(caption~=nil and r~=nil) extra.caption:SetText(caption or "")
 queue:SetShown(p.x~=nil and p.zone~=nil)
 plan:SetShown(dungeon~=nil and r~=nil)
 setPage(first)
end
selectRow=function(n) if items[n] then pos=n draw() end end
local function scaleWindow()
 local fit=math.min((UIParent:GetWidth()-24)/W,(UIParent:GetHeight()-24)/H)
 local scale=math.min(a.db.journalScale or 1,fit)
 win:SetScale(scale)
 local p=a.db.journalPosition
 win:ClearAllPoints()
 win:SetPoint("CENTER",UIParent,"CENTER",p and p.x/scale or 0,p and p.y/scale or 0)
end
local function refreshOptions()
 for _,b in ipairs(settings) do b.refresh() end
end
local function toggle(name,key,invert,x,y,apply)
 local b
 b=button(options,x,y,278,38,"",function()
  a.db[key]=not a.db[key]
  if apply then apply(a.db[key]) end
  refreshOptions() api.refresh()
 end)
 b.refresh=function()
  local on=(not not a.db[key])~=invert
  b.caption:SetText(name.."     "..(on and "ON" or "OFF")) b:paint(on)
 end
 settings[#settings+1]=b
end
local identity=label(options,36,23,577,"GameFontNormalLarge",gold)
identity:SetMaxLines(1)
button(options,640,14,278,38,"Character profiles",function() loadView("profiles") end)
toggle("Show tracker","hidden",true,36,66,function(v) api.visible(not v) end)
toggle("Compact tracker","compact",false,338,66)
toggle("Lock positions","locked",false,640,66, function(v) api.lock(v) end)
toggle("Direction arrow","noArrow",true,36,117)
toggle("Minimap line","noLine",true,338,117)
toggle("Map markers","noPins",true,640,117)
toggle("Gear tooltips","noTips",true,36,168,function() a.enableTips(a.db) end)
toggle("Minimap button","noLauncher",true,36,213,function() a.initMinimap(a.db) end)
toggle("Auctionator prices","auction",false,338,213)
toggle("Flight timer","flightTimer",false,640,213,a.configureTravel)
toggle("Zone hints","noHints",true,338,168)
button(options,640,168,278,38,"Reset positions",function() a.db.journalPosition=nil win:ClearAllPoints() win:SetPoint("CENTER") api.reset() end)
label(options,36,260,500,"GameFontNormalLarge",gold):SetText("Smart guide priorities")
for i,name in ipairs({"Balanced","Speed","Equipment","Dungeon","Economic","Exploration","Completionist","Custom"}) do
 local b=button(options,36+(i-1)%4*225,290+math.floor((i-1)/4)*47,208,38,name,function()
  a.db.style=name:lower() refreshOptions() api.refresh()
 end)
 b.refresh=function() b:paint(a.db.style==name:lower()) end
 settings[#settings+1]=b
end
for i,size in ipairs({.9,1,1.1,1.2}) do
 local b=button(options,36+(i-1)*148,397,138,33,("Size %d%%"):format(math.floor(size*100+.5)),function()
  a.db.journalScale=size scaleWindow() refreshOptions()
 end)
 b.refresh=function() b:paint((a.db.journalScale or 1)==size) end
 settings[#settings+1]=b
end
toggle("Terrain routing","directOnly",true,640,395,a.cancelRoute)
label(options,36,445,870,"GameFontHighlight",muted):SetText("Custom uses your /trail weights values. Choose Smart under Journey to preview suggestions.\nEnable Minimap line for walking routes. Direct means terrain guidance is unavailable or off.")
local native={Find=true,Sweep=true,Loot=true,hunt=true,chain=true,recipes=true,prof=true,shopping=true,gather=true,upgrades=true}
loadView=function(v,q,focus)
 view,query=v,q or ""
 local title
 for i,g in ipairs(groups) do for j=2,#g do if g[j][2]==view then group=i title=g[j][1] end end end
 for i,b in ipairs(tabs) do b:paint(i==group) end
 for i,b in ipairs(sub) do
  local entry=groups[group][i+1]
  b:SetShown(entry~=nil)
  if entry then b.caption:SetText(entry[1]) b:paint(view==entry[2]) end
 end
 local settingsView=view=="options"
 options:SetShown(settingsView) browse:SetShown(not settingsView)
 subtitle:SetText(a.zone().."   /   Level "..UnitLevel("player"))
 a.refreshStats()
 if settingsView then identity:SetText("Active profile  •  "..a.characterName()) refreshOptions() return end
 search:SetText(query)
 hint:SetText(({Find="Quest name, ID or zone",Sweep="Zone name or all",Loot="Zone name",hunt="Item name or ID",chain="Quest ID"})[view] or "Filter "..title:lower().." by name")
 local list=api.list(view,native[view] and query or "")
 items={} pos=1
 for i,p in ipairs(list) do
  if native[view] or query=="" or a.match(p.title,query) then
   items[#items+1]=p
   if (focus and p==focus) or (not focus and ((view=="Route" and i==a.db.index) or (view=="Dungeons" and i==a.db.lastDungeon))) then pos=#items end
  end
 end
 first=math.max(1,pos-3)
 draw()
end
for i,g in ipairs(groups) do tabs[i]=button(win,18+(i-1)*133,78,128,36,g[1],function() loadView(g[2][2]) end) end
for i=1,8 do sub[i]=button(browse,18+(i-1)*116,4,112,32,"",function() loadView(groups[group][i+1][2]) end) end
function a.openJournal(v,q,focus)
 if not api then return end
 if InCombatLockdown() then print("Trail Ledger journal is unavailable during combat.") return end
 scaleWindow()
 win:Show()
 loadView(v or view,q,focus)
end
function a.bindJournal(controller) api=controller end
function a.refreshTrades()
 if not win:IsShown() or InCombatLockdown() then return end
 if group==5 or view=="profiles" or view=="ledger" or view=="trainers" or view=="near" then
  loadView(view,query)
 end
end
function a.journalUpdate(item)
 if not win:IsShown() or not api or InCombatLockdown() or view=="options" then return end
 if search:HasFocus() then return end
 if item then
  if detail and detail.item==item and C_Item.GetItemInfo(item) then draw() end
 else loadView(view,query,items[pos]) end
end
a.journalState=function() return view,items,pos,detail end

-- Keep the launcher independent of the tracker and journal visibility.
function a.initMinimap(db)
 if a.minimapButton then
  a.launcherWatcher:SetShown(not db.noLauncher)
  a.minimapButton:SetShown(not db.noLauncher and Minimap:IsVisible())
  return
 end
 if db.noLauncher or not Minimap then return end
 -- Follow the map anchor without becoming a child managed by a button collector.
 local b=CreateFrame("Button",nil,UIParent)
 a.minimapButton=b
 b:SetSize(32,32)
 b:SetShown(Minimap:IsVisible())
 b:SetFrameStrata("MEDIUM")
 b:SetFrameLevel(8)
 b:RegisterForClicks("LeftButtonUp")
 b:RegisterForDrag("LeftButton")
 b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
 local back=b:CreateTexture(nil,"BACKGROUND")
 back:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
 back:SetSize(26,26)
 back:SetPoint("CENTER")
 local icon=b:CreateTexture(nil,"ARTWORK")
 icon:SetTexture("Interface\\Icons\\INV_Misc_Map_01")
 icon:SetSize(20,20)
 icon:SetPoint("CENTER")
 local border=b:CreateTexture(nil,"OVERLAY")
 border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
 border:SetSize(54,54)
 border:SetPoint("TOPLEFT",0,0)
 local function hideTip()
  if GameTooltip and GameTooltip:GetOwner()==b then GameTooltip:Hide() end
 end
 local function position()
  local angle=db.minimapAngle or math.rad(225)
  local x,y=math.cos(angle),math.sin(angle)
  if GetMinimapShape and GetMinimapShape()=="SQUARE" then
   local scale=math.max(math.abs(x),math.abs(y))
   x,y=x/scale,y/scale
  end
  b:ClearAllPoints()
  b:SetPoint("CENTER",Minimap,"CENTER",x*(Minimap:GetWidth()/2+4),y*(Minimap:GetHeight()/2+4))
 end
 function a.resetMinimap() db.minimapAngle=nil position() end
 local function drag()
  local cx,cy=Minimap:GetCenter()
  if not cx then return end
  local x,y=GetCursorPosition()
  local scale=Minimap:GetEffectiveScale()
  local dx,dy=x/scale-cx,y/scale-cy
  if dx*dx+dy*dy>1 then
   local angle=math.acos(math.max(-1,math.min(1,dx/math.sqrt(dx*dx+dy*dy))))
   db.minimapAngle=dy<0 and -angle or angle
   position()
  end
 end
 b:SetScript("OnDragStart",function()
  if db.locked then return end
  hideTip()
  b:SetScript("OnUpdate",drag)
 end)
 local function stop() b:SetScript("OnUpdate",nil) end
 b:SetScript("OnDragStop",stop)
 b:SetScript("OnHide",function() stop() hideTip() end)
 b:SetScript("OnEnter",function()
  if not GameTooltip then return end
  GameTooltip:SetOwner(b,"ANCHOR_LEFT")
  GameTooltip:AddLine("Trail Ledger",unpack(gold))
  GameTooltip:AddLine("Left-click to open Options",unpack(mint))
  if not db.locked then GameTooltip:AddLine("Drag to move around the minimap",.8,.85,.9) end
  GameTooltip:Show()
 end)
 b:SetScript("OnLeave",hideTip)
 b:SetScript("OnClick",function()
  hideTip()
  a.openJournal("options")
 end)
 -- Observe size/visibility from our own frame. Never hook or write to Minimap.
 local watcher=CreateFrame("Frame",nil,UIParent)
 watcher:SetShown(not db.noLauncher)
 a.launcherWatcher=watcher
 local elapsed,width,height=0
 watcher:SetScript("OnUpdate",function(_,dt)
  if db.noLauncher then return end
  elapsed=elapsed+dt
  if elapsed<.3 then return end
  elapsed=0
  local visible=Minimap:IsVisible()
  if visible~=b:IsShown() then b:SetShown(visible) end
  if visible and (width~=Minimap:GetWidth() or height~=Minimap:GetHeight()) then
   width,height=Minimap:GetWidth(),Minimap:GetHeight()
   position()
  end
 end)
 position()
end
