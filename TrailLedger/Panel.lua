local _, addon = ...
local panel = CreateFrame("Frame","TrailLedgerPanel",UIParent)
panel:SetSize(372,340)
panel:SetClampedToScreen(true)
panel:Hide()
local db, steps, identity
local auto=true
local quest = C_QuestLog
local function stripe(layer,r,g,b,a)
    local t=panel:CreateTexture(nil,layer)
    t:SetColorTexture(r,g,b,a)
    return t
end
stripe("BACKGROUND",.035,.065,.09,.96):SetAllPoints()
local bar=stripe("ARTWORK",.27,.84,.72,1)
bar:SetPoint("TOPLEFT")
bar:SetHeight(3)
local function label(font,r,g,b)
    local line=panel:CreateFontString(nil,"OVERLAY",font)
    line:SetWidth(338)
    line:SetJustifyH("LEFT")
    line:SetTextColor(r,g,b)
    return line
end
local header=label("GameFontNormal",.43,.92,.8)
header:SetPoint("TOPLEFT",16,-15)
local stats=label("GameFontHighlight",.8,.86,.91)
stats:SetPoint("TOPLEFT",16,-38)
local section=label("GameFontNormal",.95,.76,.44)
section:SetPoint("TOPLEFT",16,-66)
local title=label("GameFontNormalLarge",1,.95,.82)
title:SetPoint("TOPLEFT",16,-88)
local body=label("GameFontHighlight",.96,.97,1)
body:SetSpacing(3)
local status=label("GameFontHighlight",.48,.92,.81)
status:SetSpacing(3)
local nav=label("GameFontNormal",.97,.8,.54)
local place,placeArrow,lockButton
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
local current,action,compactButton,questButton,dropButton
local tabs={}
local preview=label("GameFontHighlight",.72,.8,.87)
preview:SetMaxLines(2)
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
    if view=="Smart" or view=="Route" then db.follow=view=="Smart" end
    if view=="Dungeons" and not query and db.lastDungeon and addon.dungeons[db.lastDungeon] then
        index=db.lastDungeon
    elseif view=="Dungeons" or view=="Activities" then
        local level=UnitLevel("player")
        for i,p in ipairs(view=="Dungeons" and addon.dungeons or addon.activities) do
            if p.level<=level then index=i end
            if query and p.title:lower():find(query,1,true) then index=i break end
        end
    end
