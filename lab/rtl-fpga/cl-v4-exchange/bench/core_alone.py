"""The core with program and data in the URAMs, alone: test 2 of docs/rtl-fpga/cl-v4-exchange/PIANO.md. `core-v4/prove4.py` is used from outside with
its bench, which compares every write, every output and the whole state with the C++ model. Six circuits:
  model   the core
  pair    the core with the one of before the URAMs inside (frozen/before), same inputs and same contents at the start: every register, every output
          and the word read are compared at every cycle, the contents of the memories one row per cycle, over and over. With 5 stages or more (`SPLIT`)
          the calculation and the memory come one stage later than in the old ones: of the chain only the stages after the choice are compared, the word read
          when the host asks for it, a value when it is one, and all of it once what was in the pipeline at the start, at random, has gone
  pair-e2 the same with the core of E2 inside (frozen/e2), the one before the queue of the XSENDs went to LUTs: the rows of 64 bits are compared whole
  pair-k1 the same with the core of K1 inside (frozen/k1), the one before its mailbox could go to LUTs
  pair-k1-256  the core with a queue of 256 places, and inside the one of K1 with its 512: what is in the two queues must be the same. The programs that
          the loader refuses because of the queue are written down, and each must need more than 256 places also for `most_in_queue`, which counts them apart
  random  a core whose memories give anything for the words read and written in the same cycle, as a URAM may do; the other quarters of the row are right
and a program made for that (`quarters`): LLD and LST in the same cycle on the same row, all the pairs of different quarters. In every circuit also `beyond`:
the words that the memory does not have, asked for by the host.
`places`, apart: a queue of 256 takes 256 values, and 257 stop with a message, in the loader and in the circuit.
The bench needs no address translation: 64-bit rows in the memory of a PC are the same bytes as 16-bit words, four at a time."""
import argparse
import collections
import multiprocessing
import os
import random
import re
import shutil
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..'))
LAB = os.path.normpath(os.path.join(ROOT, '..'))
BUILD = os.environ.get('XCL_BUILD', '/tmp/cl-v4-exchange')
os.environ.setdefault('FNX4_CARTELLA', os.path.join(BUILD, 'model'))
C4 = os.path.join(LAB, 'core-v4')
sys.path[:0] = [HERE, ROOT, C4, os.path.join(C4, 'modello'), os.path.join(C4, 'banco')]
import make_rtl  # noqa: E402
import prove4  # noqa: E402
import queue_by_cycle  # noqa: E402
import rtl4  # noqa: E402

RTL = os.environ.get('XCL_RTL')                                       # a folder whose files take the place of the real ones, for the faults
OLD = {'pair': os.path.join(ROOT, 'frozen', 'before', 'fnx4_core.sv'), 'pair-e2': os.path.join(ROOT, 'frozen', 'e2', 'fnx4_core.sv'),
       **dict.fromkeys(('pair-k1', 'pair-k1-256'), os.path.join(ROOT, 'frozen', 'k1', 'fnx4_core.sv'))}
CIRCUITS = ('model', 'pair', 'pair-e2', 'pair-k1', 'pair-k1-256', 'random')
SHORT, LONG = 256, 512                                               # places in the queue: the two that a synthesis may ask for
PROGRAMS = 2037                                                      # those of prove4.py today

