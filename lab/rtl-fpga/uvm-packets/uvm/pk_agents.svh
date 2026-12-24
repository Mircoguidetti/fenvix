// The agents of today's bench with the packets behind them: same names, same ports, same messages, but nothing here runs at every cycle.
// The bit numbers of the errors are those of rtl/pk_tile.sv and rtl/pk_slave.sv.
class pk_rec;                               // one record, as pk_next gives it
  int kind, agent, cycle, opcode, param, size, source, address, req_cycle, flags, words;
  bit [511:0] data;
  bit [63:0]  mask;
  longint     err;
  bit [319:0] text;
  function bit next();
    kind = pk_next(agent, cycle, opcode, param, size, source, address, req_cycle, flags, words, data, mask, err, text);
    return kind != 0;
  endfunction
endclass

class pk_tile_monitor extends tile_monitor;
  `uvm_component_utils(pk_tile_monitor)
  int told = -1;                            // cycle of the last message about an old request
  function new(string name, uvm_component parent); super.new(name, parent); endfunction
  function void build_phase(uvm_phase phase);     // no interface to the chip
    if (!uvm_config_db#(bench_cfg)::get(this, "", "cfg", cfg)) `uvm_fatal("CFG", "missing cfg")
    if (!uvm_config_db#(virtual bench_if)::get(this, "", "bif", bif)) `uvm_fatal("CFG", "missing bif")
  endfunction
  task run_phase(uvm_phase phase); endtask
  function int open_requests(); return open_n[core + 2]; endfunction
  function void counters();
    stats_t s = stats[core + 2];
    requests = s.requests; longest_quiet = s.longest; upgrades = s.upgrades; gives = s.gives; windows = 32'(s.windows);
  endfunction
  function void take(pk_rec r);
    tile_txn t;
    if (r.kind == 5) begin errors(r); return; end
    t = tile_txn::type_id::create("t");
    t.core = core; t.cycle = r.cycle; t.opcode = 3'(r.opcode); t.size = 3'(r.size); t.address = r.address;
    t.has_data = r.flags[0];
    t.data = r.flags[0] ? r.data : '0;
    t.from = NONE; t.to = NONE;
    case (r.kind)
      1: begin
        t.kind = GIVE;
        case (r.param)                      // TtoB, TtoN, BtoN, TtoT, BtoB, NtoN
          0: begin t.from = WRITE; t.to = READ;  end
          1: t.from = WRITE;
          2: t.from = READ;
          3: begin t.from = WRITE; t.to = WRITE; end
          4: begin t.from = READ;  t.to = READ;  end
          default: ;
        endcase
      end
      2: begin t.kind = GRANT; t.to = r.flags[1] ? WRITE : READ; end
      default: t.kind = UNCACHED;
    endcase
    ap.write(t);
  endfunction
  function void say(int cycle, string s); `uvm_error("PROTOCOL", $sformatf("%s, cycle %0d: %s", who, cycle, s)) endfunction
  function void errors(pk_rec r);
    text_t x = text_t'(r.text[$bits(text_t)-1:0]);
    for (int i = 0; i < 40; i++) if (r.err[i])
      case (i)
        0:  say(r.cycle, $sformatf("B: opcode %0d is not Probe", x.b_op));
        1:  say(r.cycle, $sformatf("B: Probe with param %0d", x.b_param));
        2:  say(r.cycle, $sformatf("B: address %08h, size %0d", x.b_addr, x.b_size));
        3:  say(r.cycle, $sformatf("B: second Probe of %08h while the first is open", x.b_addr));
        4:  say(r.cycle, $sformatf("A: address %08h, size %0d", x.a_addr, x.a_size));
        5:  say(r.cycle, $sformatf("A: source %0d used again while open", x.a_src));
        6:  say(r.cycle, $sformatf("A: Acquire with param %0d", x.a_param));
        7:  say(r.cycle, $sformatf("A: Acquire of size %0d", x.a_size));
        8:  say(r.cycle, "A: control changed inside a burst");
        9:  say(r.cycle, "A: corrupt");
        10: say(r.cycle, $sformatf("C: opcode %0d", x.c_op));
        11: say(r.cycle, $sformatf("C: param %0d", x.c_param));
        12: say(r.cycle, $sformatf("C: address %08h, size %0d", x.c_addr, x.c_size));
        13: say(r.cycle, $sformatf("C: ProbeAck of %08h without a Probe", x.c_addr));
        14: say(r.cycle, $sformatf("C: source %0d used again while open", x.c_src));
        15: say(r.cycle, "C: control changed inside a burst");
        16: say(r.cycle, "C: corrupt");
        17: say(r.cycle, $sformatf("C: core keeps more than the Probe of %08h allows", x.c_block));
        18: say(r.cycle, "D: ReleaseAck without a Release");
        19: say(r.cycle, "D: ReleaseAck of another size");
        20: say(r.cycle, $sformatf("D: opcode %0d, source %0d, without a request", x.d_op, x.d_src));
        21: say(r.cycle, "D: answer of another size");
        22: say(r.cycle, "D: a write needs AccessAck");
        23: say(r.cycle, "D: a read needs AccessAckData");
        24: say(r.cycle, "D: a hint needs HintAck");
        25: say(r.cycle, "D: an Acquire needs Grant or GrantData");
        26: say(r.cycle, $sformatf("D: Grant with param %0d", x.d_param));
        27: say(r.cycle, $sformatf("D: write permission asked for %08h, not given", x.d_block));
        28: say(r.cycle, $sformatf("D: Grant of %08h without data", x.d_block));
        29: say(r.cycle, $sformatf("D: sink %0d used again while open", x.d_sink));
        30: say(r.cycle, "D: denied");
        31: say(r.cycle, "D: control changed inside a burst");
        32: say(r.cycle, "D: corrupt");
        33: say(r.cycle, $sformatf("E: GrantAck for sink %0d without a Grant", x.e_sink));
        34: `uvm_error("TRAFFIC", $sformatf("%s: no request from cycle %0d to %0d%s", who, x.window_from, r.cycle, x.started ? "" : ", and none before"))
        35, 36, 37, 38: if (told != r.cycle) begin     // one message a check, like today: also while the last requests drain
          told = r.cycle;
          too_old(x.age_channel == 1 ? "A" : x.age_channel == 2 ? "B" : x.age_channel == 3 ? "C" : "D", x.age_addr, x.age_since);
        end
        default: `uvm_error("CAPACITY", $sformatf("%s, cycle %0d: more Probes open than the logic can follow", who, r.cycle))
      endcase
  endfunction
endclass

class pk_slave_monitor extends slave_monitor;
  `uvm_component_utils(pk_slave_monitor)
  int id;                                   // 0 memory, 1 mmio
  function new(string name, uvm_component parent); super.new(name, parent); endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    id = who == "mmio";
  endfunction
  task run_phase(uvm_phase phase); endtask
  function int open_requests(); return open_n[id]; endfunction
  function void counters();
    requests = stats[id].requests; longest_quiet = stats[id].longest; windows = 32'(stats[id].windows);
  endfunction
  function void take(pk_rec r);
    tl_req t;
    if (r.kind == 5) begin errors(r); return; end
    t = tl_req::type_id::create("r");
    t.opcode = 3'(r.opcode); t.param = 3'(r.param); t.size = 3'(r.size); t.source = 4'(r.source); t.address = r.address; t.cycle = r.req_cycle;
    for (int i = 0; i < r.words; i++) begin t.data.push_back(r.data[64*i +: 64]); t.mask.push_back(r.mask[8*i +: 8]); end
    done_ap.write(t);
  endfunction
  function void say(int cycle, string s); `uvm_error("PROTOCOL", $sformatf("%s, cycle %0d: %s", who, cycle, s)) endfunction
  function void errors(pk_rec r);
    text_t x = text_t'(r.text[$bits(text_t)-1:0]);
    for (int i = 0; i < 12; i++) if (r.err[i])
      case (i)
        0:  say(r.cycle, $sformatf("opcode %0d on channel A", x.a_op));
        1:  say(r.cycle, $sformatf("size %0d", x.a_size));
        2:  say(r.cycle, $sformatf("address %08h not aligned to size %0d", x.a_addr, x.a_size));
        3:  say(r.cycle, $sformatf("source %0d used again while open", x.a_src));
        4:  say(r.cycle, "control changed inside a burst on channel A");
        5:  say(r.cycle, "corrupt on channel A");
        6:  say(r.cycle, $sformatf("mask %02h on opcode %0d, size %0d, address %08h", x.a_mask, x.a_op, x.a_size, x.a_addr));
        7:  say(r.cycle, "answer without a request");
        8:  say(r.cycle, "answer of the wrong kind");
        9:  `uvm_error("TRAFFIC", $sformatf("%s: no request from cycle %0d to %0d%s", who, x.window_from, r.cycle, x.started ? "" : ", and none before"))
        10: too_old("A", x.age_addr, x.age_since);
        default: `uvm_error("CAPACITY", $sformatf("%s, cycle %0d: more requests waiting than the logic can keep", who, r.cycle))
      endcase
  endfunction
endclass

// What UVM decides for the bus in advance: when a_ready is low, and how long each of the next answers waits.
class pk_stim extends tl_rsp;
  `uvm_object_utils(pk_stim)
  bit [63:0] ready[$];                      // 64 cycles each
  int        delay[$];                      // one for each request
  function new(string name = "pk_stim"); super.new(name); endfunction
endclass
class pk_stim_sequence extends uvm_sequence #(tl_rsp);
  `uvm_object_utils(pk_stim_sequence)
  bench_cfg cfg;
  int id;
  function new(string name = "pk_stim_sequence"); super.new(name); endfunction
  task body();
    forever begin
      pk_stim s;
      int words, delays;
      pk_need(id, words, delays);
      if (words > 0 || delays > 0) begin
        s = pk_stim::type_id::create("s");
        repeat (words) begin
          bit [63:0] w;
          for (int i = 0; i < 64; i++) w[i] = cfg.stall_pct == 0 || $urandom_range(99, 0) >= cfg.stall_pct;
          s.ready.push_back(w);
        end
        repeat (delays) s.delay.push_back(cfg.max_latency > 0 ? int'($urandom_range(cfg.max_latency, 0)) : 0);
        start_item(s);
        finish_item(s);
      end
      @(pk_sim::ready);
    end
  endtask
endclass
class pk_slave_driver extends slave_driver;
  `uvm_component_utils(pk_slave_driver)
  int id;
  function new(string name, uvm_component parent); super.new(name, parent); endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    id = get_parent().get_name() == "mmio";
  endfunction
  task run_phase(uvm_phase phase);
    forever begin
      tl_rsp a;
      pk_stim s;
      seq_item_port.get_next_item(a);
      if (!$cast(s, a)) `uvm_fatal("CFG", "not a pk_stim")
      foreach (s.ready[i]) pk_give_ready(id, s.ready[i]);
      foreach (s.delay[i]) pk_give_delay(id, s.delay[i]);
      seq_item_port.item_done();
    end
  endtask
endclass
