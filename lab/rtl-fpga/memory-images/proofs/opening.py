"""The opening proof: no path of the chain may take an image and lose it in silence.

    python3 -I opening.py TREE BASE WORK [--list FILE] [--scan]

WORK: the folder left by prove_circuits.py on TREE. BASE: the same files before the graft. Three things:

1. Every source file of lab/rtl-fpga that reads a circuit, or writes, reads or runs a compiled program, falls in one of three classes.
   - closed: it goes through the doors (`fnx.leggi_testo`, the object `Fnx`, `Programma`, the loaders) without saying that it knows images. The doors stop it.
   - open: it says so (`images=True`, `take_images`, `memories_with_images`, ...). It needs a line in paths.txt with the proofs that run it.
   - aside: it goes around the doors: a reader or a class of its own, the private fields, a write straight into a memory. It needs a line in
     paths.txt with a proof, or `never:` and the reason why it can never run an image.
   A file without its line, a line without its file, or a file that has changed class is an error. The search goes by words (OPEN, CLOSED, ASIDE below): it is
   a help for who writes a new file, not a guarantee. It does not see who only counts the lines of a circuit with words of its own (fase2/analisi, lr10-fnxir).
2. The proofs named in paths.txt run rom_reg.sv through those files: 68, 51, 34, 17 with the contents of the source, 1, 2, 3, 4 with an image given by
   name, or a stop with the message about images. With 1 and 2 FPGAs, from files and from objects, and on a program compiled by BASE. The tests of the owners
   that are open (`tests_...`, `v4`) run on small circuits and programs of their own.
3. The doors, closed on purpose: stops.py.

--list writes the class of every file; --scan does only the first part. Exits with 1 if something is wrong; on the files of before the graft it is."""
import argparse
import concurrent.futures
import io
import os
import re
import subprocess
import sys
import tokenize

HERE = os.path.dirname(os.path.abspath(__file__))
SOURCES = r'\.(py|c|cc|cpp|h|hpp|sh)$'
OPEN = r'images=True|take_images|memories_with_images|load_image|fnxm_carica_images|with_images\(|fnxrt_image|program_images|import images\b|IMMAGINI\b|take_away_images'
CLOSED = r'''\bleggi_testo\(|\bfnx2?\.Fnx|\bProgramma\(|da_file\(|\.mems\b|\.memorie\b|\bfnxm_carica\b|\bfnxrt_load\b|fnx_da_testo\(|\bcompila\.compila\(|import (fnx2?|modello_rif|modello_v4|modello_v5|compila\w*)\b'''
# uvm_hdl_deposit is the function of UVM: it reaches the engine only through g1-g2/guscio_comune.cpp, which has its line
ASIDE = (r'(?m)^ *class (Fnx|Programma|Program|Interprete|Macchina)\b', r"""startswith\(["']fnxir|(==|!=|\bin) *\(? *["']fnxir["' ]|["']fnxir [0-9]""", r"""["']isa["']\]? *(!=|==|not in|in |:)|["']isa["'], *[0-9]|\bisa *(!=|==) *[0-9]""", r"""\bFNXM [0-9%]|["']FNXM["']|["']OPS["' ]""",
         r'\._mems\b|\b(self|p|prog)\._memorie\b', r'fnxp\.json', r"""\.M\[[^\]]*\](\[[^\n=]*\])? *= |scrivi_mem\w*\(|\bscrivi_m\(|deposita\(|ripristina\(|(?<!uvm_hdl)_deposit\(""")

