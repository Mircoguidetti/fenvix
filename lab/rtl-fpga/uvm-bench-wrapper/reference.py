"""Says if the runs of a build give the lines already saved by the reference bench. Usage: python3 -I reference.py BUILD SAVED_FILE RUNS
Compared: verdict, agents, seed, options, last cycle, errors by severity and by name, how many times a fault acted, exit code.
Not compared: seconds and memory. Saved lines with options that BUILD has not run are left out."""
import os
import re
import sys

build, saved, runs = sys.argv[1], sys.argv[2], int(sys.argv[3])


def clean(line):
    return re.sub(r'(walltime|allocated) [^|]*\| ', '', line).strip()


def key(line):
    return tuple(x.strip() for x in line.split('|')[1:4])


want = {key(x): clean(x) for x in open(saved)}
got = {key(x): clean(x) for f in os.listdir(f'{build}/lines') for x in open(f'{build}/lines/{f}')}
bad = [k for k in sorted(got) if want.get(k) != got[k]]
for k in bad:
    print(f'DIFFERENT {" ".join(k)}\n  saved {want.get(k)}\n  now   {got[k]}')
print(f'{"ALL THE SAME" if not bad and len(got) == runs else "NOT THE SAME"}: {len(got) - len(bad)} of {runs} lines are the ones saved in {os.path.basename(saved)}')
sys.exit(bool(bad) or len(got) != runs)
