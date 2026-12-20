from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import subprocess
import tempfile
import os
import shutil
files=[Path("Install-TrailLedger.sh"),Path("TrailLedger.sha256")]
for root in ("TrailLedger","tools"):
 files.extend(sorted(p for p in Path(root).rglob("*") if p.is_file() and "__pycache__" not in p.parts))
name=Path("TrailLedger-3.0.0-alpha5.zip")
with ZipFile(name,"w",ZIP_DEFLATED) as archive:
 for p in files:archive.write(p)
with tempfile.TemporaryDirectory() as temp, ZipFile(name) as archive:
 assert archive.testzip() is None
 assert all(archive.read(str(f))==f.read_bytes() for f in files)
 archive.extractall(temp)
 root=Path(temp)
 base=root/"Interface/AddOns"
 base.mkdir(parents=True)
 old=Path(os.environ["A"])/"TrailLedger"
 shutil.copytree(old,base/"TrailLedger")
 for _ in range(2):subprocess.run(["bash","Install-TrailLedger.sh",str(base)],cwd=root,check=True)
 backup=next((root/"Interface/TrailLedger-backups").glob("*/TrailLedger"))
 subprocess.run(["diff","-qr",old,backup],check=True)
 subprocess.run(["diff","-qr","TrailLedger",base/"TrailLedger"],check=True)
 subprocess.run(["lua5.1","tools/test.lua","Horde","HUNTER","Skyborne","18","deep"],cwd=root,check=True)
print(name,len(files),name.stat().st_size)
