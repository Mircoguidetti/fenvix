// Passive agent on the TileLink port of one core. It rebuilds the transactions of the five channels and checks the protocol.
typedef enum { GRANT, GIVE, UNCACHED } tile_kind_e;
typedef enum bit [1:0] { NONE = 0, READ = 1, WRITE = 2 } perm_e;   // TileLink N, B, T

class tile_txn extends uvm_sequence_item;
  tile_kind_e kind;
  int core;
  bit [2:0]  opcode;                        // opcode of the message that made this transaction
  bit [2:0]  size;
  bit [31:0] address;
  perm_e     from, to;                      // GIVE: declared before and after; GRANT: 'to' only
  bit        has_data;
  block_t    data;
  int unsigned cycle;
  `uvm_object_utils(tile_txn)
  function new(string name = "tile_txn"); super.new(name); endfunction
endclass

class tile_monitor extends bench_monitor;
  `uvm_component_utils(tile_monitor)
  virtual tile_if vif;
  int core;
  uvm_analysis_port #(tile_txn) ap;
  int unsigned upgrades = 0;                // Acquire BtoT: from reader to writer
  int unsigned gives = 0;                   // messages on channel C that give a block back (Release, ReleaseData)

  typedef struct { bit [2:0] opcode, param; bit [3:0] size; bit [31:0] address; int unsigned cycle; } open_t;
  open_t open_a[int];                       // by source: requests on A, closed on D
  open_t open_c[int];                       // by source: Release on C, closed by ReleaseAck on D
  open_t open_b[bit [31:0]];                // by address: Probe on B, closed by ProbeAck on C
  open_t open_d[int];                       // by sink: Grant on D, closed by GrantAck on E
  // position inside the current burst of each channel
  int a_beat = 0, c_beat = 0, d_beat = 0;
  open_t a_cur, c_cur, d_req;
  bit [2:0] d_op; bit [3:0] d_size; bit [1:0] d_src, c_src, a_src; bit [2:0] d_sink; bit [1:0] d_param;
  block_t c_data, d_data;
  bit d_ok;

  function new(string name, uvm_component parent); super.new(name, parent); ap = new("ap", this); endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual tile_if)::get(this, "", $sformatf("tile%0d", core), vif))
      `uvm_fatal("CFG", $sformatf("missing interface of core %0d", core))
  endfunction
  function int open_requests(); return open_a.num() + open_b.num() + open_c.num() + open_d.num(); endfunction
  function void bad(string s); `uvm_error("PROTOCOL", $sformatf("%s, cycle %0d: %s", who, bif.cycle, s)) endfunction
  function bit aligned(bit [31:0] a, bit [3:0] size); return (a & ((32'd1 << size) - 1)) == 0; endfunction

  function void send(tile_kind_e kind, open_t m, bit [2:0] opcode, perm_e from, perm_e to, bit has_data, block_t data);
    tile_txn t = tile_txn::type_id::create("t");
    t.kind = kind; t.core = core; t.opcode = opcode; t.size = m.size[2:0]; t.address = m.address;
    t.from = from; t.to = to; t.has_data = has_data; t.data = data; t.cycle = bif.cycle;
    ap.write(t);
  endfunction

  function void channel_a(tile_tl_t v);
    if (a_beat == 0) begin
      a_cur = '{v.a_opcode, v.a_param, v.a_size, v.a_address, bif.cycle};
      a_src = v.a_source;
      saw_request();
      if (v.a_size > 6 || !aligned(v.a_address, v.a_size)) bad($sformatf("A: address %08h, size %0d", v.a_address, v.a_size));
      if (open_a.exists(int'(v.a_source))) bad($sformatf("A: source %0d used again while open", v.a_source));
      if (v.a_opcode == 3'd6 || v.a_opcode == 3'd7) begin        // AcquireBlock, AcquirePerm
        if (v.a_param > 2) bad($sformatf("A: Acquire with param %0d", v.a_param));
        if (v.a_size != 6) bad($sformatf("A: Acquire of size %0d", v.a_size));
        // 'I hold a copy' (BtoT) is not checked: a Probe may take the copy while this request waits in a queue, and that is legal
        if (v.a_param == 2) upgrades++;
      end
      open_a[int'(v.a_source)] = a_cur;
    end else if (v.a_opcode != a_cur.opcode || v.a_size != a_cur.size || v.a_address != a_cur.address || v.a_source != a_src)
      bad("A: control changed inside a burst");
    if (v.a_corrupt) bad("A: corrupt");
    a_beat++;
    if (a_beat == (v.a_opcode < 4 ? tl_req::beats(v.a_size) : 1)) a_beat = 0;
  endfunction

  function void channel_b(tile_tl_t v);
    if (v.b_opcode != 3'd6) begin bad($sformatf("B: opcode %0d is not Probe", v.b_opcode)); return; end
    if (v.b_param > 2) bad($sformatf("B: Probe with param %0d", v.b_param));
    if (v.b_size != 6 || !aligned(v.b_address, v.b_size)) bad($sformatf("B: address %08h, size %0d", v.b_address, v.b_size));
    if (open_b.exists(v.b_address)) bad($sformatf("B: second Probe of %08h while the first is open", v.b_address));
    open_b[v.b_address] = '{v.b_opcode, 3'(v.b_param), v.b_size, v.b_address, bif.cycle};
  endfunction

  function void channel_c(tile_tl_t v);
    bit probe_ack = v.c_opcode inside {3'd4, 3'd5}, has_data = v.c_opcode inside {3'd5, 3'd7};
    perm_e from, to;
    if (c_beat == 0) begin
      c_cur = '{v.c_opcode, v.c_param, v.c_size, v.c_address, bif.cycle};
      c_src = v.c_source; c_data = '0;
      if (!(v.c_opcode inside {[3'd4:3'd7]})) bad($sformatf("C: opcode %0d", v.c_opcode));
      if (v.c_param > 5) bad($sformatf("C: param %0d", v.c_param));
      if (v.c_size != 6 || !aligned(v.c_address, v.c_size)) bad($sformatf("C: address %08h, size %0d", v.c_address, v.c_size));
      if (probe_ack && !open_b.exists(v.c_address)) bad($sformatf("C: ProbeAck of %08h without a Probe", v.c_address));
      if (!probe_ack) begin
        if (open_c.exists(int'(v.c_source))) bad($sformatf("C: source %0d used again while open", v.c_source));
        open_c[int'(v.c_source)] = c_cur;
        gives++;
      end
    end else if (v.c_opcode != c_cur.opcode || v.c_param != c_cur.param || v.c_size != c_cur.size
                 || v.c_address != c_cur.address || v.c_source != c_src)
      bad("C: control changed inside a burst");
    if (v.c_corrupt) bad("C: corrupt");
    if (has_data) c_data[64*(c_beat % 8) +: 64] = v.c_data;
    c_beat++;
    if (c_beat < (has_data ? tl_req::beats(v.c_size) : 1)) return;
    c_beat = 0;
    case (c_cur.param)                      // TtoB, TtoN, BtoN, TtoT, BtoB, NtoN
      0: begin from = WRITE; to = READ;  end
      1: begin from = WRITE; to = NONE;  end
      2: begin from = READ;  to = NONE;  end
      3: begin from = WRITE; to = WRITE; end
      4: begin from = READ;  to = READ;  end
      default: begin from = NONE; to = NONE; end
    endcase
    if (probe_ack && open_b.exists(c_cur.address)) begin
      // the Probe says the most the core may keep: 0 write, 1 read, 2 nothing
      if (to > (open_b[c_cur.address].param == 0 ? WRITE : open_b[c_cur.address].param == 1 ? READ : NONE))
        bad($sformatf("C: core keeps more than the Probe of %08h allows", c_cur.address));
      open_b.delete(c_cur.address);
    end
    send(GIVE, c_cur, c_cur.opcode, from, to, has_data, c_data);
  endfunction

  function void channel_d(tile_tl_t v);
    bit has_data;
    if (d_beat == 0) begin
      d_op = v.d_opcode; d_size = v.d_size; d_src = v.d_source; d_sink = v.d_sink; d_param = v.d_param; d_data = '0; d_ok = 1;
      if (v.d_opcode == 3'd6) begin                              // ReleaseAck
        if (!open_c.exists(int'(v.d_source))) begin bad("D: ReleaseAck without a Release"); d_ok = 0; end
        else begin
          if (open_c[int'(v.d_source)].size != v.d_size) bad("D: ReleaseAck of another size");
          open_c.delete(int'(v.d_source));
        end
      end else if (!open_a.exists(int'(v.d_source))) begin
        bad($sformatf("D: opcode %0d, source %0d, without a request", v.d_opcode, v.d_source)); d_ok = 0;
      end else begin
        d_req = open_a[int'(v.d_source)];
        if (d_req.size != v.d_size) bad("D: answer of another size");
        case (d_req.opcode)
          0, 1: if (v.d_opcode != 0) bad("D: a write needs AccessAck");
          2, 3, 4: if (v.d_opcode != 1) bad("D: a read needs AccessAckData");
          5: if (v.d_opcode != 2) bad("D: a hint needs HintAck");
          default: begin                                         // Acquire
            if (!(v.d_opcode inside {3'd4, 3'd5})) bad("D: an Acquire needs Grant or GrantData");
            if (v.d_param > 1) bad($sformatf("D: Grant with param %0d", v.d_param));
            if (d_req.param != 0 && v.d_param != 0) bad($sformatf("D: write permission asked for %08h, not given", d_req.address));
            if (d_req.opcode == 3'd6 && d_req.param != 2 && v.d_opcode != 3'd5) bad($sformatf("D: Grant of %08h without data", d_req.address));
            if (open_d.exists(int'(v.d_sink))) bad($sformatf("D: sink %0d used again while open", v.d_sink));
            open_d[int'(v.d_sink)] = '{v.d_opcode, 3'(v.d_param), v.d_size, d_req.address, bif.cycle};
          end
        endcase
      end
      if (v.d_denied) bad("D: denied");
    end else if (v.d_opcode != d_op || v.d_size != d_size || v.d_source != d_src || v.d_param != d_param || v.d_sink != d_sink)
      bad("D: control changed inside a burst");
    if (v.d_corrupt) bad("D: corrupt");
    has_data = d_op inside {3'd1, 3'd5};
    if (has_data) d_data[64*(d_beat % 8) +: 64] = v.d_data;
    d_beat++;
    if (d_beat < (has_data ? tl_req::beats(d_size) : 1)) return;
    d_beat = 0;
    if (!d_ok || d_op == 3'd6) return;
    open_a.delete(int'(d_src));
    if (d_op inside {3'd4, 3'd5}) send(GRANT, d_req, d_op, NONE, d_param == 0 ? WRITE : READ, has_data, d_data);
    else send(UNCACHED, d_req, d_req.opcode, NONE, NONE, has_data, d_data);
  endfunction

  function void channel_e(tile_tl_t v);
    if (!open_d.exists(int'(v.e_sink))) bad($sformatf("E: GrantAck for sink %0d without a Grant", v.e_sink));
    else open_d.delete(int'(v.e_sink));
  endfunction

  function void ages();
    foreach (open_a[s]) if (bif.cycle - open_a[s].cycle > cfg.max_open) begin too_old("A", open_a[s].address, open_a[s].cycle); return; end
    foreach (open_c[s]) if (bif.cycle - open_c[s].cycle > cfg.max_open) begin too_old("C", open_c[s].address, open_c[s].cycle); return; end
    foreach (open_b[s]) if (bif.cycle - open_b[s].cycle > cfg.max_open) begin too_old("B", open_b[s].address, open_b[s].cycle); return; end
    foreach (open_d[s]) if (bif.cycle - open_d[s].cycle > cfg.max_open) begin too_old("D", open_d[s].address, open_d[s].cycle); return; end
  endfunction

  task run_phase(uvm_phase phase);
    tile_tl_t v;
    forever begin
      @(vif.mon);
      if (bif.reset) continue;
      v = vif.mon.tl;
      // an answer can come in the same cycle as what it answers: questions first
      if (v.b_valid && v.b_ready) channel_b(v);
      if (v.a_valid && v.a_ready) channel_a(v);
      if (v.c_valid && v.c_ready) channel_c(v);
      if (v.d_valid && v.d_ready) channel_d(v);
      if (v.e_valid && v.e_ready) channel_e(v);
      traffic_check();
      if (bif.cycle % 256 == 0) ages();
    end
  endtask
endclass

class tile_agent extends uvm_agent;
  `uvm_component_utils(tile_agent)
  tile_monitor mon;
  int core;
  function new(string name, uvm_component parent); super.new(name, parent); endfunction
  function uvm_active_passive_enum get_is_active(); return UVM_PASSIVE; endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    mon = tile_monitor::type_id::create("mon", this);
    mon.core = core; mon.who = $sformatf("core %0d", core);
  endfunction
endclass
