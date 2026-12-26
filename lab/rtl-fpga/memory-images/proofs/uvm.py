"""Proof of the UVM path (g1-g2) on ../circuits/shell.sv: the compiled program behind a generated shell, inside a Verilator bench.

    python3 -I uvm.py TREE WORK F        after prove_circuits.py TREE WORK shell

1. the shell and the source give the same trace from cycle 0, with 1 or 2 FPGAs: the contents of the memory travel inside the `.fnxm` file;
2. names from C++ (nomi.cpp): every register, output and word is equal to the trace of Verilator; a memory cannot be written, and with an early read in the
   program neither can a register;
3. an image given by name has no way in here: a `.fnxm` with other contents is refused by the shell, which knows the fingerprint of its own;
4. the check of the names (g1-g2/deposit_check.cpp, genera.py --backdoor) starts the engine with the contents of the memory: equal to Verilator, and with
   another image in the `.fnxm` file it says that they differ. deposit_check.py itself does not take a circuit with images yet: it stops;
5. the shell is not made without --senza-confronto: the comparison at random of phase 1 does not know about images and says so.
Prints one line of JSON."""
import hashlib
import json
import os
import re
import subprocess
import sys
import types
from contextlib import chdir

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import common  # noqa: E402

TREE = os.path.join(os.path.abspath(sys.argv[1]), 'lab', 'rtl-fpga')
WORK, F = os.path.join(os.path.abspath(sys.argv[2]), 'shell'), int(sys.argv[3])
G = os.path.join(TREE, 'g1-g2')
sys.path.insert(0, G)
import prova_nomi as N  # noqa: E402
import programma as PR  # noqa: E402
import veloce  # noqa: E402
DC = None
if os.path.exists(os.path.join(G, 'deposit_check.py')):         # not there in a tree of before 25/12: "names checked" is false
    import deposit_check as DC  # noqa: E402

SOURCE = os.path.join(common.CIRCUITS, 'shell.sv')
BENCH = """module tb;
  reg clk = 0, we = 0; reg [1:0] a = 0; reg [7:0] d = 0; wire [7:0] q; wire [15:0] sum;
  shell dut(.clk(clk), .we(we), .a(a), .d(d), .q(q), .sum(sum));
  integer k = 0; reg [31:0] s = 32'h9E3779B9;
  always #5 clk = ~clk;
  always @(posedge clk) begin s <= {s[30:0], s[31] ^ s[21] ^ s[1] ^ s[0]}; we <= s[4:2] == 0; a <= s[6:5]; d <= s[15:8]; k <= k + 1; end
  always @(negedge clk) begin $display("%0d %h %h", k, q, sum); if (k == 300) $finish; end
endmodule
"""


def generate(out, *more):
    """-> (exit code, what it says). The report of the translator is not there and genera.py wants to be told that we know: this circuit has nothing to report"""
    with open(os.path.join(WORK, 'v0.fnx'), encoding='utf-8') as h, open(os.path.join(WORK, 'uvm.fnx'), 'w', encoding='utf-8') as o:
        o.write(re.sub('^clock .*', 'clock clk', h.read(), count=1, flags=re.M))        # the translator gives the clock a name that no shell takes
    r = subprocess.run([sys.executable, '-I', os.path.join(G, 'genera.py'), '--top', 'shell', '--verilog', SOURCE, '--fnx', os.path.join(WORK, 'uvm.fnx'), '--F', str(F),
                        '-o', out, '--accetta-rapporto', *more], capture_output=True, text=True, cwd=os.path.join(WORK, 'A'))
    return r.returncode, r.stdout + r.stderr


def build(out, name, *sources):
    bench = os.path.join(out, 'tb.sv')
    with open(bench, 'w', encoding='utf-8') as h:
        h.write(BENCH)
    r = subprocess.run([os.path.join(N.STRUMENTI, 'inst', 'bin', 'verilator'), '-Wno-fatal', '-Wno-lint', '-Wno-style', '--binary', '--x-initial', '0', '--x-assign', '0', '--top-module', 'tb',
                        '-Mdir', os.path.join(out, name), bench, *sources], capture_output=True, text=True)
    if r.returncode:
        raise SystemExit(f'{name}: {r.stderr[-1500:]}')
    return os.path.join(out, name, 'Vtb')


def run(program):
    r = subprocess.run([program], capture_output=True, text=True, cwd=os.path.join(WORK, 'A'))
    return [x for x in r.stdout.split('\n') if re.fullmatch('[0-9]+ [0-9a-f]+ [0-9a-f]+', x)], r.stdout + r.stderr


