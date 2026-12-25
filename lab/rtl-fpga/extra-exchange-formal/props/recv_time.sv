// fnxs_receive, original file: it does not get stuck. Bounded check from the reset, with a memory that does hold two short rings.
// Two participants (1 and the host, 8) have written 0-2 messages of 0-2 lines each. Every line becomes visible at a moment of its own (any, up to cycle TV; the first read comes back at about cycle 20, so a smaller TV never makes it read again),
// the tail in the bell too: until then a read gives zeros. Whatever the moments, by cycle TV + TN (101; the slowest of 200,000 runs at random, sim/time_tb.sv, needs 89) every message has come out: a message read too early
// is read again until it is good. The memory answers in order, with up to one empty cycle before every beat and before every address taken.
// The words of the lines are 0 except one byte, so the CRC (the real one) has something to say about lines not yet visible.
`ifndef TV
`define TV 31
`endif
`ifndef TN
`define TN 70
`endif
module recv_time (
  input logic clk, rst, ar_wait, r_wait, o_wait,
  input logic [1:0][1:0] msgs_i, lines_i, input logic [1:0][5:0][4:0] seen_at, input logic [1:0][4:0] bell_at
);
  localparam int NID = 24;
  // how many messages and lines: any (0-2), or fixed by the job (MS, LN: a digit in base 4 for the host and one for participant 1), which is much faster
  wire [1:0][1:0] msgs, lines;
`ifdef MS
  assign msgs = 4'(`MS), lines = 4'(`LN);