VALUES = '{0}source {1} 68 51 34 17\n' * 2 + '{0}second {1} 1 2 3 4\n' * 2
# proof: the command, and what it must say
PROOFS = {
    'values1': (['rom_values.py', '{tree}', '{work}', '1'], VALUES.format('', 1) + VALUES.format('phase2 ', 1) + VALUES.format('phase3 ', 1)),
    'values2': (['rom_values.py', '{tree}', '{work}', '2'], VALUES.format('', 2) + VALUES.format('phase2 ', 2)),
    'circuits': (['prove_circuits.py', '{tree}', '{mine}', 'rom_reg', 'constant_address', 'chain', 'outside_rom'], '4 circuits, 0 wrong'),
    'lane': (['lane.py', '{tree}', '{work}', 'rom_reg', 'constant_address', 'chain', 'later_initial'], '"errors": {}'),
    'v4': (['-c', "import sys; sys.path.insert(0, '{tree}/lab/rtl-fpga/isa-v4'); import prove_v4; prove_v4.prova_immagini(); print('passes')"], 'passes'),      # its own test
    'tests_compiler': (['-c', "import sys; sys.path.insert(0, '{tree}/lab/rtl-fpga/compilatore-v4'); import prove; c = prove.first_contents(); print('wrong:', c['SBAGLIATO'])"], 'wrong: 0\n'),
    'tests_v5': (['-c', "import sys; sys.path.insert(0, '{tree}/lab/rtl-fpga/corsia-v4'); import prove_v5; prove_v5.p6(); print('passes')"], 'passes'),
    'tests_lane': (['-c', "import sys; sys.path.insert(0, '{tree}/lab/rtl-fpga/lane-compiler'); import tests; tests.test_first_contents_of_the_memories(); print('passes')"], 'passes'),
    'batches': (['-c', "import subprocess, sys; sys.exit(subprocess.run([sys.executable, 'test_batches.py', 'command'], cwd='{tree}/lab/rtl-fpga/compilatore-v4').returncode)"], 'ALL GOOD'),
    'uvm1': (['uvm.py', '{tree}', '{work}', '1'], '"errors": []'),
    'uvm2': (['uvm.py', '{tree}', '{work}', '2'], '"errors": []'),
    'host': (['host.py', '{tree}', '{work}'], '"errors": {}'),
    'host4': (['-c', "import subprocess, sys; d = '{tree}/lab/rtl-fpga/host-v4'; subprocess.run(['make', '-s', '-C', d, 'build/tests.so', 'build/model.so'], check=True); "
               "sys.exit(any([subprocess.run([sys.executable, d + '/tests/' + x[0], *x[1:]]).returncode for x in (['loader.py', '--only', 'images', 'pieces', 'both', '--programs', '3'], "
               "['filled.py', 'words', '--programs', '3'], ['big.py', '{tree}', '{mine}/big', '--circuits', 'opening', '--fpgas', '1', '--cycles', '100', '--jobs', '1'])]))"], 'images   loaded, '),
    'stops': (['stops.py', '{tree}', '{base}', '{work}'], '"errors": []'),
}


def code(path, text):
    """the text of a Python file without its strings: a test that holds a line of another file as text does not say anything about itself"""
    if not path.endswith('.py'):
        return text
    try:
        return ' '.join(x.string for x in tokenize.generate_tokens(io.StringIO(text).readline) if x.type != tokenize.STRING).replace(' . ', '.').replace(' = ', '=').replace(' (', '(')
    except (tokenize.TokenError, SyntaxError):
        return text


def classify(folder):
    """{file: (class, why)}"""
    out = {}
    listed = subprocess.run(['git', '-C', folder, 'ls-files', '-co', '--exclude-standard', '.'], capture_output=True, text=True, check=True).stdout.split('\n')
    for path in sorted(x for x in set(listed) if re.search(SOURCES, x) and not x.startswith(('memory-images/', 'big-memories/'))):
        full = os.path.join(folder, path)
        if not os.path.exists(full):
            continue
        with open(full, encoding='utf-8', errors='replace') as h:
            text = h.read()
        aside = [m.group(0).strip() for r in ASIDE for m in [re.search(r, text)] if m]
        known = re.search(OPEN, code(path, text))
        if known:
            out[path] = 'open', known.group(0)
        elif aside:
            out[path] = 'aside', ' ; '.join(aside)
        elif re.search(CLOSED, text):
            out[path] = 'closed', re.search(CLOSED, text).group(0)
    return out