REGISTERS = '''c_coda c_n c_testa cas_q coda finito im_primo im_q im_ultimo im_vq inj_dst inj_rd inj_v inj_val mem_q par pc plen q_cas q_ctl q_sp rd_doppi resto
s1_base s1_core s1_f s1_imm s1_k s1_k2 s1_lo s1_op s1_par s1_rd s1_v s1_w st_chi st_rd st_t st_val testa testa_v x_r x_testa x_w'''.split()
E2 = ['mem_riga', 'mem_quarto', 'mem_oltre']                           # the registers of E2 in the place of mem_q, inside g_mem
FILE = [f'u_rf.{x}' for x in ('s0', 's1', 's2', 's3', *(f'c{k}{i}.rd' for k in 'pn' for i in range(4)))]
VALID = {'t_wdp': 't_wep', 't_mwd': 't_mwe', 't_xval': 't_xwe', 'inj_val': 'inj_v'}      # with SPLIT a value is compared when it is one: the host may write the table of the functions under an instruction that is not there
STAGES = ('st_t', 'st_chi', 'st_rd', 'st_val')                          # the chain: with SPLIT it starts one stage later
WORDS = ['im_q', 'testa', 'coda']                                    # they hold a program word, with SPLIT of 72 bits: the 64 low ones are those of the old core, the others are 0 in a program of today
SMALL = ['cas', 'xf', 'u_alu.tab', *(f'u_rf.c{k}{i}.m' for k in 'pn' for i in range(4))]        # memories with the same shape in the two cores
OUTPUTS = '''h_rd inj_v inj_dst inj_rd inj_val x_testa t_wep t_wen t_mwe t_xwe t_wap t_wan t_wdp t_wdn t_mwa t_mwd t_xval e_vuota e_piena e_secca'''.split()
INPUTS = 'clk prep_inizio prep_fine attivo av fine j0 rnd h_v h_we h_sp h_off h_wd arr_v arr_rd arr_val x_togli cw_v cw_a cw_d'.split()


