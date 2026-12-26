"""Test 6: a chip with one clock does not change. For every chip of g1-g2/chip and uvm-registers/chips that is one file, the genera.py of
another folder (the one before this work, a git worktree) and this one give the same files, byte for byte, except the lines that say the
command and the versions of the tools; or both stop with the same message. Every second chip is tried with --backdoor, the others without.
Usage: python3 -I prova_same.py NEW_FOLDER BASE/lab/rtl-fpga/g1-g2/genera.py [FROM:TO]"""
import concurrent.futures as cf
import glob
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import common as K  # noqa: E402


def chips():
    """[(top, file)]: the top is the first module of the file that no other module of it uses"""
    out = []
    for f in sorted(glob.glob(os.path.join(K.G12, 'chip', '*.*v')) + glob.glob(os.path.join(K.G12, '..', 'uvm-registers', 'chips', '*.*v'))):
        text = re.sub(r'//.*|/\*.*?\*/', ' ', open(f, errors='replace').read())
        modules = re.findall(r'^\s*module\s+(\w+)', text, re.M)
        tops = [m for m in modules if len(re.findall(rf'\b{m}\b', text)) == 1]
        if tops:
            out.append((tops[0], f))
    return out


def plain(text, folders):
    for x in folders:
        text = text.replace(x, 'FOLDER')
    # the line of the command and of the versions, and the temporary folders
    text = text.replace(': give the clocks with --clock NAME=PERIOD[@PHASE], for one clock --clock NAME=2', '')       # the one new message
    return [re.sub(r'/tmp/fnx_\w+', '/tmp/fnx_', x) for x in text.split('\n') if not re.search(r'sha256 di genera|comando:|command:', x)]


def one(folder, base, top, file, more):
    got = []
    for k, genera in enumerate((base, os.path.join(K.G12, 'genera.py'))):
        d = os.path.join(folder, os.path.basename(file), 'ab'[k])
        os.makedirs(os.path.dirname(d), exist_ok=True)
        rc, out = K.generate(d, top, [os.path.abspath(file)], (), ['--senza-confronto', '--accetta-rapporto', *more], genera)
        names = (d, *(y for x in (base, os.path.join(K.G12, 'genera.py')) for y in (os.path.dirname(os.path.realpath(x)), os.path.dirname(x))))
        files = {}
        for x in sorted(glob.glob(os.path.join(d, '**'), recursive=True)) if not rc else ():
            if os.path.isfile(x):
                files[os.path.relpath(x, d)] = plain(open(x, errors='replace').read(), names)
        got.append((rc, plain(out, names) if rc else [], files))
    (ra, oa, fa), (rb, ob, fb) = got
    if ra != rb or oa != ob or fa.keys() != fb.keys():
        return f'WRONG {top}: exit {ra} and {rb}; {[x for x in oa + ob if x][-2:]}; files {sorted(fa.keys() ^ fb.keys())}'[:700]
    for n in fa:
        if fa[n] != fb[n]:
            other = [(x, y) for x, y in zip(fa[n], fb[n]) if x != y][:2]
            return f'WRONG {top}: {n}: {len(fa[n])} and {len(fb[n])} lines, {other}'[:900]
    return f'ok {top}{" " + " ".join(more) if more else ""}: ' + (f'{len(fa)} files the same' if not ra else 'both stop: ' + oa[-2 if not oa[-1] else -1][:110])


def main(folder, base, which='0:999'):
    a, b = map(int, which.split(':'))
    bad = done = 0
    with cf.ThreadPoolExecutor(4) as pool:
        for x in pool.map(lambda j: one(folder, os.path.abspath(base), *j[1], ['--backdoor'] if j[0] % 2 else []), list(enumerate(chips()))[a:b]):
            print(x, flush=True)
            done, bad = done + 1, bad + x.startswith('WRONG')
    print(f'total: {done} chips, {bad} wrong')
    return int(bad > 0)


if __name__ == '__main__':
    K.main(main)
