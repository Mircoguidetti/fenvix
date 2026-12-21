// Cima del banco: lo stesso file per il chip in Verilator (picorv32.v) e per il chip dietro il guscio
// (guscio_pico.sv, modulo con lo stesso nome e le stesse porte). Cambia solo la lista dei file.
module tb;
  import uvm_pkg::*;
  import pico_pkg::*;
  bit clk;
  always #5 clk = ~clk;
  pico_if vif (clk);
  wire        mem_la_read, mem_la_write, pcpi_valid, trace_valid;
  wire [31:0] mem_la_addr, mem_la_wdata, pcpi_insn, pcpi_rs1, pcpi_rs2, eoi;
  wire [3:0]  mem_la_wstrb;
  wire [35:0] trace_data;
  picorv32 dut (
    .clk(clk), .resetn(vif.resetn), .trap(vif.trap),
    .mem_valid(vif.mem_valid), .mem_instr(vif.mem_instr), .mem_ready(vif.mem_ready),
    .mem_addr(vif.mem_addr), .mem_wdata(vif.mem_wdata), .mem_wstrb(vif.mem_wstrb), .mem_rdata(vif.mem_rdata),
    .mem_la_read(mem_la_read), .mem_la_write(mem_la_write), .mem_la_addr(mem_la_addr),
    .mem_la_wdata(mem_la_wdata), .mem_la_wstrb(mem_la_wstrb),
    .pcpi_valid(pcpi_valid), .pcpi_insn(pcpi_insn), .pcpi_rs1(pcpi_rs1), .pcpi_rs2(pcpi_rs2),
    .pcpi_wr(1'b0), .pcpi_rd(32'b0), .pcpi_wait(1'b0), .pcpi_ready(1'b0),
    .irq(32'b0), .eoi(eoi), .trace_valid(trace_valid), .trace_data(trace_data));
  initial begin
    uvm_config_db#(virtual pico_if)::set(uvm_root::get(), "*", "vif", vif);
    run_test("pico_test");
  end
endmodule
