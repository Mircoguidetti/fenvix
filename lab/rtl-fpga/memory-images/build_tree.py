"""The tree in which everything is proved: the files of the project as they were, with the changes of patches/ on top.

    python3 -I build_tree.py FOLDER [--only 1,2,3] [--base] [--at COMMIT [--front]] [--patches ../ported]
    python3 -I build_tree.py --write FOLDER [--patches ported]                the patches again, from a tree in which the files have been changed

FOLDER must not exist. --base: without the changes. --at: put the changes on another commit, for example the last one of the branch on which they are
grafted (the front of the translator too comes from there); a change that does not fit any more stops everything, with the names of the files.
--front: with --at, the front of the translator is the one of 30076969 all the same: before the translator is grafted, the only one that patch 7 opens, and
without it no proof reaches the compilers. --patches: another folder, with the changes carried to the files of today (ported/).

The two trees of a graft, before (the common branch a moment earlier) and after (with the changes 1, 2, 3 already in the commit):
    build_tree.py BEFORE --at COMMIT --front --base        build_tree.py AFTER --at GRAFTED --front --only 7

The commits: c63cefc3 for everything, 30076969 for the front of the translator (branch claude/project-thread-onealv)."""
import argparse
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
PROJECT, FRONT = 'c63cefc3', '30076969'
FRONT_PATH = 'lab/rtl-fpga/traduttore-radice/front'
R, D = 'lab/rtl-fpga/', 'docs/rtl-fpga/'
# in the order of the graft, one for each owner: (file, paths)
PATCHES = [
    ('1-contracts-readers.patch', [D + 'contratti/FNX-IR.md', D + 'contratti/FNX-IR-v2.md', R + 'fase1/fnxir', R + 'n5-clock/fnxir2']),
    ('2-compiler.patch', [R + 'fase2/compilatore', R + 'compilatore-v4', R + 'fase3/programmi']),
    ('3-models.patch', [R + 'fase2/motore', R + 'fase2/modello', R + 'fase3/modello']),
    ('4-uvm.patch', [R + 'g1-g2']),
    ('5-core-v4-lane.patch', [D + 'isa-v4', D + 'corsia-v4', R + 'isa-v4', R + 'corsia-v4', R + 'core-v4', R + 'lane-compiler']),
    ('6-host.patch', [D + 'contratti/ISA.md', D + 'contratti/CL.md', R + 'runtime-host']),
    ('7-translator.patch', [FRONT_PATH]),
]


def git(folder, *command, **more):
    r = subprocess.run(['git', '-C', folder, *command], capture_output=True, **more)
    if r.returncode:
        sys.exit(f'git {" ".join(command[:3])}: {r.stderr.decode()}')
    return r.stdout


def unpack(commit, folder, *paths):
    data = git(HERE + '/../../..', 'archive', commit, *paths)
    subprocess.run(['tar', '-x', '-C', folder], input=data, check=True)


def build(folder, base, only, at, front, patches):
    os.makedirs(folder)
    unpack(at or PROJECT, folder, 'lab/rtl-fpga', 'docs/rtl-fpga')
    if not at or front:
        subprocess.run(['rm', '-r', os.path.join(folder, FRONT_PATH)], check=True)
        unpack(FRONT, folder, FRONT_PATH)
    git(folder, 'init', '-q')                                       # opening.py asks git for the list of the files
    git(folder, 'add', '-A')
    git(folder, '-c', 'user.name=build_tree', '-c', 'user.email=build_tree@localhost', 'commit', '-q', '-m', 'base')
    for i, (name, _paths) in enumerate(PATCHES, 1):
        path = os.path.join(patches, name)
        if not base and i in only and os.path.getsize(path):
            git(folder, 'apply', '--whitespace=nowarn', path)
            print('applied', name)


def write(folder, patches):
    os.makedirs(patches, exist_ok=True)
    left = set(git(folder, 'diff', '--name-only', first(folder)).decode().split())
    for name, paths in PATCHES:
        data = git(folder, 'diff', '--no-color', '--no-ext-diff', '--full-index', first(folder), '--', *paths)
        left -= set(git(folder, 'diff', '--name-only', first(folder), '--', *paths).decode().split())
        with open(os.path.join(patches, name), 'wb') as h:
            h.write(data)
        print(name, data.count(b'\ndiff --git') + data.startswith(b'diff --git'), 'files')
    if left:
        sys.exit(f'changed, and of no patch: {sorted(left)}')


def first(folder):
    return git(folder, 'rev-list', '--max-parents=0', 'HEAD').decode().split()[0]


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('folder', type=os.path.abspath)
    p.add_argument('--write', action='store_true')
    p.add_argument('--base', action='store_true')
    p.add_argument('--at')
    p.add_argument('--front', action='store_true')
    p.add_argument('--patches', type=os.path.abspath, default=os.path.join(HERE, 'patches'))
    p.add_argument('--only', default=','.join(str(i + 1) for i in range(len(PATCHES))))
    a = p.parse_args()
    if a.write:
        write(a.folder, a.patches)
    else:
        build(a.folder, a.base, {int(x) for x in a.only.split(',')}, a.at, a.front, a.patches)


if __name__ == '__main__':
    main()
