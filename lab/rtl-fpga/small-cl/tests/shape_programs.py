"""The programs of f2-exchange-prep that are written for another shape, written again for this one. Each keeps the limit it was made for:
  l-agenda   the second deadline, at cycle 1,030: with 10 bits of cycle it would be taken for cycle 6. FPGA 1 must be past its cycle 6 when it comes to
             look at that deadline: so FPGA 0 waits, in the rounds where it sends at the last moment, for what FPGA 1 sends at the end of its Vcycle, and in some of them its second lot is late alone.
             The deadline of the credit of FPGA 1, at V - L - 2, is past 1,024 too: with 10 bits that one is wrong first
             The period is short because the simulated board counts a microsecond every cycle: 1,250 with nothing that moves, and the late lot is sent
  l-long     deadlines, XRCV, XSEND and stop after cycle 32,768 and after 61,440 of a period of 65,535
  l-period   a period of 65,535 cycles with one NOP longer than 65,000
  pauses     a pause shorter than NX + NY - 2 makes two messages meet on a link
  early      the program of f2-exchange-prep, with a period of 415 cycles in the place of 400: its registers written as late as the contract allows, and read at cycle 0, show a period that is one
             cycle short, and 415 has a 1 in the five low bits. With 400 bits 2 and 3 of the period could stay at 0 and no replay of this shape saw it (run 51953681777, 12 parts of 24)
  lanes      a new one. The cores send together, so a step of the collection takes eight values, and the words of a line are shuffled: every lane carries words with a 1 in every bit of their number.
             In the other programs lane 4 carries only words whose number is a multiple of 4, and bit 1 of its word could stay at 0 (bit 86 of passo[] in fnx4_raccolta.sv)
The first three had their cycles counted with latency 4: here every wait is written with the latency of the shape."""
import random


def agenda(programs, c, V=1120):
    L = c['L']
    a = [(300, 'ADD', dict(rd=10, a=10, b=1)), (301, 'ADD', dict(rd=11, a=11, b=1)), (300 + L, 'XSEND', dict(slot=0, a=10)), (1040, 'XSEND', dict(slot=1, a=11)),
         (1060, 'XRCV', dict(rd=20, posto=0)), (1060 + L, 'ADD', dict(rd=23, a=23, b=20))]
    b = [(300, 'XRCV', dict(rd=20, posto=0)), (1030, 'XRCV', dict(rd=21, posto=1)), (1030 + L, 'ADD', dict(rd=22, a=22, b=21)), (V - L - 2, 'XSEND', dict(slot=2, a=22))]
    lots = [dict(tipo='stato', da=0, a=1, scadenza=(300, 1030)[i], voci=[dict(casella=i, stato=[f'r{i}', 0], posti=[[0, i]])]) for i in (0, 1)]
    lots.append(dict(tipo='stato', da=1, a=0, scadenza=1060, voci=[dict(casella=2, stato=['sum', 0], posti=[[0, 0]])]))
    doc, code = programs.real_cores.prove4.a_mano(c, {(0, 0): a, (1, 0): b}, lots, F=2, Q=2, vcpl=V, init=[(1, 7), (10, 100), (11, 200), (23, 0)],
                                                  registri={**{f'r{i}': dict(w=16, padrone=[[0, 0, 10 + i]], copie=[]) for i in (0, 1)}, 'sum': dict(w=16, padrone=[[1, 0, 22]], copie=[]), 'back': dict(w=16, padrone=[[0, 0, 23]], copie=[])},
                                                  cassetta={(1, 0): [[0, 100], [1, 200]], (0, 0): [[0, 0]]})
    next(x for x in doc['core'] if (x['fpga'], x['core']) == (1, 0))['init'] = [[22, 0]]          # an old value read once stays in the sum
    return doc, code


