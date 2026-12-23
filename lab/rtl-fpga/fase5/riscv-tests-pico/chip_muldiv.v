`timescale 1 ns / 1 ps
// PicoRV32 con moltiplicazioni e divisioni, fatto con i tre moduli di picorv32.v non modificati: il core con
// ENABLE_PCPI=1 e, sulla sua porta PCPI, picorv32_pcpi_fast_mul e picorv32_pcpi_div (gli stessi che il core si mette da
// solo con ENABLE_FAST_MUL=1 e ENABLE_DIV=1). Stanno qui fuori perché dentro il core sono in un blocco `generate`, e il
// banco della fase 1 non legge lo stato lì dentro (FNX-IR.md §5, "si fermano al banco"). Il moltiplicatore lento
// (picorv32_pcpi_mul) non si converte: PIANO.md S3. Porte uguali a picorv32, così il banco è lo stesso; gli
// ingressi pcpi_* del modulo restano non usati.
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
