local _, addon = ...
local guide = CreateFrame("Frame","TrailLedgerArrow",UIParent)
guide:SetSize(112,100)
guide:Hide()
local back = guide:CreateTexture(nil,"BACKGROUND")
back:SetAllPoints()
addon.paint(back,addon.colors.ink,.94)
for i=0,31 do
    local t=i*math.pi/16
    local len=i%8==0 and 7 or (i%4==0 and 5 or 2)
    local tick=guide:CreateLine(nil,"BORDER")
    tick:SetStartPoint("CENTER",guide,36*math.sin(t),10+36*math.cos(t))
    tick:SetEndPoint("CENTER",guide,(36-len)*math.sin(t),10+(36-len)*math.cos(t))
    tick:SetThickness(i%8==0 and 3 or 1.5)
    addon.paint(tick,addon.colors.ochre,i%4==0 and 1 or .55)
end
local range = guide:CreateFontString(nil,"OVERLAY","GameFontNormal")
range:SetPoint("BOTTOM",0,6)
range:SetTextColor(unpack(addon.colors.sand))
local function stroke(parent,width)
    local line=parent:CreateLine(nil,"OVERLAY")
    addon.paint(line,addon.colors.turquoise)
    line:SetThickness(width)
    return line
end
local stem,left,right=stroke(guide,6),stroke(guide,6),stroke(guide,6)
local function segment(line,parent,x1,y1,x2,y2)
    line:SetStartPoint("CENTER",parent,x1,y1)
    line:SetEndPoint("CENTER",parent,x2,y2)
end

-- Preserve the top edge when the guide expands to show quest objectives.
function addon.movable(frame,db,key,defaultY)
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:RegisterForDrag("LeftButton")
    local function restore(reset)
        local p=db[key]
        if reset then
            p=nil
            db[key]=nil
        end
        frame:ClearAllPoints()
        if p then
            frame:SetPoint("TOP",UIParent,"TOPLEFT",p.x,p.y)
        else
            frame:SetPoint("CENTER",UIParent,"CENTER",0,defaultY)
        end
        frame:EnableMouse(frame~=guide or not db.locked)
    end
    local moving=false
    local function save(self)
        if not moving then return end
        moving=false
        self:StopMovingOrSizing()
        db[key]={x=self:GetCenter()-UIParent:GetLeft(),y=self:GetTop()-UIParent:GetTop()}
        restore()
    end
    frame:SetScript("OnDragStart",function(self)
        if not db.locked then
            moving=true
            self:StartMoving()
        end
    end)
    frame:SetScript("OnDragStop",save)
    frame:HookScript("OnHide",save)
    restore()
    return restore
end

local lines,tip={},nil
local function hideMap()
    for _,line in ipairs(lines) do line:Hide() end
    if tip then tip:Hide() end
end
function addon.hideNavigation()
    addon.cancelRoute()
    guide:Hide()
    hideMap()
    addon.mark(nil)
end

-- Draw only the portion from the player to the first exit from the minimap.
-- Reuse our own regions and never change minimap scripts, children or zoom.
local function drawMap(east,north,yards,facing,route)
    hideMap()
    if not Minimap or not Minimap:IsVisible() then return end
    local rotate=C_CVar and C_CVar.GetCVarBool and C_CVar.GetCVarBool("rotateMinimap")
    if C_Minimap and C_Minimap.IsRotateMinimapIgnored and C_Minimap.IsRotateMinimapIgnored() then rotate=false end
    if rotate and not facing then return end
    local c,s=math.cos(rotate and facing or 0),math.sin(rotate and facing or 0)
    local radius=math.min(Minimap:GetWidth(),Minimap:GetHeight())*.5
    local view=C_Minimap and C_Minimap.GetViewRadius and C_Minimap.GetViewRadius()
    if radius<=8 or (issecretvalue and issecretvalue(view)) then return end
    local limit=radius-5
    local scaled=type(view)=="number" and view>0
    local scale=scaled and radius/view or limit/yards
    local x,y,count=0,0,0
    local function extend(e,n)
        local u,v=(e*c+n*s)*scale,(n*c-e*s)*scale
        local dx,dy=u-x,v-y
        local d=dx*dx+dy*dy
        if d<.01 then return true end
        local outside=u*u+v*v>limit*limit
        if outside then
            local dot=x*dx+y*dy
            local t=(math.sqrt(math.max(0,dot*dot+d*(limit*limit-x*x-y*y)))-dot)/d
            u,v=x+t*dx,y+t*dy
        end
        count=count+1
        local line=lines[count]
        if not line then line=stroke(Minimap,3) lines[count]=line end
        segment(line,Minimap,x,y,u,v)
        line:Show()
        x,y=u,v
        return not outside and count<48
    end
    if route and scaled then
        local pos=route.pos
        if extend(pos.y-route.rejoin.y,route.rejoin.x-pos.x) then
            for i=route.nextIndex,#route.points do
                local p=route.points[i]
                if not extend(pos.y-p.y,p.x-pos.x) then break end
            end
        end
    else
        extend(east*yards,north*yards)
    end
    if count==0 then return end
    if not tip then
        tip=Minimap:CreateTexture(nil,"OVERLAY")
        tip:SetSize(6,6)
        addon.paint(tip,addon.colors.ochre)
    end
    tip:ClearAllPoints()
    tip:SetPoint("CENTER",Minimap,"CENTER",x,y)
    tip:Show()