end
local function build()
    if mode=="Route" then
        pages=steps
        index=db.index
    elseif mode=="Dungeons" then pages=addon.dungeons
    elseif mode=="Activities" then pages=addon.activities
    elseif mode=="Gear" or mode=="Rewards" then pages=addon.gear(db,mode=="Rewards")
    elseif mode=="Loot" then pages=addon.loot(term)
    else local entries=activeQuests() pages=addon.pages(mode,term,entries) or addon.questPages(mode,entries,term) end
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
    if mode=="Dungeons" then db.lastDungeon=index end
    local dungeonView=mode=="Dungeons" and not db.compact
    questButton:SetShown(dungeonView)
    dropButton:SetShown(dungeonView)
    for _,b in ipairs(addon.dungeonButtons) do b:SetShown(dungeonView) end
    if mode=="Route" then current=addon.routeTarget(row)
    elseif row then current=addon.detail(row)
    else current={title="No results",body=empty[mode] or "No matches yet. Check your filter or wait for indexing.",note=addon.coverage} end
    addon.current=current
    if row and mode~="resume" and mode~="Rewards" then
        db.last={title=current.title,body=current.body,zone=current.zone,x=current.x,y=current.y,note="Last viewed • "..mode}
    end
    local count=mode=="Route" and db.index or index
    local level=current.level and current.level>0 and ("Lv "..current.level.."  •  ") or ""
    local heading=(current.act and current.act:upper()) or phase(current) or mode:upper()
    section:SetText(heading.."  •  "..level..(#pages>0 and count.." / "..#pages or "0"))
    bar:SetWidth(372*count/math.max(1,#pages))
    title:SetText(current.title)
    body:SetText(current.body)
    local note=current.note
    action:SetText("My level")
    if mode=="Route" then
        if completed(current) then note="Turned in • Next to continue"
        elseif current.id and quest.IsOnQuest(current.id) then note=objectives(current.id)
        elseif current.id then note="Quest #"..current.id.." • Pick up or skip with Next"
        else note="Manual stop • Next when ready" end
        if current.id and not quest.IsOnQuest(current.id) and addon.byID[current.id] then note=addon.state(addon.byID[current.id]).." • "..note end
        if current.act then note=current.act:upper().." • "..(current.chapter or "").."\n"..note end
    elseif mode=="Activities" or mode=="Dungeons" then
        local key=current.title
        action:SetText(db.checked[key] and "Undo" or "Done")
        note=db.checked[key] and "Checked off • saved for this character" or "Mark Done when finished"
        if mode=="Dungeons" and db.compact then note=note.."\n/trail quests or /trail drops for this area" end
    elseif mode=="Sweep" then
        note=(note or "").."\n"..addon.sweep
    elseif mode=="Smart" or mode=="Log" or mode=="Find" then
        action:SetText(selected and "Unpin" or "Pin")
        if mode=="Smart" and row then note=note.."\n"..addon.coverage end
    elseif current.item then
        local link=C_Item.GetItemInfo(current.item)
        if link then
            body:SetText((current.body or "").."\n"..addon.compare(current.item,addon.profile(db)))
        elseif C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(current.item) end
    end
    if current.item then action:SetText(db.goals[current.item] and "Unwish" or "Wish") end
    if current.flight then action:SetText("Learned") end
    local nextText
    if mode=="Smart" or mode=="Route" or mode=="Log" then
        local upcoming=pages[index+1]
        if upcoming then nextText="Next • "..upcoming.title end
        if current.id and current.target and mode=="Route" then
            note=current.target.." • "..(note or "")
        end
        local progress=addon.zoneProgress()
        if progress then nextText=progress..(nextText and "\n"..nextText or "") end
    elseif mode=="Gear" then
        nextText=bagHint or ("Scoring • "..addon.profile(db))
    end
    if mode=="Smart" and not db.compact then
        local tips=addon.opportunities(addon.zone())
        if tips[1] then nextText=tips[1].."\n"..(nextText or "") end
    end
    if db.compact then nextText=nil end
    if current.id and addon.byID[current.id] and mode=="Sweep" then note=addon.state(addon.byID[current.id]).." • "..note end
    preview:SetText(nextText or "")
    preview:SetShown(nextText~=nil)
    status:SetText(note or "")
    compactButton:SetText(db.compact and "Expand" or "Compact")
    for _,b in ipairs(tabs) do b:SetShown(not db.compact) end
    stats:SetShown(not db.compact)
    section:ClearAllPoints()
    section:SetPoint("TOPLEFT",16,db.compact and -41 or -66)
    title:ClearAllPoints()
    title:SetPoint("TOPLEFT",16,db.compact and -63 or -88)
    local function below(line,previous)
        line:ClearAllPoints()
        line:SetPoint("TOPLEFT",previous,"TOPLEFT",0,-previous:GetStringHeight()-13)
    end
    below(body,title)
    below(status,body)
    below(nav,status)
    location()
    below(preview,nav)
    local extra=nextText and preview:GetStringHeight()+13 or 0
    if dungeonView then extra=extra+30 end
    extra=extra+addon.sheet(panel,current)
    panel:SetHeight((db.compact and 165 or 220)+extra+title:GetStringHeight()+body:GetStringHeight()+status:GetStringHeight()+nav:GetStringHeight())
end
local function render()
    if not db or not panel:IsShown() or InCombatLockdown() then return end
    local money=GetMoney()
    local free=0
    for bag=0,4 do
        local count,family=C_Container.GetContainerNumFreeSlots(bag)
        if family==0 then free=free+count end
    end
    header:SetText(identity)
    stats:SetText(string.format("Lv %d   •   %dg %02ds   •   %d bag slots free",UnitLevel("player"),math.floor(money/10000),math.floor(money/100)%100,free))
    build()
    display()
end
addon.rebuild=render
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
local function button(text,x,w,click,y)
    local b=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate")
    b:SetSize(w,25)
    b:SetPoint("BOTTOMLEFT",x,y or 12)
    b:SetText(text)
    b:SetScript("OnClick",click)
    return b
end
button("Back",12,65,function() move(-1) end)
button("Next",80,65,function() move(1) end)
button("Guide",148,76,function() addon.menu(panel,switch) end)
action=button("My level",227,86,function()
    if mode=="Dungeons" or mode=="Activities" then
        db.checked[current.title]=not db.checked[current.title]
        if mode=="Dungeons" and db.checked[current.title] then db.runs[current.title]=(db.runs[current.title] or 0)+1 end
        render()
    elseif mode=="Smart" or mode=="Log" or mode=="Find" then
        if selected then selected=nil else selected=pages[index] and pages[index].id end
        render()
    elseif current and current.item then
        db.goals[current.item]=not db.goals[current.item] or nil
        render()
    elseif current and current.flight then db.flights[current.flight]=true render()
    else
        sync(UnitLevel("player"))
        switch("Route")
    end
end)
button("X",316,43,function() db.hidden=true panel:Hide() end)
for _,tab in ipairs({{"Route",12,58},{"Smart",73,60},{"Dungeons",136,86},{"Gear",225,50},{"Activities",278,81}}) do
    local view=tab[1]
    tabs[#tabs+1]=button(view,tab[2],tab[3],function() switch(view) end,42)
end
questButton=button("Prepare",12,84,function() switch("prep") end,72)
dropButton=button("Drops",101,80,function() switch("drops") end,72)
local bosses=button("Bosses",186,82,function() switch("bosses") end,72)
local quests=button("Quests",273,86,function() switch("quests") end,72)
addon.dungeonButtons={bosses,quests}
local function lock(value)
    db.locked=value
    lockButton:SetText(value and "Unlock" or "Lock")
    addon.arrow:EnableMouse(not value)
end
lockButton=button("Lock",0,68,function() lock(not db.locked) end)
lockButton:ClearAllPoints()
lockButton:SetPoint("TOPRIGHT",-10,-7)
compactButton=button("Compact",0,81,function()
    db.compact=not db.compact
    render()
end)
compactButton:ClearAllPoints()
compactButton:SetPoint("TOPRIGHT",-81,-7)
header:SetWidth(193)
header:SetMaxLines(1)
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
    identity=name.." "..className

    TrailLedgerDB=TrailLedgerDB or {}
    db=TrailLedgerDB
    db.checked=db.checked or {}
    steps=addon.init(db,token,sky,class)
    if db.spec then addon.spec(db,db.spec:lower()) end
    addon.enableTips(db)
    if db.follow then choose("Smart") end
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
    if not db.hidden then panel:Show() end
    print("Trail Ledger loaded. /trail toggles the guide. /trail help for commands.")
end
local pending,bagDirty=false,true
local prior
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
    if event=="PLAYER_LOGIN" then login() end
    if db and (event=="ZONE_CHANGED_NEW_AREA" or event=="PLAYER_ENTERING_WORLD") then db.visited[addon.zone()]=true end
    if event=="PLAYER_LEVEL_UP" and db and db.spec then addon.spec(db,db.spec:lower()) end
    if event=="BAG_UPDATE_DELAYED" then bagDirty=true end
    if event=="GET_ITEM_INFO_RECEIVED" then
        if mode~="Gear" and mode~="Rewards" and (not current or current.item~=id) then return end
    end
    if not db then return end
    if event=="QUEST_ACCEPTED" and mode=="Smart" and not selected and current and current.id then
        if quest.IsOnQuest(current.id) then selected=current.id end
    end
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
    if not pending then
        pending=true
        C_Timer.After(.15,refresh)
    end
end)
for _,event in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","PLAYER_LEVEL_UP","PLAYER_MONEY","QUEST_ACCEPTED","QUEST_COMPLETE","QUEST_FINISHED","PLAYER_EQUIPMENT_CHANGED","GET_ITEM_INFO_RECEIVED","BAG_UPDATE_DELAYED","QUEST_LOG_UPDATE","QUEST_TURNED_IN","PLAYER_REGEN_ENABLED","ZONE_CHANGED_NEW_AREA"}) do
    pcall(panel.RegisterEvent,panel,event)
end
SLASH_TRAILLEDGER1="/trail"
SlashCmdList.TRAILLEDGER=function(msg)
    if not db then return end
    msg=msg:lower():match("^%s*(.-)%s*$")
    local cmd,query=msg:match("^(%S+)%s*(.-)$")
    local views={sweep="Sweep",smart="Smart",log="Log",route="Route",gear="Gear",dungeons="Dungeons",activities="Activities",find="Find",loot="Loot"}
    if msg=="help" then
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
        for _,p in ipairs(addon.pages("plan","",{})) do table.insert(db.queue,p) end
        choose("queue")
    elseif msg=="menu" then db.hidden=false panel:Show() render() addon.menu(panel,switch) return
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
        choose("Gear")
    elseif cmd=="budget" then
        local n=tonumber(query)
        if n and n>=0 and n<=1000000 then db.budget=math.floor(n) end
        choose("economy")
    elseif cmd=="group" then
        if query=="on" then db.share=true addon.broadcast() elseif query=="off" then db.share=false end
        choose("group")
    elseif cmd=="wish" then
        local id=tonumber(query)
        if id and id>0 and id<10000000 then db.goals[id]=not db.goals[id] or nil end
        choose("wish")
    elseif msg=="add" then
        if current and current.zone and current.x and current.y then
            table.insert(db.queue,{title=current.title,body=current.body,zone=current.zone,x=current.x,y=current.y})
            print("Waypoint added • "..#db.queue)
        else print("No coordinates on this page.") end
    elseif msg=="clear" then db.queue={} choose("queue")
    elseif msg=="learned" and current and current.flight then db.flights[current.flight]=true
    elseif msg=="run" then
        local d=addon.dungeons[db.lastDungeon or 1]
        db.runs[d.title]=(db.runs[d.title] or 0)+1 db.checked[d.title]=true choose("ledger")
    elseif cmd and addon.views[cmd] then choose(cmd,query)
    elseif msg=="compact" then db.compact=not db.compact
    elseif msg=="hints" then db.noHints=not db.noHints
    elseif msg=="tips" then
        db.noTips=not db.noTips
        print("Trail Ledger gear tips "..(db.noTips and "off" or "on"))
    elseif msg=="next" or msg=="prev" then
        db.hidden=false
        panel:Show()
        render()
        move(msg=="next" and 1 or -1)
        return
    elseif msg=="sync" then
        auto=true
        selected=nil
        skipFinished()
    elseif msg=="center" then
        place(true)
        placeArrow(true)
    elseif msg=="lock" then lock(true)
    elseif msg=="unlock" then lock(false)
    elseif msg=="arrow" then db.noArrow=not db.noArrow
    elseif msg=="line" then db.noLine=not db.noLine
    elseif views[cmd] then choose(views[cmd],query~="" and query or nil)
    elseif cmd=="profile" then
        print("Trail Ledger profile: "..addon.profile(db,query))
        choose("Gear")
    elseif msg=="here" then choose("Route") sync(UnitLevel("player"))
    elseif tonumber(msg) then choose("Route") sync(math.max(1,math.min(60,tonumber(msg)))) end
    db.hidden=false
    panel:Show()
    render()
end
