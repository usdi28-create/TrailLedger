local _,a=...
-- Keep live settings and progress in the existing per-character SavedVariables.
-- Only display summaries cross characters. Never apply another character's data.
function a.characterName()
 local name,realm
 if UnitName then name,realm=UnitName("player") end
 if not realm or realm=="" then realm=GetRealmName and GetRealmName() end
 return (name or "Player")..(realm and realm~="" and (" – "..realm) or "")
end

function a.serviceKnown(text)
 for name in pairs(a.PROFESSION_TRAINERS) do
  if text:find(name,1,true) and not a.skill[name] then return false end
 end
 return true
end

function a.professionList()
 local names={}
 for name in pairs(a.PROFESSIONS) do
  if a.skill[name] then names[#names+1]=name.." "..a.skill[name] end
 end
 table.sort(names)
 return #names>0 and table.concat(names,", ") or "No professions detected"
end

local function flag(value) return value and "On" or "Off" end
function a.saveProfile()
 local db=a.db
 local name=a.characterName()
 local key=UnitGUID and UnitGUID("player") or name
 TrailLedgerProfiles=TrailLedgerProfiles or {}
 TrailLedgerProfiles[key]={title=name,body=table.concat({
  (UnitClass("player") or a.class).."  •  Level "..UnitLevel("player"),
  a.professionList(),"",
  "Guide: "..db.style.."  •  Gear: "..(db.spec or db.profile or "Automatic"),
  "Tracker: "..flag(not db.hidden).."  •  Compact: "..flag(db.compact).."  •  Locked: "..flag(db.locked),
  "Journal size: "..math.floor((db.journalScale or 1)*100+.5).."%",
  "Arrow: "..flag(not db.noArrow).."  •  Terrain: "..flag(not db.directOnly),
  "Minimap line: "..flag(not db.noLine).."  •  Button: "..flag(not db.noLauncher),
  "Map markers: "..flag(not db.noPins).."  •  Gear tips: "..flag(not db.noTips),
  "Zone hints: "..flag(not db.noHints).."  •  Party sharing: "..flag(db.share),
  "Auctionator: "..flag(db.auction).."  •  Flight timer: "..flag(db.flightTimer),
  "Budget: "..db.budget.."g"
 },"\n")}
 return key
end

function a.profilePages()
 local active=a.saveProfile()
 local list={}
 for key,p in pairs(TrailLedgerProfiles) do
  list[#list+1]={title=(key==active and "Active • " or "")..p.title,body=p.body,
   active=key==active,note=key==active and "Options → Display changes this character only." or "Last saved settings. Log in as this character to edit them."}
 end
 table.sort(list,function(x,y)
  if x.active~=y.active then return x.active end
  return x.title<y.title
 end)
 return list
end
