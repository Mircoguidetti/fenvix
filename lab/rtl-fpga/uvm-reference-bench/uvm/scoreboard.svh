`uvm_analysis_imp_decl(_tile)
`uvm_analysis_imp_decl(_mem)
`uvm_analysis_imp_decl(_mmio)

// Coherence, data and results (checks 2, 3 and 4 of the plan). Protocol and traffic are checked by the monitors.
class scoreboard extends uvm_scoreboard;
  `uvm_component_utils(scoreboard)
  uvm_analysis_imp_tile #(tile_txn, scoreboard) tile_imp;
  uvm_analysis_imp_mem  #(tl_req, scoreboard)   mem_imp;
  uvm_analysis_imp_mmio #(tl_req, scoreboard)   mmio_imp;
  bench_cfg cfg;
  traffic_model model;
  ram_model ram;
  slave_monitor mem_mon;                    // told to stop watching at the first result
  tile_monitor tile_mon[$];
  block_t last[2048];                       // last value written to each block, as far as the watched cores show it
  perm_e  perm[][2048];                     // the most each watched core can hold: clean blocks are dropped without a word
  bit     got[int];                         // results received, by core (index 'cores' = total)
  bit     done = 0;
  bit [31:0] code = 0;
  int unsigned n_coherence = 0, n_data = 0, n_data_shared = 0, n_data_reread = 0, n_writeback = 0, n_result = 0;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    tile_imp = new("tile_imp", this); mem_imp = new("mem_imp", this); mmio_imp = new("mmio_imp", this);
  endfunction
  function void start_of_simulation_phase(uvm_phase phase);
    perm = new[cfg.watched];
    foreach (last[i]) last[i] = ram.block(32'(i * 64));
  endfunction

  // the last value is known only if every core that can write the block is watched
  function bit known(bit [31:0] a);
    int h = model.owner(a);
    if (traffic_model::is_code(a) || h == -2) return 1;
    return h == -1 ? cfg.watched == cfg.cores : h < cfg.watched;
  endfunction
  function void compare(string what, bit [31:0] a, block_t seen, int unsigned cycle);
    if (model.owner(a) == -1 && !traffic_model::is_code(a)) n_data_shared++;
    if (seen !== last[a[16:6]])
      `uvm_error("DATA", $sformatf("%s, cycle %0d, block %08h: %0128h, last written %0128h", what, cycle, a, seen, last[a[16:6]]))
  endfunction

  function void write_tile(tile_txn t);
    int b = int'(t.address[16:6]);
    string who = $sformatf("core %0d", t.core);
    if (!ram_model::inside_ram(t.address)) return;     // ROM, mmio, interrupt controller
    case (t.kind)
      GIVE: begin
        n_coherence++;
        if (t.from > perm[t.core][b])
          `uvm_error("COHERENCE", $sformatf("%s, cycle %0d: gives back %08h as %s, but had at most %s", who, t.cycle, t.address, t.from.name(), perm[t.core][b].name()))
        if (t.has_data) last[b] = t.data;
        perm[t.core][b] = t.to;
      end
      GRANT: begin
        n_coherence++;
        for (int u = 0; u < cfg.watched; u++)
          if (u != t.core && perm[u][b] != NONE && (t.to == WRITE || perm[u][b] == WRITE))
            `uvm_error("COHERENCE", $sformatf("%s, cycle %0d: gets %08h to %s while core %0d can still %s it", who, t.cycle, t.address, t.to.name(), u, perm[u][b].name()))
        if (t.has_data && known(t.address)) begin
          n_data++;
          if (model.owner(t.address) >= 0 && t.data != 0) n_data_reread++;     // private blocks start at 0: this one was written before
          compare(who, t.address, t.data, t.cycle);
        end
        perm[t.core][b] = t.to;
      end
      UNCACHED: if (t.opcode == 3'd4 && t.size == 6 && known(t.address)) begin n_data++; compare({who, " (instructions)"}, t.address, t.data, t.cycle); end
    endcase
  endfunction

  function void write_mem(tl_req r);
    block_t d;
    if (!ram_model::inside_ram(r.address)) begin
      `uvm_error("DATA", $sformatf("memory bus: address %08h is outside the memory", r.address))
      return;
    end
    if (!r.is_put() || r.size != 6 || !known(r.address)) return;
    foreach (r.data[i]) d[64*i +: 64] = r.data[i];
    n_writeback++;
    compare("write to memory", r.address, d, r.cycle);
  endfunction

  function void write_mmio(tl_req r);
    int h = int'(r.address - MMIO_BASE) / 8 - 1;
    bit [63:0] want;
    if (!r.is_put()) begin `uvm_error("RESULT", $sformatf("read of %08h: the program never reads mmio", r.address)) return; end
    if (done) begin `uvm_error("RESULT", $sformatf("write to %08h after the end of the test", r.address)) return; end
    if (r.address == MMIO_BASE) begin done = 1; code = r.data[0][31:0]; return; end
    if (r.address < MMIO_BASE || h > cfg.cores || r.address[2:0] != 0 || r.mask[0] != 8'hff) begin
      `uvm_error("RESULT", $sformatf("unexpected write to %08h", r.address)) return;
    end
    if (got.exists(h)) `uvm_error("RESULT", $sformatf("second result of core %0d", h))
    got[h] = 1; n_result++;
    mem_mon.watching = 0;
    foreach (tile_mon[i]) if (tile_mon[i].core == h) tile_mon[i].watching = 0;
    want = h == cfg.cores ? model.total() : model.result(h);
    if (r.data[0] != want)
      `uvm_error("RESULT", $sformatf("%s: %016h, expected %016h", h == cfg.cores ? "total" : $sformatf("core %0d", h), r.data[0], want))
  endfunction

  function int unsigned least_windows();    // windows checked by the agent that checked fewest; mmio has none, it is quiet until the end
    int unsigned n = mem_mon.windows;
    foreach (tile_mon[i]) if (tile_mon[i].windows < n) n = tile_mon[i].windows;
    return n;
  endfunction

  function void check_phase(uvm_phase phase);
    super.check_phase(phase);
    if (!done) return;                      // already an error of the test
    if (code != 1) `uvm_error("RESULT", $sformatf("test finished with code %0d", code))
    if (cfg.agents >= 2 && got.num() != cfg.cores + 1) `uvm_error("RESULT", $sformatf("%0d results, expected %0d", got.num(), cfg.cores + 1))
    // a check that was on and never ran is an error
    if (least_windows() == 0) `uvm_error("TRAFFIC", $sformatf("an agent never completed a window of %0d cycles: more laps or a smaller +WINDOW", cfg.window))
    if (cfg.watched > 0 && (n_data == 0 || n_coherence == 0)) `uvm_error("TRAFFIC", "coherence and data checks never ran")
    if (cfg.watched > 0 && n_data_reread == 0) `uvm_error("TRAFFIC", "no core read back private data written before")
    if (n_writeback == 0 && cfg.watched > 0) `uvm_error("TRAFFIC", "no write to memory was checked")
  endfunction
  function void report_phase(uvm_phase phase);
    `uvm_info("CHECKS", $sformatf("protocol on | coherence %s (%0d) | data %s (%0d, shared %0d, private read back %0d, write-backs %0d) | results %s (%0d) | traffic on (%0d windows)",
      cfg.watched > 1 ? "on" : cfg.watched == 1 ? "one core only" : "off", n_coherence,
      cfg.watched == cfg.cores ? "private and shared" : cfg.watched > 0 ? "private only" : "off", n_data, n_data_shared, n_data_reread, n_writeback,
      cfg.agents >= 2 ? "on" : "off", n_result, least_windows()), UVM_NONE)
  endfunction
endclass
