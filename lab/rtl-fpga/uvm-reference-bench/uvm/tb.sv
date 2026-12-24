// Top of the UVM reference bench. The chip is FnxTop (one clock, one reset), written by prepare.sh for any chip of the family;
// NTILES is its number of cores. The number of agents is chosen at run time with +AGENTS=n.
`timescale 1ns/1ps
module tb;
  import uvm_pkg::*;
  import bench_types::*;
  import bench_pkg::*;
  bit clock;
  always #5 clock = ~clock;

  bench_if    bif (clock);
  tl_slave_if mem (clock);
  tl_slave_if mmio (clock);
  wire tile_tl_t tile_tl [`NTILES];

  // reset and end of the run on the plain mmio module
  initial begin
    repeat (20) @(posedge clock);
    #1 bif.reset = 0;
  end

  // mmio: driven by the UVM agent, or by the plain module below when there is only one agent
  logic        s_busy = 0;
  logic [2:0]  s_op, s_size;
  logic [3:0]  s_source;
  wire         mmio_a_ready  = bif.use_stub ? !s_busy : mmio.a_ready;
  wire         mmio_d_valid  = bif.use_stub ? s_busy  : mmio.d_valid;
  wire [2:0]   mmio_d_opcode = bif.use_stub ? {2'b0, s_op == 3'd4} : mmio.d_opcode;
  wire [2:0]   mmio_d_size   = bif.use_stub ? s_size : mmio.d_size;
  wire [3:0]   mmio_d_source = bif.use_stub ? s_source : mmio.d_source;
  always @(posedge clock)
    if (bif.reset) s_busy <= 0;
    else if (bif.use_stub) begin
      if (s_busy && mmio.d_ready) s_busy <= 0;
      if (!s_busy && mmio.a_valid) begin
        s_busy <= 1; s_op <= mmio.a_opcode; s_size <= mmio.a_size; s_source <= mmio.a_source;
        if (mmio.a_opcode < 3'd2) begin
          bif.stub_result <= 1;
          if (mmio.a_address == MMIO_BASE) begin bif.stub_done <= 1; bif.stub_code <= mmio.a_data[31:0]; end
        end
      end
    end

  assign mmio.a_address[31] = 1'b0;
  FnxTop dut (
    `include "tiles_connect.svh"
    .clock(clock), .reset(bif.reset),
    .mem_tl_0_a_ready(mem.a_ready), .mem_tl_0_a_valid(mem.a_valid), .mem_tl_0_a_bits_opcode(mem.a_opcode),
    .mem_tl_0_a_bits_param(mem.a_param), .mem_tl_0_a_bits_size(mem.a_size), .mem_tl_0_a_bits_source(mem.a_source),
    .mem_tl_0_a_bits_address(mem.a_address), .mem_tl_0_a_bits_mask(mem.a_mask), .mem_tl_0_a_bits_data(mem.a_data),
    .mem_tl_0_a_bits_corrupt(mem.a_corrupt),
    .mem_tl_0_d_ready(mem.d_ready), .mem_tl_0_d_valid(mem.d_valid), .mem_tl_0_d_bits_opcode(mem.d_opcode),
    .mem_tl_0_d_bits_param(mem.d_param), .mem_tl_0_d_bits_size(mem.d_size), .mem_tl_0_d_bits_source(mem.d_source),
    .mem_tl_0_d_bits_sink(mem.d_sink), .mem_tl_0_d_bits_denied(mem.d_denied), .mem_tl_0_d_bits_data(mem.d_data),
    .mem_tl_0_d_bits_corrupt(mem.d_corrupt),
    .mmio_tl_0_a_ready(mmio_a_ready), .mmio_tl_0_a_valid(mmio.a_valid), .mmio_tl_0_a_bits_opcode(mmio.a_opcode),
    .mmio_tl_0_a_bits_param(mmio.a_param), .mmio_tl_0_a_bits_size(mmio.a_size), .mmio_tl_0_a_bits_source(mmio.a_source),
    .mmio_tl_0_a_bits_address(mmio.a_address[30:0]), .mmio_tl_0_a_bits_mask(mmio.a_mask), .mmio_tl_0_a_bits_data(mmio.a_data),
    .mmio_tl_0_a_bits_corrupt(mmio.a_corrupt),
    .mmio_tl_0_d_ready(mmio.d_ready), .mmio_tl_0_d_valid(mmio_d_valid), .mmio_tl_0_d_bits_opcode(mmio_d_opcode),
    .mmio_tl_0_d_bits_param(2'b0), .mmio_tl_0_d_bits_size(mmio_d_size), .mmio_tl_0_d_bits_source(mmio_d_source),
    .mmio_tl_0_d_bits_sink(1'b0), .mmio_tl_0_d_bits_denied(1'b0), .mmio_tl_0_d_bits_data(64'b0), .mmio_tl_0_d_bits_corrupt(1'b0));

  for (genvar k = 0; k < `NTILES; k++) begin : g_tile
    tile_if vif (clock);
    assign vif.tl = tile_tl[k];
    initial uvm_config_db#(virtual tile_if)::set(uvm_root::get(), "*", $sformatf("tile%0d", k), vif);
  end

`ifdef FAULTY_CHIP
  initial begin
    void'($value$plusargs("FAULT=%d", fnx_fault_pkg::sel));
    void'($value$plusargs("FAULT_NTH=%d", fnx_fault_pkg::nth));
  end
  final $display("FAULT %0d applied %0d times", fnx_fault_pkg::sel, fnx_fault_pkg::hits);
`endif

  initial begin
    int agents = 0;
    no_name_check quiet = new();
    uvm_coreservice_t cs = uvm_coreservice_t::get();
    cs.set_component_visitor(quiet);
    void'($value$plusargs("AGENTS=%d", agents));
    bif.use_stub = agents == 1;
    uvm_config_db#(virtual bench_if)::set(uvm_root::get(), "*", "bif", bif);
    uvm_config_db#(virtual tl_slave_if)::set(uvm_root::get(), "uvm_test_top.env.mem*", "vif", mem);
    uvm_config_db#(virtual tl_slave_if)::set(uvm_root::get(), "uvm_test_top.env.mmio*", "vif", mmio);
    uvm_config_db#(int)::set(uvm_root::get(), "*", "ntiles", `NTILES);
    run_test("bench_test");
  end
endmodule
