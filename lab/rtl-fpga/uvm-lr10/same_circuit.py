"""Proof that the chip made by trim.py or near.py is the whole chip, for every state and not only for the random ones of run_early.py.

    python same_circuit.py CHIP.fnx TRIMMED.fnx        TRIMMED.fnx.removed.txt beside it; exit code 1 if anything is different

Every value gets a number that depends only on its operation and on the numbers of what it reads, so two values with the same number are the same expression of the same registers,
memories and inputs. Then: every register and memory left has the same size, first value, next value and writes; what is missing is in the list, and nothing of the packet logic is;
the copies of near.py, that count as the memory they are copies of, have its writes, its size and its first words; the outputs are the same, and the parts of stop_next are its terms.
"""
import re
import sys

import run_early  # noqa: F401  (the folders of the compiler in the path)
import fnx

LOGIC, COPY = 'u_logic/', run_early.COPY
numbers = {}


def original(name):
    return LOGIC + name[len(COPY):].split('/', 1)[1] if name.startswith(COPY) else name


def read(path):
    with open(path, encoding='utf-8') as h:
        f = fnx.leggi_testo(h.read())
    v, number = {}, lambda *key: numbers.setdefault(key, len(numbers))
    for i, n, w in f.ingressi:
        v[i] = number('in', n, w)
    for i, d in f.regs.items():
        v[i] = number('reg', d['nome'], d['larghezza'], d['init'])
    for i, d in f.mems.items():
        v[i] = number('mem', original(d['nome']), d['larghezza'], d['profondita'])
    for i, (op, w, args, more) in f.nodi.items():
        v[i] = number(op, w, tuple(v[a] for a in args), tuple(more))
    state = {d['nome']: (v[i], v[d['next']]) for i, d in f.regs.items()}
    state.update({d['nome']: (v[i], [tuple(v[a] for a in w) for w in d['scritture']]) for i, d in f.mems.items()})
    return f, v, state, {n: v[i] for n, i in f.uscite}


def terms(f, i):
    """what an `or` of one bit is made of; one bit of (concat != 0) is a term too"""
    op, _w, args, _n = f.nodi.get(i, ('', 0, [], []))
    if op == 'or':
        return [t for a in args for t in terms(f, a)]
    if op == 'ne' and f.nodi.get(args[0], ('',))[0] == 'concat' and zero(f, args[1]):
        return list(f.nodi[args[0]][2])
    return [i]


def zero(f, i):
    return f.nodi.get(i, ('',))[0] == 'const' and list(f.nodi[i][3]) == [0]


def same_stop(whole, trimmed):
    (f, v, _s, _o), (g, w, _t, parts) = whole, trimmed
    draining = next(i for i, n, _w in f.ingressi if n == 'draining')
    stop, busy = set(), None
    for t in terms(f, dict(f.uscite)['stop_next']):
        op, _w, args, _n = f.nodi.get(t, ('', 0, [], []))
        if op == 'and' and draining in args:
            x = f.nodi[next(a for a in args if a != draining)]                   # draining and (concat of the busy bits == 0)
            if busy is not None or x[0] != 'eq' or not zero(f, x[2][1]) or f.nodi[x[2][0]][0] != 'concat':
                return False
            busy = {v[a] for a in f.nodi[x[2][0]][2]}
        else:
            stop.add(v[t])
    got = {n: x for n, x in parts.items() if n.startswith(('stop_next_', 'busy_next_'))}
    rest = {w[t] for t in terms(g, dict(g.uscite)['stop_next_rest'])}
    return stop == rest | {x for n, x in got.items() if re.fullmatch(r'stop_next_\d+', n)} and busy == {x for n, x in got.items() if n.startswith('busy_next_')}


def main(chip, path):
    whole, trimmed = read(chip), read(path)
    with open(path + '.removed.txt', encoding='utf-8') as h:
        removed = set(h.read().split('\n')) - {''}
    (_f, _v, state, outputs), (_g, _w, left, out) = whole, trimmed
    copies = [n for n in left if n.startswith(COPY)]
    bad = [n for n, x in left.items() if state.get(original(n)) != x]
    if len(whole[0].regs) + len(whole[0].mems) != len(state) or len(trimmed[0].regs) + len(trimmed[0].mems) != len(left):
        sys.exit('NOT THE SAME: a name twice')
    if whole[0].images or trimmed[0].images:
        sys.exit('memories with first words: this proof does not compare them')
    if bad:
        sys.exit(f'NOT THE SAME: {len(bad)} registers or memories, for example {bad[:3]}')
    if set(state) - set(left) != removed or any(n.startswith(LOGIC) for n in removed):
        sys.exit('NOT THE SAME: something is missing that is not in the list, or it is of the packet logic')
    parts = {n for n in out if re.fullmatch(r'(stop|busy)_next_(\d+|rest)', n)}
    if any(outputs.get(n) != x for n, x in out.items() if n not in parts) or set(outputs) - set(out) != ({'stop_next'} if parts else set()):
        sys.exit('NOT THE SAME: outputs')
    if parts and not same_stop(whole, trimmed):
        sys.exit('NOT THE SAME: the parts of stop_next')
    print(f'SAME CIRCUIT: {len(left) - len(copies)} registers and memories, {len(removed)} taken away and none of the packet logic, {len(copies)} copies, {len(out) - len(parts)} outputs, '
          f'stop_next in {len(parts)} parts')


if __name__ == '__main__':
    main(*sys.argv[1:])