def pair(new, old, e2=False):
    """the new core with the old one inside. `different` stays 1 from the first difference; the bench looks at it at every cycle. `e2`: the old one has
    the data in rows of 64 bits too, so they are the same memory with the same registers. A row beyond the memory is not compared: it is not in the circuit, Verilator
    gives each of the two its own random bits, and the core reads 0 there (mem_q, compared always)"""
    body = re.sub(r'//.*', '', old)
    clocked = set(re.findall(r'(?:^|;|begin|else|\)|:)\s*(\w+)(?:\[[^\]]*\](?:\[[^\]]*\])?)?\s*<=\s', body, re.M)) - {'i', 'cas'}
    known = {*REGISTERS, *E2} - {'mem_q'} if e2 else set(REGISTERS)
    assert clocked == known, f'registers of the core: {clocked ^ known}'
    ports = re.findall(r'^  (input|output)\s+logic\s*(?:\[[^\]]*\])?\s*([\w, ]+?),?\s*(?://.*)?$', old[old.index(') (\n'):old.index('  localparam')], re.M)
    assert [x for d, n in ports if d == 'input' for x in n.replace(' ', '').split(',')] == INPUTS and [x for d, n in ports if d == 'output' for x in n.replace(' ', '').split(',')] == OUTPUTS
    shadow = '''
  // ---------------------------------------------------------------- bench only: the core of before, side by side
  logic different /*verilator public_flat_rd*/ = 1'b0;
  int   row = 0;
  wire  [63:0] w_im_q = im_q[63:0], w_testa = testa[63:0];
  wire  [70:0] w_coda [0:3];
  generate for (genvar i = 0; i < 4; i++) begin : g_words assign w_coda[i] = {coda[i][WB +: 7], coda[i][63:0]}; end endgenerate
''' + ''.join(f'  logic [$bits({x})-1:0] b_{x};\n' for x in OUTPUTS) + '''  fnx4_core_before #(.L(L), .W(W), .MEM(MEM), .P(P), .CP(CP), .XF(XF)) u_before (
    ''' + ', '.join([f'.{x}({x})' for x in INPUTS] + [f'.{x}(b_{x})' for x in OUTPUTS]) + ''');
  initial begin
''' + ''.join(f'    u_before.{x} = {x};\n' for x in [*(r for r in REGISTERS if r not in ('mem_q', *STAGES, *WORDS)), *FILE, *SMALL, *(['mem'] if e2 else [])]) + (
        '    u_before.im_q = im_q[63:0]; u_before.testa = testa[63:0]; for (int i = 0; i < 4; i++) u_before.coda[i] = {coda[i][WB +: 7], coda[i][63:0]};\n    for (int a = 0; a < P; a++) u_before.im[a] = im[a][63:0];\n') + (
        '' if e2 else '    for (int a = 0; a < W; a++) u_before.mem[a] = mem[a / 4][16*(a % 4) +: 16];\n') + '''  end
  logic stopped = 1'b0;
  always_ff @(posedge clk) stopped <= !attivo;
  generate if (!SPLIT) begin : g_chain
    initial begin ''' + ' '.join(f'u_before.{x} = {x};' for x in STAGES) + ''' end
    always_ff @(posedge clk) if (''' + ' || '.join(f'{x} != u_before.{x}' for x in ('mem_q', 'h_rd', *STAGES)).replace('u_before.h_rd', 'b_h_rd') + ''') begin different <= 1'b1; if (!different) $display("different: the chain, or the word read"); end
  end else begin : g_chain
    initial begin s2_v = 1'b0; for (int i = F; i < L; i++) st_t[i] = 3'd0; for (int i = 2; i < L; i++) u_before.st_t[i] = 3'd0; end      // nothing under way
    always_ff @(posedge clk) begin
      for (int i = F; i < L; i++) if (st_chi[i] != u_before.st_chi[i] || st_rd[i] != u_before.st_rd[i]) begin different <= 1'b1; if (!different) $display("different: st_chi or st_rd"); end
      for (int i = M + 1; i < L; i++) if (st_t[i] != u_before.st_t[i] || (st_t[i] != 0 && st_val[i] != u_before.st_val[i])) begin different <= 1'b1; if (!different) $display("different: st_t or st_val"); end
      if (stopped && h_rd != b_h_rd) begin different <= 1'b1; if (!different) $display("different: h_rd"); end
    end
  end endgenerate
  generate if (MEM) begin : g_same
''' + (f"    initial begin {' '.join(f'u_before.g_mem.{x} = g_mem.{x};' for x in E2)} end\n    always_ff @(posedge clk) if (!SPLIT) if (g_mem.mem_quarto != u_before.g_mem.mem_quarto || g_mem.mem_oltre != u_before.g_mem.mem_oltre || (!g_mem.mem_oltre && g_mem.mem_riga != u_before.g_mem.mem_riga)) different <= 1'b1;\n" if e2 else
       "    initial begin g_mem.mem_riga = {4{u_before.mem_q}}; g_mem.mem_oltre = 1'b0; end\n") + '''  end endgenerate
  always_ff @(posedge clk) begin
    row <= row + 1;
''' + ''.join('    if (' + (f'(!SPLIT || {VALID[x]}) && ' if x in VALID else '') + f'{x} != {y}) begin different <= 1\'b1; if (!different) $display("different: {x}"); end\n' for x, y in [*(('w_' * (x in WORDS) + x, 'u_before.' + x) for x in [*REGISTERS, *FILE] if x not in ('mem_q', *STAGES)), *((x, 'b_' + x) for x in OUTPUTS if x != 'h_rd')]) + '''    if (im[row % P][63:0] != u_before.im[row % P] || cas[row % (2*CP)] != u_before.cas[row % (2*CP)] || xf[row % XF] != u_before.xf[row % XF]) different <= 1'b1;
    if (av && testa_v && (testa >> 64) != 0) begin different <= 1'b1; if (!different) $display("different: bits 71:64 of a program of today"); end
    if (u_rf.cp0.m[row % 2048] != u_before.u_rf.cp0.m[row % 2048]) different <= 1'b1;
''' + ("    if (mem[row % RIGHE] != u_before.mem[row % RIGHE]) different <= 1'b1;\n" if e2 else
       "    for (int q = 0; q < 4; q++) if (4 * (row % RIGHE) + q < W && mem[row % RIGHE][16*q +: 16] != u_before.mem[4 * (row % RIGHE) + q]) different <= 1'b1;\n") + '''  end
'''
    shadow = shadow.replace("different <= 1'b1", 'different <= ready').replace('if (!different)', 'if (ready && !different)').replace('  int   row = 0;\n', '  int   row = 0;\n  wire  ready = !SPLIT || row > 64;                  // stages and registers of `av` are fewer, and loading a program is longer\n')
    i = new.rindex('endmodule')
    return new[:i] + shadow + new[i:] + '\n' + old.replace('module fnx4_core #(', 'module fnx4_core_before #(')


