// Interfaccia del banco UVM di PicoRV32 (G0): solo le porte che il banco della fase 1 usa (fase1/banco/banco_pico.py).
interface pico_if (input logic clk);
  logic        resetn;
  logic        mem_valid, mem_instr, mem_ready, trap;
  logic [31:0] mem_addr, mem_wdata, mem_rdata;
  logic [3:0]  mem_wstrb;

  // il banco legge le uscite poco prima del fronte e scrive gli ingressi poco dopo (come Antmicro: #1)
  clocking cb @(posedge clk);
    default input #1 output #1;
    input  mem_valid, mem_instr, mem_addr, mem_wdata, mem_wstrb, trap;
    output resetn, mem_ready, mem_rdata;
  endclocking
endinterface
