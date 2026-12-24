// Top of today's bench corrected (uvm/pk_fixed_pkg.sv) on the replay of a recording. PK_TILES cores can be watched.
`timescale 1ns/1ps
module tb;
  import uvm_pkg::*;
  import bench_types::*;
  import bench_pkg::*;
  import pk_pkg::*;
  bit clock;
  always #5 clock = ~clock;
  bench_if    bif (clock);
  wire        reset = bif.reset;
  initial begin repeat (20) @(posedge clock); #1 bif.reset = 0; end
  wire tile_tl_t tile_tl [`NTILES];

  wire        mem_a_valid, mem_a_corrupt, mem_d_ready, mmio_a_valid, mmio_a_corrupt, mmio_d_ready;
  wire [2:0]  mem_a_opcode, mem_a_param, mem_a_size, mmio_a_opcode, mmio_a_param, mmio_a_size;
  wire [3:0]  mem_a_source, mmio_a_source;
  wire [31:0] mem_a_address, mmio_a_address;
  wire [7:0]  mem_a_mask, mmio_a_mask;
  wire [63:0] mem_a_data, mmio_a_data;
  wire        mem_a_ready, mem_d_valid, mmio_a_ready, mmio_d_valid;
  wire [2:0]  mem_d_opcode, mem_d_size, mmio_d_opcode, mmio_d_size;
  wire [3:0]  mem_d_source, mmio_d_source;
  wire [63:0] mem_d_data;
  assign mmio_a_address[31] = 1'b0;

  FnxTop dut (
    `include "tiles_connect.svh"
    .clock(clock), .reset(reset),
    .mem_tl_0_a_ready(mem_a_ready), .mem_tl_0_a_valid(mem_a_valid), .mem_tl_0_a_bits_opcode(mem_a_opcode),
    .mem_tl_0_a_bits_param(mem_a_param), .mem_tl_0_a_bits_size(mem_a_size), .mem_tl_0_a_bits_source(mem_a_source),
    .mem_tl_0_a_bits_address(mem_a_address), .mem_tl_0_a_bits_mask(mem_a_mask), .mem_tl_0_a_bits_data(mem_a_data),
    .mem_tl_0_a_bits_corrupt(mem_a_corrupt),
    .mem_tl_0_d_ready(mem_d_ready), .mem_tl_0_d_valid(mem_d_valid), .mem_tl_0_d_bits_opcode(mem_d_opcode),
    .mem_tl_0_d_bits_param(2'b0), .mem_tl_0_d_bits_size(mem_d_size), .mem_tl_0_d_bits_source(mem_d_source),
    .mem_tl_0_d_bits_sink(1'b0), .mem_tl_0_d_bits_denied(1'b0), .mem_tl_0_d_bits_data(mem_d_data), .mem_tl_0_d_bits_corrupt(1'b0),
    .mmio_tl_0_a_ready(mmio_a_ready), .mmio_tl_0_a_valid(mmio_a_valid), .mmio_tl_0_a_bits_opcode(mmio_a_opcode),
    .mmio_tl_0_a_bits_param(mmio_a_param), .mmio_tl_0_a_bits_size(mmio_a_size), .mmio_tl_0_a_bits_source(mmio_a_source),
    .mmio_tl_0_a_bits_address(mmio_a_address[30:0]), .mmio_tl_0_a_bits_mask(mmio_a_mask), .mmio_tl_0_a_bits_data(mmio_a_data),
    .mmio_tl_0_a_bits_corrupt(mmio_a_corrupt),
    .mmio_tl_0_d_ready(mmio_d_ready), .mmio_tl_0_d_valid(mmio_d_valid), .mmio_tl_0_d_bits_opcode(mmio_d_opcode),
    .mmio_tl_0_d_bits_param(2'b0), .mmio_tl_0_d_bits_size(mmio_d_size), .mmio_tl_0_d_bits_source(mmio_d_source),
    .mmio_tl_0_d_bits_sink(1'b0), .mmio_tl_0_d_bits_denied(1'b0), .mmio_tl_0_d_bits_data(64'b0), .mmio_tl_0_d_bits_corrupt(1'b0));

  tl_slave_if mem (clock);                  // only the answers go through it
  tl_slave_if mmio (clock);
  fx_ready_if mem_ready (.clock, .reset), mmio_ready (.clock, .reset);
  bus_t       mem_now, mmio_now;
  assign mem_now  = '{mem_a_valid & mem_a_ready, mem_d_valid & mem_d_ready, mem_a_opcode, mem_a_param, mem_a_size, mem_a_source, mem_a_address,
                      mem_a_mask, mem_a_data, mem_a_corrupt, mem_d_opcode, mem_d_size, mem_d_source};
  assign mmio_now = '{mmio_a_valid & mmio_a_ready, mmio_d_valid & mmio_d_ready, mmio_a_opcode, mmio_a_param, mmio_a_size, mmio_a_source, mmio_a_address,
                      mmio_a_mask, mmio_a_data, mmio_a_corrupt, mmio_d_opcode, mmio_d_size, mmio_d_source};
  fx_if #($bits(bus_t)) mem_fx  (.clock, .reset, .fire(mem_now.a_fire | mem_now.d_fire), .now(mem_now));
  fx_if #($bits(bus_t)) mmio_fx (.clock, .reset, .fire(mmio_now.a_fire | mmio_now.d_fire), .now(mmio_now));
  wire [`PK_TILES:0] tile_fire;             // bit PK_TILES is not a core: it keeps the vector alive with no cores
  assign tile_fire[`PK_TILES] = 0;
  fx_if #($bits(bus_t)) limit_fx (.clock, .reset, .fire(mem_now.a_fire | mem_now.d_fire | mmio_now.a_fire | mmio_now.d_fire | (|tile_fire)), .now('0));

  // plain mmio logic for one agent, as in uvm-reference-bench/uvm/tb.sv
  logic        s_busy = 0;
  logic [2:0]  s_op, s_size;
  logic [3:0]  s_source;
  always @(posedge clock)
    if (reset) s_busy <= 0;
    else if (bif.use_stub) begin
      if (s_busy && mmio_d_ready) s_busy <= 0;
      if (!s_busy && mmio_a_valid) begin
        s_busy <= 1; s_op <= mmio_a_opcode; s_size <= mmio_a_size; s_source <= mmio_a_source;
        if (mmio_a_opcode < 3'd2) begin
          bif.stub_result <= 1;
          if (mmio_a_address == MMIO_BASE) begin bif.stub_done <= 1; bif.stub_code <= mmio_a_data[31:0]; end
        end
      end
    end
  assign mem_a_ready   = mem_ready.ready;
  assign mem_d_valid   = mem.d_valid;
  assign mem_d_opcode  = mem.d_opcode;
  assign mem_d_size    = mem.d_size;
  assign mem_d_source  = mem.d_source;
  assign mem_d_data    = mem.d_data;
  assign mmio_a_ready  = bif.use_stub ? !s_busy : mmio_ready.ready;
  assign mmio_d_valid  = bif.use_stub ? s_busy  : mmio.d_valid;
  assign mmio_d_opcode = bif.use_stub ? {2'b0, s_op == 3'd4} : mmio.d_opcode;
  assign mmio_d_size   = bif.use_stub ? s_size : mmio.d_size;
  assign mmio_d_source = bif.use_stub ? s_source : mmio.d_source;
  for (genvar k = 0; k < `PK_TILES; k++) begin : g_tile
    wire tile_tl_t t = tile_tl[k];
    assign tile_fire[k] = (t.a_valid & t.a_ready) | (t.b_valid & t.b_ready) | (t.c_valid & t.c_ready)
                        | (t.d_valid & t.d_ready) | (t.e_valid & t.e_ready);
    fx_if #($bits(tile_tl_t)) fx (.clock, .reset, .now(t), .fire(tile_fire[k]));
    initial uvm_config_db#(tile_fx)::set(uvm_root::get(), "*", $sformatf("tile%0d", k), fx);
  end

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
    uvm_config_db#(bus_fx)::set(uvm_root::get(), "*", "mem", mem_fx);
    uvm_config_db#(bus_fx)::set(uvm_root::get(), "*", "mmio", mmio_fx);
    uvm_config_db#(bus_fx)::set(uvm_root::get(), "*", "limit", limit_fx);
    uvm_config_db#(virtual fx_ready_if)::set(uvm_root::get(), "*", "ready0", mem_ready);
    uvm_config_db#(virtual fx_ready_if)::set(uvm_root::get(), "*", "ready1", mmio_ready);
    uvm_config_db#(int)::set(uvm_root::get(), "*", "ntiles", `NTILES);
    run_test("fixed_test");
  end
endmodule
