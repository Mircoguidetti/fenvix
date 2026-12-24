// Interfaces of the UVM reference bench. As in the bench of G0: outputs of the chip are read just before the clock edge,
// inputs are written just after it.

// One external TileLink bus of the chip (mem_tl_0 or mmio_tl_0): two channels, A out of the chip and D into it.
interface tl_slave_if (input logic clock);
  logic        a_valid, a_ready, a_corrupt, d_valid, d_ready, d_sink, d_denied, d_corrupt;
  logic [2:0]  a_opcode, a_param, a_size, d_opcode, d_size;
  logic [1:0]  d_param;
  logic [3:0]  a_source, d_source;
  logic [31:0] a_address;
  logic [7:0]  a_mask;
  logic [63:0] a_data, d_data;
  clocking cb @(posedge clock);
    default input #1 output #1;
    input  a_valid, a_opcode, a_param, a_size, a_source, a_address, a_mask, a_data, a_corrupt, d_ready;
    output a_ready, d_valid, d_opcode, d_param, d_size, d_source, d_sink, d_denied, d_data, d_corrupt;
  endclocking
  // what the bench itself drives, read back by the monitor
  clocking mon @(posedge clock);
    default input #1;
    input a_valid, a_ready, a_opcode, a_param, a_size, a_source, a_address, a_mask, a_data, a_corrupt,
          d_valid, d_ready, d_opcode, d_param, d_size, d_source, d_denied, d_data, d_corrupt;
  endclocking
endinterface

// The TileLink port of one core, five channels, only to look at.
interface tile_if (input logic clock);
  import bench_types::*;
  tile_tl_t tl;
  clocking mon @(posedge clock);
    default input #1;
    input tl;
  endclocking
endinterface

// Clock, reset, cycle number, and what the plain mmio module reports when there is no mmio agent.
interface bench_if (input logic clock);
  logic        reset = 1;
  int unsigned cycle = 0;
  logic        use_stub = 0;              // 1: the plain module answers on mmio (one agent only)
  logic        stub_result = 0;           // first result of a core seen
  logic        stub_done = 0;
  logic [31:0] stub_code = 0;
  always @(posedge clock) cycle <= cycle + 1;
endinterface
