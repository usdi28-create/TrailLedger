"""Build and test an archive that extracts directly into Interface/AddOns."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import subprocess
import tempfile

project = Path(__file__).resolve().parents[1]
addon = project / "TrailLedger"
toc = addon / "TrailLedger.toc"
version = next(line.split(":", 1)[1].strip() for line in toc.read_text().splitlines()
               if line.startswith("## Version:"))
name = project / f"TrailLedger-{version}.zip"
files = sorted(p for p in addon.rglob("*") if p.is_file()
               and not any(s.startswith(".") or s == "__pycache__"
                           for s in p.relative_to(addon).parts))

with tempfile.TemporaryDirectory(dir=project) as temp:
    candidate = Path(temp) / name.name
    with ZipFile(candidate, "w", ZIP_DEFLATED) as archive:
        for path in files:
            archive.write(path, path.relative_to(project).as_posix())

    base = Path(temp) / "Interface" / "AddOns"
    with ZipFile(candidate) as archive:
        assert archive.testzip() is None
        assert "TrailLedger/TrailLedger.toc" in archive.namelist()
        assert all(n.startswith("TrailLedger/") for n in archive.namelist())
        archive.extractall(base)
    assert list(base.iterdir()) == [base / "TrailLedger"]
    subprocess.run(["diff", "-qr", addon, base / "TrailLedger"], check=True)
    for script, args in [("terrain.lua", []), ("test.lua", ["Horde", "HUNTER", "Skyborne", "18", "deep"])]:
        subprocess.run(["lua5.1", project / "tools" / script, *args], cwd=base, check=True)
    candidate.replace(name)
print(name.name, len(files), name.stat().st_size)