# the new core has 256 places and the old one 512. The pointers of the new one are those of the old one without the highest bit; the values are compared where the
# queue holds one: k places after the head, one k per cycle. `x_testa` is read at every cycle, from an empty queue too, and then it is whatever was left in that
# place, which nobody uses: it is compared when the cycle before had a value to read. Before the first `prep_inizio` the pointers are anything
SHORTER = [('.CP(CP), .XF(XF)) u_before (', f'.CP(CP), .XF({LONG})) u_before ('),
           ('    u_before.xf = xf;\n', f'    for (int k = 0; k < {LONG}; k++) u_before.xf[k] = xf[k % XF];\n'),
           ('  int   row = 0;\n', f'''  int   row = 0;
  logic started = 1'b0, full_head = 1'b0;
  wire  [9:0] held = u_before.x_w - u_before.x_r;
  initial if (XF != {SHORT}) $fatal(1, "a queue of %0d places", XF);
  always_ff @(posedge clk) begin
    started <= started || prep_inizio; full_head <= started && !prep_inizio && x_w != x_rn;
    if (started && {{1'b0, x_w - x_r}} != held) begin different <= 1'b1; if (!different) $display("different: values in the queue"); end
    if (started && 10'(row % XF) < held && xf[8'(x_r + 9'(row % XF))] != u_before.xf[9'(u_before.x_r + 10'(row % XF))]) begin different <= 1'b1; if (!different) $display("different: a value in the queue"); end
  end
'''),
           *((f'    if ({x} != u_before.{x}) ', f'    if ({x} != u_before.{x}[XB:0]) ') for x in ('x_w', 'x_r')),
           *((f'    if (x_testa != {y}) ', f'    if (full_head && x_testa != {y}) ') for y in ('u_before.x_testa', 'b_x_testa')),
           (' || xf[row % XF] != u_before.xf[row % XF]', '')]
RANDOM = [("        mem_riga <= mem[m_ra[2 +: RB]];\n", '''        mem_riga <= mem[m_ra[2 +: RB]];
        for (int q = 0; q < 4; q++) if (m_we && m_wa < 16'(W) && m_wa[2 +: RB] == m_ra[2 +: RB] && (m_wa[1:0] == 2'(q) || WHOLE)) mem_riga[16*q +: 16] <= 16'($urandom);
'''),
          ("  localparam int RIGHE = (W + 3) / 4;\n", "  localparam int RIGHE = (W + 3) / 4;\n  localparam bit WHOLE = 1'b0;                  // the fault: the whole row at random\n"),
          ("    im_q <= im[(h_v && h_sp == 2'd2) ? h_off[PB-1:0] : pc[PB-1:0]];\n",
           "    im_q <= (h_v && h_we && h_sp == 2'd2) ? WB'({$urandom, $urandom, $urandom}) : im[(h_v && h_sp == 2'd2) ? h_off[PB-1:0] : pc[PB-1:0]];\n")]
