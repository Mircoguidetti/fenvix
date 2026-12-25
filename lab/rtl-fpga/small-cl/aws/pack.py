#!/usr/bin/env python3
"""The two archives that the machine with the FPGA downloads: small-sources.tar.xz, every C file of small_run with the folders it has here, and small-recordings.tar.xz, the
recordings of tests/record.py. The same files give always the same bytes.
Usage: pack.py RECORDINGS            writes them in this folder
       pack.py --check [RECORDINGS]  exit code 1 if the sources here are not those of this working copy (and, given a folder, the recordings)"""
import io
import lzma
import os
import sys
import tarfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "tests"), os.path.join(HERE, "..")]
import cl_build  # noqa: E402
import shape  # noqa: E402

SOURCES, RECORDINGS = (os.path.join(HERE, f"small-{x}.tar.xz") for x in ("sources", "recordings"))
MORE = [os.path.join(cl_build.HOST, "from-host-v4", "SHA256SUMS"), cl_build.lab("exchange-shell", "host", "prepare_machine.sh")]


def archive(files):
    """files: {name inside: path}"""
    raw = io.BytesIO()
    with tarfile.open(fileobj=raw, mode="w", format=tarfile.USTAR_FORMAT) as t:
        for name, path in sorted(files.items()):
            i = tarfile.TarInfo(name)
            i.size, i.mode = os.path.getsize(path), 0o644
            with open(path, "rb") as f:
                t.addfile(i, f)
    return lzma.compress(raw.getvalue(), preset=9 | lzma.PRESET_EXTREME)


def sources():
    return archive({os.path.relpath(x, shape.LAB): x for x in [*cl_build.C_FILES, *cl_build.HEADS, *MORE] if not x.endswith("redirect.h")})


def recordings(folder):
    return archive({x: os.path.join(folder, x) for x in os.listdir(folder) if x.endswith((".fnxr", ".fnxw"))})


def main():
    check = "--check" in sys.argv
    folders = [x for x in sys.argv[1:] if x != "--check"]
    if len(folders) > 1 or not (check or folders):
        raise SystemExit(__doc__)
    bad = 0
    for path, data in [(SOURCES, sources()), *((RECORDINGS, recordings(f)) for f in folders)]:
        if not check:
            with open(path, "wb") as f:
                f.write(data)
        elif not os.path.exists(path) or open(path, "rb").read() != data:
            print("DIFFERENT:", os.path.basename(path))
            bad = 1
        print(f"{os.path.basename(path)}: {len(data)} bytes")
    return bad


if __name__ == "__main__":
    raise SystemExit(main())
