"""Scrive i file che dipendono da N per la misura con N agenti, nella cartella di lavoro:
  multi_N.v        chip con N copie di PicoRV32 (multi.py)
  tb_uvm_N.sv      cima del banco UVM: N interfacce pico_if, una per copia, ognuna data all'agente agt<i>
  tb_base_N.sv     cima del banco senza UVM: un banco1 per copia; chiude quando tutte le copie hanno finito
  guscio_N.sv      guscio a mano del chip `multi` (stesso nome e stesse porte), sopra guscio_multi.cpp
Le due cime stampano la stessa riga finale "agenti N, cicli C, impronta X" (X = FNV-1a a 64 bit delle N impronte
di copia in fila, byte basso prima), che legge misura_agenti.sh.
Uso: python3 -I genera.py N CARTELLA
"""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import multi  # noqa: E402

FNV = "64'hcbf29ce484222325"
PRIMO = "64'h100000001b3"


def tb_uvm(n):
    r = ['// generato da genera.py: banco UVM con %d agenti (multi_pkg.sv)' % n, 'module tb;', '  import uvm_pkg::*;',
         '  import pico_pkg::*;', '  import multi_pkg::*;', '  bit clk;', '  always #5 clk = ~clk;']
    r += [f'  pico_if vif{i} (clk);' for i in range(n)]
    con = ['.clk(clk)']
    for i in range(n):
        con += [f'.resetn_{i}(vif{i}.resetn)', f'.mem_ready_{i}(vif{i}.mem_ready)', f'.mem_rdata_{i}(vif{i}.mem_rdata)']
        con += [f'.{p}_{i}(vif{i}.{p})' for p, _ in multi.USCITE]
    r.append('  multi dut (' + ',\n    '.join(con) + ');')
    r.append('  initial begin')
    r += [f'    uvm_config_db#(virtual pico_if)::set(uvm_root::get(), "uvm_test_top.env.agt{i}.*", "vif", vif{i});'
          for i in range(n)]
    r += ['    run_test("multi_test");', '  end']
    # +FERMA=C: chiude dopo C cicli (solo per i profili con valgrind; senza il parametro non fa niente)
    r += ['  initial begin', '    int unsigned f;', '    if ($value$plusargs("FERMA=%d", f)) begin',
          '      #(10 * f); $display("FERMA: chiuso a %0d cicli", f); $finish;', '    end', '  end']
    r.append('endmodule')
    return '\n'.join(r) + '\n'


def tb_base(n):
    r = ['// generato da genera.py: banco senza UVM con %d copie (banco1.sv)' % n, 'module tb;', '  bit clk;',
         '  always #5 clk = ~clk;']
    for i in range(n):
        r += [f'  logic resetn_{i}, mem_ready_{i};', f'  logic [31:0] mem_rdata_{i};',
              f'  wire trap_{i}, mem_valid_{i}, mem_instr_{i};', f'  wire [31:0] mem_addr_{i}, mem_wdata_{i};',
              f'  wire [3:0] mem_wstrb_{i};', f'  bit finito_{i}, ok_{i};', f'  int unsigned cicli_{i};',
              f'  longint unsigned impronta_{i};']
    con = ['.clk(clk)'] + [f'.{p}_{i}({p}_{i})' for i in range(n) for p, _ in multi.INGRESSI + multi.USCITE]
    r.append('  multi dut (' + ', '.join(con) + ');')
    for i in range(n):
        r.append(f'  banco1 b{i} (.clk(clk), .resetn(resetn_{i}), .mem_ready(mem_ready_{i}), .mem_rdata(mem_rdata_{i}), '
                 f'.trap(trap_{i}), .mem_valid(mem_valid_{i}), .mem_addr(mem_addr_{i}), .mem_wdata(mem_wdata_{i}), '
                 f'.mem_wstrb(mem_wstrb_{i}), .finito(finito_{i}), .ok(ok_{i}), .cicli(cicli_{i}), '
                 f'.impronta(impronta_{i}));')
    tutti_finiti = ' && '.join(f'finito_{i}' for i in range(n))
    tutti_ok = ' && '.join(f'ok_{i}' for i in range(n))
    r += ['  // sul fronte di discesa: i banchi hanno già scritto finito e ok sul fronte di salita',
          f'  always @(negedge clk) if ({tutti_finiti}) begin',
          f'    longint unsigned tutte = {FNV};',
          '    longint unsigned x;']
    for i in range(n):
        r += [f'    x = impronta_{i};',
              f'    for (int b = 0; b < 8; b++) begin tutte ^= x[8*b +: 8]; tutte *= {PRIMO}; end']
    r += [f'    $display("G0 base: agenti {n}, cicli %0d, impronta %016h", cicli_0, tutte);',
          f'    if (!({tutti_ok})) $fatal(1, "G0 base: ERRORE");',
          '    $display("G0 base: OK");', '    $finish;', '  end']
    # +FERMA=C: chiude dopo C cicli (solo per i profili con valgrind; senza il parametro non fa niente)
    r += ['  initial begin', '    int unsigned f;', '    if ($value$plusargs("FERMA=%d", f)) begin',
          '      #(10 * f); $display("FERMA: chiuso a %0d cicli", f); $finish;', '    end', '  end']
    r.append('endmodule')
    return '\n'.join(r) + '\n'


