"""Chip grande senza Chisel per il prototipo "lotti": N PicoRV32 in un solo modulo, ognuno con la sua interfaccia di
memoria (porte con suffisso _j), reset in comune; pcpi e irq a 0 dentro il modulo. Uso: multi_pico.py N > multi.v"""
import sys

n = int(sys.argv[1])
p = ['input clk', 'input resetn']
for j in range(n):
    p += [f'output trap_{j}', f'output mem_valid_{j}', f'output [31:0] mem_addr_{j}', f'output [31:0] mem_wdata_{j}',
          f'output [3:0] mem_wstrb_{j}', f'input mem_ready_{j}', f'input [31:0] mem_rdata_{j}']
r = ['`timescale 1 ns / 1 ps', f'module multi_pico (\n  ' + ',\n  '.join(p) + '\n);']
for j in range(n):
    r.append(f'''  picorv32 c{j} (.clk(clk), .resetn(resetn), .trap(trap_{j}), .mem_valid(mem_valid_{j}), .mem_instr(),
    .mem_ready(mem_ready_{j}), .mem_addr(mem_addr_{j}), .mem_wdata(mem_wdata_{j}), .mem_wstrb(mem_wstrb_{j}),
    .mem_rdata(mem_rdata_{j}), .mem_la_read(), .mem_la_write(), .mem_la_addr(), .mem_la_wdata(), .mem_la_wstrb(),
    .pcpi_valid(), .pcpi_insn(), .pcpi_rs1(), .pcpi_rs2(), .pcpi_wr(1'b0), .pcpi_rd(32'd0), .pcpi_wait(1'b0),
    .pcpi_ready(1'b0), .irq(32'd0), .eoi(), .trace_valid(), .trace_data());''')
r.append('endmodule')
print('\n'.join(r))
