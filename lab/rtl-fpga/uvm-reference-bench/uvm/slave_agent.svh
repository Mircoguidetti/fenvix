// Active agent for one external bus of the chip: the chip asks on channel A, the agent answers on channel D.
// Answers are in request order: Parendi's memory (TLRAM) promises that order, so the chip may rely on it.
class tl_req extends uvm_sequence_item;
  bit [2:0]  opcode, param, size;
  bit [3:0]  source;
  bit [31:0] address;
  bit [63:0] data[$];
  bit [7:0]  mask[$];
  int unsigned cycle;                       // when the request was complete
  `uvm_object_utils(tl_req)
  function new(string name = "tl_req"); super.new(name); endfunction
  function bit is_put(); return opcode inside {3'd0, 3'd1}; endfunction
  static function int beats(bit [3:0] size); return size > 3 ? 1 << (size - 3) : 1; endfunction
endclass

class tl_rsp extends uvm_sequence_item;
  bit [2:0]  opcode, size;
  bit [3:0]  source;
  bit [63:0] data[$];                       // one entry per beat
  int unsigned ready_cycle;                 // not before this cycle
  `uvm_object_utils(tl_rsp)
  function new(string name = "tl_rsp"); super.new(name); endfunction
endclass

// Shared by all monitors: traffic windows (check 5) and the age of open requests.
virtual class bench_monitor extends uvm_monitor;
  bench_cfg cfg;
  virtual bench_if bif;
  string who;                               // name used in messages
  int unsigned requests = 0;
  bit watching = 1;                         // cleared when this agent may go quiet
  bit abort = 0;                            // a request never closed: the run must stop
  int unsigned longest_quiet = 0;
  int unsigned windows = 0;                 // windows checked
  protected int unsigned last_req, win_start, win_reqs = 0;
  protected bit started = 0;
  function new(string name, uvm_component parent); super.new(name, parent); endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(bench_cfg)::get(this, "", "cfg", cfg)) `uvm_fatal("CFG", "missing cfg")
    if (!uvm_config_db#(virtual bench_if)::get(this, "", "bif", bif)) `uvm_fatal("CFG", "missing bif")
  endfunction
  function void saw_request();
    if (started && watching && bif.cycle - last_req > longest_quiet) longest_quiet = bif.cycle - last_req;
    if (!started) win_start = bif.cycle;
    started = 1; last_req = bif.cycle; requests++; win_reqs++;
  endfunction
  function void traffic_check();            // once per cycle
    if (!watching) return;
    if (bif.cycle - win_start < cfg.window) return;
    windows++;
    if (win_reqs == 0) begin
      `uvm_error("TRAFFIC", $sformatf("%s: no request from cycle %0d to %0d%s", who, win_start, bif.cycle,
                 started ? "" : ", and none before"))
      if (bif.cycle - last_req > longest_quiet) longest_quiet = bif.cycle - last_req;
      watching = 0;                         // one message is enough
    end
    win_start = bif.cycle; win_reqs = 0;
  endfunction
  function void too_old(string channel, bit [31:0] address, int unsigned since);
    `uvm_error("TIMEOUT", $sformatf("%s: request on channel %s, address %08h, open since cycle %0d", who, channel, address, since))
    abort = 1;
  endfunction
  pure virtual function int open_requests();
endclass

