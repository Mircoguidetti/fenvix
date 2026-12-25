// pk_logic with the taps of uvm-packets bound to it, for taps_test.cpp, which writes its registers from outside.
module taps_top import pk_types::*; (input logic clock, input logic push, see, output logic [31:0] cycle);
  import "DPI-C" function void taps_seen(input int open_n [130], input stats_t stats [130]);
  wire bench_types::tile_tl_t t [`NTILES];
  for (genvar i = 0; i < `NTILES; i++) assign t[i] = '0;
  pk_logic u_logic (
    `include "logic_connect.svh"
    .clock, .reset(1'b0), .agents(8'(`NTILES + 2)), .cores(8'(`NTILES)), .max_open(32'h7fffffff), .window(32'd0), .limit(32'd0), .draining(1'b0), .ack(1'b0),
    .mem_a_valid(1'b0), .mem_a_corrupt(1'b0), .mem_d_ready(1'b0), .mmio_a_valid(1'b0), .mmio_a_corrupt(1'b0), .mmio_d_ready(1'b0), .mem_a_opcode(3'd0), .mem_a_param(3'd0), .mem_a_size(3'd0),
    .mmio_a_opcode(3'd0), .mmio_a_param(3'd0), .mmio_a_size(3'd0), .mem_a_source(4'd0), .mmio_a_source(4'd0), .mem_a_address(32'd0), .mmio_a_address(32'd0), .mem_a_mask(8'd0), .mmio_a_mask(8'd0),
    .mem_a_data(64'd0), .mmio_a_data(64'd0), .cycle, .hw_we(1'b0), .hw_mmio(1'b0), .hw_what(2'd0), .hw_addr(14'd0), .hw_data(64'd0), .hr_agent(8'd0), .hr_addr(10'd0));
  always @(push) begin pk_sim::cycle = cycle - 32'd1; pk_sim::push = ~pk_sim::push; end
  always @(see) taps_seen(pk_sim::open_n, pk_sim::stats);     // after the taps have pushed; the clock never moves
endmodule
