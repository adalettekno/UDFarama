"""Build the current checkout (including uncommitted changes), not a stale tag."""
import argparse
import hashlib
import os
from pathlib import Path
import re
import subprocess
import tarfile

from build_deb import ROOT, project_version


def prepare():
    version = project_version()
    if not re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", version):
        raise ValueError("Invalid project version")
    output = ROOT / "dist/arch"
    output.mkdir(parents=True, exist_ok=True)
    archive = output / f"UDFarama-{version}.tar.gz"
    # Explicit inputs avoid including credentials, build outputs or user data.
    with tarfile.open(archive, "w:gz") as tar:
        for name in ("src", "tests", "data", "packaging/com.adalettekno.UDFarama.metainfo.xml", "LICENSE"):
            path = ROOT / name
            paths = sorted(path.rglob("*")) if path.is_dir() else [path]
            for item in paths:
                if item.is_file() and "__pycache__" not in item.parts and item.suffix != ".pyc":
                    tar.add(item, arcname=f"UDFarama-{version}/{item.relative_to(ROOT)}")
    recipe = (ROOT / "packaging/arch/PKGBUILD").read_text()
    recipe = re.sub(r"^pkgver=.*$", f"pkgver={version}", recipe, flags=re.M)
    recipe = re.sub(r"^source=.*$", f"source=('{archive.name}')", recipe, flags=re.M)
    digest = hashlib.sha256(archive.read_bytes()).hexdigest()
    recipe = re.sub(r"^sha256sums=.*$", f"sha256sums=('{digest}')", recipe, flags=re.M)
    (output / "PKGBUILD").write_text(recipe)
    return output


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--prepare-only", action="store_true")
    args = parser.parse_args()
    output = prepare()
    if not args.prepare_only:
        subprocess.run(["makepkg", "--syncdeps", "--cleanbuild", "--force", "--noconfirm"],
                       cwd=output, check=True,
                       env={**os.environ, "PKGEXT": ".pkg.tar.zst"})
    print(output)