end

local function drawArrow(east,north,yards,facing)
    if not facing then return guide:Hide() end
    local c,s=math.cos(facing),math.sin(facing)
    local x,y=east*c+north*s,north*c-east*s
    local tx,ty=26*x,26*y+10
    segment(stem,guide,-23*x,10-23*y,tx,ty)
    segment(left,guide,tx,ty,6*x-17*y,10+6*y+17*x)
    segment(right,guide,tx,ty,6*x+17*y,10+6*y-17*x)
    range:SetText(string.format("%.0f yd",yards))
    guide:Show()
end

local function destination(step,map,zone)
    if not step then return end
    local id=step.id
    local active=id and C_QuestLog.IsOnQuest(id)
    if active and C_QuestLog.GetNextWaypointForMap then
        local x,y=C_QuestLog.GetNextWaypointForMap(id,map)
        if x and y and x>0 and y>0 and x<=1 and y<=1 then
            return zone,x*100,y*100
        end
    end
    if not step.zone then return end
    if id==94978 or id==94979 or id==94013 then
        if not active or C_QuestLog.IsComplete(id) then return step.zone,59.6,72.6 end
    elseif active and not step.objective and not C_QuestLog.IsComplete(id) then
        -- A quest giver is not a reliable fallback for a missing objective.
        return
    end
    return step.zone,step.x,step.y
end

function addon.navigate(step,db,label)
    local map=C_Map.GetBestMapForUnit("player")
    local info=map and C_Map.GetMapInfo(map)
    local pos=map and C_Map.GetPlayerMapPosition(map,"player")
    if not info or not pos then
        addon.hideNavigation()
        label:SetText(GetZoneText() or "")
        return
    end
    local px,py=pos:GetXY()
    local zone,x,y=destination(step,map,info.name)
    if UnitIsGhost and UnitIsGhost("player") and C_DeathInfo and C_DeathInfo.GetCorpseMapPosition then
        local pos=C_DeathInfo.GetCorpseMapPosition(map)
        if pos then zone,x,y=info.name,pos.x*100,pos.y*100 end
    end
    if addon.arrival and UnitOnTaxi and UnitOnTaxi("player") then
        addon.hideNavigation()
        label:SetText(("Flight • ~%ds left"):format(math.max(0,addon.arrival-GetTime())))
        return
    end
    if not zone or not x or not y then
        addon.hideNavigation()
        label:SetText(string.format("You • %s %.1f, %.1f",info.name,px*100,py*100))
        return
    end
    local text=string.format("%s  %.1f, %.1f",zone,x,y)
    if zone~=info.name then
        local leg=addon.leg(map,zone)
        if not leg then addon.hideNavigation() label:SetText(text) return end
        x,y=leg.x,leg.y
        text=leg.via
        addon.mark({zone=info.name,x=x,y=y})
    else
        addon.mark(step)
    end
    local width,height=C_Map.GetMapWorldSize(map)
    if not width or not height or width<=0 or height<=0 then
        addon.hideNavigation()
        label:SetText(text)
        return
    end
    local east,north=(x/100-px)*width,(py-y/100)*height
    local yards=math.sqrt(east*east+north*north)
    if yards<6 then
        addon.hideNavigation()
        label:SetText(text.."  •  Nearby")
        if step and step==db.queue[1] and zone==info.name and zone==step.zone and not (UnitIsGhost and UnitIsGhost("player")) then
            table.remove(db.queue,1)
            C_Timer.After(.1,addon.rebuild)
        end
        return
    end
    local route,status
    local run=step and step.runName
    if not db.directOnly and (run or not (db.noLine and db.noArrow)) and not (IsInInstance and IsInInstance()) then
        route,status=addon.walkRoute(map,px,py,x/100,y/100)
    else
        addon.cancelRoute()
    end
    if status=="Planning" then
        hideMap()
        guide:Hide()
        label:SetText("Planning  •  "..text)
        return
    end
    if route then
        east,north,yards=route.east,route.north,route.yards
    else
        east,north=east/yards,north/yards
    end
    label:SetText(string.format("%s %.0f yd  •  %s",status or "Direct",yards,text))
    local facing=GetPlayerFacing()
    if issecretvalue and issecretvalue(facing) then facing=nil end
    if db.noLine then hideMap() else drawMap(east,north,yards,facing,route) end
    if db.noArrow and not run then guide:Hide() else drawArrow(east,north,yards,facing) end
end
addon.arrow=guide
