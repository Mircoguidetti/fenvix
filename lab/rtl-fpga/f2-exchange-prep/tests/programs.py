"""The programs written by hand, for what the random ones of core-v4 do not reach: run by Recorded (record_replay.py). `c`: the shape of the circuit."""
import cores

real_cores = cores.real_cores


def early(c, V=400):
    """2 FPGAs: 0 sends its state at the beginning of the Vcycle and reads that of 1 at the end; 1 waits for the host, reads the state of 0 late and sends at
    the end. So the lot of k from 0 finds 1 still in k - 1, and must wait (ISA v4 §5.2). In both, core 1 counts with a register written as late as the contract allows
    (cycle V - L) and read at cycle 0, as the longest path of a circuit, and nothing makes the machine wait there."""
    L = c['L']
    zero = [(0, 'ADD', dict(rd=10, a=10, b=1)), (L, 'XSEND', dict(slot=0, a=10)), (V - 4 * L, 'XRCV', dict(rd=20, posto=0)), (V - 3 * L, 'ADD', dict(rd=11, a=11, b=20))]
    one = [(V - 6 * L, 'XRCV', dict(rd=20, posto=0)), (V - 6 * L + 1, 'XRCV', dict(rd=21, posto=1)), (V - 5 * L, 'ADD', dict(rd=12, a=11, b=20)), (V - 5 * L + 1, 'ADD', dict(rd=11, a=11, b=20)),
           (V - 4 * L + 1, 'XSEND', dict(slot=1, a=11)), (V - 3 * L + 2, 'XSEND', dict(slot=2, a=12))]
    lots = [dict(tipo='stato', da=0, a=1, scadenza=0, voci=[dict(casella=0, stato=['b', 0], posti=[[0, 0]])]),
            dict(tipo='stato', da=1, a=0, scadenza=V - 5 * L, voci=[dict(casella=1, stato=['a', 0], posti=[[0, 0]])]),
            dict(tipo='ingresso', da='host', a=1, scadenza=0, voci=[dict(ingresso=['i', 0], posti=[[0, 1]])]),
            dict(tipo='uscita', da=1, a='host', voci=[dict(casella=2, uscita=['o', 0])])]
    doc, code = real_cores.prove4.a_mano(dict(NX=c['NX'], NY=c['NY'], L=L), {(0, 0): zero, (1, 0): one, **{(f, 1): [(0, 'ADD', dict(rd=11, a=10, b=1)), (V - L, 'OR', dict(rd=10, a=11, b=11))] for f in (0, 1)}}, lots, F=2, Q=2, vcpl=V, ingr=dict(i=dict(w=16)), uscite=dict(o=dict(w=16, parole=[[1, 0, 12]])),
                              registri=dict(b=dict(w=16, padrone=[[0, 0, 10]], copie=[]), a=dict(w=16, padrone=[[1, 0, 11]], copie=[]), c=dict(w=16, padrone=[[0, 0, 11]], copie=[]), **{f'n{f}': dict(w=16, padrone=[[f, 1, 10]], copie=[]) for f in (0, 1)}),
                              cassetta={(1, 0): [[0, 5]], (0, 0): [[0, 3]]})
    first = {(0, 0): [[10, 5], [11, 1]], (1, 0): [[11, 3]], (0, 1): [[10, 0]], (1, 1): [[10, 0]]}
    for x in doc['core']:
        x['init'] = [[1, 7919], *first.get((x['fpga'], x['core']), [])]
    return doc, code


