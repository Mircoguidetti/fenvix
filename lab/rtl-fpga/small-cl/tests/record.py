#!/usr/bin/env python3
"""Records every program for the one shape, and writes what the machine with the real FPGA needs: <kind>-<seed>-<fpgas>.fnxr, the traffic, and for each FPGA that can be
the real one <the same>.<real>.fnxw, its words. Every run is compared with the model of the core before anything is written.
Usage: record.py FOLDER [--processes 4] [kind ...]                 the programs (LIST), or only some
       record.py --pack FOLDER ARCHIVE.tar.xz                      one small archive, always the same bytes for the same files
A few minutes. The programs are those of f2-exchange-prep (F2X_TESTS), with those of shape_programs.py in the place of the ones written for another shape."""
import argparse
import concurrent.futures
import io
import lzma
import os
import subprocess
import sys
import tarfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import shaped  # noqa: E402
import words  # noqa: E402

VCYCLES = 30


def programs():
    """[(kind, seed, fpgas)]: those with which circuit_faults.py looks for faults, and random ones: 3 and 8 are the first seeds after 1 that fit; 2 wants 512 registers for the
    network, which no v4 core has (256)"""
    shaped.load()
    import circuit_faults
    return [*circuit_faults.PROGRAMS, ('random', 1, 2), ('random', 3, 2), ('random', 8, 2)]


def one(folder, kind, seed, n):
    rr = shaped.load()
    rec = rr.Recorded(folder, kind, seed, n, VCYCLES)
    for real in rec.busy:
        words.write(rec.path[:-5] + f'.{real}.fnxw', rec, real, rr.C4.a_macchina(rr.C4.Z_REG, rr.C4.M_CORSA), rec.m.p.W)
    size = lambda x: os.path.getsize(x)                                     # noqa: E731
    print(f'{kind} {seed}: {rec.n} FPGAs, {rec.done} Vcycles, {rec.m.p.W} words of memory, real one: {rec.busy}; {size(rec.path)} bytes, words {[size(rec.path[:-5] + f".{r}.fnxw") for r in rec.busy]}', flush=True)


def pack(folder, archive):
    raw = io.BytesIO()
    with tarfile.open(fileobj=raw, mode='w', format=tarfile.USTAR_FORMAT) as t:
        for name in sorted(x for x in os.listdir(folder) if x.endswith(('.fnxr', '.fnxw'))):
            i = tarfile.TarInfo(name)
            i.size = os.path.getsize(os.path.join(folder, name))
            i.mode = 0o644
            with open(os.path.join(folder, name), 'rb') as f:
                t.addfile(i, f)
    with open(archive, 'wb') as f:
        f.write(lzma.compress(raw.getvalue(), preset=9 | lzma.PRESET_EXTREME))
    print(f'{archive}: {len(raw.getvalue())} bytes, {os.path.getsize(archive)} compressed')


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--one', nargs=4)
    p.add_argument('--pack', nargs=2)
    p.add_argument('--processes', type=int, default=4)
    p.add_argument('folder', nargs='?')
    p.add_argument('kinds', nargs='*')
    a = p.parse_args()
    if a.one:
        return one(a.one[0], a.one[1], int(a.one[2]), int(a.one[3]))
    if a.pack:
        return pack(*a.pack)
    os.makedirs(a.folder, exist_ok=True)

    def child(program):
        r = subprocess.run([sys.executable, os.path.abspath(__file__), '--one', a.folder, *map(str, program)], capture_output=True, text=True)
        return program, r
    bad = 0
    with concurrent.futures.ThreadPoolExecutor(a.processes) as pool:
        for program, r in pool.map(child, [x for x in programs() if not a.kinds or x[0] in a.kinds]):
            why = (r.stdout + r.stderr)[-1500:] if r.returncode else shaped.wrong_shape(r.stdout)
            bad += bool(why)
            print(f'{program}: NOT RECORDED: {why}' if why else '\n'.join(x for x in r.stdout.splitlines() if not x.startswith('SHAPE|')), flush=True)
    return bool(bad)


if __name__ == '__main__':
    raise SystemExit(main())
