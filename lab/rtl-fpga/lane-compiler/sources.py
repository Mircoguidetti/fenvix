"""Fingerprints of the files of other folders that this compiler reads. If one changes, the proofs have to be done again.

    python sources.py write      writes sources.txt
    python sources.py check      exit code 1 when a file is different from the one the proofs were made with
"""
import hashlib
import os
import sys

import paths

LIST = os.path.join(paths.HERE, 'sources.txt')


def used():
    """every file of the repository, outside this folder, that a compile, the proofs or the chip proofs load"""
    import chips  # noqa: F401
    import reference  # noqa: F401
    import confronto  # noqa: F401
    import nomi_firtool  # noqa: F401
    import prova_rocket  # noqa: F401
    root = os.path.abspath(os.path.join(paths.LAB, '..', '..'))
    files = {os.path.abspath(m.__file__) for m in list(sys.modules.values()) if getattr(m, '__file__', None)}
    files |= {os.path.join(paths.LAB, *x) for x in (('quota-scambio', 'lista.cpp'), ('corsia-lr10', 'corsia.cpp'), ('fase1', 'banco', 'vlib.cpp'),
                                                    ('fase1', 'rocket', 'mai-stretti-piccolo.txt'), ('corsia-calendario', 'registri', 'corsia.v'), ('fase1', 'banco', 'banco_pico.py'))}
    firmware = os.path.join(paths.LAB, 'fase1', 'banco', 'firmware')
    files |= {os.path.join(firmware, x) for x in os.listdir(firmware)}
    files |= {os.path.join(paths.DOCS, *x) for x in (('isa-v4', 'isa-v4.csv'), ('corsia-v4', 'corsia-v4.csv'), ('corsia-v4', 'CORSIA-v4.md'),
                                                     ('isa-v4', 'ISA-v4.md'), ('contratti', 'isa.csv'), ('corsia-v4', 'prova', 'tb_parole.sv'), ('corsia-v4', 'prova', 'prove.py'))}
    files.add(os.path.join(paths.LAB, 'corsia-calendario', 'registri', 'prova_corsia.py'))
    return root, sorted(os.path.relpath(os.path.realpath(x), root) for x in files
                        if x.startswith(root + os.sep) and not x.startswith(paths.HERE + os.sep))


def fingerprints():
    root, files = used()
    out = []
    for x in files:
        with open(os.path.join(root, x), 'rb') as f:
            out.append(f'{hashlib.sha256(f.read()).hexdigest()}  {x}')
    return out


def main():
    now = fingerprints()
    if sys.argv[1:] == ['write']:
        with open(LIST, 'w', encoding='utf-8') as f:
            f.write('\n'.join(now) + '\n')
        print(f'{len(now)} files')
        return 0
    with open(LIST, encoding='utf-8') as f:
        then = f.read().splitlines()
    changed = sorted({x.split('  ')[1] for x in set(now) ^ set(then)})
    print('\n'.join(['changed since the proofs:', *changed]) if changed else f'{len(now)} files, all the same')
    return int(bool(changed))


if __name__ == '__main__':
    sys.exit(main())
