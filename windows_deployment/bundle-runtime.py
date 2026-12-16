"""Copy MinGW DLL imports that windeployqt does not resolve."""

import re
import shutil
import subprocess
import sys
from pathlib import Path


def bundle_runtime(stage: Path, mingw_bin: Path) -> None:
    available = {dll.name.lower(): dll for dll in mingw_bin.glob("*.dll")}
    binaries = list(stage.rglob("*.exe")) + list(stage.rglob("*.dll"))
    bundled = {dll.name.lower() for dll in stage.glob("*.dll")}

    while binaries:
        binary = binaries.pop()
        imports = subprocess.check_output(
            ["objdump", "-p", str(binary)], text=True, errors="replace"
        )
        for name in re.findall(r"^\s*DLL Name:\s*(\S+)", imports, re.MULTILINE):
            name = name.lower()
            if name in available and name not in bundled:
                copied = stage / available[name].name
                shutil.copy2(available[name], copied)
                binaries.append(copied)
                bundled.add(name)


if __name__ == "__main__":
    bundle_runtime(Path(sys.argv[1]), Path(sys.argv[2]))
