"""What must not be written, and why:
- kept.v, every.v and part.v: a word of `m` (`n` and `k` too in part.v) chooses the branch of a `full_case` that the converter needs, so it can only be read;
  `free` can be written only where the selector is a register. Without that rule the random check of deposit_check.cpp must find the same without `free`;
- timeout.v and these: the selector can come to a value without a branch, and the first write of every name says it; not for a PicoRV32;
- a memory filled from a file: refused; the other memories of that program: written, but refused if it has reads done one cycle before too;
- a program with those reads and without their addresses (fnxn_early): refused; with a wrong address: refused before anything is written;
- an entry out of the memory and bits above the width: refused by the engine;
- early_reads.py stops if the circuit is not the one that was compiled.
Usage: venv/bin/python -I prova_refused.py WORK"""
import ctypes
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
TOOLS = os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti')
sys.path.insert(0, os.path.join(HERE, '..', 'g1-g2'))
import deposit_check as DC  # noqa: E402
import early_reads as ER  # noqa: E402
import programma as PR  # noqa: E402
import prova_nomi as N  # noqa: E402
import veloce  # noqa: E402

wrong = 0


def check(ok, text):
    global wrong
    wrong += not ok
    print(('ok: ' if ok else 'WRONG: ') + text, flush=True)


class Engine:
    def __init__(self, lib, program, fnxm, early=None):
        self.n, self.m, self.lib, self.p = N.Nomi(lib, open(fnxm).read()), veloce.Macchina(program), lib, program
        self.early = None if early is None else lib.fnxn_early(self.n.h, early.encode())

    def write(self, name, entry, value):
        """-> (0 done, what it says, the words of every memory and the registers before and after)"""
        i = self.n.trova(name, 'esatto')
        size = self.n.descrivi(i)[3]
        words = (ctypes.c_uint16 * size)(*[value >> 16 * j & 0xffff for j in range(size)])
        before = self.state()
        bad = self.lib.fnxn_scrivi_parola(self.n.h, self.m.h, i, entry, words)
        return bad, self.n.errore() if bad else '', before, self.state()

    def state(self):
        out = {}
        for i in range(self.lib.fnxn_quanti(self.n.h)):
            kind, name, _w, size, depth = self.n.descrivi(i)
            if kind not in ('reg', 'mem'):
                continue
            for j in range(max(depth, 1)):
                out[kind, name, j] = self.n.leggi(self.m, i, size, j)
        return out


def refused(e, name, entry, value, text):
    bad, says, before, after = e.write(name, entry, value)
    return bool(bad) and text in says and before == after, says or 'written'


def written(e, name, entry, value):
    bad, says, before, after = e.write(name, entry, value)
    changed = {k for k in after if before[k] != after[k] and not k[1].startswith('anticipa/')}
    return not bad and {x[1:] for x in changed} == {(name, entry)}, says or f'changed {sorted(changed)}'


