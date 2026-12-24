// Everything that can be changed from the command line. Defaults are for the 3x3.
class bench_cfg extends uvm_object;
  `uvm_object_utils(bench_cfg)
  int ntiles;                      // cores of the chip
  int agents;                      // +AGENTS: 1 memory, 2 memory and mmio, n: also cores 0 to n-3
  int cores, laps;                 // read from the program image
  int max_latency = 20;            // +MEM_LAT: a memory answer waits 0 to this many cycles
  int stall_pct = 10;              // +STALL: how often a_ready is low, per cent
  int unsigned window = 50000;     // +WINDOW: every working agent sees at least one request in each window of this many cycles.
                                   // At least twice the longest silence of the good chip: 24,889 cycles on the 5x5 with 3 laps
  int unsigned max_open = 100000;  // +MAX_OPEN: oldest age of an open request, in cycles
  int unsigned max_cycles = 2000000; // +MAX_CYCLES
  int unsigned drain = 5000;       // +DRAIN: cycles left to close open requests after "test finished"
  int watched;                     // cores watched = agents - 2
  function new(string name = "bench_cfg"); super.new(name); endfunction
  function void read_plusargs();
    if (!$value$plusargs("AGENTS=%d", agents)) `uvm_fatal("CFG", "missing +AGENTS=n")
    void'($value$plusargs("MEM_LAT=%d", max_latency));
    void'($value$plusargs("STALL=%d", stall_pct));
    void'($value$plusargs("WINDOW=%d", window));
    void'($value$plusargs("MAX_OPEN=%d", max_open));
    void'($value$plusargs("MAX_CYCLES=%d", max_cycles));
    void'($value$plusargs("DRAIN=%d", drain));
    if (agents < 1 || agents > ntiles + 2)
      `uvm_fatal("CFG", $sformatf("+AGENTS=%0d, this chip takes 1 to %0d", agents, ntiles + 2))
    if (stall_pct < 0 || stall_pct > 90 || max_latency < 0 || window == 0) `uvm_fatal("CFG", "+STALL is 0-90, +MEM_LAT 0 or more, +WINDOW 1 or more")
    watched = agents > 2 ? agents - 2 : 0;
  endfunction
endclass

typedef bit [511:0] block_t;     // one 64-byte cache block

// The memory behind mem_tl_0: 128 KiB, loaded from +PROGRAM.
class ram_model extends uvm_object;
  `uvm_object_utils(ram_model)
  bit [63:0] w[16384];
  function new(string name = "ram_model"); super.new(name); endfunction
  function void load(string file);
    bit [63:0] img[8192];
    $readmemh(file, img);
    foreach (img[i]) w[i] = img[i];
  endfunction
  static function bit inside_ram(bit [31:0] a); return a >= RAM_BASE && a < RAM_BASE + RAM_BYTES; endfunction
  function block_t block(bit [31:0] a);
    block_t b;
    for (int i = 0; i < 8; i++) b[64*i +: 64] = w[{a[16:6], 3'(i)}];
    return b;
  endfunction
endclass
