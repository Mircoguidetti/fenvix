// The list of operations, written the same way for today's bench and for the packets, and the random choices of today's bench.
//   +OPS=FILE        one line for each operation that reaches the scoreboard, in that order
//   +STIMLOG=PREFIX  the delays drawn by today's bench, in PREFIX.delay
//   +STIM=FILE       stalls and delays from a table instead of the draw (the numbers are drawn all the same)
//   +QUIT=n          errors before the run stops (bench_test says 50)
`uvm_analysis_imp_decl(_ltile)
`uvm_analysis_imp_decl(_lmem)
`uvm_analysis_imp_decl(_lmmio)
class op_log extends uvm_component;
  `uvm_component_utils(op_log)
  uvm_analysis_imp_ltile #(tile_txn, op_log) tile_imp;
  uvm_analysis_imp_lmem  #(tl_req, op_log)   mem_imp;
  uvm_analysis_imp_lmmio #(tl_req, op_log)   mmio_imp;
  virtual bench_if bif;
  static int cycle = -1;                    // set by the packets, which deliver after the fact
  int f;
  function new(string name, uvm_component parent);
    super.new(name, parent);
    tile_imp = new("tile_imp", this); mem_imp = new("mem_imp", this); mmio_imp = new("mmio_imp", this);
  endfunction
  function void write_ltile(tile_txn t);
    $fdisplay(f, "%0d core%0d %s op %0d size %0d %08h %0d>%0d %0d %h", t.cycle, t.core, t.kind.name(), t.opcode, t.size, t.address, t.from, t.to, t.has_data, t.has_data ? t.data : '0);
  endfunction
  function void bus(string who, tl_req r);
    string s = $sformatf("%0d %s op %0d param %0d size %0d source %0d %08h asked %0d", cycle < 0 ? int'(bif.cycle) : cycle, who, r.opcode, r.param, r.size, r.source, r.address, r.cycle);
    foreach (r.data[i]) s = {s, $sformatf(" %h/%h", r.data[i], r.mask[i])};
    $fdisplay(f, "%s", s);
  endfunction
  function void write_lmem(tl_req r);  bus("mem", r);  endfunction
  function void write_lmmio(tl_req r); bus("mmio", r); endfunction
  function void final_phase(uvm_phase phase); $fclose(f); endfunction
endclass

// The table of tb/pk_host.cpp, read here for the two benches without packets.
class stim_table;
  static bit on = 0;
  static bit [63:0] ready[2][$];
  static int delay[2][$], given[2];
  static function void load();
    string file, what, text;
    bit [63:0] x;
    int b, f;
    if (!$value$plusargs("STIM=%s", file)) return;
    f = $fopen(file, "r");
    if (f == 0) `uvm_fatal("CFG", {"cannot read ", file})
    on = 1;
    while ($fscanf(f, "%s %d %s", what, b, text) == 3)
      if (what == "R") begin void'($sscanf(text, "%h", x)); ready[b].push_back(x); end
      else delay[b].push_back(text.atoi());
    $fclose(f);
  endfunction
  static function bit [63:0] word(int b, int n, bit [63:0] drawn); return !on ? drawn : n < ready[b].size() ? ready[b][n] : 0; endfunction
  static function int next_delay(int b, int drawn);
    if (!on) return drawn;
    given[b]++;
    return given[b] <= delay[b].size() ? delay[b][given[b] - 1] : 0;
  endfunction
endclass
class logged_slave_driver extends slave_driver;     // the a_ready loop of slave_driver, with the table
  `uvm_component_utils(logged_slave_driver)
  int id;
  function new(string name, uvm_component parent); super.new(name, parent); endfunction
  task run_phase(uvm_phase phase);
    if (!stim_table::on) begin super.run_phase(phase); return; end
    id = get_parent().get_name() == "mmio";
    fork
      forever begin
        bit r;
        @(vif.cb);
        r = cfg.stall_pct == 0 || $urandom_range(99, 0) >= cfg.stall_pct;
        vif.cb.a_ready <= !bif.reset && stim_table::word(id, bif.cycle / 64, {64{r}})[bif.cycle % 64];
      end
      answers();
    join
  endtask
endclass

class logged_ram_sequence extends ram_sequence;
  `uvm_object_utils(logged_ram_sequence)
  static int f = 0;
  int unsigned asked;
  function new(string name = "logged_ram_sequence"); super.new(name); endfunction
  function void put(tl_req r); super.put(r); asked = r.cycle; endfunction
  function void get(tl_req r, tl_rsp a); super.get(r, a); asked = r.cycle; endfunction
  virtual function void mid_do(uvm_sequence_item this_item);
    tl_rsp a;
    void'($cast(a, this_item));
    a.ready_cycle = asked + stim_table::next_delay(0, a.ready_cycle - asked);
    if (f != 0) $fdisplay(f, "D 0 %0d", a.ready_cycle - asked);
  endfunction
endclass
class logged_mmio_sequence extends mmio_sequence;
  `uvm_object_utils(logged_mmio_sequence)
  int unsigned asked;
  function new(string name = "logged_mmio_sequence"); super.new(name); endfunction
  function void put(tl_req r); super.put(r); asked = r.cycle; endfunction
  function void get(tl_req r, tl_rsp a); super.get(r, a); asked = r.cycle; endfunction
  virtual function void mid_do(uvm_sequence_item this_item);
    tl_rsp a;
    void'($cast(a, this_item));
    a.ready_cycle = asked + stim_table::next_delay(1, a.ready_cycle - asked);
    if (logged_ram_sequence::f != 0) $fdisplay(logged_ram_sequence::f, "D 1 %0d", a.ready_cycle - asked);
  endfunction
endclass

class logged_test extends bench_test;
  `uvm_component_utils(logged_test)
  op_log ops;
  bit own_driver = 1;                       // cleared by the tests that bring another driver
  function new(string name, uvm_component parent); super.new(name, parent); endfunction
  function void build_phase(uvm_phase phase);
    string file;
    int n;
    ram_sequence::type_id::set_type_override(logged_ram_sequence::get_type());
    mmio_sequence::type_id::set_type_override(logged_mmio_sequence::get_type());
    if (own_driver) slave_driver::type_id::set_type_override(logged_slave_driver::get_type());
    stim_table::load();
    super.build_phase(phase);
    if ($value$plusargs("QUIT=%d", n)) begin
      uvm_report_server server = uvm_report_server::get_server();
      server.set_max_quit_count(n);
    end
    if ($value$plusargs("STIMLOG=%s", file)) logged_ram_sequence::f = $fopen({file, ".delay"}, "w");
    if ($value$plusargs("OPS=%s", file)) begin
      ops = op_log::type_id::create("ops", this);
      ops.bif = bif; ops.f = $fopen(file, "w");
    end
  endfunction
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (ops == null) return;
    env.mem.mon.done_ap.connect(ops.mem_imp);
    if (env.mmio != null) env.mmio.mon.done_ap.connect(ops.mmio_imp);
    foreach (env.tile[i]) env.tile[i].mon.ap.connect(ops.tile_imp);
  endfunction
  function void final_phase(uvm_phase phase);
    super.final_phase(phase);
    if (logged_ram_sequence::f != 0) $fclose(logged_ram_sequence::f);
  endfunction
endclass