class slave_monitor extends bench_monitor;
  `uvm_component_utils(slave_monitor)
  virtual tl_slave_if vif;
  uvm_analysis_port #(tl_req) req_ap;       // complete requests, to the sequencer
  uvm_analysis_port #(tl_req) done_ap;      // answered requests, to the scoreboard
  tl_req open[int];                         // by source
  function new(string name, uvm_component parent);
    super.new(name, parent);
    req_ap = new("req_ap", this); done_ap = new("done_ap", this);
  endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual tl_slave_if)::get(this, "", "vif", vif)) `uvm_fatal("CFG", "missing vif")
  endfunction
  function int open_requests(); return open.num(); endfunction
  function void bad(string s); `uvm_error("PROTOCOL", $sformatf("%s, cycle %0d: %s", who, bif.cycle, s)) endfunction

  task run_phase(uvm_phase phase);
    tl_req r, q;
    int a_left = 0, d_left = 0;
    bit [7:0] lanes;
    forever begin
      @(vif.mon);
      if (bif.reset) continue;
      if (vif.mon.a_valid && vif.mon.a_ready) begin
        if (a_left == 0) begin
          r = tl_req::type_id::create("r");
          r.opcode = vif.mon.a_opcode; r.param = vif.mon.a_param; r.size = vif.mon.a_size;
          r.source = vif.mon.a_source; r.address = vif.mon.a_address;
          saw_request();
          if (!(r.opcode inside {3'd0, 3'd1, 3'd4})) bad($sformatf("opcode %0d on channel A", r.opcode));
          if (r.size > 6) bad($sformatf("size %0d", r.size));
          if ((r.address & ((32'd1 << r.size) - 1)) != 0) bad($sformatf("address %08h not aligned to size %0d", r.address, r.size));
          if (open.exists(int'(r.source))) bad($sformatf("source %0d used again while open", r.source));
          a_left = r.is_put() ? tl_req::beats(4'(r.size)) : 1;
        end else if (vif.mon.a_opcode != r.opcode || vif.mon.a_size != r.size || vif.mon.a_source != r.source
                     || vif.mon.a_address != r.address)
          bad("control changed inside a burst on channel A");
        if (vif.mon.a_corrupt) bad("corrupt on channel A");
        // bytes of this beat that the request covers: PutFullData and Get must name them all, PutPartialData only some of them
        lanes = r.size >= 3 ? 8'hff : 8'((1 << (1 << r.size)) - 1) << r.address[2:0];
        if (r.opcode == 3'd1 ? (vif.mon.a_mask & ~lanes) != 0 : vif.mon.a_mask != lanes)
          bad($sformatf("mask %02h on opcode %0d, size %0d, address %08h", vif.mon.a_mask, r.opcode, r.size, r.address));
        r.data.push_back(vif.mon.a_data); r.mask.push_back(vif.mon.a_mask);
        a_left--;
        if (a_left == 0) begin
          r.cycle = bif.cycle;
          open[int'(r.source)] = r;
          req_ap.write(r);
        end
      end
      if (vif.mon.d_valid && vif.mon.d_ready) begin
        if (d_left == 0) begin
          if (!open.exists(int'(vif.mon.d_source))) begin bad("answer without a request"); continue; end
          q = open[int'(vif.mon.d_source)];
          d_left = q.is_put() ? 1 : tl_req::beats(4'(q.size));
          if (vif.mon.d_opcode != (q.is_put() ? 3'd0 : 3'd1) || vif.mon.d_size != q.size) bad("answer of the wrong kind");
        end
        d_left--;
        if (d_left == 0) begin open.delete(int'(q.source)); done_ap.write(q); end
      end
      traffic_check();
      if (bif.cycle % 256 == 0)
        foreach (open[s]) if (bif.cycle - open[s].cycle > cfg.max_open) begin too_old("A", open[s].address, open[s].cycle); break; end
    end
  endtask
endclass

class slave_sequencer extends uvm_sequencer #(tl_rsp);
  `uvm_component_utils(slave_sequencer)
  uvm_tlm_analysis_fifo #(tl_req) requests;
  function new(string name, uvm_component parent);
    super.new(name, parent);
    requests = new("requests", this);
  endfunction
endclass

