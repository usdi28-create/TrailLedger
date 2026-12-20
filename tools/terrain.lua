-- Run against the packaged grids and navigation code, including map projection.
local worker,lines,frames=nil,{},{}
local function noop() end
local function frame()
 local f={scripts={}}
 function f:SetScript(k,v) self.scripts[k]=v end
 function f:Show() self.visible=true end
 function f:Hide() self.visible=false end
 function f:IsVisible() return self.visible end
 function f:GetWidth() return 200 end
 function f:GetHeight() return 200 end
 function f:SetStartPoint(_,_,x,y) self.x,self.y=x,y end
 function f:SetEndPoint(_,_,x,y) self.u,self.v=x,y end
 function f:SetText(t) self.text=t end
 function f:CreateLine()
  local l=frame()
  if self==Minimap then lines[#lines+1]=l end
  return l
 end
 f.CreateTexture=frame
 f.CreateFontString=frame
 frames[#frames+1]=f
 return setmetatable(f,{__index=function(_,key) if key:match('^[A-Z]') then return noop end end})
end
CreateFrame=frame
Minimap=frame()
Minimap:Show()
UIParent=frame()
local combat,rotate,view,world=false,false,1200,1
function InCombatLockdown() return combat end
function GetPlayerFacing() return math.pi/2 end
function CreateVector2D(x,y) return {x=x,y=y} end
C_CVar={GetCVarBool=function() return rotate end}
C_Minimap={GetViewRadius=function() return view end}
C_QuestLog={}
local px,py=.6,.1
C_Map={
 GetBestMapForUnit=function() return 1413 end,
 GetMapInfo=function() return {name="Test"} end,
 GetPlayerMapPosition=function() return {GetXY=function() return px,py end} end,
 GetMapWorldSize=function() return 5000,5000 end,
 GetWorldPosFromMapPos=function(_,v)
  return world,{x=1629-(v.y-.1)*5000,y=-4373-(v.x-.6)*5000}
 end
}
local a={mark=noop}
for _,file in ipairs({"Store","Terrain/RouteTerrain","Terrain/RouteTerrain0","Terrain/RouteTerrain1","Terrain/Planner","Navigation"}) do
 if file=="Store" then SlashCmdList={} end
 assert(loadfile("TrailLedger/"..file..".lua"))("TrailLedger",a)
 if file=="Terrain/Planner" then worker=frames[#frames] end
end
local function finish()
 local n=0
 while worker.scripts.OnUpdate do
  n=n+1
  assert(n<1200,"unbounded route search")
  worker.scripts.OnUpdate()
 end
 return n
end
-- Travel southwest from Orgrimmar toward the Crossroads.
local goal={zone="Test",x=60-1721/50,y=10+2085/50}
local label,db=frame(),{}
local function update() a.navigate(goal,db,label) end
update()
assert(label.text:find("Planning"))
local ticks=finish()
assert(ticks>1)
update()
assert(label.text:find("Swim") or label.text:find("Terrain"),label.text)
local route=assert(a.walkRoute(1413,px,py,goal.x/100,goal.y/100))
assert(#route.points>=3 and route.yards>math.sqrt(1721^2+2085^2))
local function checkLines()
 local n=0
 for _,l in ipairs(lines) do
  if l.visible then
   n=n+1
   assert(l.x^2+l.y^2<=95.001^2 and l.u^2+l.v^2<=95.001^2)
  end
 end
 return n
end
assert(checkLines()>=2 and #lines<=48)
local x,y=lines[1].u,lines[1].v
rotate=true
update()
assert(math.abs(lines[1].u-y)<.001 and math.abs(lines[1].v+x)<.001)
view=35
update()
assert(checkLines()>=1 and not worker.scripts.OnUpdate)
for i=1,20 do update() end
assert(not worker.scripts.OnUpdate)
px=.65
update()
assert(worker.scripts.OnUpdate and checkLines()==0)
combat=true
finish()
combat=false
update()
assert(worker.scripts.OnUpdate)
db.directOnly=true
update()
assert(not worker.scripts.OnUpdate and label.text:find("Direct"))
db.directOnly=false
world=2991
update()
assert(label.text:find("Direct"))
db.noLine=true
update()
assert(checkLines()==0)
world=0
C_Map.GetWorldPosFromMapPos=function(_,v)
 return world,{x=-9464-(v.y-.1)*5000,y=64-(v.x-.1)*5000}
end
local function eastern() return a.walkRoute(1429,.1,.1,.4928,.1072) end
assert(select(2,eastern())=="Planning")
finish()
local r=assert(eastern())
assert(#r.points>2)
a.cancelRoute()
C_Map.GetWorldPosFromMapPos=nil
assert(select(2,eastern())=="Direct")
print("Terrain checks passed: Kalimdor, Eastern Kingdoms, rotation, zoom, reuse, deviation, combat and fallback",ticks)
