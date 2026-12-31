"""Build both preview archives from an explicit list of release files."""
import configparser
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

root = Path(__file__).resolve().parents[1]
output = root / "dist"
output.mkdir(exist_ok=True)
config = configparser.ConfigParser()
config.read(root / "addons/gridcraft/plugin.cfg")
version = config["plugin"]["version"].strip('"')
addon = ["addons/gridcraft/" + name for name in
         ("board.gd", "board.gd.uid", "plugin.cfg", "plugin.gd", "plugin.gd.uid")]
extra = ["README.md", "CHANGELOG.md", "project.godot", "demo/workshop.tscn",
         "demo/workshop.gd", "demo/workshop.gd.uid", "tests/run.gd", "tests/run.gd.uid",
         "docs/.gdignore", "docs/workshop.svg", "tools/.gdignore", "tools/preview.gd",
         "tools/package.py", "docs/release.md", ".gitignore"]
if (root / "LICENSE").is_file():
    addon.append("LICENSE")
for target, paths in (("Addon", addon), ("Demo", addon + extra)):
    path = output / f"GridCraft-{target}-{version}.zip"
    with ZipFile(path, "w") as archive:
        for name in sorted(paths):
            entry = ZipInfo(name)
            entry.external_attr = 0o100644 << 16
            archive.writestr(entry, (root / name).read_bytes(), ZIP_DEFLATED)
    print(path)
