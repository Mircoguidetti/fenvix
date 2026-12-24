// UVM checks component names with a regular expression that needs DPI; without DPI every name with a digit gives a warning.
class no_name_check extends uvm_visitor #(uvm_component);
  function new(string name = "no_name_check"); super.new(name); endfunction
  virtual function void visit(uvm_component node); endfunction
endclass

class bench_env extends uvm_env;
  `uvm_component_utils(bench_env)
  bench_cfg cfg;
  ram_model ram;
  traffic_model model;
  slave_agent mem, mmio;
  tile_agent tile[$];
  scoreboard sb;
  function new(string name, uvm_component parent); super.new(name, parent); endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(bench_cfg)::get(this, "", "cfg", cfg)) `uvm_fatal("CFG", "missing cfg")
    mem = slave_agent::type_id::create("mem", this);
    if (cfg.agents >= 2) mmio = slave_agent::type_id::create("mmio", this);
    for (int k = 0; k < cfg.watched; k++) begin
      tile_agent a = tile_agent::type_id::create($sformatf("tile%0d", k), this);
      a.core = k;
      tile.push_back(a);
    end
    sb = scoreboard::type_id::create("sb", this);
    sb.cfg = cfg; sb.ram = ram; sb.model = model;
  endfunction
  function void connect_phase(uvm_phase phase);
    mem.mon.done_ap.connect(sb.mem_imp);
    sb.mem_mon = mem.mon;
    if (mmio != null) begin mmio.mon.done_ap.connect(sb.mmio_imp); mmio.mon.watching = 0; end   // mmio is quiet until the end
    foreach (tile[i]) begin tile[i].mon.ap.connect(sb.tile_imp); sb.tile_mon.push_back(tile[i].mon); end
  endfunction
  function int open_requests();
    int n = mem.mon.open_requests() + (mmio != null ? mmio.mon.open_requests() : 0);
    foreach (tile[i]) n += tile[i].mon.open_requests();
    return n;
  endfunction
  function bit abort();
    if (mem.mon.abort || (mmio != null && mmio.mon.abort)) return 1;
    foreach (tile[i]) if (tile[i].mon.abort) return 1;
    return 0;
  endfunction
endclass

class bench_test extends uvm_test;
  `uvm_component_utils(bench_test)
  bench_cfg cfg;
  bench_env env;
  ram_model ram;
  traffic_model model;
  virtual bench_if bif;
  function new(string name, uvm_component parent); super.new(name, parent); endfunction
  function void build_phase(uvm_phase phase);
    string file;
    super.build_phase(phase);
    begin
      uvm_report_server server = uvm_report_server::get_server();
      server.set_max_quit_count(50);         // a broken chip can give thousands of errors
    end
    cfg = bench_cfg::type_id::create("cfg");
    if (!uvm_config_db#(int)::get(this, "", "ntiles", cfg.ntiles)) `uvm_fatal("CFG", "missing ntiles")
    if (!uvm_config_db#(virtual bench_if)::get(this, "", "bif", bif)) `uvm_fatal("CFG", "missing bif")
    cfg.read_plusargs();
    ram = ram_model::type_id::create("ram");
    if (!$value$plusargs("PROGRAM=%s", file)) `uvm_fatal("CFG", "missing +PROGRAM=file.hex")
    ram.load(file);
    cfg.cores = int'(ram.w['hfc0 / 8]); cfg.laps = int'(ram.w['hfc8 / 8]);
    if (cfg.cores != cfg.ntiles) `uvm_fatal("CFG", $sformatf("program for %0d cores, chip with %0d", cfg.cores, cfg.ntiles))
    model = traffic_model::type_id::create("model");
    model.cores = cfg.cores; model.laps = cfg.laps;
    uvm_config_db#(bench_cfg)::set(this, "*", "cfg", cfg);
    env = bench_env::type_id::create("env", this);
    env.cfg = cfg; env.ram = ram; env.model = model;
  endfunction

  task run_phase(uvm_phase phase);
    ram_sequence rs = ram_sequence::type_id::create("rs");
    mmio_sequence ms = mmio_sequence::type_id::create("ms");
    int unsigned stop;
    phase.raise_objection(this);
    rs.cfg = cfg; rs.ram = ram; ms.cfg = cfg;
    fork
      rs.start(env.mem.sqr);
      if (env.mmio != null) ms.start(env.mmio.sqr);
    join_none
    forever begin
      @(posedge bif.clock);
      if (cfg.agents == 1) begin
        if (bif.stub_result) env.mem.mon.watching = 0;
        if (bif.stub_done) begin env.sb.done = 1; env.sb.code = bif.stub_code; end
      end
      if (env.sb.done || env.abort()) break;
      if (bif.cycle > cfg.max_cycles) begin
        `uvm_error("TIMEOUT", $sformatf("test not finished after %0d cycles, %0d requests open", bif.cycle, env.open_requests()))
        break;
      end
    end
    `uvm_info("END", $sformatf("%s at cycle %0d", env.sb.done ? "test finished" : "stopped", bif.cycle), UVM_NONE)
    if (env.sb.done) begin                  // the write that ends the test is itself still open: let everything close
      stop = bif.cycle + cfg.drain;
      while (env.open_requests() != 0 && bif.cycle < stop) @(posedge bif.clock);
      if (env.open_requests() != 0) `uvm_error("PROTOCOL", $sformatf("%0d requests still open %0d cycles after the end", env.open_requests(), cfg.drain))
    end
    phase.drop_objection(this);
  endtask

  function void check_phase(uvm_phase phase);
    super.check_phase(phase);
    if (env.sb.done)
      foreach (env.tile[i]) if (env.tile[i].mon.gives == 0) `uvm_error("TRAFFIC", $sformatf("core %0d gave no block back", i))
  endfunction
  function void report_phase(uvm_phase phase);
    string s = $sformatf("agents %0d, cores %0d, laps %0d | requests: memory %0d", cfg.agents, cfg.cores, cfg.laps, env.mem.mon.requests);
    int unsigned quiet = 0, upgrades = 0;
    if (env.mmio != null) s = {s, $sformatf(", mmio %0d", env.mmio.mon.requests)};
    foreach (env.tile[i]) begin
      s = {s, $sformatf(", core %0d %0d (%0d back)", i, env.tile[i].mon.requests, env.tile[i].mon.gives)};
      upgrades += env.tile[i].mon.upgrades;
      if (env.tile[i].mon.longest_quiet > quiet) quiet = env.tile[i].mon.longest_quiet;
    end
    `uvm_info("REQUESTS", $sformatf("%s | reader to writer: %0d", s, upgrades), UVM_NONE)
    `uvm_info("QUIET", $sformatf("longest silence: memory %0d cycles, cores %0d; window %0d", env.mem.mon.longest_quiet, quiet, cfg.window), UVM_NONE)
    if (env.mem.mon.longest_quiet > quiet) quiet = env.mem.mon.longest_quiet;
    if (env.sb.done && 2 * quiet > cfg.window)
      `uvm_warning("QUIET", $sformatf("+WINDOW=%0d is less than twice the longest silence, use at least %0d", cfg.window, 2 * quiet))
  endfunction
endclass
