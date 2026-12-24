// Today's bench with one thing corrected: it sleeps while nothing happens on the ports. Everything else is the code of
// uvm-reference-bench/uvm. This gain belongs to a well written bench, not to the packets, so it is measured apart.
// An interface (fx_if) wakes a monitor only when a channel moves, and every 256 cycles for the ages.
interface fx_if #(parameter int W = 1) (input logic clock, reset, fire, input logic [W-1:0] now);
  bit           act = 0;                    // changes after an edge with something to look at
  bit           wake = 0;                   // changes when cycle 'wake_at' is reached
  bit [W-1:0]   v;                          // the port as it was at that edge
  int unsigned  n = 0, wake_at = 0;
  always @(posedge clock) begin
    n <= n + 1;
    if (!reset && (fire || (n + 1) % 256 == 0)) begin act <= ~act; v <= now; end
    if (n + 1 == wake_at) wake <= ~wake;
  end
endinterface

// a_ready from words of 64 cycles, two of them in turn
interface fx_ready_if (input logic clock, reset);
  bit [63:0]   word [2];
  bit          half = 0;                    // the word in use; when it changes the other one can be drawn
  int unsigned n = 0;
  logic        ready = 0;
  wire  [31:0] m = n + 1;
  always @(posedge clock) begin n <= m; half <= m[6]; ready <= word[m[6]][m[5:0]] & ~reset; end
endinterface

package pk_pkg;
  import uvm_pkg::*;
  import bench_types::*;
  import bench_pkg::*;
`ifndef uvm_component_utils
  `include "uvm_macros.svh"
