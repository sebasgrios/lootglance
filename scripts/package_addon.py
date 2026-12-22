"""Build a reproducible ZIP from the files declared in the addon TOC."""

import argparse
import re
from pathlib import Path, PurePosixPath
from tempfile import TemporaryDirectory
from zipfile import ZIP_DEFLATED, BadZipFile, ZipFile, ZipInfo

ADDON = "LootGlance"
MANIFEST = f"{ADDON}.toc"
NUMBER = r"(?:0|[1-9][0-9]*)"
PRERELEASE_ID = rf"(?:{NUMBER}|[0-9A-Za-z-]*[A-Za-z-][0-9A-Za-z-]*)"
SEMVER = re.compile(
    rf"{NUMBER}\.{NUMBER}\.{NUMBER}"
    rf"(?:-{PRERELEASE_ID}(?:\.{PRERELEASE_ID})*)?"
    r"(?:\+[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*)?"
)


def read_header(lines, header, *, required=True):
    prefix = f"## {header}:"
    values = [line[len(prefix):].strip() for line in lines if line.startswith(prefix)]
    if not values and not required:
        return None
    if len(values) != 1:
        raise ValueError(f"{MANIFEST} must declare exactly one {header} header")
    return values[0]


def toc_file(addon_dir, entry, suffix, description):
    normalized = entry.replace("\\", "/")
    parts = normalized.split("/")
    if any(not re.fullmatch(r"[a-zA-Z0-9_][a-zA-Z0-9_.-]*", part) for part in parts):
        raise ValueError(f"Unsafe TOC entry: {entry}")
    relative = PurePosixPath(normalized)
    if relative.suffix != suffix:
        raise ValueError(f"Expected {description} in the TOC: {entry}")

    source = addon_dir
    for part in relative.parts:
        source /= part
        if source.is_symlink():
            raise ValueError(f"Symlink in TOC entry: {entry}")
    if not source.is_file():
        raise ValueError(f"Missing TOC source: {entry}")
    return relative.as_posix(), source


def icon_file(addon_dir, texture):
    normalized = texture.replace("\\", "/")
    if not normalized.casefold().startswith("interface/addons/"):
        return None
    prefix = f"Interface/AddOns/{ADDON}/"
    if not normalized.startswith(prefix):
        raise ValueError(f"Expected an icon under {prefix}: {texture}")
    entry = normalized[len(prefix):]
    if entry and not PurePosixPath(entry).suffix:
        entry += ".tga"
    return toc_file(addon_dir, entry, ".tga", "a TGA icon")


def package_addon(repo, output_dir):
    addon_dir = repo / "addon" / ADDON
    manifest = addon_dir / MANIFEST
    if any(path.is_symlink() for path in (addon_dir.parent, addon_dir, manifest)):
        raise ValueError("The addon directory and manifest must not be symlinks")
    if not manifest.is_file():
        raise ValueError(f"No installable addon yet: missing {manifest.relative_to(repo)}")

    lines = manifest.read_text(encoding="utf-8-sig").splitlines()
    version = read_header(lines, "Version")
    if not SEMVER.fullmatch(version):
        raise ValueError(f"Invalid Semantic Version: {version}")
    if not re.fullmatch(r"[1-9][0-9]*", read_header(lines, "Interface")):
        raise ValueError("The TOC must target one numeric interface version")

    files = {MANIFEST: manifest, "LICENSE": repo / "LICENSE"}
    seen = set()
    for line in lines:
        entry = line.strip()
        if not entry or entry.startswith("#"):
            continue
        name, source = toc_file(addon_dir, entry, ".lua", "a Lua source")
        if name.casefold() in seen:
            raise ValueError(f"Duplicate TOC entry: {entry}")
        seen.add(name.casefold())
        files[name] = source
    if not seen:
        raise ValueError("The TOC lists no runtime Lua sources")
    texture = read_header(lines, "IconTexture", required=False)
    if texture:
        icon = icon_file(addon_dir, texture)
        if icon:
            name, source = icon
            files[name] = source

    # Read all inputs before creating the destination.
    contents = [(name, source.read_bytes()) for name, source in sorted(files.items())]
    output_dir.mkdir(parents=True, exist_ok=True)
    output = output_dir / f"{ADDON}-v{version}.zip"
    with TemporaryDirectory(dir=output_dir) as temporary_dir:
        candidate = Path(temporary_dir) / output.name
        with ZipFile(candidate, "w", compression=ZIP_DEFLATED) as archive:
            for name, data in contents:
                entry = ZipInfo(f"{ADDON}/{name}", date_time=(2020, 1, 1, 0, 0, 0))
                entry.create_system = 3
                entry.external_attr = 0o100644 << 16
                archive.writestr(entry, data, compress_type=ZIP_DEFLATED)
        with ZipFile(candidate) as archive:
            bad_entry = archive.testzip()
            if bad_entry is not None:
                raise ValueError(f"ZIP verification failed for {bad_entry}")
        candidate.replace(output)
    return output


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output-dir", type=Path, default=Path("dist"))
    args = parser.parse_args()
    try:
        output = package_addon(Path(__file__).resolve().parents[1], args.output_dir)
    except (OSError, ValueError, BadZipFile) as error:
        parser.exit(1, f"{error}\n")
    print(output)


if __name__ == "__main__":
    main()
