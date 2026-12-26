// One of the eight 64-bit banks of a bus agent: the write data of each request and, for the memory bus, one eighth of the memory.
module pk_bank #(parameter bit HAS_RAM = 1, parameter int SLOTS_LOG = 6) (
  input  logic        clock, here, fresh, have, in_ram, put, load,
  input  logic [SLOTS_LOG-1:0] in_slot, out_slot, hr_slot,
  input  logic [71:0] in_word,              // {mask, data}
  input  logic [10:0] w_row, load_row,
  input  logic [63:0] load_data,
  output logic [63:0] row,
  output logic [71:0] hr_word
);
  logic [71:0] words [1 << SLOTS_LOG];
  always_ff @(posedge clock) if (here) words[in_slot] <= in_word;
  wire  [71:0] stored = words[out_slot];
  wire  [71:0] word = here & fresh ? in_word : stored;       // a write answered in the cycle of its last beat
  wire  [7:0]  m = have ? word[71:64] : 8'd0;
  logic  [63:0] old, merged;
  for (genvar i = 0; i < 8; i++) assign merged[8*i +: 8] = m[i] ? word[8*i +: 8] : old[8*i +: 8];
  pk_ram #(.HAS_RAM(HAS_RAM)) u_ram (.clock, .we(load | (put & in_ram)), .wa(load ? load_row : w_row), .wd(load ? load_data : merged),
                                     .ra(w_row), .rd(old));
  assign row = in_ram ? old : 64'd0;
  assign hr_word = words[hr_slot];
endmodule

