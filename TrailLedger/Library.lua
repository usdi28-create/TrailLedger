local name, addon = ...
local log=C_QuestLog
local lib, raceMask, classMask
local catalog, byID, drops = {},{},{}
local areaNames,localStarts={},{}
local function areaName(id)
    if not id or id<=0 then return "" end
    if not areaNames[id] then
        areaNames[id]=C_Map.GetAreaInfo(id) or ""
    end
    return areaNames[id]
end
local function allowed(mask,player)
    return not mask or mask==0 or not player or addon.has(mask,player)
end
local function read(entity,key,id)
    if entity and entity[key] then return entity[key](id) end
end
local function eachSource(groups,visit)
    for i,kind in ipairs({"Npc","Object","Item"}) do
        for _,row in ipairs(groups[i] or {}) do
            local id=type(row)=="table" and row[1] or row
            if type(id)=="number" and id>0 then visit(kind,id) end
        end
    end
end
local function sources(kind,id,visit)
    if kind~="Item" then return visit(kind,id) end
    for _,npc in ipairs(read(lib.Item,"npcDrops",id) or {}) do visit("Npc",npc) end
    for _,obj in ipairs(read(lib.Item,"objectDrops",id) or {}) do visit("Object",obj) end
end
local function scanQuest(id)
    local q=lib.Quest
    if not allowed(read(q,"requiredRaces",id),raceMask) or not allowed(read(q,"requiredClasses",id),classMask) then return end
    local title=q.name(id)
    if not title or title=="" or title:lower():match("^zzold") then return end
    local minimum=q.requiredLevel(id) or 0
    if minimum>60 then return end
    local row={id=id,title=title,level=read(q,"questLevel",id) or minimum,
        minimum=minimum,area=areaName(read(q,"zoneOrSort",id)),starts={}}
    eachSource(q.startedBy(id) or {},function(kind,key)
        sources(kind,key,function(group,index)
            for area in pairs(lib[group].spawns(index) or {}) do
                row.starts[areaName(area)]=true
            end
        end)
    end)
    for zone in pairs(row.starts) do
        if zone~="" then
            localStarts[zone]=localStarts[zone] or {}
            table.insert(localStarts[zone],row)
        end
    end
    local data=addon.records.Quest[id]
    for _,j in ipairs({12,13}) do for _,parent in ipairs(data[j] or {}) do addon.unlocks[parent]=(addon.unlocks[parent] or 0)+1 end end
    catalog[#catalog+1]=row
    byID[id]=row
end
local function indexDrops(id)
    local r=addon.records.Item[id]
    for _,q in ipairs(r[6] or {}) do
        addon.rewards[q]=addon.rewards[q] or {}
        table.insert(addon.rewards[q],id)
    end
    local npcs=read(lib.Item,"npcDrops",id)
    if not npcs then return end
    for _,npc in ipairs(npcs) do
        if type(npc)=="number" then
            for area in pairs(lib.Npc.spawns(npc) or {}) do
                local zone=areaName(area)
                if zone~="" then
                    drops[zone]=drops[zone] or {}
                    drops[zone][#drops[zone]+1]=id*1000000+npc
                end
            end
        end
    end
end
function addon.loadLibrary()
    addon.coverage="Preparing Forever index"
    lib=addon.dataset()
    local _,_,race=UnitRace("player")
    local _,_,class=UnitClass("player")
    raceMask=lib.Enum.raceMaskById[race]
    classMask=class and 2^(class-1)
    local worker=CreateFrame("Frame")
    local quests=lib.Quest.GetAllIds()
    local items=lib.Item.GetAllIds()
    local cursor=1
    local failures=0
    local function batch()
        if InCombatLockdown() then return end
        local start=debugprofilestop and debugprofilestop()
        for i=1,60 do
            if cursor>#quests+#items then
                worker:SetScript("OnUpdate",nil)
                addon.coverage=string.format("%d class/race quest records • %d read errors",#catalog,failures)
                addon.ready=true
                addon.rebuild()
                return
            end
            local ok
            if cursor<=#quests then ok=pcall(scanQuest,quests[cursor])
            else ok=pcall(indexDrops,items[cursor-#quests]) end
            if not ok then failures=failures+1 end
            cursor=cursor+1
            if start and debugprofilestop()-start>2 then break end
        end
        addon.coverage="Indexing Forever • "..math.floor(100*(cursor-1)/(#quests+#items)).."%"
    end
    worker:SetScript("OnUpdate",batch)
end
local function missing(row)
    if not lib then return end
    local q=lib.Quest
    for _,id in ipairs(read(q,"preQuestGroup",row.id) or {}) do
        if id>0 and not log.IsQuestFlaggedCompleted(id) then return id end
    end
    local any
    for _,id in ipairs(read(q,"preQuestSingle",row.id) or {}) do
        if id>0 then
            if log.IsQuestFlaggedCompleted(id) then return end
            if not any or (byID[id] and not byID[any]) or log.IsOnQuest(id) then any=id end
        end
    end
    return any
end
addon.catalog,addon.byID,addon.starts,addon.drops=catalog,byID,localStarts,drops
addon.missing=missing
addon.area=areaName
function addon.block(row,level)
    local id=row.id
    local q=addon.records.Quest[id]
    if not q then return "Unverified" end
    local function started(i) return i and i>0 and (log.IsOnQuest(i) or log.IsQuestFlaggedCompleted(i)) end
    if row.minimum>level then return "Requires level "..row.minimum end
    if q[32] and q[32]>0 and q[32]<level then return "Above level limit" end
    for _,i in ipairs(q[16] or {}) do if started(i) then return "Exclusive with #"..i end end
    if started(q[22]) or started(q[27]) or (q[33] and log.IsQuestFlaggedCompleted(q[33])) then return "Superseded" end
    if q[36] and log.IsOnQuest(q[36]) then return "Conflicting quest" end
    if q[25] and not log.IsOnQuest(q[25]) then return "Needs active #"..q[25] end
    if q[34] and not started(q[34]) then return "Needs #"..q[34] end
    if q[18] and (addon.skill[q[18][1]] or 0)<(q[18][2] or 1) then return "Skill "..q[18][1].." required" end
    for _,k in ipairs({19,20}) do
        local r=q[k]
        if r then
            local f=C_Reputation and C_Reputation.GetFactionDataByID and C_Reputation.GetFactionDataByID(r[1])
            local rep=f and f.currentStanding
            if not rep or (k==19 and rep<r[2]) or (k==20 and rep>=r[2]) then return "Check reputation #"..r[1] end
        end
    end
    if q[30] and not addon.known(q[30]) then return "Requires spell #"..q[30] end
    if q[31] and not addon.known(q[31]) then return "Check specialization #"..q[31] end
    if q[35] then
        local ok=false
        for _,r in ipairs(q[35]) do if (addon.skill[r[1]] or 0)>=r[2] then ok=true end end
        if not ok then return "Profession rank required" end
    end
    local pre=missing(row)
    if pre then return "Prerequisite #"..pre end
end
function addon.state(row)
    if log.IsOnQuest(row.id) then return log.IsComplete(row.id) and "Turn in" or "Active" end
    local flags=addon.records.Quest[row.id][24] or 0
    if flags%2==1 then return "Repeatable" end
    if log.IsQuestFlaggedCompleted(row.id) then return "Completed" end
    return addon.block(row,UnitLevel("player")) or (addon.db.skips[row.id] and "Skipped" or "Available")
end
local function eligible(row,level)
    return addon.state(row)=="Available"
end
local function context()
    local map=C_Map.GetBestMapForUnit("player")
    local info=map and C_Map.GetMapInfo(map)
    local pos=map and C_Map.GetPlayerMapPosition(map,"player")
    local ctx={map=map,zone=info and info.name or "",x=50,y=50,w=1.5,h=1}
    if pos then
        local x,y=pos:GetXY()
        ctx.x,ctx.y=x*100,y*100
        local w,h=C_Map.GetMapWorldSize(map)
        if w and h and w>0 and h>0 then ctx.w,ctx.h=w/100,h/100 end
    end
    return ctx
end
local function consider(step,ctx,zone,x,y,label)
    if not x or not y or x<0 or y<0 or x>100 or y>100 or zone=="" then return end
    local distance=math.sqrt(((x-ctx.x)*ctx.w)^2+((y-ctx.y)*ctx.h)^2)
    if zone~=ctx.zone then distance=distance+100000 end
    if zone==ctx.zone then
        step.points=step.points or {}
        if #step.points<30 then table.insert(step.points,{x,y}) end
    end
    if not step.distance or distance<step.distance then
        step.distance,step.zone,step.x,step.y,step.target=distance,zone,x,y,label
    end
end
local function locate(step,ctx,field,objectives)
    local groups=read(lib.Quest,field,step.id) or {}
    local total=0
    eachSource(groups,function() total=total+1 end)
    local n=0
    eachSource(groups,function(kind,id)
        n=n+1
        local label=lib[kind].name(id) or (kind.." #"..id)
        if field=="objectives" then
            local match
            for _,obj in ipairs(objectives) do
                if obj.text and obj.text:lower():find(label:lower(),1,true) then match=obj break end
            end
            if match and match.finished then return end
            if not match and total==#objectives and objectives[n].finished then return end
        end
        step.hint=step.hint or label
        sources(kind,id,function(group,key)
            local target=label
            if kind=="Item" then target=label.." • "..(lib[group].name(key) or "source") end
            for area,points in pairs(lib[group].spawns(key) or {}) do
                local zone=areaName(area)
                for _,pt in ipairs(addon.unpackPoints(points)) do consider(step,ctx,zone,pt[1],pt[2],target) end
            end
        end)
    end)
end
local function describe(row,ctx)
    local id=row.id
    local step={id=id,title=row.title,objective=true,level=row.level}
    local active=log.IsOnQuest(id)
    local ready=active and log.IsComplete(id)
    local objectives=active and log.GetQuestObjectives(id) or {}
    local phase=ready and "Turn in" or active and "Do" or "Pick up"
    local field=ready and "finishedBy" or active and "objectives" or "startedBy"
    if active and ctx.map and log.GetNextWaypointForMap then
        local x,y=log.GetNextWaypointForMap(id,ctx.map)
        if x and y and x>0 and y>0 then consider(step,ctx,ctx.zone,x*100,y*100,"Game waypoint") end
    end
    if lib and not step.distance then
        local ok=pcall(locate,step,ctx,field,objectives)
        if not ok then step.hint="Source unavailable • use the quest log" end
    end
    local loc=addon.QUEST_OBJECTIVE_LOCS[id]
    if active and not ready and not step.distance and loc then consider(step,ctx,addon.mapName(loc[1]) or "",loc[2],loc[3],"Objective area") end
    local lines={}
    for _,obj in ipairs(objectives) do
        if obj.text and not obj.finished then lines[#lines+1]=obj.text end
    end
    local source=step.target or step.hint
    if source then table.insert(lines,1,source) end
    if #lines==0 then lines[1]=ready and "Check your quest log for the recipient." or "Open the quest text for instructions." end
    step.body=table.concat(lines,"\n")
    step.note=phase.." • #"..id.." • "..(step.zone or row.area or "Location unknown")
    if not active and log.IsQuestFlaggedCompleted(id) then step.note="Completed • #"..id
    elseif not active and lib then
        local pre=missing(row)
        if pre then step.note="Prerequisite • "..(lib.Quest.name(pre) or tostring(pre)).." (#"..pre..")"
        elseif row.minimum and row.minimum>UnitLevel("player") then step.note="Requires level "..row.minimum.." • #"..id
        else step.note=addon.state(row).." • #"..id.." • "..(step.zone or row.area or "") end
    end
    step.rank=(step.distance or 200000)+(active and 0 or 100)+(ready and -80 or 0)
    addon.rate(step,active,ready)
    return step
end
addon.describe=function(r) return describe(r,context()) end
local function contains(s,term) return s and s:lower():find(term,1,true) end
function addon.questPages(mode,entries,term)
    term=term or ""
    local ctx=context()
    local pages,seen={},{}
    local function append(row)
        if seen[row.id] then return end
        local page=describe(row,ctx)
        pages[#pages+1]=page
        seen[row.id]=true
    end
    if mode=="Smart" or mode=="Log" then
        for _,q in ipairs(entries) do append(byID[q.questID] or {id=q.questID,title=q.title}) end
    end
    if mode=="Sweep" then
        local zone=term~="" and term or ctx.zone:lower()
        local total=0
        for _,row in ipairs(catalog) do
            if zone=="all" or (zone~="" and contains(row.area,zone)) or addon.inZone(row,zone) then
                total=total+1
                if addon.state(row)~="Completed" then pages[#pages+1]=row end
            end
        end
        table.sort(pages,function(a,b)
            if a.minimum==b.minimum then return a.id<b.id end
            return a.minimum<b.minimum
        end)
        addon.sweep=string.format("%s • %d of %d nonrepeatable completions",zone,total-#pages,total)
    elseif mode=="Smart" or mode=="Find" then
        local level=UnitLevel("player")
        local pool=mode=="Smart" and (localStarts[ctx.zone] or {}) or catalog
        for _,row in ipairs(pool) do
            if mode=="Find" then
                if tonumber(term)==row.id or contains(row.title,term) or contains(row.area,term) then
                    pages[#pages+1]=row
                end
            elseif row.starts[ctx.zone] and not seen[row.id] and (log.IsOnQuest(row.id) or eligible(row,level)) then
                append(row)
            end
        end
    end
    if mode=="Smart" then
        table.sort(pages,function(a,b)
            if a.rank==b.rank then return a.id<b.id end
            return a.rank<b.rank
        end)
    end
    return pages
end
function addon.detail(row)
    if row.starts then
        local source=row
        local seen={}
        while not log.IsOnQuest(source.id) and not log.IsQuestFlaggedCompleted(source.id) do
            seen[source.id]=true
            local pre=missing(source)
            if not pre or seen[pre] or not byID[pre] then break end
            source=byID[pre]
        end
        local detail=describe(source,context())
        if source~=row then
            detail.body="Prerequisite for "..row.title.."\n"..detail.body
        end
        return detail
    end
    return row
end
function addon.loot(term)
    term=term or ""
    if term=="" then term=context().zone:lower() end
    local results={}
    for zone,items in pairs(drops) do
        if contains(zone,term) then
            for _,packed in ipairs(items) do
                local record={id=math.floor(packed/1000000),npc=packed%1000000}
                results[#results+1]={title=lib.Item.name(record.id) or ("Item #"..record.id),
                    body=zone.." • "..(lib.Npc.name(record.npc) or ("NPC #"..record.npc)),
                    note="Recorded drop source • item #"..record.id,item=record.id}
            end
        end
    end
    table.sort(results,function(a,b) return a.body..a.title<b.body..b.title end)
    return results
end


-- Route guidance keeps its authored advice while using live objective locations.
function addon.routeTarget(row)
    if row.act and row.x and (not row.id or not byID[row.id] or log.IsOnQuest(row.id) or not missing(byID[row.id])) then return row end
    if not row.id or not byID[row.id] then return row end
    local target=addon.detail(byID[row.id])
    if target.id~=row.id then return target end
    if row.act and row.x then return row end
    if not target.zone then return row end
    target.body=row.body
    target.title=row.title
    return target
end

local zoneCache={}
function addon.zoneProgress()
    local map=C_Map.GetBestMapForUnit("player")
    local info=map and C_Map.GetMapInfo(map)
    if not info or #catalog==0 then return end
    local zone=info.name
    if zoneCache.zone~=zone or zoneCache.count~=#catalog then
        zoneCache={zone=zone,count=#catalog,ids={}}
        for _,row in ipairs(catalog) do
            if row.starts[zone] or row.area==zone then
                table.insert(zoneCache.ids,row.id)
            end
        end
    end
    local total=#zoneCache.ids
    if total==0 then return end
    local count=0
    for _,id in ipairs(zoneCache.ids) do
        if addon.state(byID[id])=="Completed" then count=count+1 end
    end
    return string.format("%s • %d / %d indexed quests",zone,count,total)
end
