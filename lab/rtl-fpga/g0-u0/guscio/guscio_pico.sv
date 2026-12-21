// Guscio a mano di PicoRV32 (G0, PIANO-v4 fase 5): stesso nome e stesse porte di picorv32, ma il chip gira nel
// modello C++ del motore (fase2/modello/motore.cpp, usato da fuori come libreria). A ogni fronte di salita il guscio
// passa al motore gli ingressi di quel ciclo, fa un Vcycle e mette sulle porte il valore dei registri dopo il fronte.
// Limiti di G0, scritti apposta: il guscio riproduce solo le 6 uscite che il banco legge, che sono registri (mem_valid,
// mem_instr, mem_addr, mem_wdata, mem_wstrb, trap); tutte le altre uscite (mem_la_*, pcpi_*, eoi, trace_*) restano a 0,
// anche quelle che nel chip sono registri. Le uscite combinatorie in generale sono G3.
// Solo DPI-C dello standard (svdpi.h), niente di proprio di Verilator.
module picorv32 (
  input clk, resetn,
  output reg trap,
  output reg mem_valid, mem_instr,
  input mem_ready,
  output reg [31:0] mem_addr, mem_wdata,
  output reg [3:0] mem_wstrb,
  input [31:0] mem_rdata,
  output mem_la_read, mem_la_write,
  output [31:0] mem_la_addr, mem_la_wdata,
  output [3:0] mem_la_wstrb,
  output pcpi_valid,
  output [31:0] pcpi_insn, pcpi_rs1, pcpi_rs2,
  input pcpi_wr,
  input [31:0] pcpi_rd,
  input pcpi_wait, pcpi_ready,
  input [31:0] irq,
  output [31:0] eoi,
  output trace_valid,
  output [35:0] trace_data
);
  import "DPI-C" function int gu_inizia(input string fnxm, output bit trap, output bit mem_valid,
      output bit mem_instr, output int mem_addr, output int mem_wdata, output bit [3:0] mem_wstrb);
  import "DPI-C" function int gu_ciclo(input bit resetn, input bit mem_ready, input int mem_rdata,
      input bit pcpi_wr, input int pcpi_rd, input bit pcpi_wait, input bit pcpi_ready, input int irq,
      output bit trap, output bit mem_valid, output bit mem_instr, output int mem_addr, output int mem_wdata,
      output bit [3:0] mem_wstrb);

  bit t_trap, t_valid, t_instr;
  int t_addr, t_wdata;
  bit [3:0] t_wstrb;
  string fnxm;

  assign {mem_la_read, mem_la_write, mem_la_addr, mem_la_wdata, mem_la_wstrb} = '0;
  assign {pcpi_valid, pcpi_insn, pcpi_rs1, pcpi_rs2, eoi, trace_valid, trace_data} = '0;

  initial begin
    if (!$value$plusargs("FNXM=%s", fnxm)) $fatal(1, "guscio: manca +FNXM=programma.fnxm");
    if (gu_inizia(fnxm, t_trap, t_valid, t_instr, t_addr, t_wdata, t_wstrb) != 0) $fatal(1, "guscio: caricamento fallito");
    {trap, mem_valid, mem_instr, mem_addr, mem_wdata, mem_wstrb} = {t_trap, t_valid, t_instr, t_addr, t_wdata, t_wstrb};
  end

  // al fronte: gli ingressi letti qui sono quelli del ciclo che finisce (il banco li cambia dopo il fronte)
  always @(posedge clk) begin
    if (gu_ciclo(resetn, mem_ready, mem_rdata, pcpi_wr, pcpi_rd, pcpi_wait, pcpi_ready, irq,
                 t_trap, t_valid, t_instr, t_addr, t_wdata, t_wstrb) != 0) $fatal(1, "guscio: errore del motore");
    trap <= t_trap; mem_valid <= t_valid; mem_instr <= t_instr;
    mem_addr <= t_addr; mem_wdata <= t_wdata; mem_wstrb <= t_wstrb;
  end
endmodule