def guscio(n):
    porte = ['input clk']
    for i in range(n):
        porte += [f'input {multi.larg(w)}{p}_{i}' for p, w in multi.INGRESSI]
        porte += [f'output reg {multi.larg(w)}{p}_{i}' for p, w in multi.USCITE]
    r = [f'// generato da genera.py: guscio a mano del chip multi con {n} copie (come guscio/guscio_pico.sv: a ogni',
         '// fronte di salita passa al motore gli ingressi del ciclo, fa un Vcycle e mette sulle porte i registri dopo il',
         '// fronte; vale perché le 6 uscite di ogni copia sono registri di PicoRV32). Solo DPI-C dello standard.',
         'module multi (', '  ' + ',\n  '.join(porte), ');',
         '  import "DPI-C" function int gm_inizia(input string fnxm);',
         '  import "DPI-C" function void gm_ingressi(input int i, input bit resetn, input bit mem_ready, input int mem_rdata);',
         '  import "DPI-C" function int gm_vcycle();',
         '  import "DPI-C" function void gm_uscite(input int i, output bit trap, output bit mem_valid, output bit mem_instr,',
         '      output int mem_addr, output int mem_wdata, output bit [3:0] mem_wstrb);',
         f'  bit t_trap[{n}], t_valid[{n}], t_instr[{n}];', f'  int t_addr[{n}], t_wdata[{n}];',
         f'  bit [3:0] t_wstrb[{n}];', '  string fnxm;', '  initial begin',
         '    if (!$value$plusargs("FNXM=%s", fnxm)) $fatal(1, "guscio: manca +FNXM=programma.fnxm");',
         '    if (gm_inizia(fnxm) != 0) $fatal(1, "guscio: caricamento fallito");']
    for i in range(n):
        r += [f'    gm_uscite({i}, t_trap[{i}], t_valid[{i}], t_instr[{i}], t_addr[{i}], t_wdata[{i}], t_wstrb[{i}]);',
              f'    {{trap_{i}, mem_valid_{i}, mem_instr_{i}, mem_addr_{i}, mem_wdata_{i}, mem_wstrb_{i}}} = '
              f'{{t_trap[{i}], t_valid[{i}], t_instr[{i}], t_addr[{i}], t_wdata[{i}], t_wstrb[{i}]}};']
    r += ['  end', '  always @(posedge clk) begin']
    r += [f'    gm_ingressi({i}, resetn_{i}, mem_ready_{i}, mem_rdata_{i});' for i in range(n)]
    r.append('    if (gm_vcycle() != 0) $fatal(1, "guscio: errore del motore");')
    for i in range(n):
        r += [f'    gm_uscite({i}, t_trap[{i}], t_valid[{i}], t_instr[{i}], t_addr[{i}], t_wdata[{i}], t_wstrb[{i}]);',
              f'    trap_{i} <= t_trap[{i}]; mem_valid_{i} <= t_valid[{i}]; mem_instr_{i} <= t_instr[{i}];',
              f'    mem_addr_{i} <= t_addr[{i}]; mem_wdata_{i} <= t_wdata[{i}]; mem_wstrb_{i} <= t_wstrb[{i}];']
    r += ['  end', 'endmodule']
    return '\n'.join(r) + '\n'


def main():
    n, lav = int(sys.argv[1]), sys.argv[2]
    os.makedirs(lav, exist_ok=True)
    for nome, testo in ((f'multi_{n}.v', multi.verilog(n)), (f'tb_uvm_{n}.sv', tb_uvm(n)),
                        (f'tb_base_{n}.sv', tb_base(n)), (f'guscio_{n}.sv', guscio(n))):
        open(os.path.join(lav, nome), 'w').write(testo)


if __name__ == '__main__':
    main()
