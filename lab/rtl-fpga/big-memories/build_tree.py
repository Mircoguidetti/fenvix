"""The tree in which everything is proved: the files of the project with the changes of memory-images, and on top those of patches/.

    python3 -I build_tree.py FOLDER [--only 1,2,3] [--base] [--at COMMIT]     what is delivered is what is proved
    python3 -I build_tree.py --write FOLDER                                   patches/ again, from a tree in which the files have been changed

FOLDER must not exist. --base: without the changes of patches/. --at: everything on another commit, for example the last one of the branch on which the changes are grafted; a
change that does not fit any more stops everything, with the names of the files. The first commit of the tree is what memory-images starts from, the second one is with its
changes: `git diff` in the tree shows only what is of here."""
import argparse
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
R, D = 'lab/rtl-fpga/', 'docs/rtl-fpga/'
# in the order of the graft, one for each owner: (file, paths)
PATCHES = [
    ('1-rule-contracts.patch', [D + 'contratti/ISA.md', D + 'isa-v4', R + 'fase1/fnxir']),
    ('2-compiler.patch', [R + 'fase2/compilatore', R + 'compilatore-v4', R + 'fase3/programmi']),
    ('3-models.patch', [R + 'fase2/motore', R + 'fase2/modello', R + 'fase3/modello', R + 'lr10-program']),
    ('4-uvm.patch', [R + 'g1-g2']),
    ('5-core-v4-lane.patch', [R + 'isa-v4', R + 'lane-compiler']),
    ('6-host.patch', [R + 'runtime-host']),
]


def git(folder, *command):
    r = subprocess.run(['git', '-C', folder, *command], capture_output=True)
    if r.returncode:
        sys.exit(f'git {" ".join(command[:3])}: {r.stderr.decode()}')
    return r.stdout


def build(folder, base, only, at):
    r = subprocess.run([sys.executable, '-I', os.path.join(HERE, '..', 'memory-images', 'build_tree.py'), folder, *(['--at', at] if at else [])])
    if r.returncode:
        sys.exit(r.returncode)
    objects = os.path.abspath(os.path.join(HERE, git(HERE, 'rev-parse', '--git-common-dir').decode().strip(), 'objects'))
    with open(os.path.join(folder, '.git', 'objects', 'info', 'alternates'), 'w', encoding='utf-8') as h:       # some tests of the compiler read old commits of the project
        h.write(objects + '\n')
    git(folder, 'add', '-A')
    git(folder, '-c', 'user.name=build_tree', '-c', 'user.email=build_tree@localhost', 'commit', '-q', '-m', 'memory images')
    for i, (name, _paths) in enumerate(PATCHES, 1):
        path = os.path.join(HERE, 'patches', name)
        if not base and i in only and os.path.getsize(path):
            git(folder, 'apply', '--whitespace=nowarn', path)
            print('applied', name)


def write(folder):
    git(folder, 'add', '-A', '--intent-to-add')
    changed = lambda *paths: set(git(folder, 'diff', '--name-only', 'HEAD', *paths).decode().split())
    left = changed()
    os.makedirs(os.path.join(HERE, 'patches'), exist_ok=True)
    for name, paths in PATCHES:
        with open(os.path.join(HERE, 'patches', name), 'wb') as h:
            h.write(git(folder, 'diff', '--no-color', '--no-ext-diff', '--full-index', 'HEAD', '--', *paths))
        print(name, len(changed('--', *paths)), 'files')
        left -= changed('--', *paths)
    if left:
        sys.exit(f'changed, and of no patch: {sorted(left)}')


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('folder', type=os.path.abspath)
    p.add_argument('--write', action='store_true')
    p.add_argument('--base', action='store_true')
    p.add_argument('--at')
    p.add_argument('--only', default=','.join(str(i + 1) for i in range(len(PATCHES))))
    a = p.parse_args()
    if a.write:
        write(a.folder)
    else:
        build(a.folder, a.base, {int(x) for x in a.only.split(',')}, a.at)


if __name__ == '__main__':
    main()
