"""Export a committed UKSF_PRC163 source tree for Mikero pboProject."""
import argparse
import hashlib
import io
import json
from pathlib import Path
import re
import subprocess
import zipfile

ROOT = Path(__file__).resolve().parents[1]
NAME = "UKSF_PRC163"


def git(*args):
    return subprocess.check_output(["git", "-C", str(ROOT), *args])


def validate(files):
    def read(name):
        return files[name].decode("utf-8-sig")

    if read("$PBOPREFIX$").strip() != NAME:
        raise ValueError("Unexpected PBO prefix")
    functions = {Path(k).stem[3:] for k in files
                 if k.startswith("functions/") and k.endswith(".sqf")}
    registered = set(re.findall(r"\bclass\s+(\w+)\s*\{", read("CfgFunctions.hpp")))
    registered -= {"CfgFunctions", NAME, "Radio"}
    if not functions or functions != registered:
        raise ValueError(f"Function registration mismatch: {functions ^ registered}")
    headers = re.findall(r'#include\s+"(CfgWeapons_IDs[^"]*\.hpp)"', read("CfgWeapons.hpp"))
    ids = sorted(int(i) for name in headers for i in
                 re.findall(r"\bclass\s+ACRE_PRC163_ID_(\d+)\b", read(name)))
    count = 512 if "reconcileCarrier" in functions else 500
    if ids != list(range(1, count + 1)):
        raise ValueError(f"Expected contiguous radio IDs 1 through {count}")
    return len(functions), count


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("destination", type=Path)
    parser.add_argument("--ref", default="HEAD")
    args = parser.parse_args()
    out = args.destination.resolve()
    if out.is_relative_to(ROOT) or out.exists():
        parser.error("Choose a new destination outside the repository")
    commit = git("rev-parse", "--verify", "--end-of-options",
                 args.ref + "^{commit}").decode().strip()
    with zipfile.ZipFile(io.BytesIO(git("archive", "--format=zip", commit))) as archive:
        files = {k: archive.read(k) for k in archive.namelist()
                 if not k.endswith("/") and (k.startswith(("functions/", "data/", "ui/"))
                 or "/" not in k and (k in ("$PBOPREFIX$", "config.cpp", "model.cfg")
                 or k.endswith(".hpp")))}
    functions, ids = validate(files)
    target = out / NAME
    out.mkdir(parents=True, exist_ok=False)
    hashes = {}
    for name, content in sorted(files.items()):
        path = (target / name).resolve()
        if not path.is_relative_to(target):
            raise ValueError(f"Invalid archive path: {name}")
        path.parent.mkdir(parents=True, exist_ok=True)
        with path.open("xb") as f:
            f.write(content)
        hashes[name] = hashlib.sha256(content).hexdigest()
    manifest = dict(commit=commit, functions=functions, ids=ids, sha256=hashes)
    (out / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf8")
    print(f"{commit} -> {target} ({len(files)} files, {functions} functions, {ids} IDs)")


if __name__ == "__main__":
    main()
