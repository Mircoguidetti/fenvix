// Synthesizable half of the passive agent of one core: rebuilds the operations of the five TileLink channels and checks the
// protocol every cycle, with the rules and the order of uvm-reference-bench/uvm/tile_agent.svh (B, A, C, D, E, windows, ages).
// One record for each finished operation goes to a ring: ring C for blocks given back, ring D for answers. An error stops the chip in
// that same cycle, so one place for errors is enough: the host reads err, the fields next to it and the tables of open requests.
module pk_tile import bench_types::*; #(
  parameter int SLOTS_LOG = 4,              // records in each ring = 2 ** SLOTS_LOG
  parameter int PROBES = 8                  // Probes open at the same time
) (
  input  logic        clock, reset, on,
  input  logic [7:0]  id,                   // agent number: the name of the sums
  input  tile_tl_t    v,
  input  logic [31:0] cycle, max_open, window,
  input  logic        finished,             // the result of this core is taken on mmio in this cycle
  input  logic        ack,                  // the host has read everything it saw at the stop
  output logic        stop, busy,
  input  logic [SLOTS_LOG+3:0] hr_addr,     // host read port: {ring, slot, beat}
  output logic [63:0] hr_data,
  output logic [81:0] hr_head
);
  localparam int S = SLOTS_LOG, N = 1 << SLOTS_LOG;
  localparam int PL = $clog2(PROBES);
  localparam logic [PL:0] NONE = 0, ALL = PROBES;
  localparam int ERRS = 40;                 // bit order = order of the messages; see uvm/pk_agents.svh

  function automatic logic [12:0] beats(input logic [3:0] size);
    return size > 4'd3 ? 13'd1 << (size - 4'd3) : 13'd1;
  endfunction
  function automatic logic misaligned(input logic [31:0] a, input logic [3:0] size);
    return (a & ((32'd1 << size) - 32'd1)) != 32'd0;
  endfunction

  wire live = on & ~reset;
  wire fa = live & v.a_valid & v.a_ready, fb = live & v.b_valid & v.b_ready, fc = live & v.c_valid & v.c_ready;
  wire fd = live & v.d_valid & v.d_ready, fe = live & v.e_valid & v.e_ready;

  // ---- channel A: requests, by source
  logic [15:0] a_beat;
  logic [2:0]  a_op;  logic [3:0] a_size;  logic [31:0] a_addr;  logic [1:0] a_src;
  logic [3:0]  oa_v;
  logic  [3:0][41:0] oa_req;                 // {opcode, param, size, address}
  logic  [3:0][31:0] oa_cycle;
  wire         a_first = a_beat == 16'd0, a_open = fa & a_first;
  wire         a_acq   = a_open & (v.a_opcode[2:1] == 2'b11);
  wire  [15:0] a_next  = a_beat + 16'd1;
  wire  [15:0] a_len   = v.a_opcode[2] ? 16'd1 : {3'd0, beats(v.a_size)};
  wire  [41:0] a_req   = {v.a_opcode, v.a_param, v.a_size, v.a_address};

  // ---- channel B: Probes, by address
  logic [PROBES-1:0] ob_v;
  logic  [PROBES-1:0][31:0] ob_addr, ob_cycle;
  logic  [PROBES-1:0][1:0]  ob_param;
  wire         b_probe = fb & (v.b_opcode == 3'd6);
  logic  [PROBES-1:0] b_hit, b_free, b_we;
  wire         b_old   = |b_hit;
  wire         b_full  = b_probe & ~b_old & (&ob_v);

  // ---- channel C: blocks given back and Probe answers
  logic [15:0] c_beat;
  logic [2:0]  c_op, c_param;  logic [3:0] c_size;  logic [31:0] c_addr;  logic [1:0] c_src;  logic [7:0] c_mask;
  logic [3:0]  oc_v;
  logic  [3:0][3:0]  oc_size;  logic  [3:0][31:0] oc_addr, oc_cycle;
  wire         c_first = c_beat == 16'd0;
  wire         c_ack   = v.c_opcode[2:1] == 2'b10, c_has = v.c_opcode[2] & v.c_opcode[0];
  wire         c_open  = fc & c_first & ~c_ack;
  wire  [2:0]  cc_op   = c_first ? v.c_opcode : c_op, cc_param = c_first ? v.c_param : c_param;
  wire  [3:0]  cc_size = c_first ? v.c_size : c_size;
  wire  [31:0] cc_addr = c_first ? v.c_address : c_addr;
  wire  [15:0] c_next  = c_beat + 16'd1;
  wire         c_last  = fc & (c_next >= (c_has ? {3'd0, beats(v.c_size)} : 16'd1));
  wire  [7:0]  c_mask_n = (c_first ? 8'd0 : c_mask) | (c_has ? 8'd1 << c_beat[2:0] : 8'd0);
  logic  [PROBES-1:0] c_hit;
  wire         c_new   = b_probe & ~b_full & (v.b_address == cc_addr);      // answered in the cycle of the Probe itself
  wire         c_known = c_new | (|c_hit);
  logic  [1:0]  c_allow;                                                     // param of the Probe being answered
  wire  [1:0]  c_most  = c_allow == 2'd0 ? 2'd2 : c_allow == 2'd1 ? 2'd1 : 2'd0;
  wire  [1:0]  c_keeps = cc_param == 3'd3 ? 2'd2 : (cc_param == 3'd0 || cc_param == 3'd4) ? 2'd1 : 2'd0;
  wire         c_close = c_last & c_ack & c_known;

  // ---- channel D: answers. They see what A and C did in this same cycle.
  logic [15:0] d_beat;
  logic [2:0]  d_op, d_sink;  logic [3:0] d_size;  logic [1:0] d_src, d_param;  logic d_ok;  logic [7:0] d_mask;
  logic [41:0] d_req;
  logic [7:0]  od_v;
  logic  [7:0][31:0] od_addr, od_cycle;
  wire         d_first = d_beat == 16'd0, d_one = fd & d_first;
  wire         d_rack  = v.d_opcode == 3'd6;
  wire         d_c_now = c_open & (v.c_source == v.d_source), d_a_now = a_open & (v.a_source == v.d_source);
  wire         d_c_ok  = d_c_now | oc_v[v.d_source], d_a_ok = d_a_now | oa_v[v.d_source];
  wire  [3:0]  d_c_size = d_c_now ? v.c_size : oc_size[v.d_source];
  wire  [41:0] d_found = d_a_now ? a_req : oa_req[v.d_source];
  wire         d_match = d_one & ~d_rack & d_a_ok;
  wire  [41:0] dd_req  = d_match ? d_found : d_req;
  wire         dd_ok   = d_first ? (d_rack ? d_c_ok : d_a_ok) : d_ok;
  wire  [2:0]  dd_op   = d_first ? v.d_opcode : d_op;
  wire  [3:0]  dd_size = d_first ? v.d_size : d_size;
  wire  [1:0]  dd_src  = d_first ? v.d_source : d_src, dd_param = d_first ? v.d_param : d_param;
  wire  [2:0]  r_op    = d_found[41:39], r_param = d_found[38:36];
  wire         d_acq   = d_match & (r_op[2:1] == 2'b11);
  wire         d_has   = dd_op == 3'd1 || dd_op == 3'd5;
  wire  [15:0] d_next  = d_beat + 16'd1;
  wire         d_last  = fd & (d_next >= (d_has ? {3'd0, beats(dd_size)} : 16'd1));
  wire         d_send  = d_last & dd_ok & (dd_op != 3'd6);
  wire         d_grant = dd_op[2:1] == 2'b10;
  wire  [7:0]  d_mask_n = (d_first ? 8'd0 : d_mask) | (d_has ? 8'd1 << d_beat[2:0] : 8'd0);

  // ---- channel E
  wire         e_known = od_v[v.e_sink] | (d_acq & (v.d_sink == v.e_sink));

  // ---- ages, every 256 cycles, on what is still open after this cycle
  wire         age_now = live & (cycle[7:0] == 8'd0);
  logic  [3:0]  old_a, old_c;
  logic  [PROBES-1:0] old_b;
  logic  [7:0]  old_d;
  logic         silent;

  logic  [3:0]  oa_n, oc_n;
  logic  [PROBES-1:0] ob_n;
  logic  [7:0]  od_n;
  always_ff @(posedge clock)
    if (reset) begin oa_v <= '0; ob_v <= '0; oc_v <= '0; od_v <= '0; end
    else begin oa_v <= oa_n; ob_v <= ob_n; oc_v <= oc_n; od_v <= od_n; end

  // the fields of each entry are registers of its own block: the converter wants one writer for each named register
  for (genvar i = 0; i < 4; i++) begin : g_ac
    localparam logic [1:0] I = i;
    logic [41:0] req;  logic [31:0] a_since, c_since, addr;  logic [3:0] size;
    wire a_set = a_open & (v.a_source == I), a_clr = d_send & (dd_src == I);
    wire c_set = c_open & (v.c_source == I), c_clr = d_one & d_rack & d_c_ok & (v.d_source == I);
    assign oa_n[i] = (oa_v[i] | a_set) & ~a_clr;
    assign oc_n[i] = (oc_v[i] | c_set) & ~c_clr;
    assign old_a[i] = oa_v[i] & ~a_set & ~a_clr & (cycle - a_since > max_open);
    assign old_c[i] = oc_v[i] & ~c_set & ~c_clr & (cycle - c_since > max_open);
    always_ff @(posedge clock) begin
      if (a_set) begin req <= a_req; a_since <= cycle; end
      if (c_set) begin size <= v.c_size; addr <= v.c_address; c_since <= cycle; end
    end
    assign oa_req[I] = req;    assign oa_cycle[I] = a_since;
    assign oc_size[I] = size;  assign oc_addr[I] = addr;  assign oc_cycle[I] = c_since;
  end
  logic [PROBES:0][1:0] c_pick;
  assign c_pick[NONE] = 2'd0;
  assign c_allow = c_new ? v.b_param : c_pick[ALL];
  for (genvar i = 0; i < PROBES; i++) begin : g_b
    localparam logic [PL-1:0] I = i;
    localparam logic [PL:0] J = i, K = i + 1;
    logic [31:0] addr, since;  logic [1:0] param;
    assign b_hit[i]  = ob_v[i] & (addr == v.b_address);
    if (i == 0) assign b_free[i] = ~ob_v[i];
    else        assign b_free[i] = ~ob_v[i] & (&ob_v[i-1:0]);
    assign b_we[i]   = b_probe & (b_old ? b_hit[i] : b_free[i]);
    assign c_hit[i]  = ob_v[i] & (addr == cc_addr);
    assign c_pick[K] = c_pick[J] | (c_hit[i] ? param : 2'd0);
    wire   b_clr     = c_close & (c_hit[i] | (b_we[i] & c_new));
    assign ob_n[i]   = (ob_v[i] | b_we[i]) & ~b_clr;
    assign old_b[i]  = ob_v[i] & ~b_we[i] & ~b_clr & (cycle - since > max_open);
    always_ff @(posedge clock) if (b_we[i]) begin addr <= v.b_address; param <= v.b_param; since <= cycle; end
    assign ob_addr[I] = addr;  assign ob_cycle[I] = since;  assign ob_param[I] = param;
  end
  for (genvar i = 0; i < 8; i++) begin : g_d
    localparam logic [2:0] I = i;
    wire d_set = d_acq & (v.d_sink == I), d_clr = fe & (v.e_sink == I);
    logic [31:0] addr, since;
    assign od_n[i]  = (od_v[i] | d_set) & ~d_clr;
    assign old_d[i] = od_v[i] & ~d_set & ~d_clr & (cycle - since > max_open);
    always_ff @(posedge clock) if (d_set) begin addr <= d_found[31:0]; since <= cycle; end
    assign od_addr[I] = addr;  assign od_cycle[I] = since;
  end

  pk_watch u_watch (.clock, .reset, .on, .cycle, .window, .finished, .saw(a_open), .skip(1'b0), .silent);

  // ---- all the checks, in the order of today's messages
  logic [ERRS-1:0] e;
  assign e[0]  = fb & ~b_probe;
  assign e[1]  = b_probe & (v.b_param > 2'd2);
  assign e[2]  = b_probe & (v.b_size != 4'd6 || misaligned(v.b_address, v.b_size));
  assign e[3]  = b_probe & b_old;
  assign e[4]  = a_open & (v.a_size > 4'd6 || misaligned(v.a_address, v.a_size));
  assign e[5]  = a_open & oa_v[v.a_source];
  assign e[6]  = a_acq & (v.a_param > 3'd2);
  assign e[7]  = a_acq & (v.a_size != 4'd6);
  assign e[8]  = fa & ~a_first & (v.a_opcode != a_op || v.a_size != a_size || v.a_address != a_addr || v.a_source != a_src);
  assign e[9]  = fa & v.a_corrupt;
  assign e[10] = fc & c_first & ~v.c_opcode[2];
  assign e[11] = fc & c_first & (v.c_param > 3'd5);
  assign e[12] = fc & c_first & (v.c_size != 4'd6 || misaligned(v.c_address, v.c_size));
  assign e[13] = fc & c_first & c_ack & ~c_known;
  assign e[14] = c_open & oc_v[v.c_source];
  assign e[15] = fc & ~c_first & (v.c_opcode != c_op || v.c_param != c_param || v.c_size != c_size || v.c_address != c_addr || v.c_source != c_src);
  assign e[16] = fc & v.c_corrupt;
  assign e[17] = c_close & (c_keeps > c_most);
  assign e[18] = d_one & d_rack & ~d_c_ok;
  assign e[19] = d_one & d_rack & d_c_ok & (d_c_size != v.d_size);
  assign e[20] = d_one & ~d_rack & ~d_a_ok;
  assign e[21] = d_match & (d_found[35:32] != v.d_size);
  assign e[22] = d_match & (r_op[2:1] == 2'b00) & (v.d_opcode != 3'd0);
  assign e[23] = d_match & (r_op == 3'd2 || r_op == 3'd3 || r_op == 3'd4) & (v.d_opcode != 3'd1);
  assign e[24] = d_match & (r_op == 3'd5) & (v.d_opcode != 3'd2);
  assign e[25] = d_acq & (v.d_opcode[2:1] != 2'b10);
  assign e[26] = d_acq & (v.d_param > 2'd1);
  assign e[27] = d_acq & (r_param != 3'd0) & (v.d_param != 2'd0);
  assign e[28] = d_acq & (r_op == 3'd6) & (r_param != 3'd2) & (v.d_opcode != 3'd5);
  assign e[29] = d_acq & od_v[v.d_sink];
  assign e[30] = d_one & v.d_denied;
  assign e[31] = fd & ~d_first & (v.d_opcode != d_op || v.d_size != d_size || v.d_source != d_src || v.d_param != d_param || v.d_sink != d_sink);
  assign e[32] = fd & v.d_corrupt;
  assign e[33] = fe & ~e_known;
  assign e[34] = silent;
  assign e[35] = age_now & (|old_a);        // today only the first of these four is reported
  assign e[36] = age_now & (|old_c);
  assign e[37] = age_now & (|old_b);
  assign e[38] = age_now & (|old_d);
  assign e[39] = b_full;                    // not a rule of the protocol: this table is too small

  // ---- registers
  logic [ERRS-1:0] err;
  logic [31:0] x_a_addr, x_b_addr, x_c_addr;
  logic [3:0]  x_a_size, x_b_size, x_c_size;
  logic [2:0]  x_a_param, x_b_op, x_c_op, x_c_param, x_d_op, x_d_sink, x_e_sink;
  logic [1:0]  x_a_src, x_b_param, x_c_src, x_d_src, x_d_param;
  logic [31:0] upgrades, gives;
  logic [S:0]  c_wp, c_rp, d_wp, d_rp;
  always_ff @(posedge clock) begin
    if (reset) begin
      a_beat <= 16'd0; c_beat <= 16'd0; d_beat <= 16'd0; err <= '0; upgrades <= 32'd0; gives <= 32'd0; d_ok <= 1'b0;
      c_wp <= '0; c_rp <= '0; d_wp <= '0; d_rp <= '0;
    end else begin
      err <= e;
      if (fa) a_beat <= a_next == a_len ? 16'd0 : a_next;
      if (fc) c_beat <= c_last ? 16'd0 : c_next;
      if (fd) begin d_beat <= d_last ? 16'd0 : d_next; d_ok <= dd_ok; end
      if (a_acq & (v.a_param == 3'd2)) upgrades <= upgrades + 32'd1;
      if (c_open) gives <= gives + 32'd1;
      if (c_last) c_wp <= c_wp + 1'b1;
      if (d_send) d_wp <= d_wp + 1'b1;
      if (ack) begin c_rp <= c_wp; d_rp <= d_wp; end
    end
    if (a_open) begin a_op <= v.a_opcode; a_size <= v.a_size; a_addr <= v.a_address; a_src <= v.a_source; end
    if (fc) begin
      c_mask <= c_mask_n;
      if (c_first) begin c_op <= v.c_opcode; c_param <= v.c_param; c_size <= v.c_size; c_addr <= v.c_address; c_src <= v.c_source; end
    end
    if (fd) begin
      d_mask <= d_mask_n; d_req <= dd_req;
      if (d_first) begin d_op <= v.d_opcode; d_size <= v.d_size; d_src <= v.d_source; d_param <= v.d_param; d_sink <= v.d_sink; end
    end
    if (|e) begin
      x_a_addr <= v.a_address; x_a_size <= v.a_size; x_a_src <= v.a_source; x_a_param <= v.a_param;
      x_b_addr <= v.b_address; x_b_size <= v.b_size; x_b_op <= v.b_opcode; x_b_param <= v.b_param;
      x_c_addr <= v.c_address; x_c_size <= v.c_size; x_c_op <= v.c_opcode; x_c_param <= v.c_param; x_c_src <= v.c_source;
      x_d_op <= v.d_opcode; x_d_src <= v.d_source; x_d_param <= v.d_param; x_d_sink <= v.d_sink; x_e_sink <= v.e_sink;
    end
  end

  // ---- rings: record at the last beat, data as it goes by
  // bit 82 (over): the message went on after 8 beats, so its words are not in the sum of the ring
  logic [82:0] c_head [N], d_head [N];
  logic [63:0] c_data [8*N], d_data [8*N];
  wire         c_over = c_beat[15:3] != 13'd0, d_over = d_beat[15:3] != 13'd0;
  wire  [82:0] c_rec = {c_over, cycle, c_has, c_mask_n, cc_op, cc_param, cc_size[2:0], cc_addr};
  wire  [82:0] d_rec = {d_over, cycle, d_has, d_mask_n, d_grant ? dd_op : dd_req[41:39], 1'b0, d_grant, dd_param == 2'd0, dd_req[34:32], dd_req[31:0]};
  always_ff @(posedge clock) if (c_last) c_head[c_wp[S-1:0]] <= c_rec;
  always_ff @(posedge clock) if (d_send) d_head[d_wp[S-1:0]] <= d_rec;
  always_ff @(posedge clock) if (fc & c_has) c_data[{c_wp[S-1:0], c_beat[2:0]}] <= v.c_data;
  always_ff @(posedge clock) if (fd & d_has) d_data[{d_wp[S-1:0], d_beat[2:0]}] <= v.d_data;
  pk_ring_sum #(.RING(8'd0)) c_sum (.clock, .reset, .id, .beat(fc), .first(c_first), .has(c_has), .over(c_over), .last(c_last), .data(v.c_data), .head(c_rec), .sum());
  pk_ring_sum #(.RING(8'd1)) d_sum (.clock, .reset, .id, .beat(fd), .first(d_first), .has(d_has), .over(d_over), .last(d_send), .data(v.d_data), .head(d_rec), .sum());
  wire [S:0] c_used = c_wp - c_rp, d_used = d_wp - d_rp;
  assign stop = (|err) | (c_used >= (S+1)'(N - 1)) | (d_used >= (S+1)'(N - 1));    // one place is for the operation in progress
  assign busy = (|oa_v) | (|ob_v) | (|oc_v) | (|od_v);
  assign hr_data = hr_addr[S+3] ? d_data[hr_addr[S+2:0]] : c_data[hr_addr[S+2:0]];
  assign hr_head = hr_addr[S+3] ? d_head[hr_addr[S+2:3]][81:0] : c_head[hr_addr[S+2:3]][81:0];
endmodule