def table(more=()):
    """{file or folder/: (class, [proof] or reason)} from paths.txt and from the files in more"""
    out = {}
    for name in [os.path.join(HERE, 'paths.txt'), *more]:
        with open(name, encoding='utf-8') as h:
            for line in h:
                if line.strip() and not line.startswith('#'):
                    path, kind, rest = line.split(None, 2)
                    if path in out:
                        raise SystemExit(f'paths.txt: {path} twice')
                    out[path] = kind, rest.strip()
    return out


def scan(folder, more=()):
    found, lines, wrong, used = classify(folder), table(more), [], set()
    for path, (kind, why) in found.items():
        key = next((k for k in lines if k == path or k.endswith('/') and path.startswith(k)), None)
        if kind == 'closed':
            if key == path:
                wrong.append(f'{path}: {lines[key][0]} in paths.txt, now closed')
            continue
        if key is None:
            wrong.append(f'{path}: {kind} ({why}) and not in paths.txt')
            continue
        used.add(key)
        expected, rest = lines[key]
        if expected != kind:
            wrong.append(f'{path}: {expected} in paths.txt, now {kind} ({why})')
        never = rest.startswith('never: ')
        if never and (kind == 'open' or len(rest) < 20) or not never and any(x not in PROOFS for x in rest.split()):
            wrong.append(f'{path}: no proof ({rest})')
    wrong += [f'{k}: in paths.txt, but no such path' for k in lines if k not in used and (k.endswith('/') or k not in found)]
    return found, wrong


def run(name, a):
    command, text = PROOFS[name]
    where = dict(tree=a.tree, base=a.base, work=a.work, mine=a.work + '.opening')
    first = command[0] if command[0] == '-c' else os.path.join(HERE, command[0])
    r = subprocess.run([sys.executable, '-I', first, *(x.format(**where) for x in command[1:])], capture_output=True, text=True)
    said = r.stdout + r.stderr[-1500:]
    return (r.returncode == 0 and text in said), said


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    for x in 'tree', 'base', 'work':
        p.add_argument(x, type=os.path.abspath)
    p.add_argument('--list')
    p.add_argument('--scan', action='store_true')
    p.add_argument('--more', action='append', default=[], help='more lines for paths.txt: ported/paths.txt for a tree of today')
    p.add_argument('--jobs', type=int, default=3)
    a = p.parse_args()
    found, wrong = scan(os.path.join(a.tree, 'lab', 'rtl-fpga'), a.more)
    if a.list:
        with open(a.list, 'w', encoding='utf-8') as h:
            h.writelines(f'{path}\t{kind}\t{why}\n' for path, (kind, why) in found.items())
    kinds = [k for k, _w in found.values()]
    print(f'{len(found)} paths: {kinds.count("closed")} closed, {kinds.count("open")} open, {kinds.count("aside")} aside; {len(wrong)} wrong', *wrong, sep='\n  ')
    if not a.scan:
        named = {n for _k, x in table(a.more).values() for n in x.split()}
        order = [*([n] for n in ('batches', 'host4') if n in named), ['values1', 'values2', 'circuits', 'v4'], ['uvm1', 'uvm2'], ['lane', 'host'], ['tests_compiler', 'tests_v5', 'tests_lane']]          # the proofs of a list write in the same folder
        with concurrent.futures.ThreadPoolExecutor(a.jobs) as pool:
            results = [x for xs in pool.map(lambda names: [(n, *run(n, a)) for n in names], order) for x in xs]
        results.append(('stops', *run('stops', a)))                                                # it uses what the others leave
        for name, fine, said in results:
            print(f'{"OK " if fine else "BAD"} {name}', *([] if fine else [said[-1500:]]), sep='\n')
            wrong += [name] * (not fine)
    print('the opening proof passes' if not wrong else f'the opening proof FAILS: {len(wrong)} wrong')
    return bool(wrong)


if __name__ == '__main__':
    sys.exit(main())
