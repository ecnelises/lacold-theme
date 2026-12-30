"""Package a clean curated build and a vsce-generated extension deterministically."""
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
import gzip
import hashlib
import json
import tarfile

dist, release = Path("dist"), Path("release")
manifest = json.loads((dist / "manifest.json").read_text())
version = "v" + manifest["generator_version"]
assert len(manifest["variants"]) == 10
release.mkdir(exist_ok=True)
assets = []


def archive(name, files):
    destination = release / f"lacold-{name}-{version}.tar.gz"
    with destination.open("wb") as raw, gzip.GzipFile(filename="", fileobj=raw, mode="wb", mtime=0) as stream:
        with tarfile.open(mode="w", fileobj=stream) as tar:
            for path in sorted(files):
                source = dist / path
                assert source.is_file() and not source.is_symlink() and dist.resolve() in source.resolve().parents
                info = tarfile.TarInfo(path)
                info.size = source.stat().st_size
                with source.open("rb") as data:
                    tar.addfile(info, data)
    assets.append(destination)


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


for path, info in manifest["files"].items():
    assert digest(dist / path) == info["sha256"]
for target in manifest["targets"]:
    archive(target["id"], target["files"])
archive("all", [*manifest["files"], "manifest.json"])
assets.append(release / "manifest.json")
assets[-1].write_bytes((dist / "manifest.json").read_bytes())

vsix = release / f"lacold-vscode-{version}.vsix"
with ZipFile("tmp/extension.vsix") as source, ZipFile(vsix, "w") as result:
    package = json.loads(source.read("extension/package.json"))
    assert package["version"] == manifest["generator_version"]
    assert len(package["contributes"]["themes"]) == 10
    for ref in package["contributes"]["themes"]:
        path = ref["path"].removeprefix("./")
        assert source.read("extension/" + path) == (dist / "vscode" / path).read_bytes()
    for path in sorted(source.namelist()):
        entry = ZipInfo(path)
        entry.create_system = 3
        entry.external_attr = 0o100644 << 16
        result.writestr(entry, source.read(path), compress_type=ZIP_DEFLATED, compresslevel=9)
assets.append(vsix)
(release / "SHA256SUMS").write_text("".join(f"{digest(file)}  {file.name}\n" for file in sorted(assets)))
