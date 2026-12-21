"""Chip con N copie indipendenti di PicoRV32 (per la misura del banco UVM con N agenti).

Scrive multi.v: modulo `multi` con, per ogni copia i, le porte del banco con il suffisso _i (resetn_i, mem_ready_i,
mem_rdata_i in ingresso; trap_i, mem_valid_i, mem_instr_i, mem_addr_i, mem_wdata_i, mem_wstrb_i in uscita). Gli
altri ingressi di PicoRV32 sono legati a 0 (come in tb.sv), le altre uscite restano scollegate.
Uso: python3 -I multi.py N FILE_USCITA
"""
import sys

USCITE = [('trap', 1), ('mem_valid', 1), ('mem_instr', 1), ('mem_addr', 32), ('mem_wdata', 32), ('mem_wstrb', 4)]
INGRESSI = [('resetn', 1), ('mem_ready', 1), ('mem_rdata', 32)]


def larg(w):
    return '' if w == 1 else f'[{w - 1}:0] '


def verilog(n):
    porte = ['input clk']
    for i in range(n):
        porte += [f'input {larg(w)}{p}_{i}' for p, w in INGRESSI]
        porte += [f'output {larg(w)}{p}_{i}' for p, w in USCITE]
    r = [f'// generato da multi.py: {n} copie indipendenti di picorv32', '`timescale 1 ns / 1 ps', 'module multi (', '  ' + ',\n  '.join(porte), ');']
    for i in range(n):
        con = [f'.clk(clk)'] + [f'.{p}({p}_{i})' for p, _ in INGRESSI + USCITE]
        con += ['.pcpi_wr(1\'b0)', '.pcpi_rd(32\'b0)', '.pcpi_wait(1\'b0)', '.pcpi_ready(1\'b0)', '.irq(32\'b0)']
        r.append(f'  picorv32 c{i} (' + ', '.join(con) + ');')
    r.append('endmodule')
    return '\n'.join(r) + '\n'


if __name__ == '__main__':
    open(sys.argv[2], 'w').write(verilog(int(sys.argv[1])))
