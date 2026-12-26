// UVM attached to the engine: the chip and pk_logic run in another program (attach_engine.cpp) and here there is no chip, no logic and no clock.
// The classes are those of uvm-packets, not changed. One turn: what UVM decided goes to the engine, the chip runs up to the next stop, UVM works.
`timescale 1ns/1ps
module tb;
  import uvm_pkg::*;
  import bench_types::*;
  import bench_pkg::*;
  import pk_types::*;
  import pk_sim::*;
  import pk_pkg::*;
  import "DPI-C" function int    attach_open(string path, int agents, int tiles, int max_open, int window, int fault, int every, int sums, int ring_sums, int wait_ms);
  import "DPI-C" function void   attach_word(int address, longint data);
  import "DPI-C" function int    attach_reset(int cycles);
  import "DPI-C" function int    attach_stop(output int cycle, output int stub_done, output int stub_code, output int open_n [130], output stats_t stats [130]);
  import "DPI-C" function int    attach_close(int cycles);
  import "DPI-C" function string attach_error();
  bit         no_clock = 0;
  bench_if    bif (no_clock);
  tl_slave_if mem (no_clock);
  bit [63:0]  image [8192];
  import "DPI-C" function void   attach_quit(int code);
  task automatic broken(); `uvm_fatal("LINK", attach_error()) wait (0); endtask       // the simulation ends at this instant
  initial begin
    string file, path;
    int    agents = 0, max_open = 100000, window = 50000, fault = -1, every = 0, sums = 1, ring_sums = 1, wait_ms = 60000, stub, code, at;
    bif.reset = 0;
    if (!$value$plusargs("SOCKET=%s", path) || !$value$plusargs("PROGRAM=%s", file)) begin $display("missing +SOCKET or +PROGRAM"); $finish; end
    $readmemh(file, image);
    void'($value$plusargs("AGENTS=%d", agents));
    void'($value$plusargs("MAX_OPEN=%d", max_open));
    void'($value$plusargs("WINDOW=%d", window));
    void'($value$plusargs("FAULT=%d", fault));          // -1: the program of the engine is the good chip, without that input
    void'($value$plusargs("STOP_EVERY=%d", every));     // more stops than needed: every n cycles, or -n: after 1 to n cycles
    void'($value$plusargs("SUMS=%d", sums));
    void'($value$plusargs("RINGSUM=%d", ring_sums));    // 0: the sums of the rings are not read
    void'($value$plusargs("WAIT_MS=%d", wait_ms));
    if ($value$plusargs("STIM=%s", file) && pk_table(file) == 0) begin $display("BAD STIM TABLE %s", file); $finish; end
    #5;                                                 // UVM has started and has drawn the first stalls
    if (attach_open(path, agents, `NTILES, max_open, window, fault, every, sums, ring_sums, wait_ms) == 0) broken();
    for (int i = 0; i < 8192; i++) if (image[i] != 0) attach_word(i, image[i]);
    if (attach_reset(20) == 0) broken();
    forever begin
      if (attach_stop(at, stub, code, pk_sim::open_n, pk_sim::stats) == 0) broken();
      pk_sim::cycle = at; pk_sim::stub_done = stub[0]; pk_sim::stub_code = code;
      -> pk_sim::ready;
      #2;
    end
  end
  final if (attach_close(int'(pk_sim::cycle)) == 0) begin $display("LINK CLOSED BADLY: %s", attach_error()); attach_quit(5); end      // never exit 0
  initial begin
    no_name_check quiet = new();
    uvm_coreservice_t cs = uvm_coreservice_t::get();
    cs.set_component_visitor(quiet);
    bif.use_stub = 0;
    uvm_config_db#(virtual bench_if)::set(uvm_root::get(), "*", "bif", bif);
    uvm_config_db#(virtual tl_slave_if)::set(uvm_root::get(), "uvm_test_top.env.*", "vif", mem);
    uvm_config_db#(int)::set(uvm_root::get(), "*", "ntiles", `NTILES);
    run_test("pk_test");
  end
endmodule