module pk_ram #(parameter bit HAS_RAM = 1) (input logic clock, we, input logic [10:0] wa, ra, input logic [63:0] wd, output logic [63:0] rd);
  logic [63:0] ram [HAS_RAM ? 2048 : 1];
  always_ff @(posedge clock) if (we & HAS_RAM) ram[HAS_RAM ? wa : 11'd0] <= wd;
  assign rd = HAS_RAM ? ram[wa_or_zero(ra)] : 64'd0;
  function automatic logic [10:0] wa_or_zero(input logic [10:0] a); return HAS_RAM ? a : 11'd0; endfunction
endmodule

// Synthesizable half of the active agent of one external bus: checks channel A, answers on channel D in request order after the
// delay UVM chose in advance, and holds the memory. Same rules and timing as slave_monitor, slave_driver and ram_sequence of
// uvm-reference-bench/uvm/slave_agent.svh. One place ("slot") for each request, from its first beat until the host has read it.
module pk_slave import bench_types::*; #(
  parameter bit HAS_RAM = 1,                // 0: writes are only recorded, reads give 0
  parameter int SLOTS_LOG = 6               // requests kept = 2 ** SLOTS_LOG; the chip can have 16 open
) (
  input  logic        clock, reset, on,
  input  logic [7:0]  id,                   // agent number: the name of the sum
  input  logic        a_valid, a_corrupt, d_ready,
  input  logic [2:0]  a_opcode, a_param, a_size,
  input  logic [3:0]  a_source,
  input  logic [31:0] a_address,
  input  logic [7:0]  a_mask,
  input  logic [63:0] a_data,
  output logic        a_ready, d_valid,
  output logic [2:0]  d_opcode, d_size,
  output logic [3:0]  d_source,
  output logic [63:0] d_data,
  input  logic [31:0] cycle, max_open, window,
  input  logic        finished,
  input  logic        ack,
  output logic        stop, busy, taken,    // taken: an answered operation is recorded in this cycle
  output logic        taken_put, taken_full,// a write; its first beat has all its bytes
  output logic [31:0] taken_addr,
  // host port: writes stalls (0), delays (1), memory (2); reads the records
  input  logic        hw_we,
  input  logic [1:0]  hw_what,
  input  logic [13:0] hw_addr,
  input  logic [63:0] hw_data,
  input  logic [SLOTS_LOG+2:0] hr_addr,     // {slot, bank}
  output logic [71:0] hr_data,
  output logic [87:0] hr_head,
  output logic [SLOTS_LOG+31:0] hr_event
);
  localparam int S = SLOTS_LOG, N = 1 << SLOTS_LOG;
  localparam int ERRS = 12;
  wire live = on & ~reset;
  function automatic logic [4:0] beats(input logic [2:0] size);
    return size > 3'd3 ? 5'd1 << (size - 3'd3) : 5'd1;
  endfunction

  // ---- channel A
  logic [4:0]  a_left;
  logic [2:0]  r_op, r_param, r_size, r_beat;  logic [3:0] r_src;  logic [31:0] r_addr;  logic [7:0] r_have;  logic r_full;
  logic [S:0]  ap;                          // next slot to fill
  logic [15:0] o_v;                         // answered requests leave; by source
  logic  [15:0][S-1:0] o_slot;
  logic  [15:0][31:0] o_cycle, o_addr;      // o_addr only for the text of the age error
  wire         fa = live & a_valid & a_ready, first = a_left == 5'd0, a_open = fa & first;
  wire  [2:0]  q_op = first ? a_opcode : r_op, q_param = first ? a_param : r_param, q_size = first ? a_size : r_size;
  wire  [3:0]  q_src = first ? a_source : r_src;
  wire  [31:0] q_addr = first ? a_address : r_addr;
  wire  [2:0]  q_beat = first ? 3'd0 : r_beat;
  wire         q_put = q_op[2:1] == 2'b00;
  wire  [4:0]  a_left_n = (first ? (q_put ? beats(a_size) : 5'd1) : a_left) - 5'd1;
  wire         a_done = fa & (a_left_n == 5'd0);
  wire  [2:0]  bank  = q_addr[5:3] + q_beat;
  wire  [7:0]  q_have = (first ? 8'd0 : r_have) | (8'd1 << bank);
  wire         q_full = first ? a_mask == 8'hff : r_full;
  wire  [7:0]  lanes = q_size >= 3'd3 ? 8'hff : q_size == 3'd2 ? 8'h0f << q_addr[2:0] : q_size == 3'd1 ? 8'h03 << q_addr[2:0] : 8'h01 << q_addr[2:0];

  // ---- records: head {cycle, full, 0, have, opcode, param, size, source, address}, one 72-bit word {mask, data} for each bank
  logic [87:0] head [N];
  wire  [87:0] q_head = {cycle, q_full, 2'b00, q_have, q_op, q_param, q_size, q_src, q_addr};
  always_ff @(posedge clock) if (a_done) head[ap[S-1:0]] <= q_head;

  // ---- channel D as seen by the monitor
  logic [4:0]  d_left;
  logic [S-1:0] m_slot;  logic [3:0] m_src;
  wire         fd = live & d_valid & d_ready, d_first = d_left == 5'd0, d_one = fd & d_first;
  wire         d_now = a_done & (q_src == d_source), d_known = d_now | o_v[d_source];
  wire  [S-1:0] n_slot = d_first ? (d_now ? ap[S-1:0] : o_slot[d_source]) : m_slot;
  wire  [87:0] n_stored = head[n_slot];
  wire  [87:0] n_head = d_first & d_now ? q_head : n_stored;
  wire         n_put = n_head[44:43] == 2'b00;
  wire  [2:0]  n_size = n_head[38:36];
  wire  [3:0]  n_src = d_first ? n_head[35:32] : m_src;
  wire         d_lost = d_one & ~d_known;
  wire  [4:0]  d_left_n = (d_first ? (n_put ? 5'd1 : beats(n_size)) : d_left) - 5'd1;
  wire         d_done = fd & ~d_lost & (d_left_n == 5'd0);
  logic [S:0]  ep, free_to;
  logic [S:0]  done_to;                     // slots before this one are answered: the host may use them again once it has read the events
  logic [S+31:0] event_q [N];
  always_ff @(posedge clock) if (d_done) event_q[ep[S-1:0]] <= {cycle, n_slot};
  pk_bus_sum #(.SLOTS_LOG(S)) e_sum (.clock, .reset, .id, .beat(fa), .first, .over(q_put & (q_size == 3'd7)), .last(a_done), .word({a_mask, a_data}), .head(q_head), .in_slot(ap[S-1:0]),
                                     .done(d_done), .now(d_first & d_now), .slot(n_slot), .cycle, .sum());
  // mixed: since the last ack a place was written again after its answer was recorded, or while it was; what the host reads there may be a mixture of two requests, and its sum
  // is not the one that went into the ring. The host uses a place again only after it has read it, so this is always the chip's fault: a table that is full, or answers that do not
  // follow the requests (errors 11, 7 and 8).
  logic [N-1:0] unread;                     // places with an answer recorded since the last ack
  logic        mixed;
  wire  [N-1:0] unread_now = ack ? '0 : unread;
  wire         halfway = d_done & (n_slot == ap[S-1:0]) & (fa | (a_left != 5'd0)) & ~(d_first & d_now);
  always_ff @(posedge clock) begin
    unread <= reset ? '0 : unread_now | (d_done ? N'(1) << n_slot : '0);
    mixed <= ~reset & ((mixed & ~ack) | halfway | (fa & unread_now[ap[S-1:0]]));
  end
  assign taken = d_done;
  assign taken_put = n_put;
  assign taken_full = n_head[55];
  assign taken_addr = n_head[31:0];

  // ---- the answers
  logic [S:0]  dp;                          // next slot to answer
  logic [4:0]  g_left;                      // beats still to send, the one on the bus included
  logic [2:0]  g_bank;  logic g_get;
  logic [15:0] delay [N];
  always_ff @(posedge clock) if (hw_we & (hw_what == 2'd1)) delay[hw_addr[S-1:0]] <= hw_data[15:0];
  assign done_to = dp - {{S{1'b0}}, d_valid};   // answers go in order; the one on the bus is not finished
  wire         g_ends = fd & (g_left == 5'd1);
  wire         w_old = dp != ap, w_new = a_done & ~w_old;
  wire  [87:0] w_stored = head[dp[S-1:0]];
  wire  [87:0] w_head = w_old ? w_stored : q_head;
  wire  [31:0] w_addr = w_head[31:0];
  wire         w_put = w_head[44:43] == 2'b00;
  wire         start = live & (~d_valid | g_ends) & (w_old | w_new) & (cycle >= w_head[87:56] + {16'd0, delay[dp[S-1:0]]});
  // word i of a request is at address + 8 i, also when the address is not aligned (an error, but the memory answers like today's):
  // the banks before the first one are in the next block
  wire  [25:0] block0 = w_addr[31:6], block1 = block0 + 26'd1;
  wire         ram0 = HAS_RAM & (block0[25:11] == RAM_BASE[31:17]), ram1 = HAS_RAM & (block1[25:11] == RAM_BASE[31:17]);
  logic  [7:0] next, in_ram;
  assign next   = (8'd1 << w_addr[5:3]) - 8'd1;
  assign in_ram = (next & {8{ram1}}) | (~next & {8{ram0}});
  logic  [511:0] row;
  logic [511:0] row_q;
  // eight instances written out: the converter does not take memories inside generate blocks
  logic  [7:0][71:0] hr_words;
  wire  [7:0]  load = hw_we & (hw_what == 2'd2) ? 8'd1 << hw_addr[2:0] : 8'd0;
  wire  [7:0]  here = fa ? 8'd1 << bank : 8'd0;
  pk_bank #(.HAS_RAM(HAS_RAM), .SLOTS_LOG(S)) b0 (.clock, .here(here[0]), .fresh(w_new), .in_slot(ap[S-1:0]), .out_slot(dp[S-1:0]), .hr_slot(hr_addr[S+2:3]),
    .in_word({a_mask, a_data}), .have(w_head[45]), .in_ram(in_ram[0]), .put(start & w_put), .w_row(next[0] ? block1[10:0] : block0[10:0]),
    .load(load[0]), .load_row(hw_addr[13:3]), .load_data(hw_data), .row(row[0 +: 64]), .hr_word(hr_words[3'd0]));
  pk_bank #(.HAS_RAM(HAS_RAM), .SLOTS_LOG(S)) b1 (.clock, .here(here[1]), .fresh(w_new), .in_slot(ap[S-1:0]), .out_slot(dp[S-1:0]), .hr_slot(hr_addr[S+2:3]),
    .in_word({a_mask, a_data}), .have(w_head[46]), .in_ram(in_ram[1]), .put(start & w_put), .w_row(next[1] ? block1[10:0] : block0[10:0]),
    .load(load[1]), .load_row(hw_addr[13:3]), .load_data(hw_data), .row(row[64 +: 64]), .hr_word(hr_words[3'd1]));
  pk_bank #(.HAS_RAM(HAS_RAM), .SLOTS_LOG(S)) b2 (.clock, .here(here[2]), .fresh(w_new), .in_slot(ap[S-1:0]), .out_slot(dp[S-1:0]), .hr_slot(hr_addr[S+2:3]),
    .in_word({a_mask, a_data}), .have(w_head[47]), .in_ram(in_ram[2]), .put(start & w_put), .w_row(next[2] ? block1[10:0] : block0[10:0]),
    .load(load[2]), .load_row(hw_addr[13:3]), .load_data(hw_data), .row(row[128 +: 64]), .hr_word(hr_words[3'd2]));
  pk_bank #(.HAS_RAM(HAS_RAM), .SLOTS_LOG(S)) b3 (.clock, .here(here[3]), .fresh(w_new), .in_slot(ap[S-1:0]), .out_slot(dp[S-1:0]), .hr_slot(hr_addr[S+2:3]),
    .in_word({a_mask, a_data}), .have(w_head[48]), .in_ram(in_ram[3]), .put(start & w_put), .w_row(next[3] ? block1[10:0] : block0[10:0]),
    .load(load[3]), .load_row(hw_addr[13:3]), .load_data(hw_data), .row(row[192 +: 64]), .hr_word(hr_words[3'd3]));
  pk_bank #(.HAS_RAM(HAS_RAM), .SLOTS_LOG(S)) b4 (.clock, .here(here[4]), .fresh(w_new), .in_slot(ap[S-1:0]), .out_slot(dp[S-1:0]), .hr_slot(hr_addr[S+2:3]),
    .in_word({a_mask, a_data}), .have(w_head[49]), .in_ram(in_ram[4]), .put(start & w_put), .w_row(next[4] ? block1[10:0] : block0[10:0]),
    .load(load[4]), .load_row(hw_addr[13:3]), .load_data(hw_data), .row(row[256 +: 64]), .hr_word(hr_words[3'd4]));
  pk_bank #(.HAS_RAM(HAS_RAM), .SLOTS_LOG(S)) b5 (.clock, .here(here[5]), .fresh(w_new), .in_slot(ap[S-1:0]), .out_slot(dp[S-1:0]), .hr_slot(hr_addr[S+2:3]),
    .in_word({a_mask, a_data}), .have(w_head[50]), .in_ram(in_ram[5]), .put(start & w_put), .w_row(next[5] ? block1[10:0] : block0[10:0]),
    .load(load[5]), .load_row(hw_addr[13:3]), .load_data(hw_data), .row(row[320 +: 64]), .hr_word(hr_words[3'd5]));
  pk_bank #(.HAS_RAM(HAS_RAM), .SLOTS_LOG(S)) b6 (.clock, .here(here[6]), .fresh(w_new), .in_slot(ap[S-1:0]), .out_slot(dp[S-1:0]), .hr_slot(hr_addr[S+2:3]),
    .in_word({a_mask, a_data}), .have(w_head[51]), .in_ram(in_ram[6]), .put(start & w_put), .w_row(next[6] ? block1[10:0] : block0[10:0]),
    .load(load[6]), .load_row(hw_addr[13:3]), .load_data(hw_data), .row(row[384 +: 64]), .hr_word(hr_words[3'd6]));
  pk_bank #(.HAS_RAM(HAS_RAM), .SLOTS_LOG(S)) b7 (.clock, .here(here[7]), .fresh(w_new), .in_slot(ap[S-1:0]), .out_slot(dp[S-1:0]), .hr_slot(hr_addr[S+2:3]),
    .in_word({a_mask, a_data}), .have(w_head[52]), .in_ram(in_ram[7]), .put(start & w_put), .w_row(next[7] ? block1[10:0] : block0[10:0]),
    .load(load[7]), .load_row(hw_addr[13:3]), .load_data(hw_data), .row(row[448 +: 64]), .hr_word(hr_words[3'd7]));
  assign hr_data  = hr_words[hr_addr[2:0]];
  assign hr_head  = head[hr_addr[S+2:3]];
  assign hr_event = event_q[hr_addr[S+2:3]];
  assign d_data   = g_get ? row_q[{g_bank, 6'd0} +: 64] : 64'd0;

  // ---- a_ready, one bit for each cycle, sent in advance (4,096 cycles)
  logic [63:0] ready_bits [64];
  always_ff @(posedge clock) if (hw_we & (hw_what == 2'd0)) ready_bits[hw_addr[5:0]] <= hw_data;
  wire  [63:0] ready_word = ready_bits[cycle[11:6]];         // bit n: a_ready at the edge after cycle n

  // ---- open requests, ages, windows
  wire         age_now = live & ~d_lost & (cycle[7:0] == 8'd0);
  logic  [15:0] old;
  logic  [15:0] o_n;
  always_ff @(posedge clock) o_v <= reset ? 16'd0 : o_n;
  for (genvar i = 0; i < 16; i++) begin : g_open
    localparam logic [3:0] I = i;
    wire set = a_done & (q_src == I), clr = d_done & (n_src == I);
    logic [S-1:0] slot;  logic [31:0] since, addr;
    assign o_n[i] = (o_v[i] | set) & ~clr;
    assign old[i] = o_v[i] & ~set & ~clr & (cycle - since > max_open);
    always_ff @(posedge clock) if (set) begin slot <= ap[S-1:0]; since <= cycle; addr <= q_addr; end
    assign o_slot[I] = slot;  assign o_cycle[I] = since;  assign o_addr[I] = addr;
  end
  logic silent;
  pk_watch u_watch (.clock, .reset, .on, .cycle, .window, .finished, .saw(a_open), .skip(d_lost), .silent);

  logic [ERRS-1:0] e;
  assign e[0]  = a_open & ~(a_opcode == 3'd0 || a_opcode == 3'd1 || a_opcode == 3'd4);
  assign e[1]  = a_open & (a_size == 3'd7);
  assign e[2]  = a_open & ((a_address & ((32'd1 << a_size) - 32'd1)) != 32'd0);
  assign e[3]  = a_open & o_v[a_source];
  assign e[4]  = fa & ~first & (a_opcode != r_op || a_size != r_size || a_source != r_src || a_address != r_addr);
  assign e[5]  = fa & a_corrupt;
  assign e[6]  = fa & (q_op == 3'd1 ? (a_mask & ~lanes) != 8'd0 : a_mask != lanes);
  assign e[7]  = d_lost;
  assign e[8]  = d_one & d_known & (d_opcode != {2'b00, ~n_put} || d_size != n_size);
  assign e[9]  = silent;
  assign e[10] = age_now & (|old);
  assign e[11] = a_done & (ap - free_to >= (S+1)'(N - 1));                  // no place left: this table is too small

  logic [ERRS-1:0] err;
  logic [2:0]  x_op, x_size;  logic [3:0] x_src;  logic [31:0] x_addr;  logic [7:0] x_mask;
  always_ff @(posedge clock) begin
    if (reset) begin
      a_left <= 5'd0; d_left <= 5'd0; ap <= '0; ep <= '0; free_to <= '0; dp <= '0;
      d_valid <= 1'b0; g_left <= 5'd0; err <= '0; a_ready <= 1'b0;
      g_get <= 1'b0; g_bank <= 3'd0; d_opcode <= 3'd0; d_size <= 3'd0; d_source <= 4'd0;
    end else begin
      err <= e;
      a_ready <= on & ready_word[cycle[5:0]];
      if (fa) begin a_left <= a_left_n; r_beat <= q_beat + 3'd1; end
      if (a_done) ap <= ap + 1'b1;
      if (fd & ~d_lost) d_left <= d_left_n;
      if (d_done) ep <= ep + 1'b1;
      if (ack) free_to <= done_to;
      if (start) begin
        dp <= dp + 1'b1; d_valid <= 1'b1; g_left <= w_put ? 5'd1 : beats(w_head[38:36]);
        d_opcode <= {2'b00, ~w_put}; d_size <= w_head[38:36]; d_source <= w_head[35:32];
        g_get <= ~w_put; g_bank <= w_addr[5:3];
      end else if (g_ends) begin d_valid <= 1'b0; g_left <= 5'd0; end
      else if (fd) begin g_left <= g_left - 5'd1; g_bank <= g_bank + 3'd1; end
    end
    if (start) row_q <= row;
    if (fa) begin
      r_have <= q_have; r_full <= q_full;
      if (first) begin r_op <= a_opcode; r_param <= a_param; r_size <= a_size; r_src <= a_source; r_addr <= a_address; end
    end
    if (d_one) begin m_slot <= n_slot; m_src <= n_src; end
    if (|e) begin x_op <= q_op; x_size <= q_size; x_src <= q_src; x_addr <= q_addr; x_mask <= a_mask; end
  end
  wire [S:0] held = ap - free_to;
  assign stop = (|err) | ((held >= (S+1)'(N - 2)) & (done_to != free_to));
  assign busy = |o_v;
endmodule
