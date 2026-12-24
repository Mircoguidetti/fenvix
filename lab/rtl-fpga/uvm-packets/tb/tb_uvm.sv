// UVM alone, fed with the packets of a run (+PACKETS_FROM=FILE, written with +TRACE by tb_pk.sv): no chip, no logic and no clock of the chip
// in the program. It works as it would behind the shell: one call that ends at the next stop, then UVM. The whole run is work of the
// host, so its time is U, without the difference between two long runs.
`timescale 1ns/1ps
module tb;
  import uvm_pkg::*;
  import bench_types::*;
  import bench_pkg::*;
  import pk_sim::*;
  import pk_pkg::*;
  bit         no_clock = 0;
  bench_if    bif (no_clock);
  tl_slave_if mem (no_clock);
  initial begin
    string file;
    int stub, code, at, bus, what, addr;
    longint data, t;
    bif.reset = 0;
    if (!$value$plusargs("PACKETS_FROM=%s", file) || pk_feed_open(file) == 0) begin $display("missing +PACKETS_FROM"); $finish; end
    if ($value$plusargs("STIM=%s", file) && pk_table(file) == 0) begin $display("BAD STIM TABLE %s", file); $finish; end
    #5;
    while (pk_pull(bus, what, addr, data) != 0);
    t = pk_clock();
    while (pk_feed(at, stub, code, pk_sim::open_n, pk_sim::stats) != 0) begin
      pk_sim::cycle = at; pk_sim::stub_done = stub[0]; pk_sim::stub_code = code;
      -> pk_sim::ready;
      #1;
      while (pk_pull(bus, what, addr, data) != 0);     // towards the logic: thrown away
      pk_uvm_time(pk_clock() - t);
      t = pk_clock();
      #1;
    end
    $display("FEED ENDED BEFORE UVM");
    $finish;
  end
  final pk_report(int'(pk_sim::cycle));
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
