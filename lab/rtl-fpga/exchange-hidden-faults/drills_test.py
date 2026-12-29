"""The expected values of the drills are the few lines of numpy of family.py. Here they are compared with the C++ model of the core, which executes the instructions of the same programs:
all those that are in the results. Usage: drills_test.py results.jsonl..."""
import concurrent.futures
import gzip
import json
import sys

import board as B
import family
import shape

Model = B.real_cores.motore4.Macchina


def compare(text):
    how = json.loads(text)
    p = family.Program(shape.CONF, **how)
    m, vcycles, words = Model(p.car), 2 * p.stop + 3 if p.stop else 6, 0
    inputs = lambda k: {f'i{f}': sum(int(v) << 16 * q for q, v in enumerate(p.input(f, k))) for f in range(p.F)} if p.inputs else {}      # noqa: E731
    if p.still:
        m.scrivi_ingressi_fermi(inputs(0))
    outputs = m.corsa(vcycles, **({} if p.still else dict(ingressi=inputs)))
    values = p.values()
    for k in range(vcycles):
        x, word = next(values)
        for i, o in enumerate(p.lots):
            if o['type'] == 'uscita':
                got = [outputs[k][f'o{o["frm"]}_{o["output"]}', q] for q in range(o['entries'])]
                want = p.lot_words(i, k, x, word).tolist()
                assert got == want, f'{how}: Vcycle {k}, lot {i}: {got} instead of {want}'
                words += o['entries']
    for f in range(p.F):
        for q, v in enumerate(x[f]):
            got = m._reg(f, q % 9, family.R + q // 9) & 0xFFFF             # the sums are kept with a carry: play.py too looks at 16 bits
            assert got == v, f'{how}: at the end x{f}[{q}] is {got} instead of {v}'
            words += 1
    if p.stop:
        assert m.parola == word, f'{how}: the stop word is {m.parola} instead of {word}'
    return how, words


if __name__ == '__main__':
    programs = {json.dumps(p, sort_keys=True) for name in sys.argv[1:] for line in (gzip.open if name.endswith('.gz') else open)(name, 'rt', encoding='utf-8') for p in json.loads(line)['programs']}
    with concurrent.futures.ProcessPoolExecutor(4) as e:
        total = sum(words for _, words in e.map(compare, sorted(programs)))
    print(f'ok: {len(programs)} programs, {total} words equal to those of the C++ model of the core')