def shell(errors, p, fnxm, out):
    lib = os.path.join(out, 'libmotore.so')
    engine = os.path.join(TREE, 'fase2', 'modello', 'motore.cpp')
    with open(engine, 'rb') as h:
        sha = hashlib.sha256(h.read()).hexdigest()
    subprocess.run(['g++', '-std=c++17', '-O2', '-shared', '-fPIC', f'-DSORGENTE_SHA="{sha}"', engine, '-o', lib], check=True)
    ref, _ = run(build(out, 'source', SOURCE))
    program = build(out, 'shell', *(os.path.join(out, f'guscio_shell.{x}') for x in ('sv', 'cpp')), os.path.join(G, 'guscio_comune.cpp'), os.path.join(G, 'nomi.cpp'),
                    '-CFLAGS', f'-I{G}', '-CFLAGS', '-std=c++17', '-LDFLAGS', f'-L{out}', '-LDFLAGS', '-lmotore', '-LDFLAGS', f'-Wl,-rpath,{out}')
    got, _ = run(program)
    if len(ref) < 300 or got != ref:
        errors.append(f'shell: {len(ref)} and {len(got)} lines, first different one {next((x for x in zip(ref, got) if x[0] != x[1]), None)}')
    with open(fnxm, encoding='utf-8') as h:
        text = h.read()
    q = p.load_image('shell.mem', os.path.join(WORK, 'B', 'four_b.hex'))
    with open(fnxm, 'w', encoding='utf-8') as h:
        h.write(PR.esporta.testo(q, images=True))
    got, said = run(program)
    if got or 'non è il file .fnxm' not in said:
        errors.append(f'a .fnxm with another image was accepted: {said[-300:]}')
    with open(fnxm, 'w', encoding='utf-8') as h:
        h.write(text)


def names(errors, p, fnxm, out):
    with open(fnxm, encoding='utf-8') as h:
        nn = N.Nomi(N.libreria_nomi(out, False), h.read())
    memories, images = p.memories_with_images()
    i_reg, i_out = {n: nn.trova(n) for n in p.registri}, {n: nn.trova(n, 'out') for n in p.uscite}
    m = veloce.Macchina(p)

    def cycle(x):
        m.scrivi_ingressi(x)
        m.vcycle()
        return ({n: nn.leggi(m, i, len(p.uscite[n]['parole'])) for n, i in i_out.items()}, {n: nn.leggi(m, i, len(p.registri[n]['padrone'])) for n, i in i_reg.items()},
                {n: [nn.leggi(m, nn.trova(n), d['parole_per_voce'], j) for j in range(d['profondita'])] for n, d in memories.items()})
    d = common.differences(common.load(os.path.join(WORK, 'A.trace.json')), cycle)
    if d:
        errors.append(f'names: {d}')
    before = nn.leggi(m, i_reg['shell.pc'], 1)
    refused = bool(nn.scrivi(m, i_reg['shell.pc'], 1, before ^ 1))
    if refused != bool(images.derived) or refused and ('immagine' not in nn.errore() or nn.leggi(m, i_reg['shell.pc'], 1) != before):
        errors.append(f'a register written from outside: refused {refused}, with {len(images.derived)} early reads: {nn.errore()}')
    if not nn.scrivi(m, nn.trova('shell.mem'), 1, 1):
        errors.append('a memory written from outside')


def deposits(errors, p, fnxm, out):
    with open(os.path.join(WORK, 'uvm.fnx'), encoding='utf-8') as h:
        f = PR.fnx_da_testo(h.read())
    try:
        DC.table(SOURCE, 'shell', f, p, fnxm, None)
        errors.append('deposit_check.py goes on with a circuit that has images')
    except Exception as e:
        if 'immagine' not in str(e):
            raise
    bare, _images = f.take_images()
    memories, images = p.memories_with_images()
    path = {d['nome']: d['nome'].split('.')[-1] for d in [*bare.regs.values(), *bare.mems.values()]}

    def check(file):
        return DC.table(SOURCE, 'shell', bare, types.SimpleNamespace(registri=p.registri, memorie=memories), file, path)[0]
    try:
        rows = check(fnxm)
    except DC.DepositError as e:
        errors.append(f'the check of the names: {e}')
        return
    closed = [x[0] for x in rows if x[-2]]
    if len(rows) != len(path) or closed != (['q', 'sum', 'pc'] if images.derived else []):
        errors.append(f'names of the check: {rows}')
    other = os.path.join(out, 'other.fnxm')
    with open(other, 'w', encoding='utf-8') as h:
        h.write(PR.esporta.testo(p.load_image('shell.mem', os.path.join(WORK, 'B', 'four_b.hex')), images=True))
    try:
        check(other)
        errors.append('the check of the names does not see another image')
    except DC.DepositError as e:
        if 'the chip and the engine differ' not in str(e):
            errors.append(f'the check of the names with another image: {e}')


def main():
    errors, out = [], os.path.join(WORK, f'uvm{F}')
    code, said = generate(out + '-refused')
    if not code or 'immagine' not in said:
        errors.append(f'made without --senza-confronto: {said[-300:]}')
    code, said = generate(out, '--senza-confronto')
    if code:
        raise SystemExit(said[-1500:])
    p = PR.modello_rif.Programma.da_file(os.path.join(out, 'chip-shell'), PR.ISA.leggi_tabella(), images=True)
    fnxm = os.path.join(out, 'shell.fnxm')
    names(errors, p, fnxm, out)
    shell(errors, p, fnxm, out)
    if DC:
        with chdir(os.path.join(WORK, 'A')):                # the chip in Verilator opens four.hex here
            deposits(errors, p, fnxm, out)
    common.loaded_from(sys.argv[1])
    print(json.dumps({'uvm': F, 'errors': errors, 'names checked': bool(DC), 'early': len(p.memories_with_images()[1].derived)}))
    return bool(errors)


if __name__ == '__main__':
    sys.exit(main())
