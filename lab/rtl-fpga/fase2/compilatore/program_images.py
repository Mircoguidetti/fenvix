"""The first contents of the memories through the compiler (docs/rtl-fpga/memory-images/PIANO.md, section 3).

At the entry `f.take_images()` takes the contents off the circuit, so the passes in between work on a circuit that has none; at the exit `attach` puts them in
the document of the program, whose version becomes the one with images. `check` looks at the finished document again, from the circuit, without anything
that `attach` and `anticipa` have worked out. A circuit without images gives the document of before, untouched."""
import images as IMAGES
import split_memories
from ops import OPS, maschera


class ImagesError(Exception):
    pass


def _whole(doc, images):
    """a memory cut in pieces that nobody has put back together is not one that the compiler has taken away: its image would be lost"""
    loose = [n for n in images if split_memories.loose(doc['memorie'], n)]
    if loose:
        raise ImagesError(f'memories with an image still in pieces, `split_memories.join` is missing: {loose[:3]}')


def attach(doc, images, derived):
    """images: {memory: Image} of the source circuit; a memory that the compiler has taken away takes its image with it. derived: `derivati`"""
    _whole(doc, images)
    images = {n: x for n, x in images.items() if n in doc['memorie']}
    if not images:
        return doc
    return dict(doc, isa=doc['isa'] + 100, immagini={n: IMAGES.to_document(x) for n, x in images.items()}, derivati=derived,
                loadable=[n for n, x in images.items() if x.loadable])


def check(doc, f, images, reads):
    """f, images: the circuit that `anticipa` has received, without contents, and the contents; reads: {read moved ahead: name of its register}"""
    _whole(doc, images)
    alive = {n: x for n, x in images.items() if n in doc['memorie']}
    if not alive:
        if doc['isa'] >= 100 or 'immagini' in doc:
            raise ImagesError('a program with images from a circuit without')
        return
    if doc['isa'] < 100 or set(doc['immagini']) != set(alive) or doc['loadable'] != [n for n in doc['immagini'] if alive[n].loadable]:
        raise ImagesError('images lost, or added, or with another right to be changed')
    for n, x in alive.items():
        m, d = doc['memorie'][n], doc['immagini'][n]
        if {i: int(v, 16) for i, v in d['words']} != x.words or [d[k] for k in ('format', 'lsb', 'start', 'end', 'sha256', 'path')] != \
                [x.form, x.lsb, x.start, x.end, x.sha256, x.path] or max(x.words, default=0) >= m['profondita']:
            raise ImagesError(f'memory {n}: the contents are not those of the circuit')
    if sorted(d['registro'] for d in doc['derivati']) != sorted(reads.values()):
        raise ImagesError('derivati: not one for each early read')
    if not reads:
        return
    # what every node is worth at cycle 0; the inputs are not known, and what depends on them is None
    now = {**{i: d['init'] for i, d in f.regs.items()}, **{i: None for i, _n, _w in f.ingressi}}
    for i, (op, w, args, numbers) in f.nodi.items():
        if op == 'memr':
            d, a = f.mems[args[0]], now[args[1]]
            now[i] = None if a is None else (images[d['nome']].words.get(a, 0) if d['nome'] in images else 0) if a < d['profondita'] else 0
        else:
            got = [now[a] for a in args]
            now[i] = None if None in got else OPS[op][2](w, [f.larghezze[a] for a in args], got, numbers) & maschera(w)
    start = {(c['fpga'], c['core']): dict(c['init']) for c in doc['core']}
    for i, n in reads.items():
        if now[i] is None:
            raise ImagesError(f'{n}: an early read whose address depends on an input')
        for places in [doc['registri'][n]['padrone'], *doc['registri'][n]['copie']]:
            if sum(start[p, c].get(r, 0) << 16 * j for j, (p, c, r) in enumerate(places)) != now[i]:
                raise ImagesError(f'{n}: at cycle 0 it is not the word that the memory has there')