def long_period(programs, c, V=65535):
    L = c['L']

    def code(f):
        out = [*((q, 'XSEND', dict(slot=q, a=30 + q)) for q in range(3)), (33000, 'XRCV', dict(rd=20, posto=0)), (33010, 'XRCV', dict(rd=21, posto=1)), (33010 + L, 'ADD', dict(rd=22, a=20, b=21)),
               (62000, 'XRCV', dict(rd=23, posto=2)), (62010, 'XRCV', dict(rd=24, posto=3)), (62010 + L, 'ADD', dict(rd=25, a=23, b=24)), (62010 + 2 * L, 'ADD', dict(rd=10, a=10, b=25)),
               (V - L - 300, 'XSEND', dict(slot=100, a=10)), (V - L - 299, 'XSEND', dict(slot=101, a=22))]
        return out + ([(V - L - 298, 'XSEND', dict(slot=102, a=3))] if f == 0 else [])
    lots = [dict(tipo='fermata', da=0, a=a, voci=[dict(casella=102)]) for a in (0, 1, 'host')]
    for f in range(2):
        lots += [dict(tipo='stato', da=f, a=1 - f, scadenza=62000, voci=[dict(casella=100, stato=[f'r{f}', 0], posti=[[0, 2]])]),
                 dict(tipo='ingresso', da='host', a=f, scadenza=33000, voci=[dict(ingresso=[f'i{f}', q], posti=[[0, q]]) for q in range(2)]),
                 dict(tipo='ingresso', da='host', a=f, scadenza=62010, voci=[dict(ingresso=[f'z{f}', 0], posti=[[0, 3]])]),
                 dict(tipo='uscita', da=f, a='host', voci=[dict(casella=101, uscita=[f'o{f}', 0])]), dict(tipo='uscita', da=f, a='host', voci=[dict(casella=q, uscita=[f'c{f}', q]) for q in range(3)])]
    doc, words = programs.real_cores.prove4.a_mano(c, {(f, 0): code(f) for f in range(2)}, lots, F=2, Q=2, vcpl=V, ingr={**{f'i{f}': dict(w=32) for f in range(2)}, **{f'z{f}': dict(w=16) for f in range(2)}},
                                                   registri={f'r{f}': dict(w=16, padrone=[[f, 0, 10]], copie=[]) for f in range(2)},
                                                   uscite={**{f'o{f}': dict(w=16, parole=[[f, 0, 22]]) for f in range(2)}, **{f'c{f}': dict(w=48, parole=[[f, 0, 30 + q] for q in range(3)]) for f in range(2)}},
                                                   cassetta={(f, 0): [[2, 5 + 1 - f]] for f in range(2)})
    for k in doc['core']:
        if k['core'] == 0:
            k['init'] = [[10, 5 + k['fpga']], [30, 1], [31, 2], [32, 3]] + ([[3, 1]] if k['fpga'] == 0 else [])
    return doc, words


def period(programs, c, V=65535):
    """as limite_periodo, with the last instruction as late as the latency allows, and the lot that programs.limit adds to who has none"""
    last = V - c['L']
    assert last - 1 > 65000, 'the NOP is not longer than 65,000 cycles'
    x = [(0, 'ADD', dict(rd=5, a=5, b=1)), (last, 'ADD', dict(rd=6, a=6, b=1))]
    lots = [dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=[dict(ingresso=['z', q], posti=[]) for q in range(3)])]
    return programs.real_cores.prove4.a_mano(c, {(0, 0): x}, lots, F=2, vcpl=V, init=[(1, 3), (6, 0), (5, 0)], ingr=dict(z=dict(w=48)),
                                             registri={n: dict(w=16, padrone=[[0, 0, q]], copie=[]) for n, q in (('r', 5), ('s', 6))})


