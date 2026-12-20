"""Local personal build. Run from project root with A pointing to Forever AddOns."""
import os,re,shutil,base64,cbor2,json,pathlib,collections
P=pathlib.Path
a=P(os.environ['A'])
t=P('TrailLedger')
d=t/'Data'
d.mkdir(exist_ok=True)
for f in d.glob('*.lua'): f.unlink()
for f in ['CoffeyGuide/LICENSE','OneForAll/LICENSE.txt','DungeonMaster/LICENSE','QuestieDB/LICENSE.md','QuestieDB/gpl-3.0.md']:
 shutil.copyfile(a/f,t/'Credits'/(f.replace('/','-')+'.txt'))
raw={}
for l in (a/'QuestieDB/QuestieDB_Forever.toc').read_bytes().splitlines():
 if l.startswith(b'## X-') and b': ' in l:
  k,v=l[5:].split(b': ',1)
  raw[k.decode()]=v
def get(k):
 b=raw[k]
 if b.startswith(b'~'): b=b''.join(raw[k+'-'+str(i+1)] for i in range(int(b.strip(b'~'))))
 return cbor2.loads(base64.b64decode(b))
def lua(o):
 if isinstance(o,bytes):o=o.decode('utf8','replace')
 if isinstance(o,str):return json.dumps(o,ensure_ascii=False).replace('\\u0000','\\000')
 if isinstance(o,dict):return '{'+','.join('['+str(k)+']='+lua(v) for k,v in o.items() if isinstance(k,int) and v is not None)+'}'
 if isinstance(o,list):return '{'+','.join(map(lua,o))+'}'
 if o==None:return 'nil'
 if isinstance(o,float):return str(round(o,3))
 return str(o).lower()
files=[]
def add(n,s):
 (d/(n+'.lua')).write_text(s)
 files.append('Data\\'+n+'.lua')
def copy(folder,fn,stop=None):
 s=(a/folder/(fn+'.lua')).read_text()
 if stop:s=s[:s.index(stop)]
 add(fn,'-- Local data from '+folder+'/'+fn+'.lua\n'+s)
for kind,fields in [('Quest',range(1,37)),('Npc',[1,4,5,6,7,9,13,14,15]),('Item',[1,2,3,5,6,8,9,10,11,12,13,14]),('Object',[1,4,5])]:
 rows=[]
 for k in raw:
  if not k.startswith(kind+'-') or not k.endswith('-S'):continue
  i=int(k.split('-')[1]);r=get(k)
  if isinstance(r,list):r=dict(enumerate(r,1))
  row={j:r[j] for j in fields if j in r}
  for j in fields:
   if k[:-1]+str(j) in raw:row[j]=get(k[:-1]+str(j))
  if kind=='Item' and not any(j in row for j in (2,3,5,6,14)) and row.get(12) not in (2,4):continue
  spawn={'Npc':7,'Object':4}.get(kind)
  if row.get(spawn):
   zones=row[spawn]
   if isinstance(zones,list):zones=dict(enumerate(zones,1))
   for z,points in zones.items():
    if points and len(points)>1:zones[z]=';'.join('%.3f,%.3f'%(pt[0],pt[1]) for pt in points)
   row[spawn]=zones
  rows.append('R[%d]=%s\n'%(i,lua(row)))
 print(kind,len(rows))
 for x in range(0,len(rows),800):
  add(kind+str(x//800),'local _,a=...\nlocal R=a.records.'+kind+'\n'+''.join(rows[x:x+800]))
for fn in sorted((a/'OneForAll/Data/Dungeons').glob('*.lua')):copy('OneForAll/Data/Dungeons',fn.stem)
maps=(a/'OneForAll/Data/DungeonMaps.lua').read_text()
add("DungeonMaps","-- Boss coordinates from OneForAll/Data/DungeonMaps.lua. Room tiles omitted.\nlocal _,FLT=...\n"+maps[maps.index("\nFLT.DUNGEON_MAPS = {"):])
copy('OneForAll/Data','DungeonMapsRaids')
copy('MapWise','CaveMapData')
for f in ['OneForAll/THIRD_PARTY_LICENSES.txt','OneForAll/DUNGEON_DATA_SOURCES.txt','MapWise/LICENSE-OpenMap-MIT.txt']:shutil.copy(a/f,t/'Credits')
for fn in sorted((a/'OneForAll/Data/Professions').glob('*.lua')):copy('OneForAll/Data/Professions','%s'%fn.stem)
for fn in 'ProfessionFees HunterPets HunterPetTames HunterPetSpells PetTrainers MapLandmarks ZoneTransitions FlightPaths TransportTimes ProfessionTrainers TrainerSpells ZoneLevels QuestObjectives GatheringGuide DungeonRoutes BossAbilities WeaponTrainers'.split():copy('OneForAll/Data',fn)
for fn in ['Data','Curated','Access','Tactics']:copy('DungeonMaster',fn,{'Access':'local function listOf','Tactics':'local function doubt'}.get(fn))
for fn in 'route_horde route_alliance classquests attunements prof_crafting prof_gathering weights specguides gear_1 gear_2 questinfo'.split()+sorted(f.stem for f in (a/'CoffeyGuide/Data').glob('plans*.lua')):copy('CoffeyGuide/Data',fn)
(t/'TrailLedger.toc').write_text('''## Interface: 16001
## Title: Trail Ledger
## Notes: Standalone Forever progression guide. /trail help
## Version: 3.0.0-alpha6
## SavedVariables: TrailLedgerProfiles
## SavedVariablesPerCharacter: TrailLedgerDB
Store.lua
'''+ '\n'.join(files)+'''
Route.lua
Content.lua
Library.lua
Gear.lua
Journey.lua
Profiles.lua
Adventure.lua
Travel.lua
Terrain\\RouteTerrain0.lua
Terrain\\RouteTerrain1.lua
Terrain\\RouteTerrain.lua
Terrain\\Planner.lua
Navigation.lua
Journal.lua
Panel.lua
''')
