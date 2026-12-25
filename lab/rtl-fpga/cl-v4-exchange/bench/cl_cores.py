"""Programs on 1 to 4 whole CLs, reached only from the ports of the F2 shell and compared with the C++ model of the v4 core.

`scambio-pcim/bench/real_cores.py` and `exchange-shell/tests/cores.py` are used from outside: the programs, the random runs and the comparison are
theirs. Only the library changes (cl_top.sv, cl_patches.py). XCL_RTL: a folder whose files take the place of the real ones, for the faults."""
import ctypes
import fcntl
import os
import random
import shutil
import sys

import cl_patches
from cl_patches import patches

ROOT = os.path.normpath(os.path.join(cl_patches.HERE, '..'))
sys.path.insert(0, ROOT)
import make_rtl  # noqa: E402

BUILD = os.environ.get('XCL_BUILD', '/tmp/cl-v4-exchange')
RTL = os.environ.get('XCL_RTL')
PLACES = int(os.environ.get('XCL_PLACES', 0))                          # places in the queue of the XSENDs, in the place of the 512 of the loader
AWS = os.environ.get('AWS_FPGA_CL', '/home/claude/ext/aws-fpga-f3')
os.environ['FNXS_BUILD'] = BUILD                                     # before anybody imports real_cores.py
os.environ.setdefault('FNX4_CARTELLA', os.path.join(BUILD, 'model'))
import cores  # noqa: E402

real_cores = cores.real_cores
r4, prove4, C4 = real_cores.rtl4, real_cores.prove4, real_cores.C4
F3 = os.path.join(patches.LAB, 'fase3')
MODELS = os.path.join(patches.LAB, 'cl-v4-clock', 'bench', 'xilinx_models.sv')          # the generator of the clock of the cores: named by the top, and with CROSSING(0) not there
INCLUDES = [*filter(None, [RTL]), os.path.join(patches.LAB, 'core-v4-shell', 'rtl'), os.path.join(AWS, 'hdk/common/shell_stable/design/interfaces'), os.path.join(AWS, 'hdk/cl/examples/CL_TEMPLATE/design'),
            os.path.join(F3, 'f2'), os.path.join(patches.EXCHANGE, 'rtl')]
STUB = os.path.join(AWS, 'hdk/common/shell_stable/design/sh_ddr/sh_ddr.stub.sv')
real_cores.FUNCTIONS.update(v_fill=(ctypes.c_int, [ctypes.c_void_p, ctypes.c_int64, ctypes.c_int]), v_rule7=(ctypes.c_int, [ctypes.c_void_p, ctypes.c_int, ctypes.c_int64]))
if PLACES:
    limits_of = prove4.limiti
    prove4.limiti = lambda conf: dict(dict(XF=PLACES), **limits_of(conf))
DEFAULTS = False                                                    # True: the top with its own sizes, no -G at all
MORE = {}                                                           # sizes that `lim` does not have
_LIB = {}
NOT_BUILT = []                                                        # a circuit that does not build is never a fault that was seen


def library(conf, W, lim):
    try:
        return build(conf, W, lim)
    except Exception as e:
        NOT_BUILT.append(str(e))
        raise RuntimeError(f'does not build: {e}') from None