def main():
    work = os.path.abspath(sys.argv[1])
    os.makedirs(work, exist_ok=True)
    for top, closed, found in (('kept', {'m'}, {'m'}), ('every', {'m', 'free'}, {'m'}), ('part', {'m', 'n', 'k'}, {'m', 'n', 'k'}), ('timeout', set(), {'m'})):
        chip = os.path.join(HERE, 'chips', f'{top}.v')
        f, _r, places = PR.fewest_kept(chip, top)
        p, fnxm, _i = PR.prepara(f, f'{work}/{top}', top)
        for rule, want, text in ((places, closed, 'full_case'), ((), found, 'then give different values')):
            rows, _report = DC.table(chip, top, f, p, fnxm, None, rule)
            got = {x[0]: x[-2] for x in rows if x[2] and x[-2]}
            check(set(got) == want and all(text in x for x in got.values()), f'{top}.v, {"with" if rule else "without"} the rule of the full_case: {got}')
            if rule:        # a selector that can come to a value without a branch: the first write of every name says it
                quiet = [x[0] for x in rows if not x[-2] and 'its selector can come to a value without a branch' not in (x[-1] or '')]
                check(not quiet, f'{top}.v: names that can be written without the warning of the full_case: {quiet}')
    # PicoRV32: only values with a branch enter the selector, so there is no warning
    chip = os.path.join(TOOLS, 'src-picorv32', 'picorv32.v')
    f, _r, places = PR.fewest_kept(chip, 'picorv32')
    names = {x['nome'].replace('/', '.'): x['nome'] for x in f.regs.values()}
    check(places and not DC.without_a_branch(f, DC.kept_cases(chip, 'picorv32', places), names), 'picorv32: no warning of the full_case')
    # words.sv: a word of `one` goes to `pc`, that can go out of `big` (20 words): said at the first write
    chip = os.path.join(HERE, 'chips', 'words.sv')
    f, report = PR.fnx_e_rapporto([chip], 'words')
    p, fnxm, _i = PR.prepara(f, f'{work}/words', 'words')
    rows, _report = DC.table(chip, 'words', f, p, fnxm, None, warnings=report['avvisi'])
    got = {x[0]: x[-1] for x in rows if x[2] and x[-1]}
    check(set(got) == {'one'} and 'the index of the memory big depends on this memory' in got['one'], f'words.sv: a warning at the first write of a word: {got}')
    lib = N.libreria_nomi(work, False)
    for name in ('fnxn_early', 'fnxn_no_word', 'fnxn_scrivi_parola'):
        getattr(lib, name).argtypes = {'fnxn_early': [ctypes.c_void_p, ctypes.c_char_p], 'fnxn_no_word': [ctypes.c_void_p, ctypes.c_int],
                                       'fnxn_scrivi_parola': [ctypes.c_void_p, ctypes.c_void_p, ctypes.c_int, ctypes.c_long, ctypes.c_void_p]}[name]
    f = PR.fnx_da_verilog([os.path.join(HERE, 'chips', 'chain.v')], 'chain')
    p, fnxm, info = PR.prepara(f, f'{work}/chain2', 'chain', F=2)
    text = ER.text(f, p, info)
    e = Engine(lib, p, fnxm, text)
    check(e.early == 0, f'chain.v, 2 FPGA: the addresses of {text.split()[1]} early reads are taken')
    check(*written(e, 'a', 3, 5))
    for name, entry, value, says in (('a', 16, 1, 'outside the memory'), ('a', -1, 1, 'outside the memory'), ('a', 0, 16, 'bits above the width')):
        check(*refused(e, name, entry, value, says))
    check(*refused(Engine(lib, p, fnxm), 'a', 3, 5, 'fnxn_early'))
    # another address for the first read (14 - p and not 15 - p). Seen after a step of the engine, when the two words are not the same
    e = Engine(lib, p, fnxm, text.replace('const 4 0 f', 'const 4 0 e', 1))
    check(text.count('const 4 0 f') and e.early == 0 and written(e, 'a', 15, 1)[0], 'a wrong address, while the two words are the same: written')
    e.m.scrivi_ingressi({'rst': 1, 'we': 0, 'at': 0, 'd': 0, 'sel': 0})
    e.m.vcycle()
    check(*refused(e, 'a', 5, 2, 'internal error'))
    try:
        ER.text(PR.fnx_da_verilog([os.path.join(HERE, 'chips', 'words.sv')], 'words'), p, info)
        check(False, 'early_reads.py takes another circuit')
    except (ER.EarlyError, KeyError) as x:
        check(isinstance(x, ER.EarlyError), f'early_reads.py with another circuit: {x}')
    # the same chip with a memory filled from a file
    number = next(i for i, m in f.mems.items() if m['nome'] == 'c')
    lines = f.testo().split('\n')
    assert lines[0].split()[1] == '0'
    lines[0] = lines[0][:-1] + '100'       # the version with images
    at = max(i for i, x in enumerate(lines) if x.startswith(('mem ', 'reg ', 'in '))) + 1
    lines[at:at] = [f'image %{number} loadable hex 0 0 - - -', f'words %{number} 0 ' + ' '.join(str(k % 10) for k in range(16))]
    for n in (1, 2):
        g = PR.fnx_da_testo('\n'.join(lines))
        p, fnxm, info = PR.prepara(g, f'{work}/image{n}', 'chain', F=n)
        early = ER.text(g, p, info)
        e = Engine(lib, p, fnxm)
        check(early == '' and refused(e, 'c', 1, 1, 'filled from a file')[0], f'{n} FPGA, a memory filled from a file: refused')
        check(*(written(e, 'a', 3, 5) if n == 1 else refused(e, 'a', 3, 5, 'filled from a file and reads done one cycle before')))
    print(f'{wrong} wrong')
    sys.exit(bool(wrong))


if __name__ == '__main__':
    main()
