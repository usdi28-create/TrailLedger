local _,addon=...
local slots={
    HEAD={1},NECK={2},SHOULDER={3},CHEST={5},ROBE={5},WAIST={6},LEGS={7},
    FEET={8},WRIST={9},HANDS={10},FINGER={11,12},TRINKET={13,14},CLOAK={15},
    WEAPON={16},WEAPONMAINHAND={16},["2HWEAPON"]={16},SHIELD={17},HOLDABLE={17},
    WEAPONOFFHAND={17},RANGED={18},RANGEDRIGHT={18},THROWN={18},RELIC={18}
}
local defaults={HUNTER="hunter",ROGUE="agility",DRUID="agility",WARRIOR="strength",
    PALADIN="strength",SHAMAN="strength",MAGE="caster",WARLOCK="caster",PRIEST="caster"}
local profiles={
    hunter={AGILITY=2,INTELLECT=.4,ATTACK_POWER=1,RANGED_ATTACK_POWER=1,CRIT_RATING=1,HIT_RATING=1},
    agility={AGILITY=2,STRENGTH=1,ATTACK_POWER=1,CRIT_RATING=1,HIT_RATING=1},
    strength={STRENGTH=2,AGILITY=1,ATTACK_POWER=1,CRIT_RATING=1,HIT_RATING=1},
    caster={INTELLECT=1.5,SPIRIT=.6,SPELL_POWER=2,SPELL_DAMAGE_DONE=2,SPELL_CRIT_RATING=1},
    healer={INTELLECT=1.5,SPIRIT=1,SPELL_POWER=1.5,SPELL_HEALING_DONE=2,MANA_REGENERATION=2},
    tank={STAMINA=2,STRENGTH=1,AGILITY=1,DEFENSE_SKILL_RATING=2,DODGE_RATING=1.5,ARMOR=.02}
}
local aliases={AGILITY="AGI",STRENGTH="STR",STAMINA="STA",INTELLECT="INT",SPIRIT="SPI",ATTACK_POWER="AP",RANGED_ATTACK_POWER="RAP",SPELL_POWER="SP",SPELL_DAMAGE_DONE="SP",SPELL_HEALING_DONE="HEAL",CRIT_RATING="CRIT",HIT_RATING="HIT",SPELL_HIT_RATING="SPELLHIT",SPELL_CRIT_RATING="SPELLCRIT",ARMOR="ARMOR",DEFENSE_SKILL_RATING="DEF",DODGE_RATING="DODGE",MANA_REGENERATION="MP5"}
function addon.spec(db,name)
    local all=addon.WEIGHTS[addon.class] or {}
    for label,spec in pairs(all) do
        if label:lower()==name then
            local w=UnitLevel("player")<60 and spec.leveling or spec.endgame
            local p={}
            for k,v in pairs(aliases) do p[k]=w[v] or 0 end
            p.DPS=w.DPS or 0
            profiles[label]=p
            db.profile,db.spec=label,label
            return true
        end
    end
end
function addon.profile(db,value)
    if profiles[value] then db.profile=value if value:lower()==value then db.spec=nil end end
    if not profiles[db.profile] then db.profile=nil end
    return db.profile or defaults[select(2,UnitClass("player"))] or "caster"
end
local function score(link,profile,slot)
    if not link then return 0 end
    local stats=C_Item.GetItemStats(link)
    if not stats then return end
    local total=0
    local weights=profiles[profile]
    for key,amount in pairs(stats) do
        local stat=key:gsub("^ITEM_MOD_",""):gsub("_SHORT$","")
        local weight=weights[stat] or (stat=="STAMINA" and .6 or 0)
        if stat=="DPS" or stat=="ITEM_DPS" then
            if addon.class=="HUNTER" and slot==18 then weight=weights.DPS or 10
            elseif slot==16 and addon.class~="HUNTER" and weights.DPS then weight=weights.DPS
            elseif (profile=="strength" or profile=="agility") and slot==16 then weight=7 end
        end
        total=total+amount*weight
    end
    return total
