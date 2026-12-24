package bench_types;
  `include "tile_tl.svh"
  localparam logic [31:0] RAM_BASE  = 32'h8000_0000;
  localparam logic [31:0] RAM_BYTES = 32'h0002_0000;     // the memory the chip knows (ROM device tree): 128 KiB
  localparam logic [31:0] MMIO_BASE = 32'h6000_0000;
endpackage
