"""Check every static export using an independent ZIP reader."""
from pathlib import Path, PurePosixPath
from xml.etree import ElementTree
from zipfile import ZipFile
import json

root = Path("_site")
catalog = json.loads((root / "themes.json").read_text())
by_name = {t["name"]: t for t in catalog["themes"]}
assert len(by_name) == 108
for theme in by_name.values():
    syntax = theme["syntax"]
    if theme["syntax_profile"] == "rainbow":
        assert syntax["definition"] == syntax["function"] == theme["spectrum"]["green"]
        assert syntax["method"] not in (syntax["function"], theme["neutrals"]["fg"])
    else:
        assert syntax["method"] == theme["neutrals"]["fg"]
keys = {t[key] for t in catalog["themes"] for key in ("id", "family_id")}
assert len(keys) == 162
paths = set()
for target in catalog["targets"]:
    index = json.loads((root / target["index"]).read_text())
    assert set(index) == keys
    for key, path in index.items():
        assert path.startswith(f"downloads/{target['id']}/") and ".." not in PurePosixPath(path).parts
        assert (root / path).is_file()
        if path in paths:
            continue
        paths.add(path)
        if not path.endswith((".vsix", ".zip")):
            continue
        with ZipFile(root / path) as archive:
            assert archive.testzip() is None
            names = archive.namelist()
            assert names == sorted(set(names))
            for item in archive.infolist():
                name = PurePosixPath(item.filename)
                assert not name.is_absolute() and ".." not in name.parts and "\\" not in item.filename
                assert item.date_time == (1980, 1, 1, 0, 0, 0)
                if path.endswith(".zip"):
                    assert name.parts[0] == target["id"]
            if path.endswith(".vsix"):
                for xml in ("[Content_Types].xml", "extension.vsixmanifest"):
                    ElementTree.fromstring(archive.read(xml))
                package = json.loads(archive.read("extension/package.json"))
                themes = package["contributes"]["themes"]
                assert len(themes) == (1 if key.endswith(("-light", "-dark")) else 2)
                for ref in themes:
                    assert ref["path"].startswith("./themes/") and ref["path"].endswith("-color-theme.json")
                    content = json.loads(archive.read("extension/" + ref["path"][2:]))
                    assert content["name"] == ref["label"]
                    syntax = by_name[ref["label"]]["syntax"]
                    semantic = content["semanticTokenColors"]
                    for token in ("function", "method", "method.declaration", "method.definition"):
                        value = semantic[token]
                        color = value["foreground"] if isinstance(value, dict) else value
                        assert color == syntax["definition" if "." in token else token], (path, token)
files = [p for p in root.rglob("*") if p.is_file()]
print(f"{len(paths)} unique exports, {len(files)} files, {sum(p.stat().st_size for p in files)} bytes")