// Answers every request of the chip, for ever. Subclasses say what the device holds.
virtual class slave_sequence extends uvm_sequence #(tl_rsp);
  `uvm_declare_p_sequencer(slave_sequencer)
  bench_cfg cfg;
  function new(string name = "slave_sequence"); super.new(name); endfunction
  pure virtual function void put(tl_req r);
  pure virtual function void get(tl_req r, tl_rsp a);
  task body();
    tl_req r;
    tl_rsp a;
    forever begin
      p_sequencer.requests.get(r);
      a = tl_rsp::type_id::create("a");
      a.size = r.size; a.source = r.source;
      a.ready_cycle = r.cycle + (cfg.max_latency > 0 ? $urandom_range(cfg.max_latency, 0) : 0);
      if (r.is_put()) begin put(r); a.opcode = 0; a.data.push_back(0); end
      else begin a.opcode = 1; get(r, a); end
      start_item(a);
      finish_item(a);
    end
  endtask
endclass

class ram_sequence extends slave_sequence;
  `uvm_object_utils(ram_sequence)
  ram_model ram;
  function new(string name = "ram_sequence"); super.new(name); endfunction
  function void put(tl_req r);
    foreach (r.data[i]) begin
      bit [31:0] a = r.address + 32'(8 * i);
      if (ram_model::inside_ram(a))
        for (int b = 0; b < 8; b++) if (r.mask[i][b]) ram.w[a[16:3]][8*b +: 8] = r.data[i][8*b +: 8];
    end
  endfunction
  function void get(tl_req r, tl_rsp a);
    for (int i = 0; i < tl_req::beats(4'(r.size)); i++) begin
      bit [31:0] x = r.address + 32'(8 * i);
      a.data.push_back(ram_model::inside_ram(x) ? ram.w[x[16:3]] : 64'h0);
    end
  endfunction
endclass

// mmio holds nothing: writes are looked at by the scoreboard, reads give 0.
class mmio_sequence extends slave_sequence;
  `uvm_object_utils(mmio_sequence)
  function new(string name = "mmio_sequence"); super.new(name); endfunction
  function void put(tl_req r); endfunction
  function void get(tl_req r, tl_rsp a);
    for (int i = 0; i < tl_req::beats(4'(r.size)); i++) a.data.push_back(0);
  endfunction
endclass

class slave_driver extends uvm_driver #(tl_rsp);
  `uvm_component_utils(slave_driver)
  bench_cfg cfg;
  virtual bench_if bif;
  virtual tl_slave_if vif;
  function new(string name, uvm_component parent); super.new(name, parent); endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(bench_cfg)::get(this, "", "cfg", cfg)) `uvm_fatal("CFG", "missing cfg")
    if (!uvm_config_db#(virtual bench_if)::get(this, "", "bif", bif)) `uvm_fatal("CFG", "missing bif")
    if (!uvm_config_db#(virtual tl_slave_if)::get(this, "", "vif", vif)) `uvm_fatal("CFG", "missing vif")
  endfunction
  task run_phase(uvm_phase phase);
    fork
      forever begin
        @(vif.cb);
        vif.cb.a_ready <= !bif.reset && (cfg.stall_pct == 0 || $urandom_range(99, 0) >= cfg.stall_pct);
      end
      answers();
    join
  endtask
  task answers();
    tl_rsp a;
    vif.cb.d_valid <= 0; vif.cb.d_param <= 0; vif.cb.d_sink <= 0; vif.cb.d_denied <= 0; vif.cb.d_corrupt <= 0;
    forever begin
      seq_item_port.get_next_item(a);
      while (bif.cycle < a.ready_cycle) @(vif.cb);
      foreach (a.data[i]) begin
        vif.cb.d_valid <= 1; vif.cb.d_opcode <= a.opcode; vif.cb.d_size <= a.size; vif.cb.d_source <= a.source;
        vif.cb.d_data <= a.data[i];
        do @(vif.mon); while (!(vif.mon.d_valid && vif.mon.d_ready));
      end
      vif.cb.d_valid <= 0;
      seq_item_port.item_done();
    end
  endtask
endclass

class slave_agent extends uvm_agent;
  `uvm_component_utils(slave_agent)
  slave_monitor mon;
  slave_driver drv;
  slave_sequencer sqr;
  function new(string name, uvm_component parent); super.new(name, parent); endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    mon = slave_monitor::type_id::create("mon", this);
    mon.who = get_name();
    drv = slave_driver::type_id::create("drv", this);
    sqr = slave_sequencer::type_id::create("sqr", this);
  endfunction
  function void connect_phase(uvm_phase phase);
    drv.seq_item_port.connect(sqr.seq_item_export);
    mon.req_ap.connect(sqr.requests.analysis_export);
  endfunction
endclass
