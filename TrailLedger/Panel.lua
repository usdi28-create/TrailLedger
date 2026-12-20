local _, addon = ...
local panel = CreateFrame("Frame","TrailLedgerPanel",UIParent)
panel:SetSize(326,190)
panel:SetClampedToScreen(true)
panel:Hide()
local db,steps
local auto=true
local quest=C_QuestLog
local ui=addon.ui
local bg=panel:CreateTexture(nil,"BACKGROUND")
bg:SetAllPoints()
addon.paint(bg,addon.colors.ink,.97)
ui.rect(panel,0,0,326,36,ui.sea,1,"BORDER")
ui.compass(panel,19,18,12)
ui.rect(panel,0,36,326,2,ui.sea,1,"BORDER")
local bar=ui.rect(panel,0,36,326,2,ui.gold,1,"ARTWORK")
local function label(font,x,y,width,lines,color)
    local line=panel:CreateFontString(nil,"OVERLAY",font)
    line:SetPoint("TOPLEFT",x,-y)
    line:SetWidth(width)
    line:SetMaxLines(lines)
    line:SetJustifyH("LEFT")
    line:SetTextColor(unpack(color))
    return line
end
local section=label("GameFontNormalSmall",39,12,248,1,ui.mint)
local title=label("GameFontNormalLarge",15,51,296,2,{1,.93,.76})
local body=label("GameFontHighlight",15,80,296,3,addon.colors.sand)
body:SetSpacing(3)
local nav=label("GameFontNormal",15,130,296,1,ui.gold)
local place,placeArrow
panel:SetScript("OnHide",addon.hideNavigation)
local function activeQuests()
    local entries={}
    for i=1,quest.GetNumQuestLogEntries() do
        local q=quest.GetInfo(i)
        if q and not q.isHeader and q.questID and q.questID>0 then
            entries[#entries+1]=q
        end
    end
    return entries
end
local function objectives(id)
    if quest.IsComplete(id) then return "Ready to turn in" end
    local lines={}
    for _,obj in ipairs(quest.GetQuestObjectives(id) or {}) do
        if obj.text then lines[#lines+1]=(obj.finished and "+ " or "- ")..obj.text end
    end
    return #lines>0 and table.concat(lines,"\n") or "In progress • see quest log for details"
end
local function completed(step)
    return step.id and quest.IsQuestFlaggedCompleted(step.id)
end
local function skipFinished()
    while db.index<#steps and addon.finished(steps[db.index]) do
        db.index=db.index+1
    end
end
local function sync(level)
    local first=1
    for i,step in ipairs(steps) do
        if step.level>level then break end
        if step.level>steps[first].level then first=i end
    end
    db.index=first
    auto=true
    skipFinished()
end
local mode,term="Route",""
local pages,index,selected={},1,nil
local current
local bagHint
local function phase(step)
    if not step or not step.id then return end
    if quest.IsOnQuest(step.id) then
        if quest.IsComplete(step.id) then return "TURN IN" end
        return "OBJECTIVE"
    end
    if completed(step) then return "DONE" end
    if addon.byID[step.id] and addon.state(addon.byID[step.id])~="Available" then return "CHECK" end
    return "ACCEPT"
end
local function location()
    if InCombatLockdown() then return addon.hideNavigation() end
    addon.navigate(current,db,nav)
end
local function choose(view,query)
    mode,term,index,selected=view,query or "",1,nil
    if view~="Rewards" then db.activeRun=view=="queue" and db.queue[1] and db.queue[1].runName or nil end
    if view=="Smart" or view=="Route" then db.follow=view=="Smart" end

end
local function list(view,q)
    if view=="Route" then return steps end
    if view=="Dungeons" then return addon.dungeons end
    if view=="Activities" then return addon.activities end
    if view=="Gear" or view=="Rewards" then return addon.gear(db,view=="Rewards") end
    if view=="Loot" then return addon.loot(q) end
    local entries=activeQuests()
    return addon.pages(view,q,entries) or addon.questPages(view,entries,q)
end
local pinned,prior
local function build()
    if mode=="Tracked" and pinned then
        pages={pinned.id and addon.byID[pinned.id] and addon.questCard(pinned.id) or pinned}
    else pages=list(mode,term) end
    if mode=="Route" then index=db.index end
    if selected then
        local found
        for i,page in ipairs(pages) do
            if page.id==selected then found=i break end
        end
        if found then index=found else selected=nil index=1 end
    elseif mode=="Smart" then index=1 end
    index=math.max(1,math.min(index,#pages))
end
local empty={
    queue="No more stops. Open the journal to choose your next route.",
    Sweep="No unfinished records found. Check coverage below, or use /trail sweep all.",
    Smart="No local pickups or visible quests. Expand your quest log or try Route.",
    Log="Expand the quest log or accept a quest.",
    Find="Search by quest name, zone or number with /trail find text.",
    Gear="No matching bag equipment. Use /trail profile hunter, agility, strength, caster, tank or healer.",
    Rewards="Open a quest reward window to compare items.",
    Loot="No indexed drops for this area. Try /trail loot zone."
}
local function display()
    local row=pages[index]
    if mode=="Route" then current=addon.routeTarget(row)
    elseif row then current=addon.detail(row)
    else current={title=mode=="queue" and "Route complete" or "No results",body=empty[mode] or "No matches yet. Check your filter or wait for indexing.",note=addon.coverage} end
    addon.current=current
    if row and mode~="resume" and mode~="Rewards" then
        db.last={title=current.title,body=current.body,zone=current.zone,x=current.x,y=current.y,note="Last viewed • "..mode}
    end
    local count=mode=="Route" and db.index or index
    local level=current.level and current.level>0 and ("Lv "..current.level.."  •  ") or ""
    local heading=current.runName and ("RUN • "..current.runName) or (current.act and current.act:upper()) or phase(current) or mode:upper()
    section:SetText(heading.."  •  "..level..(#pages>0 and count.." / "..#pages or "0"))
    bar:SetWidth(math.max(1,326*count/math.max(1,#pages)))
    title:SetText(current.title)
    local text=current.body or ""
    if current.id and quest.IsOnQuest(current.id) then text=objectives(current.id) end
    if mode=="Rewards" then text=current.body or "" end
    body:SetText(text)
    body:SetShown(not db.compact)
    body:ClearAllPoints()
    local y=51+title:GetStringHeight()+10
    body:SetPoint("TOPLEFT",15,-y)
    if not db.compact then y=y+body:GetStringHeight()+11 end
    nav:ClearAllPoints()
    nav:SetPoint("TOPLEFT",15,-y)
    panel:SetHeight(y+67)
    location()
end
local function render()
    if not db or not panel:IsShown() or InCombatLockdown() then return end
    build()
    display()
end
addon.rebuild=function() render() addon.journalUpdate() end
local function switch(view,query)
    choose(view,query)
    render()
end
local function move(delta)
    if InCombatLockdown() then return end
    if mode=="Route" then
        db.index=math.max(1,math.min(#steps,db.index+delta))
        auto=delta>0
        if auto then skipFinished() end
        index=db.index
    elseif #pages>0 then
        index=(index-1+delta)%#pages+1
        if mode=="Smart" or mode=="Log" then selected=pages[index].id end
    end
    display()
end
local function lock(value)
    db.locked=value
    addon.arrow:EnableMouse(not value)
end
local function visible(show)
    db.hidden=not show
    panel:SetShown(show)
end
local function track(view,row,p)
    if not row then return end
    visible(true)
    if view=="Route" then
        choose("Route")
        for i,r in ipairs(steps) do if r==row then db.index=i break end end
        auto=true
    elseif view=="Smart" or view=="Log" then
        choose(view)
        selected=row.id
    elseif view=="queue" then
        choose("queue")
        for i,r in ipairs(db.queue) do if row==r then index=i break end end
    else
        pinned=p
        choose("Tracked")
    end
    render()
end
local function planRun()
    if InCombatLockdown() then print("Trail Ledger • Plan a run after combat.") return end
    local dungeon=addon.dungeons[db.lastDungeon or 1]
    if not dungeon then print("Trail Ledger • Select a dungeon first.") return end
    local map=C_Map.GetBestMapForUnit("player")
    local zone=addon.zone()
    local connected=map and (zone==dungeon.zone or addon.leg(map,dungeon.zone))
    local stops={}
    for _,p in ipairs(addon.pages("plan","",{})) do
        if p.zone and p.x and p.y and (p.entrance or (connected and (p.zone==zone or addon.leg(map,p.zone)))) then
            p.runName=dungeon.title
            stops[#stops+1]=p
        end
    end
    if #stops==0 then print("Trail Ledger • No mapped stops for this dungeon.") return end
    local count=#stops
    for _,p in ipairs(db.queue) do
        if not p.runName then stops[#stops+1]=p end
    end
    db.queue=stops
    addon.hideNavigation()
    choose("queue")
    prior=nil
    visible(true)
    render()
    TrailLedgerJournal:Hide()
    if connected then
        print(("Trail Ledger • %s • %d stop(s) • %s"):format(dungeon.title,count,current.title))
    else
        print("Trail Ledger • Tracking the entrance. No mapped connection to "..dungeon.zone.." from here.")
    end
end
addon.bindJournal({plan=planRun,list=list,refresh=render,lock=lock,visible=visible,track=track,
    reset=function() place(true) placeArrow(true) if addon.resetMinimap then addon.resetMinimap() end end})
local function journal()
    if TrailLedgerJournal:IsShown() then TrailLedgerJournal:Hide() return end
    if mode=="Tracked" and current and current.id then addon.openJournal("Find",tostring(current.id))
    elseif mode=="Tracked" or mode=="Rewards" then addon.openJournal("Route")
    else addon.openJournal(mode,term,pages[index]) end
end
local function control(x,w,name,click)
    local b=ui.button(panel,0,0,w,26,name,click)
    b:ClearAllPoints()
    b:SetPoint("BOTTOMLEFT",x,10)
    return b
end
control(12,75,"Back",function() if mode=="Tracked" then switch("Route") else move(-1) end end)
control(94,138,"Journal",journal):paint(true)
control(239,75,"Next",function() if mode=="Tracked" then switch("Route") else move(1) end end)
ui.button(panel,292,5,27,25,"X",function() visible(false) end)
addon.getView=function() return mode,pages,index end
local elapsed,replan=0,0
panel:SetScript("OnUpdate",function(_,dt)
    elapsed=elapsed+dt
    if mode=="Route" and auto and db and steps[db.index] and steps[db.index].act=="go" and elapsed>=.08 and addon.finished(steps[db.index]) then skipFinished() render() end
    if mode=="Smart" and not selected then
        replan=replan+dt
        if replan>5 then
            replan=0
            render()
        end
    end
    if elapsed>=.08 then
        elapsed=0
        location()
    end
end)
local function login()
    local name,token=UnitRace("player")
    local className,class=UnitClass("player")
    local sky=string.find(string.lower(name.." "..token),"skyborne",1,true) or GetZoneText()=="Zephras Isle"


    TrailLedgerDB=TrailLedgerDB or {}
    db=TrailLedgerDB
    db.checked=db.checked or {}
    for _,key in ipairs({"noLine","noPins","noTips"}) do
        if db[key]==nil then db[key]=true end
    end
    if db.noLauncher==nil then
        local loaded=C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded
        db.noLauncher=loaded and loaded("EllesmereUIMinimap") or false
    end
    steps=addon.init(db,token,sky,class)
    if db.spec then addon.spec(db,db.spec:lower()) end
    addon.configureTravel()
    addon.enableTips(db)
    if db.queue[1] and db.queue[1].runName and db.activeRun then choose("queue") elseif db.follow then choose("Smart") end
    local loaded,why=pcall(addon.loadLibrary)
    if not loaded then addon.coverage="Index unavailable • "..tostring(why) print(addon.coverage) end
    if not db.index or not steps[db.index] then sync(UnitLevel("player")) end
    if db.index and steps[db.index] then skipFinished() end
    if db.x and not db.panelPosition then
        db.panelPosition={x=UIParent:GetWidth()/2+db.x,y=db.y+170-UIParent:GetHeight()/2}
        db.x,db.y=nil,nil
    end
    place=addon.movable(panel,db,"panelPosition",0)
    placeArrow=addon.movable(addon.arrow,db,"arrowPosition",UIParent:GetHeight()*.33)
    lock(db.locked or false)
    addon.initMinimap(db)
    if not db.hidden then panel:Show() end
    print("Trail Ledger loaded. "..(addon.alias and (addon.alias.." options opens settings.") or "Chat aliases unavailable."))
end
local pending,bagDirty=false,true
local function refresh()
    pending=false
    if not db or InCombatLockdown() then return end
    if bagDirty then
        bagDirty=false
        local hint=addon.bagAdvice()
        if hint and hint~=bagHint then print("Trail Ledger • "..hint) end
        bagHint=hint
    end
    if auto then skipFinished() end
    if db.noHints~=true and addon.ready and addon.zone()~=addon.lastHint then
        addon.lastHint=addon.zone()
        local tips=addon.opportunities(addon.lastHint)
        if tips[1] then print("Trail Ledger • "..tips[1].." • /trail near") end
    end
    render()
end
panel:SetScript("OnEvent",function(_,event,id)
    if event=="PLAYER_LOGIN" then
        if addon.started then return end
        local ok,err=pcall(login)
        if not ok then
            addon.startError=tostring(err)
            print("Trail Ledger startup failed: "..addon.startError)
            return
        end
        addon.started=true
    end
    if not addon.started then return end
    if event=="PLAYER_LOGOUT" then addon.saveProfile() return end
    if event=="PLAYER_MONEY" or event=="BAG_UPDATE_DELAYED" then
        addon.refreshStats()
        if TrailLedgerJournal:IsShown() and addon.journalState()=="economy" then addon.journalUpdate() end
    end
    if event=="SKILL_LINES_CHANGED" or event=="PLAYER_ENTERING_WORLD" or event=="TRADE_SKILL_SHOW" or event=="PLAYER_REGEN_ENABLED" then
        addon.skill=addon.skills()
        addon.refreshTrades()
    end
    if db and (event=="ZONE_CHANGED_NEW_AREA" or event=="PLAYER_ENTERING_WORLD") then db.visited[addon.zone()]=true end
    if event=="PLAYER_LEVEL_UP" and db and db.spec then addon.spec(db,db.spec:lower()) end
    if event=="BAG_UPDATE_DELAYED" then bagDirty=true end
    if event=="GET_ITEM_INFO_RECEIVED" then
        addon.journalUpdate(id)
        if mode~="Gear" and mode~="Rewards" and (not current or current.item~=id) then return end
    end
    if not db then return end
    if event=="QUEST_ACCEPTED" and mode=="Smart" and not selected and current and current.id then
        if quest.IsOnQuest(current.id) then selected=current.id end
    end
    if event=="QUEST_TURNED_IN" and prior and prior[1]=="Tracked" and pinned and pinned.id==id then prior={db.follow and "Smart" or "Route","",1,nil} end
    if event=="QUEST_TURNED_IN" and mode=="Tracked" and pinned and pinned.id==id then choose(db.follow and "Smart" or "Route") end
    if event=="QUEST_COMPLETE" and GetNumQuestChoices and GetQuestItemLink and GetNumQuestRewards then
        if mode~="Rewards" then prior={mode,term,index,selected} end
        choose("Rewards")
    elseif event=="QUEST_FINISHED" and prior then
        if mode=="Rewards" then mode,term,index,selected=prior[1],prior[2],prior[3],prior[4] end
        prior=nil
    elseif event=="QUEST_TURNED_IN" and selected==id then
        selected=nil
        index=1
    end
    if event=="QUEST_TURNED_IN" and prior and prior[4]==id then prior[4]=nil end
    if event=="QUEST_TURNED_IN" and id and steps[db.index] and id==steps[db.index].id then
        db.index=math.min(#steps,db.index+1)
        auto=true
    end
    if event=="QUEST_TURNED_IN" or event=="QUEST_ACCEPTED" or event=="PLAYER_EQUIPMENT_CHANGED" or event=="ZONE_CHANGED_NEW_AREA" then addon.journalUpdate() end
    if not pending then
        pending=true
        C_Timer.After(.15,refresh)
    end
end)
for _,event in ipairs({"PLAYER_LOGIN","PLAYER_LOGOUT","SKILL_LINES_CHANGED","TRADE_SKILL_SHOW","PLAYER_ENTERING_WORLD","PLAYER_LEVEL_UP","PLAYER_MONEY","QUEST_ACCEPTED","QUEST_COMPLETE","QUEST_FINISHED","PLAYER_EQUIPMENT_CHANGED","GET_ITEM_INFO_RECEIVED","BAG_UPDATE_DELAYED","QUEST_LOG_UPDATE","QUEST_TURNED_IN","PLAYER_REGEN_ENABLED","ZONE_CHANGED_NEW_AREA"}) do
    pcall(panel.RegisterEvent,panel,event)
end
function addon.command(msg)
    if not db then return end
    msg=msg:lower():match("^%s*(.-)%s*$")
    local cmd,query=msg:match("^(%S+)%s*(.-)$")
    local views={sweep="Sweep",smart="Smart",log="Log",route="Route",gear="Gear",dungeons="Dungeons",activities="Activities",find="Find",loot="Loot"}
    local reference=views[cmd] or (addon.views[cmd] and cmd)
    if reference and reference~="Route" and reference~="Smart" and reference~="queue" and reference~="plan" and not (cmd=="group" and query~="") and not (cmd=="wish" and query~="") then
        addon.openJournal(reference,query)
        return
    end
    if msg=="help" then
        print("/trail profiles • Character settings and learned professions")
        print("/trail terrain enables minimap routing • /trail direct uses straight lines • /trail line toggles the overlay")
        print("/trailledger options • /trailledger safe disables shared features and hides the tracker")
        print("/trail journal • /trail options • /trail toggles the tracker")
        print("/trail recipes <name> • /trail chain <quest ID> • /trail plan • /trail diagram")
        print("/trail menu • mode balanced|speed|equipment|dungeon|completionist|economic|exploration|custom")
        print("/trail weights <xp gear chains group gold exploration proximity> • /trail skip or restore <quest id>")
        print("/trail near • leave • resume • ledger • prep • bosses • attune • class • spec <name> • trainers • pets • rare • abilities")
        print("/trail hunt <item> • wish [id] • upgrades • bis • prof • shopping • gather • economy • budget <gold>")
        print("/trail group on|off • queue • add • clear • flights • learned • caves • run")

        print("/trail compact • /trail tips • /trail next • /trail prev • /trail sync")
        print("/trail sweep [zone or all] for unfinished quests • /trail quests and /trail drops in Dungeons")
        print("/trail smart • log • route • gear • dungeons [name] • activities • find [quest, zone or ID] • loot [zone]")
        print("In Dungeons use /trail quests or /trail drops. /trail profile hunter|agility|strength|caster|healer|tank")
        print(addon.coverage)
        print("Drag panel and arrow separately • /trail lock or unlock • /trail arrow and /trail line toggle guides")
        print("/trail toggles • /trail 1-60 jumps to a level • /trail log • /trail here syncs to your level • /trail center restores position")
        return
    elseif msg=="" and panel:IsShown() then
        db.hidden=true
        panel:Hide()
        return
    elseif msg=="plan" then
        return planRun()
    elseif msg=="menu" or msg=="journal" then journal() return
    elseif msg=="options" then addon.openJournal("options") return
    elseif cmd=="mode" then
        if addon.styles[query] then db.style=query choose("Smart") else print("Style: "..db.style) end
    elseif cmd=="weights" then
        local w={}
        for v in query:gmatch("%S+") do
            local x=tonumber(v)
            if not x or x<0 or x>10 then print("Use 7 numbers from 0 to 10.") return end
            w[#w+1]=x
        end
        if #w~=7 then print("Expected 7 weights. See /trail help.") return end
        db.custom=w db.style="custom" choose("Smart")
    elseif cmd=="skip" or cmd=="restore" then
        local id=tonumber(query) or (query=="" and current and current.id)
        if id then db.skips[id]=cmd=="skip" or nil auto=true skipFinished() selected=nil end
    elseif cmd=="spec" then
        if not addon.spec(db,query) then print("Use /trail class to see specializations.") end
        addon.openJournal("Gear") return
    elseif cmd=="budget" then
        local n=tonumber(query)
        if n and n>=0 and n<=1000000 then db.budget=math.floor(n) end
        addon.openJournal("economy") return
    elseif cmd=="group" then
        if query=="on" then db.share=true addon.configureTravel() addon.broadcast() elseif query=="off" then db.share=false addon.configureTravel() end
        addon.openJournal("group") return
    elseif cmd=="wish" then
        local id=tonumber(query)
        if id and id>0 and id<10000000 then db.goals[id]=not db.goals[id] or nil end
        addon.openJournal("wish") return
    elseif msg=="add" then
        if current and current.zone and current.x and current.y then
            table.insert(db.queue,{title=current.title,body=current.body,zone=current.zone,x=current.x,y=current.y})
            print("Waypoint added • "..#db.queue)
        else print("No coordinates on this page.") end
    elseif msg=="clear" then db.queue={} choose("queue")
    elseif msg=="learned" and current and current.flight then db.flights[current.flight]=true
    elseif msg=="run" then
        local d=addon.dungeons[db.lastDungeon or 1]
        db.runs[d.title]=(db.runs[d.title] or 0)+1 db.checked[d.title]=true addon.openJournal("ledger") return
    elseif cmd and addon.views[cmd] then choose(cmd,query)
    elseif msg=="compact" then db.compact=not db.compact
    elseif msg=="hints" then db.noHints=not db.noHints
    elseif msg=="tips" then
        db.noTips=not db.noTips
        addon.enableTips(db)
        print("Trail Ledger gear tips "..(db.noTips and "off" or "on"))
    elseif msg=="next" or msg=="prev" then
        if mode=="Tracked" then switch("Route") return end
        db.hidden=false
        panel:Show()
        render()
        move(msg=="next" and 1 or -1)
        return
    elseif msg=="sync" then
        auto=true
        selected=nil
        skipFinished()
    elseif msg=="safe" then
        db.noPins,db.noLine,db.noTips,db.noLauncher=true,true,true,true
        db.auction,db.flightTimer,db.share=false,false,false
        addon.configureTravel()
        addon.initMinimap(db)
        addon.hideNavigation()
        visible(false)
        TrailLedgerJournal:Hide()
        print("Trail Ledger shared features and tracker off. Reload to detach optional hooks.")
        return
    elseif msg=="center" then
        place(true)
        placeArrow(true)
        if addon.resetMinimap then addon.resetMinimap() end
    elseif msg=="lock" then lock(true)
    elseif msg=="unlock" then lock(false)
    elseif msg=="arrow" then db.noArrow=not db.noArrow
    elseif msg=="terrain" then db.directOnly,db.noLine=false,false
    elseif msg=="direct" then db.directOnly=true addon.cancelRoute()
    elseif msg=="line" then db.noLine=not db.noLine
    elseif views[cmd] then choose(views[cmd],query~="" and query or nil)
    elseif cmd=="profile" then
        print("Trail Ledger profile: "..addon.profile(db,query))
        addon.openJournal("Gear") return
    elseif msg=="here" then choose("Route") sync(UnitLevel("player"))
    elseif tonumber(msg) then choose("Route") sync(math.max(1,math.min(60,tonumber(msg)))) end
    db.hidden=false
    panel:Show()
    render()
end
