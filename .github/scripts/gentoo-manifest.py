"""Advance the overlay only after both release archives exist. Existing distfiles are immutable."""
import hashlib
import re
import sys
from pathlib import Path

version, downloads = sys.argv[1:]
if not re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", version):
    sys.exit("Invalid Gentoo release version")
package = Path(__file__).resolve().parents[2] / "net-vpn/fulli-vpn-bin"
manifest = package / "Manifest"
records = {line.split()[1]: line for line in manifest.read_text().splitlines()} if manifest.exists() else {}
for arch in ("amd64", "arm64"):
    name = f"Fulli-VPN-{version}-gentoo-{arch}.tar.xz"
    archive = Path(downloads) / name
    b2, sha = hashlib.blake2b(), hashlib.sha512()
    with archive.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            b2.update(chunk)
            sha.update(chunk)
    line = f"DIST {name} {archive.stat().st_size} BLAKE2B {b2.hexdigest()} SHA512 {sha.hexdigest()}"
    if name in records and records[name] != line:
        sys.exit(f"Previously published archive changed: {name}")
    records[name] = line

recipe = package / f"fulli-vpn-bin-{version}.ebuild"
if not recipe.exists():
    def version_key(path):
        match = re.fullmatch(r"fulli-vpn-bin-(\d+)\.(\d+)\.(\d+)(?:-r(\d+))?\.ebuild", path.name)
        if not match:
            sys.exit(f"Unexpected recipe version: {path.name}")
        return tuple(map(int, match.groups(default="0")))
    previous = max(package.glob("fulli-vpn-bin-*.ebuild"), key=version_key)
    recipe.write_bytes(previous.read_bytes())
manifest.write_bytes(("".join(records[name] + "\n" for name in sorted(records))).encode("ascii"))