end
function addon.compare(link,profile)
    local title,full,_,_,minimum,_,_,_,equip,_,price=C_Item.GetItemInfo(link)
    if not title then return "Waiting for item data",0 end
    local pair=slots[(equip or ""):gsub("^INVTYPE_","")]
    local value=string.format("Vendor %dg %ds %dc",math.floor((price or 0)/10000),math.floor((price or 0)/100)%100,(price or 0)%100)
    if not pair then return value,0 end
    if minimum and minimum>UnitLevel("player") then return "Requires level "..minimum.." • "..value,0 end
    local _,_,_,_,_,itemClass,subclass=C_Item.GetItemInfoInstant(link)
    local _,class=UnitClass("player")
    local spell=itemClass==2 and addon.WEAPON_SKILL_SPELL[subclass]
    if spell and (IsPlayerSpell or IsSpellKnown) and not addon.known(spell) then
        return "Check proficiency: "..addon.WEAPON_SKILL_NAME[subclass].." • "..value,-9999
    end
    if itemClass==4 and subclass and subclass>=1 and subclass<=4 and equip~="INVTYPE_CLOAK" then
        local armor=1
        if class=="DRUID" or class=="ROGUE" then armor=2 end
        if class=="SHAMAN" or class=="HUNTER" then armor=UnitLevel("player")>=40 and 3 or 2 end
        if class=="PALADIN" or class=="WARRIOR" then armor=UnitLevel("player")>=40 and 4 or 3 end
        if subclass>armor then return "Above current armor proficiency • "..value,-9999 end
    end
    local slot=pair[1]
    local old=GetInventoryItemLink("player",slot)
    local before=score(old,profile,slot)
    local after=score(full or link,profile,slot)
    if not before or not after then return "Waiting for stats • "..value,0 end
    if pair[2] then
        local other=GetInventoryItemLink("player",pair[2])
        local second=score(other,profile,pair[2])
        if second and second<before then old,before=other,second end
    end
    if equip=="INVTYPE_2HWEAPON" and GetInventoryItemLink("player",17) then
        local off=score(GetInventoryItemLink("player",17),profile,17)
        if not off then return "Waiting for off-hand stats",0 end
        before=before+off
        old="both hands"
    end
    if slot==17 and GetInventoryItemLink("player",16) then
        local _,_,_,main=C_Item.GetItemInfoInstant(GetInventoryItemLink("player",16))
        if main=="INVTYPE_2HWEAPON" then return "Requires replacing your two-handed weapon",0 end
    end
    local delta=after-before
    local note=string.format("%s score %+.1f vs %s\n%s",profile,delta,old or "empty slot",value)
    return note,delta
end
function addon.gear(db,rewards)
    local list={}
    local profile=addon.profile(db)
    local function inspect(link,source)
        if type(link)~="string" then return end
        local _,_,_,equip=C_Item.GetItemInfoInstant(link)
        if not rewards and not slots[(equip or ""):gsub("^INVTYPE_","")] then return end
        local note,delta=addon.compare(link,profile)
        list[#list+1]={title=link,body=source.."\n"..note,delta=delta,
          note="Stat estimate • verify proficiency, effects and sets"}
    end
    if rewards then
        for i=1,GetNumQuestChoices() do inspect(GetQuestItemLink("choice",i),"Choice "..i) end
        for i=1,GetNumQuestRewards() do inspect(GetQuestItemLink("reward",i),"Fixed reward "..i) end
    else
        for bag=0,4 do
            for i=1,C_Container.GetContainerNumSlots(bag) do
                inspect(C_Container.GetContainerItemLink(bag,i),"Bag "..bag.." • slot "..i)
            end
        end
    end
    table.sort(list,function(a,b)
        if a.delta==b.delta then return a.body<b.body end
        return a.delta>b.delta
    end)
    return list
end


function addon.enableTips(db)
    if db.noTips or addon.tipsInstalled or not TooltipDataProcessor or not TooltipDataProcessor.AddTooltipPostCall or not Enum or not Enum.TooltipDataType then return end
    local function addEstimate(tooltip,data)
        if db.noTips or tooltip~=GameTooltip or InCombatLockdown() then return end
        local link=data and data.hyperlink
        if issecretvalue and issecretvalue(link) then return end
        if type(link)~="string" then return end
        local _,_,_,equip=C_Item.GetItemInfoInstant(link)
        if not slots[(equip or ""):gsub("^INVTYPE_","")] then return end
        local note,delta=addon.compare(link,addon.profile(db))
        local first=note:match("^[^\n]+")
        if delta>0 then tooltip:AddLine("Trail Ledger • "..first,.36,.95,.68,true)
        else tooltip:AddLine("Trail Ledger • "..first,.94,.79,.5,true) end
    end
    local busy=false
    local function guarded(tooltip,data)
        if busy or db.noTips then return end
        busy=true
        local ok=pcall(addEstimate,tooltip,data)
        busy=false
        if not ok then db.noTips=true print("Trail Ledger gear tips disabled after an item error.") end
    end
    addon.tipsInstalled=pcall(TooltipDataProcessor.AddTooltipPostCall,Enum.TooltipDataType.Item,guarded)
    if not addon.tipsInstalled then db.noTips=true end
end

