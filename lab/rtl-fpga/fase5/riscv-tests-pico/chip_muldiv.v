`timescale 1 ns / 1 ps
// PicoRV32 with multiplications and divisions, made of the three unmodified modules of picorv32.v: the core with
// ENABLE_PCPI=1 and, on its PCPI port, picorv32_pcpi_fast_mul and picorv32_pcpi_div (the same ones that the core puts in
// by itself with ENABLE_FAST_MUL=1 and ENABLE_DIV=1). They sit outside because inside the core they are in a `generate`
// block, and the bench of phase 1 does not read the state in there (FNX-IR.md §5, "si fermano al banco"). The slow
// multiplier (picorv32_pcpi_mul) does not convert: PIANO.md S3. Same ports as picorv32, so that the bench is the same;
// the pcpi_* inputs of the module stay unused.
module chip_muldiv (
  input clk,
  input resetn,
  output trap,
  output mem_valid,
  output mem_instr,
  input mem_ready,
  output [31:0] mem_addr,
  output [31:0] mem_wdata,
  output [3:0] mem_wstrb,
  input [31:0] mem_rdata,
  output mem_la_read,
  output mem_la_write,
  output [31:0] mem_la_addr,
  output [31:0] mem_la_wdata,
  output [3:0] mem_la_wstrb,
  output pcpi_valid,
  output [31:0] pcpi_insn,
  output [31:0] pcpi_rs1,
  output [31:0] pcpi_rs2,
  input pcpi_wr,
  input [31:0] pcpi_rd,
  input pcpi_wait,
  input pcpi_ready,
  input [31:0] irq,
  output [31:0] eoi,
  output trace_valid,
  output [35:0] trace_data);

  wire        mul_wr, mul_wait, mul_ready, div_wr, div_wait, div_ready;
  wire [31:0] mul_rd, div_rd;

  picorv32_pcpi_fast_mul mul (
    .clk(clk), .resetn(resetn), .pcpi_valid(pcpi_valid), .pcpi_insn(pcpi_insn), .pcpi_rs1(pcpi_rs1),
    .pcpi_rs2(pcpi_rs2), .pcpi_wr(mul_wr), .pcpi_rd(mul_rd), .pcpi_wait(mul_wait), .pcpi_ready(mul_ready));

  picorv32_pcpi_div div (
    .clk(clk), .resetn(resetn), .pcpi_valid(pcpi_valid), .pcpi_insn(pcpi_insn), .pcpi_rs1(pcpi_rs1),
    .pcpi_rs2(pcpi_rs2), .pcpi_wr(div_wr), .pcpi_rd(div_rd), .pcpi_wait(div_wait), .pcpi_ready(div_ready));

  picorv32 #(.ENABLE_PCPI(1)) cpu (
    .clk(clk), .resetn(resetn), .trap(trap),
    .mem_valid(mem_valid), .mem_instr(mem_instr), .mem_ready(mem_ready), .mem_addr(mem_addr),
    .mem_wdata(mem_wdata), .mem_wstrb(mem_wstrb), .mem_rdata(mem_rdata),
    .mem_la_read(mem_la_read), .mem_la_write(mem_la_write), .mem_la_addr(mem_la_addr),
    .mem_la_wdata(mem_la_wdata), .mem_la_wstrb(mem_la_wstrb),
    .pcpi_valid(pcpi_valid), .pcpi_insn(pcpi_insn), .pcpi_rs1(pcpi_rs1), .pcpi_rs2(pcpi_rs2),
    .pcpi_wr(mul_wr | div_wr), .pcpi_rd(mul_ready ? mul_rd : div_rd),
    .pcpi_wait(mul_wait | div_wait), .pcpi_ready(mul_ready | div_ready),
    .irq(irq), .eoi(eoi), .trace_valid(trace_valid), .trace_data(trace_data));
endmodule