def build(conf, W, lim):
    """`lim` in the names of carica4.LIMITI, as real_cores.Machine passes it"""
    par = {} if DEFAULTS else dict({k: conf[k] for k in ('NX', 'NY', 'L', 'DP')}, W=W, **{r4.PARAMETRI[k]: v for k, v in lim.items() if k in r4.PARAMETRI}, **MORE)
    copy = os.path.join(BUILD, 'source')
    os.makedirs(BUILD, exist_ok=True)
    with open(copy + '.lock', 'w') as f:
        fcntl.flock(f, fcntl.LOCK_EX)
        cl_patches.bench(copy)
    sv = [*make_rtl.cl_files(RTL), MODELS, os.path.join(cl_patches.HERE, 'cl_top.sv')]
    host_c = [os.path.join(cores.HOST, 'exchange_platform.c'), os.path.join(F3, 'host', 'fnx_host.c')]
    others = [*(make_rtl.file(n, RTL) for n in make_rtl.HEADERS), os.path.join(patches.EXCHANGE, 'rtl', 'fnxs_crc.svh'), *(os.path.join(copy, *n) for n in (('bench', 'real_cores.cpp'), ('bench', 'memory.h'), ('host', 'fnxs_host.h'))),
              *(os.path.join(patches.HERE, n) for n in ('cores_sdk.h', 'cores_redirect.h')), os.path.join(cores.HOST, 'exchange_platform.h'), *host_c,
              *(os.path.join(F3, *n) for n in (('banco', 'piattaforma_cl.cpp'), ('banco', 'piattaforma_cl.h'), ('host', 'fnx_host.h'), ('host', 'fnx_cl_mappa.h'), ('host', 'piattaforma.h')))]
    key = 'cl-' + real_cores.motore4.sha(*sv, *others) + '-' + ('-'.join(f'{k}{v}' for k, v in par.items()) or 'defaults')
    if key in _LIB:
        return _LIB[key]
    folder = os.path.join(BUILD, key)
    os.makedirs(folder, exist_ok=True)
    lib = os.path.join(folder, 'libcl.so')
    with open(os.path.join(folder, 'lock'), 'w') as f:
        fcntl.flock(f, fcntl.LOCK_EX)
        if not os.path.exists(lib):
            obj, inc = os.path.join(folder, 'obj'), os.path.join(r4._esegui(['verilator', '--getenv', 'VERILATOR_ROOT']), 'include')
            r4._esegui(['verilator', '--cc', '--build', '-j', '2', '--Mdir', obj, '--top-module', 'cl_top', '--prefix', 'Vfnx_cl', '-Wno-fatal', '--x-assign', 'unique',
                        '--x-initial', 'unique', *(['-DDEFAULTS'] if DEFAULTS else [f'-G{k}={v}' if k != 'SENZA_MEM' else f"-G{k}=2048'h{v:x}" for k, v in par.items()]),
                        *('-I' + x for x in INCLUDES), '-CFLAGS', '-fPIC -O2', STUB, *sv])
            c_inc = ['-I', cores.HOST, '-I', cores.SDK, '-I', os.path.join(F3, 'host'), '-I', os.path.join(F3, 'banco')]
            r4._esegui(['gcc', '-std=c11', '-O2', '-msse4.2', '-fPIC', '-include', os.path.join(patches.HERE, 'cores_redirect.h'), *c_inc, '-c', host_c[0], '-o', os.path.join(obj, 'platform.o')])
            r4._esegui(['gcc', '-std=c11', '-O2', '-fPIC', *c_inc, '-c', host_c[1], '-o', os.path.join(obj, 'fnx_host.o')])
            r4._esegui(['g++', '-std=c++17', '-O2', '-msse4.2', '-shared', '-fPIC', '-I', obj, '-I', inc, '-I', os.path.join(inc, 'vltstd'), '-I', patches.HERE, *c_inc,
                        os.path.join(copy, 'bench', 'real_cores.cpp'), os.path.join(F3, 'banco', 'piattaforma_cl.cpp'), os.path.join(obj, 'platform.o'), os.path.join(obj, 'fnx_host.o'),
                        os.path.join(obj, 'Vfnx_cl__ALL.a'), os.path.join(obj, 'libverilated.a'), '-Wl,-Bsymbolic', '-pthread', '-latomic', '-o', lib + '.tmp'])
            os.replace(lib + '.tmp', lib)
            shutil.rmtree(obj, ignore_errors=True)
    _LIB[key] = real_cores.motore4.tipi(ctypes.CDLL(lib), real_cores.FUNCTIONS)
    return _LIB[key]


real_cores.library = library


# ------------------------------------------------------------------ test 4: the exchange full, then rule 7
# Lines of the lots for the host. The queue of a machine has 1,024 lines, for Q copies of each lot. The smallest ring has 512, headers included, the buffer
# of the exchange holds 508. Alone, Q = 4: 255 lines a Vcycle; the ring takes three lots, the buffer 508 lines, the other 129 stay in the machine, and
# only its reset can clear them. Linked, Q = 3: a machine goes on only if the counter of the one before arrives, and the counters wait behind the lots that
# found no room. The ring takes one Vcycle and the first lot of the next; the third still gets its counter, and there are 639 lines for the buffer: the
# last 131, with one whole lot, stay in the machine
LINES, LINKED_LINES = (128, 127), (40, 128, 128, 43)
STATE = 15000                                                        # slot of the counter that goes to the next FPGA