`else
  assign msgs = msgs_i, lines = lines_i;
`endif
  function automatic logic [3:0] part(input logic i); part = i ? 4'd8 : 4'd1; endfunction
  logic [8:0][63:0] ring; always_comb for (int p = 0; p < 9; p++) ring[p] = {38'd1, 4'(p), 22'd0};
  wire [63:0] my_bell = {38'd1, 4'd15, 22'd0};
  logic [6:0] now; wire on = !rst && now != 0;
  logic quiet, o_v, o_last, cred_v, e_rresp, e_bell, e_stuck, n_message, n_line, n_reread, m_arvalid, m_rvalid, m_rlast;
  logic [8:0][23:0] head_to, head_from; logic [15:0] o_lot, o_run, cred_lotto; logic [31:0] o_k; logic [7:0] o_line, m_arlen; logic [511:0] o_d, m_rdata;
  logic [63:0] m_araddr; logic [4:0] m_arid, m_rid;
  logic p_wait; wire o_ready = !(o_wait && !p_wait);
  wire m_arready = !ar_wait;
  wire [8:0][23:0] tail_to = '0;
  fnxs_receive dut (.me(3'd0), .ring_a(4'd9), .session(16'd7), .active(9'h102), .cadence(16'd6), .cred_pronto(1'b1), .m_rresp(2'd0), .*);

  // ---------------------------------------------------------------- time and choices
  logic started = 1'b0; logic p_ar;
  logic [1:0][1:0] msgs_q, lines_q; logic [1:0][5:0][4:0] sa_q; logic [1:0][4:0] ba_q;
  always_ff @(posedge clk) begin
    started <= 1'b1; now <= rst ? 7'd0 : now + 7'(now != '1); p_ar <= ar_wait; p_wait <= o_wait && !p_wait; msgs_q <= msgs; lines_q <= lines; sa_q <= seen_at; ba_q <= bell_at;
  end
  always_comb begin
    assume (rst == !started);
    if (started) assume (msgs == msgs_q && lines == lines_q && seen_at == sa_q && bell_at == ba_q && !(ar_wait && p_ar));
    for (int i = 0; i < 2; i++) begin assume (msgs[i] <= 2'd2 && lines[i] <= 2'd2 && bell_at[i] <= 5'(`TV)); for (int l = 0; l < 6; l++) assume (seen_at[i][l] <= 5'(`TV)); end
  end
  wire [1:0][23:0] total;
  assign total[0] = 24'(msgs[0]) * (24'(lines[0]) + 24'd1), total[1] = 24'(msgs[1]) * (24'(lines[1]) + 24'd1);

  // ---------------------------------------------------------------- what the rings hold in the end
  function automatic logic [31:0] cl(input logic [511:0] d); cl = dut.crc_join(dut.crc_pieces(d)); endfunction
  function automatic logic [511:0] body(input logic i, input logic [2:0] pos); body = 512'({4'hA, i, pos}); endfunction
  function automatic logic [511:0] line_of(input logic i, input logic [2:0] pos, input logic [1:0] n);
    logic [2:0] first; logic [511:0] h; logic [31:0] s;
    first = pos >= 3'(n) + 3'd1 ? 3'(n) + 3'd1 : 3'd0;           // of its message: there are at most two
    s = 32'hFFFF_FFFF;
    for (int l = 1; l <= 2; l++) if (l <= 32'(n)) s = dut.crc_advance(s) ^ cl(body(i, first + 3'(l)));
    h = '0; h[15:0] = 16'h5846; h[31:16] = 16'd7; h[55:32] = 24'(first); h[63:56] = i ? 8'd255 : 8'd1; h[79:64] = n == 0 ? 16'd0 : 16'(first); h[135:128] = 8'(n); h[143:136] = 8'd1; h[271:256] = 16'(first) + 16'd100;
    h[191:160] = ~(dut.crc_advance(s) ^ cl(h));
    line_of = pos == first ? h : body(i, pos);
  endfunction

  // ---------------------------------------------------------------- the reads, answered in order
  typedef struct packed { logic poll; logic i; logic [4:0] id; logic [2:0] at; logic [6:0] len; } rd_t;
  rd_t q [0:31]; logic [4:0] qw, qr; logic [6:0] beat; logic p_r;
  wire rd_t f = q[qr];
  wire [2:0] pos = f.at + beat[2:0];
  assign m_rvalid = started && !rst && qw != qr && !(r_wait && !p_r);
  assign m_rid = f.id, m_rlast = beat + 7'd1 == f.len;
  always_comb begin
    m_rdata = '0;
    if (f.poll) begin
      m_rdata[127:64] = {16'd7, 24'd0, now >= 7'(bell_at[0]) + 7'd1 ? total[0] : 24'd0};
      m_rdata[63:0] = {16'd7, 24'd0, now >= 7'(bell_at[1]) + 7'd1 ? total[1] : 24'd0};         // my own slot is the one of the host
    end else if (pos < 3'd6 && now >= 7'(seen_at[f.i][pos]) + 7'd1) m_rdata = line_of(f.i, pos, lines[f.i]);
  end
  always_ff @(posedge clk)
    if (rst) begin qw <= '0; qr <= '0; beat <= '0; p_r <= 1'b0; end
    else begin
      p_r <= r_wait && !p_r;
      if (m_arvalid && m_arready) begin q[qw] <= '{poll: m_araddr[25:22] == 4'd15, i: m_araddr[25], id: m_arid, at: m_araddr[8:6], len: m_arlen[6:0] + 7'd1}; qw <= qw + 5'd1; end
      if (m_rvalid) begin beat <= m_rlast ? 7'd0 : beat + 7'd1; if (m_rlast) qr <= qr + 5'd1; end
    end

  // ---------------------------------------------------------------- everything comes out
  logic [3:0] got_l, got_c;
  always_ff @(posedge clk) if (rst) begin got_l <= '0; got_c <= '0; end else begin got_l <= got_l + 4'(o_v && o_ready); got_c <= got_c + 4'(cred_v); end
  wire all = head_from[1] == total[0] && head_from[8] == total[1] && got_l == 4'(msgs[0]) * 4'(lines[0]) + 4'(msgs[1]) * 4'(lines[1]) && got_c == 4'(msgs[0]) + 4'(msgs[1]);
  logic was; always_ff @(posedge clk) was <= !rst && (was || n_reread);
  always_comb if (started) begin
    if (now >= 7'(`TV + `TN)) a_all_out: assert (all);
    a_clean: assert (!e_bell && !e_stuck && !e_rresp);
`ifdef COVER
    c_out: cover (all && (msgs[0] != 0 || msgs[1] != 0));
    c_reread: cover (all && was);
    c_late: cover (now == 7'(`TV + `TN - 1) && all);
`endif
  end
endmodule
