"""The reads of a memory that the compiler does one cycle before (fase2/compilatore/anticipa.py), for a bench that writes a memory by name.

The register `anticipa/N` has always the word of its memory at the address that the registers give now. When the memory is written from
outside that word can be the old one, so nomi.cpp (fnxn_scrivi_parola) calculates the addresses and reads again. text() writes how each address is
made (derived.cones), from the circuit that anticipa.py had. That this is the same circuit is checked: anticipa.py done again on it must give, character by
character, the circuit that was compiled."""
import re

import programma as PR  # noqa: F401  (it puts the folders of the compiler in the path)
import anticipa
import catene_mux
import derived


class EarlyError(Exception):
    pass


def _hex(s):
    return s.encode('utf-8', 'surrogatepass').hex()


def text(f, program, info):
    """f: what programma.prepara had; program, info: what it gave. -> the text for fnxn_early, '' if there is no early read or if the program has images
    (then no memory is written from outside)"""
    names = {n: re.fullmatch(re.escape(anticipa.PREFISSO) + r'(\d+)_*', n) for n in program.registri if n.startswith(anticipa.PREFISSO)}
    if f.images or not names:
        return ''
    if not all(names.values()) or 'fnx' not in info:
        raise EarlyError(f'registers {sorted(names)[:3]}: not the ones of the early reads (form not proven)')
    before, _info = catene_mux.catene_mux(f)
    reads = {int(m.group(1)): n for n, m in names.items()}
    try:
        again, got = anticipa.anticipa(before, solo=list(reads))
    except KeyError:
        got = None
    if got != reads or again.testo() != info['fnx'].testo():
        raise EarlyError('the early reads done again do not give the circuit that was compiled (form not proven)')
    cones = derived.cones(before, reads)
    place = {d['registro']: k for k, d in enumerate(cones)}

    def argument(a):
        return f'n {a[1]}' if a[0] == 'n' else f'e {place[a[1]]}' if a[1] in place else f'r {_hex(a[1])}'
    lines = [f'EARLY {len(cones)}']
    for d in cones:
        lines.append(f'{_hex(d["registro"])} {_hex(d["memoria"])} {len(d["nodi"])}')
        for op, w, args, numbers in d['nodi']:
            lines.append(' '.join([op, str(w), str(len(args)), *map(argument, args), *(f'{x:x}' if op == 'const' else str(x) for x in numbers)]))
        lines.append(argument(d['indirizzo']))
    return '\n'.join([*lines, 'END']) + '\n'