def full_program(conf, F, linked):
    """Every FPGA sends the host long lots, whose words change with the input and with the Vcycle; `linked`: and before them a counter to the next FPGA."""
    L, nc = conf['L'], conf['NX'] * conf['NY']
    lines = LINKED_LINES if linked else LINES
    per = 32 * sum(lines) // nc                                      # XSENDs of a core: the same 100 registers over and over
    assert per * nc == 32 * sum(lines)
    lanes = min(nc, conf.get('CN', 8))
    gap = -(-nc // lanes)                                            # cycles between two XSENDs of a core: the collection takes `lanes` words per cycle
    start, cut = 2 * L + 2, [sum(lines[:i]) for i in range(len(lines) + 1)]
    istr, lots, outputs = {}, [], {}
    for f in range(F):
        for c in range(nc):
            x = [(0, 'XRCV', dict(rd=1, posto=0)), (L, 'ADD', dict(rd=10, a=10, b=1)), *((start + q, 'ADD', dict(rd=100 + q, a=10, b=400 + q)) for q in range(100)),
                 *((start + 102 + L + gap * q, 'XSEND', dict(slot=per * c + q, a=100 + q % 100)) for q in range(per))]
            if c == 0 and linked:
                x += [(1, 'XRCV', dict(rd=2, posto=1)), (L + 1, 'ADD', dict(rd=11, a=11, b=2)), (2 * L + 1, 'XSEND', dict(slot=STATE, a=11))]
            istr[f, c] = x
        box = [dict(casella=per * c + q, uscita=[f'o{f}_{c}', q]) for q in range(per) for c in range(nc)]
        if linked:
            lots.append(dict(tipo='stato', da=f, a=(f + 1) % F, scadenza=0, voci=[dict(casella=STATE, stato=[f's{f}', 0], posti=[[0, 1]])]))
        lots += [*(dict(tipo='uscita', da=f, a='host', voci=box[32 * a:32 * b]) for a, b in zip(cut, cut[1:])),
                 dict(tipo='ingresso', da='host', a=f, scadenza=0, voci=[dict(ingresso=[f'i{f}', 0], posti=[[c, 0] for c in range(nc)])])]
        outputs.update({f'o{f}_{c}': dict(w=16 * per, parole=[[f, c, 100 + q % 100] for q in range(per)]) for c in range(nc)})
    doc, istr = prove4.a_mano(conf, istr, lots, Q=3 if linked else 4, F=F, vcpl=start + gap * per + 6 * L + 900, uscite=outputs, ingr={f'i{f}': dict(w=16) for f in range(F)},
                              cassetta={(f, 0): [[1, 1000 + (f - 1) % F]] for f in range(F)} if linked else None,
                              registri={**{f'r{f}_{c}': dict(w=16, padrone=[[f, c, 10]], copie=[]) for f in range(F) for c in range(nc)},
                                        **({f's{f}': dict(w=16, padrone=[[f, 0, 11]], copie=[]) for f in range(F)} if linked else {})})
    for k in doc['core']:
        k['init'] = [[10, 77 * k['fpga'] + k['core']], [11, 1000 + k['fpga']]] + [[400 + q, 513 * q + 64 * k['fpga'] + k['core']] for q in range(100)]
    return doc, istr


def full_machine(seed):
    """(machine, its inputs, stopped). Stopped: the machines have ended their run, with old lines still in their queues; otherwise they are still running"""
    r = random.Random(f'full {seed}')
    conf, F = real_cores.CONF[seed % 2], (2, 3, 1, 4)[seed // 2 % 4]
    stopped = seed // 8 % 2 == 1
    if F > 1 and not stopped and conf.get('CN', 8) < 4:
        conf = dict(conf, CN=4)                                      # long lots: with fewer lanes the collection needs more steps than it has
    # a lot for the host with no room holds up those for the other FPGAs behind it: linked machines wait for each other and never stop
    doc, istr = full_program(conf, F, F > 1 and not stopped)
    car = C4.Caricatore(doc, istr, prove4.limiti(conf))
    prove4.valida(car, seed)
    m = real_cores.Machine(car, seed, conf, real_cores.random_times(r), 9, r.choice([5, 100, 800]), r.choice([0, 500]))
    inputs = lambda: {f'i{f}': r.getrandbits(16) for f in range(F)}
    m.corsa(r.choice([1, 2]), lambda k: {f'i{f}': 9 * k + f for f in range(F)})
    m.svuota()
    return m, inputs, stopped


def full(seed, no_rst=False):
    """The rings of the host fill up in every FPGA; then rule 7. With the reset nothing old may arrive, and the next run, same number and other inputs, is the one of the model."""
    m, inputs, stopped = full_machine(seed)
    m.scrivi_ingressi_fermi(inputs())
    m._bene(m.v.v_prepare(m.b, m.p.Q if stopped else 1000, 0, 0, None, 0, 0, (m.corsa_n + 1) & 0xFFFF, 0, 0))
    m._bene(m.v.v_fill(m.b, 200000, stopped))
    m._bene(m.v.v_rule7(m.b, no_rst, 60000))
    m.ricarica()
    m.scrivi_ingressi_fermi(inputs())
    m.corsa(3)
    m.confronta_n1()
    return dict(programmi=1, **m.conti)


def held(seed):
    """The same, but then the host reads again: every line that had to wait must arrive, and be the one of the model."""
    m, inputs, stopped = full_machine(seed)
    m.scrivi_ingressi_fermi(inputs())

    def run(N, ingressi, maschera, reattivo):
        m._prepare(N, ingressi, maschera, reattivo, m.j - m.fatti)
        m._bene(m.v.v_fill(m.b, 200000, stopped))
        m._bene(m.v.v_run(m.b, m.j & 0xFFFFFFFF, 1000000))
    m._dopo = run
    m.corsa(m.p.Q if stopped else m.p.Q + 3)
    m.confronta_n1()
    return dict(programmi=1, **m.conti)


# ------------------------------------------------------------------ what core-v4-shell/prove_cl4.py does with the test ring, with the exchange
sys.path.insert(0, os.path.join(patches.LAB, 'core-v4-shell', 'banco'))
import specchio  # noqa: E402

SIZES = [dict(NX=2, NY=2, L=4, DP=3, DT=2), dict(NX=3, NY=2, L=14, DP=3, DT=2)]        # as over there; DP and DT are those of the CL
LARGE = dict(NX=8, NY=8, L=14, DP=3, DT=2)
TODAY = dict(L=14, NX=8, NY=8, W=16384, CP=256, CN=8, NLOT=64, NAG=256, XF=512, NRIGHE=1024, NRAC=4096, NCON=4096, P=4096, DT=2, DP=3)
WITHOUT = 0b0110                                                     # cores without local memory


def program(kind, seed, conf, rounds=4, W=None, runs=None, **par):
    """`a_specchio`: two FPGAs that send each other the same things; `con_fermata`: one alone, whose stop lot goes to itself and to the host"""
    r = random.Random(f'{kind} {seed}')
    if W:
        par['W'] = W
    doc, istr, _c = getattr(specchio, kind)(f'{kind} {seed}', densita=r.choice([1, .9, .5]), senza_mem=conf.get('SENZA_MEM', 0), NX=conf['NX'], NY=conf['NY'], L=conf['L'], **par)
    m = real_cores.machine(doc, istr, conf, seed if runs is None else runs)          # `runs`: another transport and other runs for the same program
    prove4.corse(m, r, seed if runs is None else runs, rounds)
    return m


def counts(m):
    return dict(programmi=1, **m.conti)


def commands(seed):
    """What the host must not do while the machines run, and the reset of the cores in the middle of a run: after it everything is clean, and a load puts everything right."""
    conf = SIZES[seed % 2]
    m = program('a_specchio', 1000 + seed, conf, 1)
    reg = lambda n: C4.a_macchina(C4.Z_REG, n)
    # 8 registers in a row that no instruction names, high ones: whatever is in them can only come from the host
    named = {x for w in m.car.istr.values() for i in w for x in prove4.ISA.decodifica(prove4.TAB, i)[1].values() if isinstance(x, int)}
    r0 = next(r for r in range(2040, 0, -1) if not named & set(range(r, r + 8)))
    mine = C4.a_core(0, C4.SP_REG, r0)
    m.svuota()
    before = [m.leggi_host(0, mine + i) for i in range(8)]
    m.scrivi_ingressi_fermi({n: 0x5A5A & (1 << x['w']) - 1 for n, x in m.p.ingressi.items()})
    for k, (what, do) in enumerate({'a machine register': lambda: m.scrivi_host(0, [(reg(C4.M_VCPL), 7)]), 'a core register': lambda: m.scrivi_host(0, [(mine, before[0] ^ 0x155)]),
                                    'a read of a core': lambda: m.leggi_host(0, mine), 'a DMA write': lambda: m.scrivi_host(0, [(mine + i, before[i] ^ 0x2AA) for i in range(8)]),
                                    'the stop mask': lambda: m.scrivi_host(0, [(reg(C4.M_MASCHERA), 3)])}.items()):
        m._bene(m.v.v_prepare(m.b, 1000000, 0, 0, None, 0, 0, 100 + k, 0, 0))
        m.passa(3000)
        assert m.leggi_host(0, reg(C4.M_STATO)) == 2 and m.leggi_host(0, reg(C4.M_ERRORI)) == 0, f'{what}: the run did not start clean'
        do()
        assert m.leggi_host(0, reg(C4.M_ERRORI)) == 1, f'{what} while running: errors {m.leggi_host(0, reg(C4.M_ERRORI))}, not bit 0 alone'
        m._bene(m.v.v_crash(m.b, k % 2, 0))                          # rule 7 with register 0x30, or the AFI loaded again
        for f in range(2):
            now = [m.leggi_host(f, reg(n)) for n in (C4.M_STATO, C4.M_ERRORI, C4.M_J, C4.M_VCPL, C4.M_MASCHERA)]
            assert now == [0] * 5, f'{what}: after the reset FPGA {f} is not clean: {now}'
        assert [m.leggi_host(0, mine + i) for i in range(8)] == before, f'{what}: it went through'
        m.ricarica()
        m.scrivi_ingressi_fermi({n: 0x5A5A & (1 << x['w']) - 1 for n, x in m.p.ingressi.items()})
    prove4.corse(m, random.Random(seed), seed, 3)
    return counts(m)


def large(seed):
    """The top with its own sizes, which nothing here passes: they must be those of today, and programs made for them must be right."""
    global DEFAULTS
    DEFAULTS = True
    try:
        m = program(('a_specchio', 'con_fermata')[seed % 2], seed + 1, LARGE, 2, W=TODAY['W'])
        for f in range(m.p.F):
            sizes = m.car.controlla_misure(lambda a, f=f: m.leggi_host(f, a))
            assert sizes == TODAY, f'sizes of the top as it is: {sizes}, today {TODAY}'
            assert all(m.leggi_host(f, C4.a_core(c, C4.SP_CTL, C4.CTL_MEM)) == TODAY['W'] for c in range(64)), 'a core of the top as it is has no memory'
        return counts(m)
    finally:
        DEFAULTS = False


# 32,768 words, two URAMs, and only in the cores that compilatore-v4/memory_mask.py chooses for a torus 4 x 2 with one memory every 4 cores: 0 and 6
MASKED = dict(NX=4, NY=2, L=14, DP=3, DT=2, SENZA_MEM=0xFF & ~0x41)
WIDE = (0, 1, 2, 3, 8, 4)                                            # programs that use a memory; all but the last one also above 16,384


def wide(k):
    """a machine with the memories that a synthesis will ask for; and a program that uses the memory of another core is refused, before it runs"""
    seed = WIDE[k]
    m = program(('a_specchio', 'con_fermata')[seed % 2], seed, MASKED, 3, W=32768)
    bases = {(x['core'], x['base']) for x in m.p.memorie.values()}
    assert {c for c, _b in bases} <= {0, 6} and (max(b for _c, b in bases) >= 16384) == (seed != 4), f'the program does not use the memories that this test is for: {bases}'
    has = [m.leggi_host(0, C4.a_core(c, C4.SP_CTL, C4.CTL_MEM)) for c in range(8)]
    assert has == [32768 if c in (0, 6) else 0 for c in range(8)], f'words of memory of each core: {has}'
    doc, istr, _c = specchio.a_specchio(f'refused {k}', densita=1, senza_mem=0xFF & ~(1 << 1 + k % 5), NX=4, NY=2, L=14, W=32768)
    while not doc['memorie']:                                        # not every program has one
        k += 5
        doc, istr, _c = specchio.a_specchio(f'refused {k}', densita=1, senza_mem=0xFF & ~(1 << 1 + k % 5), NX=4, NY=2, L=14, W=32768)
    try:
        C4.Caricatore(doc, istr, prove4.limiti(MASKED))
    except C4.NonAdatto as e:
        assert 'senza memoria' in str(e), e
    else:
        raise AssertionError('a program that uses the memory of a core without it is not refused')
    return counts(m)


def sizes(seed):
    """Every size different from the one of today: each must get to the machine. Two sizes that are the same with a seed are not with the other."""
    global MORE
    want = dict(NX=2, NY=1, L=5, CP=128, CN=1, NLOT=32, NAG=(128, 512)[seed], XF=(1024, 256)[seed], NRIGHE=512, NRAC=(2048, 1024)[seed], NCON=(1024, 2048)[seed], DT=3)
    MORE = dict(P=2048)
    try:
        m = program('a_specchio', 7 + seed, dict(want, DP=6, SENZA_MEM=0b10), 2, CP=128)
        for f in range(2):
            got = m.car.controlla_misure(lambda a, f=f: m.leggi_host(f, a))
            assert got == dict(want, P=2048, DP=6, W=64), f'sizes {got}'
            assert [m.leggi_host(f, C4.a_core(c, C4.SP_CTL, C4.CTL_MEM)) != 0 for c in (0, 1)] == [True, False], 'the wrong core has no memory'
        return counts(m)
    finally:
        MORE = {}


REST = {'sizes': sizes, 'mirror': lambda s: counts(program('a_specchio', s // 2, SIZES[s % 2])), 'stop': lambda s: counts(program('con_fermata', s // 2, SIZES[s % 2])),
        'crowded': lambda s: counts(program('a_specchio', 0, SIZES[s % 2], 6, runs=s, registri=100, uscite=130, copie=0, vcpl=1500)),
        'no memory': lambda s: counts(program(('a_specchio', 'con_fermata')[s % 2], 99, dict(SIZES[0], SENZA_MEM=WITHOUT))),
        'commands': commands, 'large': large, 'wide-memory': wide, 'full': full, 'held': held, 'full no rst': None}
CASES = [('circuits', 60), ('dense', 100), ('crashes', 60), ('starts', 30), ('outputs', 20), ('inputs', 30), ('no rst', 8),                                  # cores.py: 271 programs and 29 that do not compile
         ('sizes', 2), ('mirror', 24), ('stop', 24), ('crowded', 12), ('no memory', 2), ('commands', 6), ('large', 2), ('wide-memory', len(WIDE)), ('full', 32), ('held', 32), ('full no rst', 16)]
# the programs of `circuits` that do not compile for these sizes: no other may be skipped
SKIPPED = {2, 4, 7, 12, 14, 16, 18, 19, 20, 21, 24, 26, 29, 37, 38, 40, 41, 43, 47, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58}



def one(job):
    """(group, seed) -> (group, seed, counts, error or None, note)"""
    group, seed = job
    NOT_BUILT.clear()
    try:
        real_cores.motore4.libreria()                                # the model, before the circuit
    except Exception as e:                                           # noqa: BLE001
        return group, seed, {}, f'does not build: the model: {e}', ''
    out = run_one(group, seed)
    return (group, seed, {}, 'does not build: ' + NOT_BUILT[0], '') if NOT_BUILT else out


def run_one(group, seed):
    if group == 'full no rst':                                       # the fault of rule 7: every case must fail, and because something old arrives
        try:
            full(seed, no_rst=True)
        except Exception as e:                                       # noqa: BLE001
            return group, seed, dict(programmi=1), None if 'OLD TRAFFIC' in str(e) else f'wrong failure: {type(e).__name__}: {e}', ''
        return group, seed, {}, 'the full exchange without the reset of the cores goes unseen', ''
    if group not in REST:
        g, s, c, e = cores.one((True, group, seed))
        if c.get('saltati') and (group != 'circuits' or seed not in SKIPPED):
            e = 'skipped, and it should not'
        return g, s, c, e, ''
    try:
        return group, seed, REST[group](seed), None, ''
    except Exception as e:                                           # noqa: BLE001
        return group, seed, {}, f'{type(e).__name__}: {e}', ''