def long_lots(c, N=1056, IN=40, OUT=70, WIDE=3, V=4500):
    """2 FPGAs, and lots of 33 lines, as many as 6 cores can take: more than the 8-20 of the big circuits (a Rocket of 64 cores), and more than a counter of 5 bits.
    The random programs have at most 12 entries in a lot. Each FPGA adds to its N registers those that the other has sent; 0 also adds a long input, 1 also gives a
    long output, and WIDE of 33 lines, all different: with 4 copies, more than half of the memory of the lines that go. The Vcycle is long too, and 1 sends at its end: counters of 10 and of 12 bits are not enough."""
    nc, regs, lots, boxes, init = c['NX'] * c['NY'], {}, [], {}, {}
    code = {(f, core): [] for f in (0, 1) for core in range(nc)}
    first = lambda f, q: 1000 * f + 3 * q + 1                                  # noqa: E731
    top, R = -(-N // nc), 20                                                   # the places of the state in a core; its registers start from R, those before are used in turn
    adds = lambda f, core, k: code[f, core].extend([(300 + 2 * k, 'XRCV', dict(rd=2 + k % 16, posto=k)), (315 + 2 * k, 'ADD', dict(rd=R + k, a=R + k, b=2 + k % 16))])      # noqa: E731
    sends = (1000, V - 500)
    for f in (0, 1):
        for q in range(N):
            core, k = q % nc, q // nc
            adds(f, core, k)
            code[f, core].append((sends[f] + 2 * k, 'XSEND', dict(slot=2000 * f + q, a=R + k)))
            boxes.setdefault((f, core), []).append([k, first(1 - f, q)])
            init.setdefault((f, core), [[1, 7919]]).append([R + k, first(f, q)])
            regs[f'r{f}_{q}'] = dict(w=16, padrone=[[f, core, R + k]], copie=[])
        lots.append(dict(tipo='stato', da=f, a=1 - f, scadenza=290, voci=[dict(casella=2000 * f + q, stato=[f'r{f}_{q}', 0], posti=[[q % nc, q // nc]]) for q in range(N)]))
    for q in range(IN):                                                        # after the state, in the same way
        core, k = q % nc, top + q // nc
        adds(0, core, k)
        init[0, core].append([R + k, 0])
        regs[f'i{q}'] = dict(w=16, padrone=[[0, core, R + k]], copie=[])
    lots.append(dict(tipo='ingresso', da='host', a=0, scadenza=290, voci=[dict(ingresso=['i', q], posti=[[q % nc, top + q // nc]]) for q in range(IN)]))
    for q in range(OUT):
        core, k = q % nc, q // nc
        code[1, core] += [(sends[1] - 99 + 2 * k, 'ADD', dict(rd=R + top + k, a=R + k, b=1)), (sends[1] + 1 + 2 * k, 'XSEND', dict(slot=5000 + q, a=R + top + k))]
    lots.append(dict(tipo='uscita', da=1, a='host', voci=[dict(casella=5000 + q, uscita=['o', q]) for q in range(OUT)]))
    outs = dict(o=dict(w=16 * OUT, parole=[[1, q % nc, R + top + q // nc] for q in range(OUT)]))
    for x in range(WIDE):                                                      # each one of the N values plus x + 1, from registers of its own
        for q in range(N):
            core, k = q % nc, WIDE * (q // nc) + x
            code[1, core] += [(680 + 2 * k, 'ADD', dict(rd=400 + k, a=R + q // nc, b=1 + x)), (701 + 2 * k, 'XSEND', dict(slot=10000 + 2000 * x + q, a=400 + k))]
        lots.append(dict(tipo='uscita', da=1, a='host', voci=[dict(casella=10000 + 2000 * x + q, uscita=[f'w{x}', q]) for q in range(N)]))
        outs[f'w{x}'] = dict(w=16 * N, parole=[[1, q % nc, 400 + WIDE * (q // nc) + x] for q in range(N)])
    doc, code = real_cores.prove4.a_mano(dict(NX=c['NX'], NY=c['NY'], L=c['L']), code, lots, F=2, Q=4, vcpl=V, registri=regs, cassetta=boxes, ingr=dict(i=dict(w=16 * IN)), uscite=outs)
    for x in doc['core']:
        x['init'] = init[x['fpga'], x['core']]
    return doc, code


def many_lots(c, F=8, PER=8, V=700):
    """8 FPGAs that run on, and 57 lots in each direction of each one (the circuit takes 64): 8 for each of the others and one of the host. The random programs of 8 FPGAs
    have at most 18. Each lot is one register: the sum of what it was and of the value that came in the lot of the same number from the same FPGA."""
    nc, regs, lots, boxes, init = c['NX'] * c['NY'], {}, [], {}, {}
    code = {(f, core): [] for f in range(F) for core in range(nc)}
    first = lambda f, q: 100 * f + 7 * q + 1                                   # noqa: E731
    others = {f: [(g, i) for i in range(PER) for g in range(F) if g != f] for f in range(F)}
    for f in range(F):
        for q, (g, i) in enumerate(others[f]):
            core, k = q % nc, q // nc
            there = others[g].index((f, i))                                    # the same lot, seen from the other one
            half = 60 if i < PER // 2 else 380                                 # half of them are read early and sent late, the others the other way round
            code[f, core] += [(half + 2 * k, 'XRCV', dict(rd=100 + k, posto=k)), (half + 40 + 2 * k, 'ADD', dict(rd=20 + k, a=20 + k, b=100 + k)),
                              (half + 100 + 2 * k, 'XSEND', dict(slot=100 * f + q, a=20 + k))]
            boxes.setdefault((f, core), []).append([k, first(g, there)])
            init.setdefault((f, core), [[1, 7919]]).append([20 + k, first(f, q)])
            regs[f'r{f}_{q}'] = dict(w=16, padrone=[[f, core, 20 + k]], copie=[])
            lots.append(dict(tipo='stato', da=f, a=g, scadenza=half - 10, voci=[dict(casella=100 * f + q, stato=[f'r{f}_{q}', 0], posti=[[there % nc, there // nc]])]))
        code[f, 0] += [(61, 'XRCV', dict(rd=200, posto=200)), (101, 'ADD', dict(rd=201, a=201, b=200)), (620, 'ADD', dict(rd=202, a=201, b=20)), (640, 'XSEND', dict(slot=1000 + f, a=202))]
        init[f, 0].append([201, 0])
        regs[f'i{f}'] = dict(w=16, padrone=[[f, 0, 201]], copie=[])
        lots.append(dict(tipo='ingresso', da='host', a=f, scadenza=50, voci=[dict(ingresso=[f'i{f}_in', 0], posti=[[0, 200]])]))
        lots.append(dict(tipo='uscita', da=f, a='host', voci=[dict(casella=1000 + f, uscita=[f'o{f}', 0])]))
    doc, code = real_cores.prove4.a_mano(dict(NX=c['NX'], NY=c['NY'], L=c['L']), code, lots, F=F, Q=2, vcpl=V, registri=regs, cassetta=boxes, ingr={f'i{f}_in': dict(w=16) for f in range(F)},
                              uscite={f'o{f}': dict(w=16, parole=[[f, 0, 202]]) for f in range(F)})
    for x in doc['core']:
        x['init'] = init[x['fpga'], x['core']]
    return doc, code


def stop(c, V=200, AT=300, LINES=33):
    """2 FPGAs. 0 counts; its stop word, as late as allowed, is 1 in Vcycle AT - 1: the run ends by its stop lot after many Vcycles, more than a counter of 8 bits. The stop lot goes also to 0 itself, while
    the lines of a long input lot come in: core k % 4 adds up one word of line k. 1 gets an input lot that no core reads (ISA §8: it is not a mistake) and, after it in the table, the state lot, that
    it adds up for the host."""
    L, nc = c['L'], c['NX'] * c['NY']
    code, init, regs = {(0, k): [] for k in range(nc)}, {(0, k): [[1, 1]] for k in range(nc)}, dict(n=dict(w=16, padrone=[[0, 0, 10]], copie=[]), s=dict(w=16, padrone=[[1, 0, 13]], copie=[]))
    code[0, 0] = [(0, 'ADD', dict(rd=11, a=10, b=1)), (L, 'XSEND', dict(slot=0, a=11)), (V - 2 * L - 1, 'SEQ', dict(rd=12, a=11, b=13)), (V - L - 1, 'XSEND', dict(slot=1, a=12)), (V - L, 'OR', dict(rd=10, a=11, b=11))]
    init[0, 0] += [[10, 0], [13, AT]]
    words = [dict(ingresso=['i', q], posti=[]) for q in range(32 * LINES)]
    for line in range(LINES):
        core, k = line % nc, line // nc
        words[32 * line + 5]['posti'] = [[core, k]]
        code[0, core] += [(60 + 4 * k, 'XRCV', dict(rd=30 + k, posto=k)), (61 + 4 * k + 2 * L, 'ADD', dict(rd=50 + k, a=50 + k, b=30 + k))]
        init[0, core].append([50 + k, 0])
        regs[f'i{line}'] = dict(w=16, padrone=[[0, core, 50 + k]], copie=[])
    code[1, 0] = [(60, 'XRCV', dict(rd=20, posto=0)), (60 + L, 'ADD', dict(rd=13, a=13, b=20)), (60 + 2 * L, 'ADD', dict(rd=14, a=13, b=1)), (60 + 3 * L, 'XSEND', dict(slot=2, a=14))]
    init[1, 0] = [[1, 1], [13, 3]]
    lots = [dict(tipo='ingresso', da='host', a=0, scadenza=50, voci=words), dict(tipo='ingresso', da='host', a=1, scadenza=50, voci=[dict(ingresso=['z', q], posti=[]) for q in range(3)]),
            dict(tipo='stato', da=0, a=1, scadenza=50, voci=[dict(casella=0, stato=['n', 0], posti=[[0, 0]])]),
            *(dict(tipo='fermata', da=0, a=a, voci=[dict(casella=1)]) for a in (0, 1, 'host')), dict(tipo='uscita', da=1, a='host', voci=[dict(casella=2, uscita=['o', 0])])]
    doc, code = real_cores.prove4.a_mano(dict(NX=c['NX'], NY=c['NY'], L=L), code, lots, F=2, Q=2, vcpl=V, ingr=dict(z=dict(w=48), i=dict(w=16 * 32 * LINES)), uscite=dict(o=dict(w=16, parole=[[1, 0, 14]])),
                                         registri=regs, cassetta={(1, 0): [[0, 0]]})
    for x in doc['core']:
        x['init'] = init.get((x['fpga'], x['core']), [])
    return doc, code


def pauses(c, V=400, N=24, STEP=5):
    """2 FPGAs, 2 x 3 cores: FPGA 0 waits for 24 input lots, one deadline every 5 cycles, and pauses when one is not there. Across each deadline two messages between cores use the same link, one cycle
    apart: a pause that begins or ends one cycle wrong makes them meet."""
    L, d = c['L'], [40 + STEP * i for i in range(N)]
    code = {(0, 0): [(t - 1, 'SEND', dict(core=5, rd=1800 + 2 * i, a=1)) for i, t in enumerate(d)], (0, 3): [(t, 'SEND', dict(core=5, rd=1801 + 2 * i, a=1)) for i, t in enumerate(d)]}
    code[0, 1] = [(d[-1] + 1 + i, 'XRCV', dict(rd=100 + i, posto=i)) for i in range(N)] + [(300, 'ADD', dict(rd=10, a=10, b=100)), (300 + L, 'XSEND', dict(slot=0, a=10))]
    code[1, 0] = [(60, 'XRCV', dict(rd=20, posto=0)), (60 + L, 'ADD', dict(rd=13, a=13, b=20))]
    lots = [dict(tipo='ingresso', da='host', a=0, scadenza=t, voci=[dict(ingresso=['i', i], posti=[[1, i]])]) for i, t in enumerate(d)]
    lots.append(dict(tipo='stato', da=0, a=1, scadenza=50, voci=[dict(casella=0, stato=['n', 0], posti=[[0, 0]])]))
    doc, code = real_cores.prove4.a_mano(dict(NX=c['NX'], NY=c['NY'], L=L), code, lots, F=2, Q=2, vcpl=V, ingr=dict(i=dict(w=16 * N)),
                                         registri=dict(n=dict(w=16, padrone=[[0, 1, 10]], copie=[]), s=dict(w=16, padrone=[[1, 0, 13]], copie=[])), cassetta={(1, 0): [[0, 0]]})
    first = {(0, 0): [[1, 111]], (0, 3): [[1, 222]], (0, 1): [[10, 0]], (1, 0): [[13, 3]]}
    for x in doc['core']:
        x['init'] = first.get((x['fpga'], x['core']), [])
    return doc, code


def host_lots(c, F=8, PER=64, V=700):
    """8 FPGAs, each one gives 64 output lots of one word to the host (the most of the circuit); one input lot each. 520 lots in the table: the numbers from 512 on have bit 9."""
    nc, lots, init, code = c['NX'] * c['NY'], [], {}, {}
    for f in range(F):
        lots.append(dict(tipo='ingresso', da='host', a=f, scadenza=50, voci=[dict(ingresso=[f'i{f}_in', 0], posti=[[0, 200]])]))
    outs, regs = {}, {}
    for f in range(F):
        for n in range(nc):
            code[f, n], init[f, n] = [], [[1, 7919]]
        code[f, 0] += [(61, 'XRCV', dict(rd=200, posto=200)), (101, 'ADD', dict(rd=201, a=201, b=200))]
        init[f, 0].append([201, 0])
        regs[f'i{f}'] = dict(w=16, padrone=[[f, 0, 201]], copie=[])
        for q in range(PER):
            core, k = q % nc, q // nc
            code[f, core] += [(150 + 2 * k, 'ADD', dict(rd=20 + k, a=20 + k, b=1)), (250 + 2 * k, 'ADD', dict(rd=400 + k, a=20 + k, b=1)), (350 + 2 * k, 'XSEND', dict(slot=100 * f + q, a=400 + k))]
            init[f, core].append([20 + k, 100 * f + 7 * q + 1])
            regs[f'r{f}_{q}'] = dict(w=16, padrone=[[f, core, 20 + k]], copie=[])
            lots.append(dict(tipo='uscita', da=f, a='host', voci=[dict(casella=100 * f + q, uscita=[f'o{f}_{q}', 0])]))
            outs[f'o{f}_{q}'] = dict(w=16, parole=[[f, core, 400 + k]])
    doc, code = real_cores.prove4.a_mano(dict(NX=c['NX'], NY=c['NY'], L=c['L']), code, lots, F=F, Q=2, vcpl=V, registri=regs, cassetta={}, ingr={f'i{f}_in': dict(w=16) for f in range(F)}, uscite=outs)
    for x in doc['core']:
        x['init'] = init[x['fpga'], x['core']]
    return doc, code


def long_code(c, WORDS=3000, V=5000):
    """2 FPGAs. Core 0 of FPGA 0 has a program of about 3,000 words (the circuit takes 4,096); at its end it counts. The count goes to the host and to FPGA 1, which gives it back to the host.
    FPGA 1 also waits, at cycle 4,104, for an input lot that it adds up and gives back: the deadline before is at 50, so a cycle of 10, 11 or 12 bits (4,104 becomes 8) goes by without waiting."""
    code = {(0, 0): [(i, 'ADD', dict(rd=100 + i % 1600, a=1, b=1)) for i in range(WORDS)], (1, 0): [(60, 'XRCV', dict(rd=20, posto=0)), (80, 'ADD', dict(rd=13, a=13, b=20)), (100, 'ADD', dict(rd=14, a=13, b=1)), (120, 'XSEND', dict(slot=2, a=14)),
            (4120, 'XRCV', dict(rd=21, posto=1)), (4140, 'ADD', dict(rd=15, a=15, b=21)), (4160, 'ADD', dict(rd=16, a=15, b=1)), (4180, 'XSEND', dict(slot=3, a=16))]}
    code[0, 0] += [(WORDS + 20, 'ADD', dict(rd=39, a=39, b=1)), (WORDS + 40, 'ADD', dict(rd=50, a=39, b=1)), (WORDS + 80, 'XSEND', dict(slot=0, a=39)), (WORDS + 90, 'XSEND', dict(slot=1, a=50))]
    regs = dict(r19=dict(w=16, padrone=[[0, 0, 39]], copie=[]), s=dict(w=16, padrone=[[1, 0, 13]], copie=[]), q=dict(w=16, padrone=[[1, 0, 15]], copie=[]))
    lots = [dict(tipo='ingresso', da='host', a=1, scadenza=4104, voci=[dict(ingresso=['i', 0], posti=[[0, 1]])]), dict(tipo='uscita', da=1, a='host', voci=[dict(casella=3, uscita=['z', 0])]),
            dict(tipo='stato', da=0, a=1, scadenza=50, voci=[dict(casella=0, stato=['r19', 0], posti=[[0, 0]])]), dict(tipo='uscita', da=0, a='host', voci=[dict(casella=1, uscita=['p', 0])]), dict(tipo='uscita', da=1, a='host', voci=[dict(casella=2, uscita=['o', 0])])]
    doc, code = real_cores.prove4.a_mano(dict(NX=c['NX'], NY=c['NY'], L=c['L']), code, lots, F=2, Q=2, vcpl=V, registri=regs, cassetta={(1, 0): [[0, 0]]}, ingr=dict(i=dict(w=16)), uscite=dict(p=dict(w=16, parole=[[0, 0, 50]]), o=dict(w=16, parole=[[1, 0, 14]]), z=dict(w=16, parole=[[1, 0, 16]])))
    first = {(0, 0): [[1, 1], [39, 0]], (1, 0): [[1, 1], [13, 0], [15, 0]]}
    for x in doc['core']:
        x['init'] = first.get((x['fpga'], x['core']), [])
    return doc, code


class _Program(Exception):
    pass


def limit(name, *what):
    """A program with which core-v4 tries its own limits (prove4.py, limite_*), as it is but for a second FPGA, if it has one only, with nothing to do: one real FPGA alone is not an exchange. All its lots
    are then from and to the host; if it has none, one of 3 values that no core reads."""
    def program(c):
        p = real_cores.prove4
        kept = p.a_mano, p.macchina

        def by_hand(conf, code, lots, *a, F=1, ingr=None, **k):
            if not lots:
                lots, ingr = [dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=[dict(ingresso=['z', q], posti=[]) for q in range(3)])], dict(z=dict(w=48))
            return kept[0](conf, code, lots, *a, F=max(F, 2), ingr=ingr, **k)

        def caught(doc, code, conf, *_a, **_k):
            raise _Program(doc, code, conf)
        p.a_mano, p.macchina = by_hand, caught
        try:
            getattr(p, 'limite_' + name)(*what)
        except _Program as x:
            doc, code, conf = x.args
        finally:
            p.a_mano, p.macchina = kept
        assert (c['NX'], c['NY'], c['L']) == (conf['NX'], conf['NY'], conf['L']), conf
        return doc, code
    return program


SMALL, SIX, TWELVE = real_cores.CONF[0], dict(NX=3, NY=2, L=4, DP=2, DT=2), dict(NX=4, NY=3, L=14, DP=2, DT=2)
# {name: (program, Vcycles, circuit)}
OURS = {'early': (early, 300, SMALL), 'code': (long_code, 6, SMALL), 'host': (host_lots, 10, SMALL), 'long': (long_lots, 12, SIX), 'many': (many_lots, 20, SMALL), 'pauses': (pauses, 30, dict(NX=2, NY=3, L=4, DP=2, DT=2)), 'stop': (stop, 320, SMALL),
        'l-lines': (limit('righe'), 5, TWELVE), 'l-tables': (limit('tabelle'), 5, TWELVE), 'l-lots': (limit('lotti', 0), 16, SMALL), 'l-outputs': (limit('uscite'), 16, SMALL),
        'l-first': (limit('primi'), 8, SMALL), 'l-queue': (limit('fila'), 8, SMALL), 'l-agenda': (limit('agenda'), 6, SMALL), 'l-long': (limit('lungo'), 4, SMALL),
        'l-code': (limit('programma'), 4, SMALL), 'l-index': (limit('indice'), 8, SMALL), 'l-period': (limit('periodo'), 3, SMALL)}
