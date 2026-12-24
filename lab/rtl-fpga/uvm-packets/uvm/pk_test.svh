// The test of today's bench, woken only at the stops of the logic. Same end, same messages.
class pk_test extends logged_test;
  `uvm_component_utils(pk_test)
  pk_rec r;
  function new(string name, uvm_component parent); super.new(name, parent); endfunction
  function void build_phase(uvm_phase phase);
    slave_monitor::type_id::set_type_override(pk_slave_monitor::get_type());
    slave_driver::type_id::set_type_override(pk_slave_driver::get_type());
    tile_monitor::type_id::set_type_override(pk_tile_monitor::get_type());
    own_driver = 0;
    super.build_phase(phase);
    r = new;
  endfunction
  function bit quit();                      // the run is over at the last error allowed, also in the middle of a stop
    uvm_report_server server = uvm_report_server::get_server();
    return server.get_max_quit_count() > 0 && server.get_quit_count() >= server.get_max_quit_count();
  endfunction
  function void deliver();
    pk_slave_monitor s;
    pk_tile_monitor t;
    while (!quit() && r.next()) begin
      op_log::cycle = r.cycle;
      if (r.agent < 2) begin void'($cast(s, r.agent == 0 ? env.mem.mon : env.mmio.mon)); s.take(r); end
      else begin void'($cast(t, env.tile[r.agent - 2].mon)); t.take(r); end
    end
  endfunction
  function void counters();
    pk_slave_monitor s;
    pk_tile_monitor t;
    void'($cast(s, env.mem.mon)); s.counters();
    if (env.mmio != null) begin void'($cast(s, env.mmio.mon)); s.counters(); end
    foreach (env.tile[i]) begin void'($cast(t, env.tile[i].mon)); t.counters(); end
  endfunction
  task run_phase(uvm_phase phase);
    pk_stim_sequence rs = pk_stim_sequence::type_id::create("rs"), ms = pk_stim_sequence::type_id::create("ms");
    int unsigned seen, stop;
    phase.raise_objection(this);
    rs.cfg = cfg; rs.id = 0; ms.cfg = cfg; ms.id = 1;
    pk_run(cfg.max_cycles + 1, 0);              // that is when today's test gives up
    if (env.mmio == null) pk_fill_from_table(1);
    fork
      rs.start(env.mem.sqr);
      if (env.mmio != null) ms.start(env.mmio.sqr);
    join_none
    forever begin
      @(pk_sim::ready);
      if (env.mmio == null) pk_fill_from_table(1);
      deliver();
      seen = pk_sim::cycle;
      if (cfg.agents == 1 && pk_sim::stub_done) begin env.sb.done = 1; env.sb.code = pk_sim::stub_code; end
      if (env.sb.done || env.abort()) break;
      if (seen > cfg.max_cycles) begin
        `uvm_error("TIMEOUT", $sformatf("test not finished after %0d cycles, %0d requests open", seen, env.open_requests()))
        break;
      end
    end
    `uvm_info("END", $sformatf("%s at cycle %0d", env.sb.done ? "test finished" : "stopped", seen), UVM_NONE)
    if (env.sb.done) begin
      stop = seen + cfg.drain;
      pk_run(stop, 1);
      while (env.open_requests() != 0 && seen < stop) begin @(pk_sim::ready); deliver(); seen = pk_sim::cycle; end
      if (env.open_requests() != 0) `uvm_error("PROTOCOL", $sformatf("%0d requests still open %0d cycles after the end", env.open_requests(), cfg.drain))
    end
    counters();
    phase.drop_objection(this);
  endtask
endclass