BENCH = [('    const uint16_t *mem, *cas;\n', '    const uint16_t *mem, *cas;\n    const uint8_t *different;\n'),
         ('                v.mem = dati<uint16_t>(f, co, "mem");\n', '                v.mem = dati<uint16_t>(f, co, "mem");\n                v.different = dati<uint8_t>(f, co, "different");\n'),
         ('            t.clk = 1; t.eval();\n            risposta(f);',
          '            t.clk = 1; t.eval();\n            for (int c = 0; c < NCO; c++) if (*s[f].viste[c].different) throw Errore{qui(f) + "core " + std::to_string(c) + ": different from the core of before"};\n            risposta(f);')]


LIMITS_OF = prove4.limiti
REFUSED = []                                                         # (values that the program puts in a queue, what the loader says)


def most_in_queue(doc, istr, CN, DT):
    """the most values in the queue of a core, counted apart from the loader (queue_by_cycle.py)"""
    p, worst = prove4.carica4.MV.Programma(doc, istr), 0
    for f in range(p.F):
        uses, sent = collections.defaultdict(list), collections.defaultdict(list)
        for lot, x in enumerate(x for x in p.lotti if x['da'] == f):
            for n, v in enumerate(x['voci']):
                uses[v['casella']].append((lot, n // 32))
        for (g, c), ii in p.prog.items():
            sent[c] += [(t, v['slot']) for t, (name, v) in ii.items() if g == f and name == 'XSEND']
        worst = max(worst, queue_by_cycle.fullest(sent, uses, p.vcpl, CN, DT))
    return worst


class Loader(prove4.carica4.Caricatore):
    """the loader, for the circuit with 256 places whatever it believes; it writes down the programs that it refuses because of the queue. Refusing one that
    needs no more than 256 places is an error of the loader"""
    def __init__(self, doc, istr, lim=None):
        try:
            super().__init__(doc, istr, lim)
        except prove4.carica4.NonAdatto as e:
            if 'in una coda degli XSEND' in str(e) and lim == prove4.limiti(lim):
                most = most_in_queue(doc, istr, self.lim['CN'], self.lim['DT'])
                assert most > SHORT, f'the loader refuses a program that has at most {most} values in a queue of {SHORT}: {e}'
                REFUSED.append(most)
            raise
        if self.lim['XF'] == prove4.limiti({})['XF']:
            self.lim['XF'] = SHORT


def use(circuit, whole=False, limit=SHORT):
    """prove4.py on that circuit, in this process and in those it starts. `limit`: places that the loader believes there are, with a queue of 256"""
    read = lambda p: open(p, encoding='utf-8').read()
    new = read(make_rtl.file('fnx4_core.sv', RTL))
    to = os.path.join(BUILD, f'core-{circuit}{"-whole" * whole}-{os.getpid()}')
    shutil.rmtree(to, ignore_errors=True)
    shutil.copytree(os.path.join(C4, 'rtl'), os.path.join(to, 'rtl'))
    for n in os.listdir(os.path.join(to, 'rtl')):
        shutil.copy(make_rtl.file(n, RTL), os.path.join(to, 'rtl'))
    for n in ('banco', 'modello'):
        os.makedirs(os.path.join(to, n))
    shutil.copy(os.path.join(C4, 'modello', 'motore4.cpp'), os.path.join(to, 'modello'))
    bench = read(os.path.join(C4, 'banco', 'banco4.cpp'))
    if circuit in OLD:
        new, bench = pair(new, read(OLD[circuit]), circuit != 'pair'), make_rtl.change(bench, BENCH, 'banco4.cpp')
        if circuit == 'pair-k1-256':
            new = make_rtl.change(new, SHORTER, 'the pair of cores')
    if circuit == 'random':
        new = make_rtl.change(new, RANDOM, 'the new core')
        if whole:
            new = new.replace("bit WHOLE = 1'b0", "bit WHOLE = 1'b1")
    for path, text in ((('rtl', 'fnx4_core.sv'), new), (('banco', 'banco4.cpp'), bench)):
        with open(os.path.join(to, *path), 'w', encoding='utf-8') as f:
            f.write(text)
    rtl4.RTL, rtl4.QUI = os.path.join(to, 'rtl'), os.path.join(to, 'banco')
    rtl4._LIB.clear()
    if circuit == 'pair-k1-256':
        prove4.limiti = lambda conf: dict(LIMITS_OF(conf), XF=limit)
        prove4.carica4.Caricatore = Loader
    return to


def quarters(seed, conf):
    """The LLD reads its row in the cycle in which an LST writes another quarter of it, L - 2 cycles after the LST (L - 3 with 5 stages or more, where the memory is read one cycle later): the 12 pairs of quarters. What is
    written changes at every Vcycle, and what is read is added up in registers that stay, so a wrong word is seen at the end of the run. Across two
    Vcycles it cannot happen: a write ends inside its own (ISA 2.2) and the first LLD reads at the end of cycle 1, or 2."""
    r, L = random.Random(f'quarters {seed}'), conf['L']
    after = L - 2 if L < 5 else L - 3
    pairs = [(a, b) for a in range(4) for b in range(4) if a != b]
    r.shuffle(pairs)
    x, t = {0: ('ADD', dict(rd=10, a=10, b=11))}, L                  # what is written
    for k, (w, q) in enumerate(pairs):
        while t in x or t + after in x:
            t += 1
        x[t] = ('LST', dict(a=2, base=4 * k + w, b=10, c=3))
        x[t + after] = ('LLD', dict(rd=100 + k, a=2, base=4 * k + q))
    t = max(x) + L
    x.update({t + k: ('ADD', dict(rd=200 + k, a=200 + k, b=100 + k)) for k in range(12)})
    doc, istr = prove4.a_mano(conf, {(0, 0): [(q, *x[q]) for q in sorted(x)]}, [], init=[(2, 0), (3, 1), (10, r.getrandbits(16)), (11, 2 * r.getrandbits(15) + 1)],
                              registri={f'r{q}': dict(w=16, padrone=[[0, 0, q]], copie=[]) for q in (10, *range(200, 212))})
    doc['memorie'] = {'m': dict(fpga=0, core=0, base=0, w=16, parole_per_voce=1, profondita=48)}
    m = prove4.macchina(doc, istr, conf, seed)
    for n in (1, 5, 2):
        m.corsa(n)
        m.svuota()
        m.confronta_n1()
    return dict(programmi=1, pairs=12, **m.conti)


def beyond(seed, conf):
    """Words that the core does not have, asked for by the host with the engine stopped, the only one that may (a program with such an address is refused, ISA 2.4): they read 0,
    and a write there changes nothing. The addresses are the first ones beyond the memory, the ones that differ from a true word in a high bit, and the last"""
    r = random.Random(f'beyond {seed}')
    doc, istr = prove4.a_mano(conf, {(0, 0): [(0, 'SET', dict(rd=1, v=1))]}, [])
    m, core = prove4.macchina(doc, istr, conf, seed), r.randrange(conf['NX'] * conf['NY'])
    W, at = m.p.W, lambda a: prove4.a_core(core, prove4.carica4.SP_MEM, a)
    true = sorted({0, 1, 2, 3, W - 1, *(r.randrange(W) for _ in range(40))})
    out = sorted({x for x in (*range(W, W + 5), *(a + (W << k) for a in true for k in range(4)), 32767) if W <= x < 32768})
    assert out, f'{W} words: every address is of the memory'
    held = {a: r.randrange(1, 65536) for a in true}
    m.scrivi_host(0, [(at(a), v) for a, v in held.items()])
    before = [m.leggi_host(0, at(a)) for a in out]
    m.scrivi_host(0, [(at(a), r.randrange(1, 65536)) for a in out])
    after, kept = [m.leggi_host(0, at(a)) for a in out], {a: m.leggi_host(0, at(a)) for a in true}
    if any(before) or any(after) or kept != held:
        raise rtl4.DifferenzaRTL(f'beyond the {W} words: read {[hex(x) for x in before + after if x][:3]}, true words changed {[a for a in true if kept[a] != held[a]][:3]}')
    return dict(programmi=1, **m.conti)


CASES = {'quarters': lambda: [(quarters, (s, c)) for s in range(4) for c in prove4.CONF], 'beyond': lambda: [(beyond, (0, c)) for c in prove4.CONF]}
OURS = sum(len(f()) for f in CASES.values())


def jobs(circuit):
    """[(name, function, arguments, named arguments)] for prove4._uno"""
    if circuit == 'ours':
        return [(n, f, a, {}) for n, cases in CASES.items() for f, a in cases()]
    return [(n, x[0], x[1], x[2] if len(x) > 2 else {}) for n, cases in prove4.prove(1.0).items() for x in cases]


def one(job):
    """prove4._uno, and the programs that the loader refused in it because of the queue: a test may leave them out without a word"""
    REFUSED.clear()
    name, arg, c, e = prove4._uno(job)
    return name, arg, c, e, list(REFUSED)


def run(circuit, part=(0, 1), processes=4, only=None, first=False, limit=SHORT):
    """(total of the counts, errors) of prove4.py, or of its groups `only`, and of `CASES`, on that circuit"""
    whole = circuit == 'random whole'
    use(circuit.split()[0], whole, limit)
    todo = [j for j in jobs('ours') + jobs('all') if not only or j[0] in only]
    assert not only or set(only) <= {j[0] for j in todo}, f'groups: {only}'
    assert only or len(todo) == PROGRAMS + OURS, f'{len(todo)} programs, not {PROGRAMS + OURS}'
    total, errors = collections.Counter(), []
    with multiprocessing.get_context('fork').Pool(processes) as pool:
        for name, arg, c, e, refused in pool.imap_unordered(one, todo[part[0]::part[1]]):
            total['cases'] += 1
            for most in refused:
                total['refused'] += 1
                print(f'refused by the loader, it needs {most} places: {name} {arg}', flush=True)
            if e and refused and e.startswith('NonAdatto'):          # `Loader` has already seen that it needs more than 256
                continue
            if e:
                errors.append(f'{name} {arg}: {e}')
                if first:
                    pool.terminate()
                    break
                continue
            total.update({k: v for k, v in c.items() if k in ('cicli', 'effetti', 'pairs')})
    return total, errors


if __name__ == '__main__':
    a = argparse.ArgumentParser()
    a.add_argument('circuit')
    a.add_argument('--part', default='0/1')
    a.add_argument('--processes', type=int, default=4)
    a.add_argument('--first', action='store_true', help='stop at the first error')
    a.add_argument('--only', nargs='+', help='these groups')
    a.add_argument('--loader-limit', type=int, default=SHORT, help='pair-k1-256: how many places the loader believes there are')
    a = a.parse_args()
    t0 = time.time()
    c, wrong = run(a.circuit, tuple(int(x) for x in a.part.split('/')), a.processes, a.only, a.first, a.loader_limit)
    absent = [x for x in wrong if not re.search(r': (DifferenzaRTL|AssertionError): (?!banco: )', x)]      # no compiler, or the bench cannot use this circuit
    unlike = len(wrong) - len(absent)                                # the circuit runs, and does something else
    if absent:
        print(f'does not build: {len(absent)} programs never ran')
    print(f'{c["cases"]} programs, {len(wrong)} wrong ({unlike} because the circuit differs), {c["cicli"]} cycles, {c["effetti"]} writes, {c["pairs"]} pairs of quarters{f", {c['refused']} refused because they need more than {SHORT} places" * (a.circuit == "pair-k1-256")}, {time.time() - t0:.0f} s')
    print(*(re.sub(r'\s+', ' ', x)[:700] for x in (absent or wrong)[:3]), sep='\n')
    sys.exit(bool(wrong) or not c['cases'])
