"""Second half of proofs C and D: PicoRV32 with its memory inside, compiled with 1 or 2 FPGAs, in the C++ model against Verilator.

    python3 -I pico_compiled.py TREE WORK F

The program is written once and run with both images, `load_image` in between: registers, memory and outputs of every cycle from cycle 0 for as long as
the trace has them, then the outputs to the end of the program and the last state. With 2 FPGAs the memory and the registers of the processor are on
different ones, so its read is an early one. Prints one line of JSON."""
import ctypes
import itertools
import json
import os
import sys
import time
import types

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import common  # noqa: E402

TREE = os.path.join(os.path.abspath(sys.argv[1]), 'lab', 'rtl-fpga')
sys.path[:0] = [os.path.join(TREE, 'compilatore-v4')]
import percorsi  # noqa: E402, F401
import compila4 as C  # noqa: E402
import dividi_fpga as DF  # noqa: E402
import fnx  # noqa: E402
import modello_rif as M  # noqa: E402
import veloce  # noqa: E402

MEMORY = 'pico_memory.memory'


def divide(g):
    """the memory with the image, and what has to stay with it, on FPGA 1; the rest on FPGA 0"""
    count = itertools.count()
    alone = DF.dividi_fpga(g, len(g.regs) + len(g.mems) + len(g.uscite), a_caso=types.SimpleNamespace(randrange=lambda F: next(count)))   # every group its own number
    group = next(b for (kind, name), b in alone.blocco_pozzo.items() if kind == 'm' and name == MEMORY)
    return DF.dividi_fpga(g, 2, fissa={k: int(b == group) for k, b in alone.blocco_pozzo.items()})


class Fast(veloce.Macchina):
    """the same model, but it takes out only the outputs: 32,768 words of memory at every cycle would cost more than the cycle"""

    def outputs(self, inputs):
        self.scrivi_ingressi(inputs)
        self.scritti = set()
        self._passo()
        self.so.fnxm_stato(self.h, self.buf)
        self.k += 1
        i, out = sum(len(d['padrone']) for d in self.p.registri.values()), {}
        for n, d in self.p.uscite.items():
            k = len(d['parole'])
            out[n] = int.from_bytes(ctypes.string_at(ctypes.addressof(self.buf) + 2 * i, 2 * k), 'little')
            i += k
        return out


def compare(p, tr):
    m, out = Fast(p), []
    expected = {n: list(v) for n, v in tr['memories'].items()}
    left = common.coverage({'states': [{'registers': tr['registers'][0], 'memories': expected}]}, p.registri, p.memories_with_images()[0])
    if left:
        out.append(('not in the program', left))

    def same(k, r, registers, memories):
        out.extend((k, n, r['registri'].get(n), v) for n, v in registers.items() if r['registri'].get(n) != v)
        out.extend((k, n) for n, v in memories.items() if r['memorie'].get(n) != v)
    full = len(tr['changes'])
    for k, o in enumerate(tr['outputs']):
        x, last = {'resetn': int(k >= tr['reset'])}, k == len(tr['outputs']) - 1
        if k < full or last:
            m.scrivi_ingressi(x)
            r = m.vcycle()
            got = r['uscite']
            if k < full:
                for n, a, v in tr['changes'][k]:
                    expected[n][a] = v
                same(k, r, tr['registers'][k + 1], expected)
            if last:
                same('end', r, *tr['final'])
        else:
            got = m.outputs(x)
        out.extend((k, n, got[n], v) for n, v in zip(tr['names'], o) if got[n] != v)
        if len(out) > 5:
            break
    return out[:6], k + 1


def main():
    work, F = os.path.join(os.path.abspath(sys.argv[2]), 'pico'), int(sys.argv[3])
    with open(os.path.join(work, 'v0.fnx'), encoding='utf-8') as h:
        f = fnx.leggi_testo(h.read(), images=True)
    t = time.time()
    doc, prog, _info = C.compila(f, F, C.Opzioni(4, 3, 1, (1,), (1,), tieni_parole=True), tieni_stato=True, divisione=divide if F > 1 else None)
    path = os.path.join(work, f'p{F}')
    M.scrivi_file(path, doc, prog, C.ISA.leggi_tabella(), images=True)
    p = M.Programma.da_file(path, images=True)
    early = [d for d in doc['derivati'] if d['memoria'] == MEMORY]
    out = {'F': F, 'errors': [], 'early reads': len(doc['derivati']), 'early reads of the image': len(early), 'vcpl': doc['vcpl'], 'compiled in': round(time.time() - t, 1)}
    if F > 1 and not early:
        out['errors'].append('no early read of the memory with the image')
    if doc['loadable'] != [MEMORY]:
        out['errors'].append(f'loadable: {doc["loadable"]}')
    children = {}
    for x in 'AB':
        read, write = os.pipe()
        if not os.fork():
            try:
                q = p if x == 'A' else p.load_image(MEMORY, os.path.join(work, 'firmware', 'B', 'firmware.hex'))
                with os.fdopen(write, 'w') as h:
                    json.dump(compare(q, common.load(os.path.join(work, x + '.trace.json'))), h)
            finally:
                os._exit(0)
        os.close(write)
        children[x] = read
    for x, read in children.items():
        with os.fdopen(read) as h:
            text = h.read()
        d, out[x + ' cycles'] = json.loads(text) if text else (['died'], 0)
        if d:
            out['errors'].append(f'{x}: {d}')
    out['seconds'] = round(time.time() - t, 1)
    common.loaded_from(sys.argv[1])
    print(json.dumps(out))
    return bool(out['errors'])


if __name__ == '__main__':
    sys.exit(main())