def pauses(programs, c, V=900, N=24, STEP=10):
    """2 FPGAs. 0 waits for 24 input lots, one deadline every STEP cycles, and pauses when one is not there. The messages between cores go along x and then y, one link a cycle, on a torus
    of one direction; those to the last core all come in by the link from the core above it. In the last cycle before each deadline the first core, the farthest, sends one; in the cycle of the deadline a core
    at every shorter distance sends another. With no pause they pass one behind the other; a pause of P cycles, 1 <= P <= hmax - 2, makes the far one meet that of distance hmax - 1 - P. Every core sends a value that changes in
    every Vcycle, and the last core adds up what it gets: a value lost once stays in the sum."""
    L, nx, ny = c['L'], c['NX'], c['NY']
    hmax, last = nx + ny - 2, nx * ny - 1
    d = [60 + STEP * i for i in range(N)]
    path = [y * nx + x for x, y in [(x, 0) for x in range(nx)] + [(nx - 1, y) for y in range(1, ny)]]               # the cores that a message from core 0 to the last goes through
    near = [(hmax - i, path[i]) for i in range(1, hmax) if hmax - i <= hmax - 2]                       # (distance, core)
    code = {(0, k): [(0, 'ADD', dict(rd=11, a=10, b=1)), (L, 'OR', dict(rd=10, a=11, b=11))] for k in {0, *(k for _, k in near)}}
    regs, sums = dict(n=dict(w=16, padrone=[[0, last, 10]], copie=[]), s=dict(w=16, padrone=[[1, 0, 13]], copie=[])), []
    regs.update({f'c{k}': dict(w=16, padrone=[[0, k, 10]], copie=[]) for _, k in code})
    places = 1 + len(near)
    for i, t in enumerate(d):
        code[0, 0].append((t - 1, 'SEND', dict(core=last, rd=1800 + places * i, a=11)))
        for j, (_, k) in enumerate(near):
            code[0, k].append((t, 'SEND', dict(core=last, rd=1801 + places * i + j, a=11)))
    first = d[-1] + 1
    code[0, last] = [(first + i, 'XRCV', dict(rd=100 + i, posto=i)) for i in range(N)]
    start = first + N + 2 * L
    for q in range(places * N):
        sums.append((start + q, 'ADD', dict(rd=300 + q, a=300 + q, b=1800 + q)))
        regs[f'sum{q}'] = dict(w=16, padrone=[[0, last, 300 + q]], copie=[])
    end = start + places * N
    code[0, last] += sums + [(end, 'ADD', dict(rd=10, a=10, b=100)), (end + L, 'XSEND', dict(slot=0, a=10))]
    assert end + 2 * L < V
    code[1, 0] = [(60, 'XRCV', dict(rd=20, posto=0)), (60 + L, 'ADD', dict(rd=13, a=13, b=20))]
    lots = [dict(tipo='ingresso', da='host', a=0, scadenza=t, voci=[dict(ingresso=['i', i], posti=[[last, i]])]) for i, t in enumerate(d)]
    lots.append(dict(tipo='stato', da=0, a=1, scadenza=50, voci=[dict(casella=0, stato=['n', 0], posti=[[0, 0]])]))
    doc, words = programs.real_cores.prove4.a_mano(c, code, lots, F=2, Q=2, vcpl=V, ingr=dict(i=dict(w=16 * N)), registri=regs, cassetta={(1, 0): [[0, 0]]})
    for x in doc['core']:
        at = x['fpga'], x['core']
        x['init'] = [[13, 3]] if at == (1, 0) else [[10, 0], *[[300 + q, 0] for q in range(places * N)]] if at == (0, last) else [[1, 1], [10, 1000 * at[1] + 7]] if at in code else []
    return doc, words


def early(programs, c):
    return programs.early(c, V=415)


def lanes(programs, c, N=384):
    doc, code = programs.long_lots(c, N=N, IN=12, OUT=12, WIDE=1, V=1900)
    mix = random.Random('lanes')
    for lot in doc['lotti']:                                                   # the entries of a line are its 32 words, in this order
        lines = [lot['voci'][i:i + 32] for i in range(0, len(lot['voci']), 32)]
        for line in lines:
            mix.shuffle(line)
        lot['voci'] = [x for line in lines for x in line]
    return doc, code


AGAIN = {'early': early, 'l-agenda': agenda, 'l-long': long_period, 'l-period': period, 'pauses': pauses}
NEW = {'lanes': (lanes, 12)}                                                  # {name: (program, Vcycles)}, after those of circuit_faults.PROGRAMS: two FPGAs, seed 0