function addon.bagAdvice()
    local smallest,slot
    for i=1,4 do
        local _,family=C_Container.GetContainerNumFreeSlots(i)
        local capacity=C_Container.GetContainerNumSlots(i)
        if (family==0 or capacity==0) and (not smallest or capacity<smallest) then
            smallest,slot=capacity,i
        end
    end
    if not smallest then return end
    local best,bestName=smallest,nil
    for bag=0,4 do
        for i=1,C_Container.GetContainerNumSlots(bag) do
            local link=C_Container.GetContainerItemLink(bag,i)
            if link then
                local _,_,_,equip,_,class,subclass=C_Item.GetItemInfoInstant(link)
                if equip=="INVTYPE_BAG" and class==1 and subclass==0 then
                    local name,_,_,_,minimum=C_Item.GetItemInfo(link)
                    if name and (minimum or 0)<=UnitLevel("player") and C_TooltipInfo and C_TooltipInfo.GetBagItem then
                        local data=C_TooltipInfo.GetBagItem(bag,i)
                        for _,line in ipairs(data and data.lines or {}) do
                            local size=tonumber((line.leftText or ""):match("(%d+)[ %-]+[Ss]lot"))
                            if size and size>best then best,bestName=size,name end
                        end
                    end
                end
            end
        end
    end
    if bestName then
        return string.format("%s • +%d slots in bag %d",bestName,best-smallest,slot)
    end
end

function addon.hunt(id,source,level)
    local r=addon.records.Item[id] or {}
    local p={title=addon.item(id),body=source or "",level=level or r[10],item=id}
    local locations={}
    local function npc(key,kind)
        local n=addon.records.Npc[key]
        if not n then return end
        local label=kind.." • "..n[1]
        for area,points in pairs(n[7] or {}) do
            points=addon.unpackPoints(points)
            local z=addon.area(area)
            if z~="" and points[1] and points[1][1]>0 then
                label=label.." ("..z..")"
                if not p.x or z==addon.zone() then p.zone,p.x,p.y=z,points[1][1],points[1][2] end
                break
            end
        end
        locations[#locations+1]=label
    end
    for _,q in ipairs(r[6] or {}) do
        if addon.byID[q] then
            local step=addon.questCard(q)
            locations[#locations+1]=step.title.." • "..addon.state(addon.byID[q])
            if step.zone then p.zone,p.x,p.y=step.zone,step.x,step.y end
        end
    end
    for _,k in ipairs(r[14] or {}) do if #locations<6 then npc(k,"Vendor") end end
    for _,k in ipairs(r[2] or {}) do if #locations<6 then npc(k,"Drop") end end
    for prof,info in pairs(addon.PROFESSIONS) do
        for _,v in ipairs(info.steps or {}) do if v.id==id then locations[#locations+1]=prof.." • "..(v.mats or v.craft) end end
    end
    p.body=p.body.."\n"..table.concat(locations,"\n")
    p.note="Item #"..id.." • "..(addon.db.goals[id] and "On wishlist" or "/trail wish "..id)
    return p
end
function addon.upgrades(t)
    local level=UnitLevel("player")
    local out={}
    for i=1,18 do
        if i~=4 then
            local link=GetInventoryItemLink("player",i)
            local points=score(link,addon.profile(addon.db),i)
            if points then table.insert(out,{score=points,name=link or ("Empty slot "..i)}) end
        end
    end
    table.sort(out,function(l,r)return l.score<r.score end)
    local list={}
    if out[3] then list[1]={title="Lowest weighted slots",body=out[1].name.."\n"..out[2].name.."\n"..out[3].name,note="Scores reflect stats only. Check special effects."} end
    local pool={}
    for id,r in pairs(addon.records.Item) do
        if (r[12]==2 or r[12]==4 or r[12]==11 or r[12]==1) and (r[2] or r[6] or r[14]) and addon.match(r[1],t) then
            local lvl=r[10] or r[9] or 0
            if t~="" or (lvl>=level-4 and lvl<=level+5) then
                local valid=r[2] or r[14]
                for _,q in ipairs(r[6] or {}) do if addon.byID[q] and not C_QuestLog.IsQuestFlaggedCompleted(q) then valid=true end end
                if valid then
                    local name=(not C_Item.IsItemDataCachedByID or C_Item.IsItemDataCachedByID(id)) and C_Item.GetItemInfo(id)
                    local delta=0
                    if name then local _,v=addon.compare(id,addon.profile(addon.db)) delta=v end
                    if delta>0 or (lvl>level or not name or t~="" or r[12]==11 or r[12]==1) and delta>=0 then
                        pool[#pool+1]={id=id,v=delta,lvl=lvl}
                    end
                end
            end
        end
    end
    table.sort(pool,function(x,y) if x.v~=y.v then return x.v>y.v end if x.lvl~=y.lvl then return x.lvl<y.lvl end return x.id<y.id end)
    for i=1,math.min(#pool,60) do local x=pool[i] list[#list+1]=addon.hunt(x.id,x.v>0 and "Potential upgrade" or "Candidate • verify stats",x.lvl) end
    return list
end