`endif
  `include "pk_log.svh"

  typedef struct packed {
    logic a_fire, d_fire;  logic [2:0] a_opcode, a_param, a_size;  logic [3:0] a_source;  logic [31:0] a_address;  logic [7:0] a_mask;
    logic [63:0] a_data;  logic a_corrupt;  logic [2:0] d_opcode, d_size;  logic [3:0] d_source;
  } bus_t;
  typedef virtual fx_if #($bits(tile_tl_t)) tile_fx;
  typedef virtual fx_if #($bits(bus_t)) bus_fx;
  event look;                               // the test has something to decide

  // the traffic windows are worked out when the monitor wakes instead of at every cycle
  class fx_tile_monitor extends tile_monitor;
    `uvm_component_utils(fx_tile_monitor)
    tile_fx fx;
    static fx_tile_monitor all[$];
    bit seen = 0;
    function new(string name, uvm_component parent); super.new(name, parent); all.push_back(this); endfunction
    function void build_phase(uvm_phase phase);
      if (!uvm_config_db#(bench_cfg)::get(this, "", "cfg", cfg)) `uvm_fatal("CFG", "missing cfg")
      if (!uvm_config_db#(virtual bench_if)::get(this, "", "bif", bif)) `uvm_fatal("CFG", "missing bif")
      if (!uvm_config_db#(tile_fx)::get(this, "", $sformatf("tile%0d", core), fx)) `uvm_fatal("CFG", "missing fx")
    endfunction
    function void windows_before(int unsigned cycle);
      while (watching && win_start + cfg.window < cycle) begin
        int unsigned e = win_start + cfg.window;
        windows++;
        if (win_reqs == 0) begin
          `uvm_error("TRAFFIC", $sformatf("%s: no request from cycle %0d to %0d%s", who, win_start, e, started ? "" : ", and none before"))
          if (e - last_req > longest_quiet) longest_quiet = e - last_req;
          watching = 0;
        end
        win_start = e; win_reqs = 0;
      end
    endfunction
    task run_phase(uvm_phase phase); endtask
    function void look_now();
      tile_tl_t v = fx.v;
      windows_before(bif.cycle);
      if (v.b_valid && v.b_ready) channel_b(v);
      if (v.a_valid && v.a_ready) channel_a(v);
      if (v.c_valid && v.c_ready) channel_c(v);
      if (v.d_valid && v.d_ready) channel_d(v);
      if (v.e_valid && v.e_ready) channel_e(v);
      traffic_check();
      if (bif.cycle % 256 == 0) begin ages(); if (abort) -> look; end
    endfunction
  endclass

  class fx_slave_monitor extends slave_monitor;
    `uvm_component_utils(fx_slave_monitor)
    bus_fx fx, clk;                         // clk: changes when any of the ports does
    static fx_slave_monitor all[$];
    bit seen = 0;
    tl_req r, q;
    int a_left = 0, d_left = 0;
    function new(string name, uvm_component parent); super.new(name, parent); all.push_back(this); endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if (!uvm_config_db#(bus_fx)::get(this, "", who, fx) || !uvm_config_db#(bus_fx)::get(this, "", "limit", clk)) `uvm_fatal("CFG", "missing fx")
    endfunction
    function void windows_before(int unsigned cycle);
      while (watching && win_start + cfg.window < cycle) begin
        int unsigned e = win_start + cfg.window;
        windows++;
        if (win_reqs == 0) begin
          `uvm_error("TRAFFIC", $sformatf("%s: no request from cycle %0d to %0d%s", who, win_start, e, started ? "" : ", and none before"))
          if (e - last_req > longest_quiet) longest_quiet = e - last_req;
          watching = 0;
        end
        win_start = e; win_reqs = 0;
      end
    endfunction
    static function void all_windows(int unsigned cycle);     // before somebody is told to stop watching
      foreach (all[i]) all[i].windows_before(cycle);
      foreach (fx_tile_monitor::all[i]) fx_tile_monitor::all[i].windows_before(cycle);
    endfunction
    // One process wakes the monitors that have something to look at, in the order of today's bench: buses, then cores
    task run_phase(uvm_phase phase);
      if (this != all[0]) return;
      forever begin
        @(clk.act);
        foreach (all[i]) if (all[i].fx.act != all[i].seen) begin all[i].seen = all[i].fx.act; all[i].look_now(); end
        foreach (fx_tile_monitor::all[i])
          if (fx_tile_monitor::all[i].fx.act != fx_tile_monitor::all[i].seen) begin
            fx_tile_monitor::all[i].seen = fx_tile_monitor::all[i].fx.act; fx_tile_monitor::all[i].look_now();
          end
      end
    endtask
    // the body of slave_monitor::run_phase, on the copy of the port that woke it
    function void look_now();
      bit [7:0] lanes;
      bus_t v = fx.v;
      begin
        windows_before(bif.cycle);
        if (v.a_fire) begin
          if (a_left == 0) begin
            r = tl_req::type_id::create("r");
            r.opcode = v.a_opcode; r.param = v.a_param; r.size = v.a_size; r.source = v.a_source; r.address = v.a_address;
            saw_request();
            if (!(r.opcode inside {3'd0, 3'd1, 3'd4})) bad($sformatf("opcode %0d on channel A", r.opcode));
            if (r.size > 6) bad($sformatf("size %0d", r.size));
            if ((r.address & ((32'd1 << r.size) - 1)) != 0) bad($sformatf("address %08h not aligned to size %0d", r.address, r.size));
            if (open.exists(int'(r.source))) bad($sformatf("source %0d used again while open", r.source));
            a_left = r.is_put() ? tl_req::beats(4'(r.size)) : 1;
          end else if (v.a_opcode != r.opcode || v.a_size != r.size || v.a_source != r.source || v.a_address != r.address)
            bad("control changed inside a burst on channel A");
          if (v.a_corrupt) bad("corrupt on channel A");
          lanes = r.size >= 3 ? 8'hff : 8'((1 << (1 << r.size)) - 1) << r.address[2:0];
          if (r.opcode == 3'd1 ? (v.a_mask & ~lanes) != 0 : v.a_mask != lanes)
            bad($sformatf("mask %02h on opcode %0d, size %0d, address %08h", v.a_mask, r.opcode, r.size, r.address));
          r.data.push_back(v.a_data); r.mask.push_back(v.a_mask);
          a_left--;
          if (a_left == 0) begin
            r.cycle = bif.cycle;
            open[int'(r.source)] = r;
            req_ap.write(r);
          end
        end
        if (v.d_fire) begin
          if (d_left == 0) begin
            if (!open.exists(int'(v.d_source))) begin bad("answer without a request"); return; end
            q = open[int'(v.d_source)];
            d_left = q.is_put() ? 1 : tl_req::beats(4'(q.size));
            if (v.d_opcode != (q.is_put() ? 3'd0 : 3'd1) || v.d_size != q.size) bad("answer of the wrong kind");
          end
          d_left--;
          if (d_left == 0) begin
            open.delete(int'(q.source));
            if (who == "mmio") all_windows(bif.cycle);
            done_ap.write(q);
            if (who == "mmio") -> look;
          end
        end
        traffic_check();
        if (bif.cycle % 256 == 0)
          foreach (open[s]) if (bif.cycle - open[s].cycle > cfg.max_open) begin too_old("A", open[s].address, open[s].cycle); -> look; break; end
      end
    endfunction
  endclass

  // a_ready is drawn for 64 cycles at a time and shifted out by the interface; the wait of an answer is one wake-up, not one for each cycle
  class fx_slave_driver extends slave_driver;
    `uvm_component_utils(fx_slave_driver)
    virtual fx_ready_if rdy;
    bus_fx fx;
    int id, drawn = 0;                      // drawn: words of 64 cycles
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      id = get_parent().get_name() == "mmio";
      if (!uvm_config_db#(virtual fx_ready_if)::get(this, "", $sformatf("ready%0d", id), rdy)) `uvm_fatal("CFG", "missing ready")
      if (!uvm_config_db#(bus_fx)::get(this, "", get_parent().get_name(), fx)) `uvm_fatal("CFG", "missing fx")
    endfunction
    function bit [63:0] draw();
      for (int i = 0; i < 64; i++) draw[i] = cfg.stall_pct == 0 || $urandom_range(99, 0) >= cfg.stall_pct;
      draw = stim_table::word(id, drawn++, draw);
    endfunction
    task run_phase(uvm_phase phase);
      fork
        begin
          rdy.word[0] = draw();
          rdy.word[1] = draw();
          forever begin @(rdy.half); rdy.word[~rdy.half] = draw(); end
        end
        answers();
      join
    endtask
    task answers();
      tl_rsp a;
      vif.cb.d_valid <= 0; vif.cb.d_param <= 0; vif.cb.d_sink <= 0; vif.cb.d_denied <= 0; vif.cb.d_corrupt <= 0;
      forever begin
        seq_item_port.get_next_item(a);
        if (bif.cycle < a.ready_cycle) begin fx.wake_at = a.ready_cycle; @(fx.wake); end
        foreach (a.data[i]) begin
          vif.cb.d_valid <= 1; vif.cb.d_opcode <= a.opcode; vif.cb.d_size <= a.size; vif.cb.d_source <= a.source;
          vif.cb.d_data <= a.data[i];
          do @(fx.act); while (!fx.v[$bits(bus_t)-2]);       // d_fire
        end
        vif.cb.d_valid <= 0;
        seq_item_port.item_done();
      end
    endtask
  endclass

  class fixed_test extends logged_test;
    `uvm_component_utils(fixed_test)
    bus_fx clk;                             // wakes the test at the cycle limit
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    function void build_phase(uvm_phase phase);
      slave_monitor::type_id::set_type_override(fx_slave_monitor::get_type());
      slave_driver::type_id::set_type_override(fx_slave_driver::get_type());
      tile_monitor::type_id::set_type_override(fx_tile_monitor::get_type());
      own_driver = 0;
      super.build_phase(phase);
      if (!uvm_config_db#(bus_fx)::get(this, "", "limit", clk)) `uvm_fatal("CFG", "missing clk")
    endfunction
    task run_phase(uvm_phase phase);
      ram_sequence rs = ram_sequence::type_id::create("rs");
      mmio_sequence ms = mmio_sequence::type_id::create("ms");
      int unsigned stop;
      phase.raise_objection(this);
      rs.cfg = cfg; rs.ram = ram; ms.cfg = cfg;
      clk.wake_at = cfg.max_cycles + 1;
      fork
        rs.start(env.mem.sqr);
        if (env.mmio != null) ms.start(env.mmio.sqr);
        forever begin @(clk.wake); -> look; end
        if (cfg.agents == 1) begin @(posedge bif.stub_result); fx_slave_monitor::all_windows(bif.cycle + 1); env.mem.mon.watching = 0; end
        if (cfg.agents == 1) begin @(posedge bif.stub_done); -> look; end
      join_none
      forever begin
        @(look);
        #0;                                 // the other monitors of this cycle first
        if (cfg.agents == 1 && bif.stub_done) begin env.sb.done = 1; env.sb.code = bif.stub_code; end
        if (env.sb.done || env.abort()) break;
        if (bif.cycle > cfg.max_cycles) begin
          `uvm_error("TIMEOUT", $sformatf("test not finished after %0d cycles, %0d requests open", bif.cycle, env.open_requests()))
          break;
        end
      end
      fx_slave_monitor::all_windows(bif.cycle + 1);
      `uvm_info("END", $sformatf("%s at cycle %0d", env.sb.done ? "test finished" : "stopped", bif.cycle), UVM_NONE)
      if (env.sb.done) begin
        stop = bif.cycle + cfg.drain;
        while (env.open_requests() != 0 && bif.cycle < stop) @(posedge bif.clock);
        if (env.open_requests() != 0) `uvm_error("PROTOCOL", $sformatf("%0d requests still open %0d cycles after the end", env.open_requests(), cfg.drain))
      end
      phase.drop_objection(this);
    endtask
  endclass
endpackage
