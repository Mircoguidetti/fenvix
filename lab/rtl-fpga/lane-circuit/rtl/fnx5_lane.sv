// The lane: one special core of the machine, 8 slots that issue one instruction each per cycle on a shared register file.
// Contract: docs/rtl-fpga/corsia-v4/CORSIA-v4.md. Plan: docs/rtl-fpga/lane-circuit/PIANO.md §3.1. The data path comes from
// corsia-calendario/registri/corsia.v (8 slots, 4 copies of every bank, Lf 4), which Vivado has already measured alone.
//
//   cycle t      issue: the instruction is in the head of its slot; the addresses of each copy are the OR of those of the slots
//   cycle t+1    the words of the banks are in a register; choice of the bank, and the value that is being written in this moment
//   cycle t+2    ALU
//   t+3 .. t+LF  delay; at the end of t+LF the value is written in the bank of the slot. Who reads at t+LF takes it on the way
//                an XSEND enters the queue at the end of t+LF; a SEND is in the output registers at t+LF+1, the first of the Sc
//
// Banks 0-7 are written by the arrivals (port j, bank j), banks 8-15 by the slots (slot s, bank 8+s). 256 registers each, {carry, value}.
//
// Host, with the engine stopped (CORSIA §8): h_v at cycle r, the answer is in `h_rd` at cycle r+3, 0 when nothing was asked.
//   space 0 register; 2 program, slot * 8,192 + word * 2 + half, half 0 first; 3: 0-31 functions, 32-39 lengths.
module fnx5_lane #(
  parameter int NX = 3,          // columns of the torus: a SEND has the number of the core, row * NX + column
  parameter int LF = 4,          // latency, at least 4: this form has one stage before the ALU
  parameter int PC = 4096,       // words of program of a slot
  parameter int XF = 512,        // places in the queue of the XSENDs
  parameter int DP = 2
) (
  input  logic        clk, rst,
  // from the machine, the same signals that a core gets, in the same cycles
  input  logic        prep_inizio, prep_fine, attivo, av, fine,
  input  logic        drain,             // the engine is stopped or stopping: the last instruction is issued at most DP cycles later
  // host
  input  logic        h_v, h_we,
  input  logic [1:0]  h_sp,
  input  logic [17:0] h_off,
  input  logic [63:0] h_wd,
  output logic [63:0] h_rd,
  // arrivals: written at the end of the cycle
  input  logic [7:0]  a_v,
  input  logic [7:0]  a_rd  [8],
  input  logic [15:0] a_val [8],
  // SEND of the slots: registers
  output logic [7:0]  s_v,
  output logic [7:0]  s_x [8], s_y [8],  // column and row of the core
  output logic [7:0]  s_rd [8],
  output logic [15:0] s_val [8],
  // queue of the XSENDs, like the one of a core
  output logic [15:0] x_testa,
  input  logic        x_togli,
  output logic        e_vuota, e_piena, e_secca, e_two      // e_two: two XSENDs in one cycle
);
  localparam int S = 8, NB = 16, PB = 8, NP = S * 4;
  localparam int K = LF - 3;                                // stages after the ALU; the last one writes
  localparam int AB = $clog2(PC), XB = $clog2(XF);
  localparam logic [4:0] NOP = 0, SEND = 23, XSEND = 24, LLD = 21, LST = 22;

  wire h_write = h_v && h_we && !attivo;
  wire h_read  = h_v && !h_we && !attivo;

  // which fields are registers: {d, c, b, a}
  function automatic logic [3:0] fields(input logic [4:0] o);
    unique case (o)
      5'd2, 5'd4, 5'd7, 5'd8, 5'd9, 5'd10, 5'd11, 5'd15, 5'd17, 5'd18, 5'd19: fields = 4'b0011;
      5'd3, 5'd5, 5'd20, 5'd25, 5'd26, 5'd27: fields = 4'b0111;
      5'd6, 5'd12, 5'd13, 5'd14, 5'd16, 5'd23, 5'd24: fields = 4'b0001;
      5'd30: fields = 4'b1111;
      default: fields = 4'b0000;
    endcase
  endfunction

  // ---------------------------------------------------------------- when the engine stops, the first instruction of the next period is already
  // in the heads: their addresses are switched off, or the host would read the OR of them and of its own
  logic [DP:0] quiet;
  always_ff @(posedge clk) quiet <= rst ? '1 : drain ? (DP+1)'({quiet, 1'b1}) : '0;
  wire off = quiet[DP];

  // ---------------------------------------------------------------- program of each slot: memory, queue of 4 words, head. Like fnx4_core.sv
  typedef struct packed {
    logic        first, last;            // of the period
    logic [3:0]  reads;                  // fields that are registers
    logic [71:0] w;
  } entry_t;
  logic [71:0]   head [S];
  logic [15:0]   hit  [NP];              // port p (slot, field) reads bank b in this cycle
  logic [S-1:0]  head_v;                 // the head has an instruction that does something
  logic [S-1:0]  empty;
  logic [71:0]   im_q [S];
  logic [AB:0]   plen [S];
  logic [63:0]   low;                    // half 0 of a word, until its half 1 arrives
  always_ff @(posedge clk) if (h_write && h_sp == 2'd2 && !h_off[0]) low <= h_wd;

  generate
    for (genvar s = 0; s < S; s++) begin : g_slot
      (* ram_style = "ultra" *) logic [71:0] im [0:PC-1];
      logic [71:0]  word;
      logic [AB:0]  pc;
      logic         im_vq, im_first, im_last;
      entry_t       queue [0:3];
      logic [1:0]   q_out, q_in;
      logic [2:0]   q_n;
      logic         done;                // every word of this period has already been in the head
      logic         full;                // the head has a word of the program
      logic [15:0]  left;                // cycles that the head still takes (NOP #n takes n)
      wire          head_end = left <= 16'd1;
      wire          starts = prep_fine || (av && fine);
      wire          load = prep_fine || (av && head_end);
      wire entry_t  next = queue[q_out];
      wire          take = load && (q_n != 0) && (starts || !next.first);
      wire [2:0]    credit = q_n + {2'b0, im_vq} - {2'b0, take};
      wire          pc_last = (pc + 1'b1) == plen[s];
      wire          read = attivo && !prep_inizio && (plen[s] != 0) && (credit < 3'd4);
      wire          h_here = h_sp == 2'd2 && h_off[15:13] == 3'(s) && h_off[17:16] == 0;

      always_ff @(posedge clk) begin
        if (h_write && h_here && h_off[0]) im[h_off[1 +: AB]] <= {h_wd[7:0], low};
        word <= im[attivo ? pc[AB-1:0] : h_off[1 +: AB]];
      end
      always_ff @(posedge clk) begin
        if (rst) plen[s] <= '0;          // no program until the host writes one: the program of before must not start again
        else if (h_write && h_sp == 2'd3 && h_off == 18'(32 + s)) plen[s] <= h_wd[AB:0];
      end

      assign im_q[s] = word;

      wire [4:0]  next_op = next.w[71:67];
      wire [11:0] at [4];
      assign at[0] = next.w[54:43]; assign at[1] = next.w[42:31]; assign at[2] = next.w[30:19]; assign at[3] = next.w[18:7];
      always_ff @(posedge clk) begin
        im_first <= pc == 0;
        im_last <= pc_last;
        if (prep_inizio) begin
          pc <= '0; q_n <= '0; q_out <= '0; q_in <= '0; im_vq <= 1'b0; done <= 1'b1; left <= 16'd1; full <= 1'b0; head_v[s] <= 1'b0;
        end else begin
          im_vq <= read;
          if (read) pc <= pc_last ? '0 : pc + 1'b1;
          if (im_vq) begin queue[q_in] <= '{first: im_first, last: im_last, reads: fields(word[71:67]), w: word}; q_in <= q_in + 1'b1; end
          if (take) q_out <= q_out + 1'b1;
          q_n <= q_n + {2'b0, im_vq} - {2'b0, take};
          if (take) begin
            full <= 1'b1; done <= next.last; head_v[s] <= next_op != NOP;
            left <= (next_op == NOP) ? {next.w[50:43], next.w[38:31]} : 16'd1;
          end else if (load) begin
            full <= 1'b0; head_v[s] <= 1'b0; left <= 16'd1;                    // the program is over: wait for the next period
          end else if (av) left <= left - 1'b1;
        end
        if (take) head[s] <= next.w;
      end
      for (genvar k = 0; k < 4; k++) begin : g_hit
        always_ff @(posedge clk)
          if (off) hit[s*4+k] <= '0;
          else if (load) for (int b = 0; b < NB; b++) hit[s*4+k][b] <= take && next.reads[k] && at[k][11:8] == 4'(b);
      end
      // a word is missing, or the period starts again before the end of the program
      assign empty[s] = (plen[s] != 0) && ((av && fine && !head_end) || (load && ((q_n == 0) ? (starts || !done) : (starts && !next.first))));
      /* verilator lint_off UNUSEDSIGNAL */
      wire unused = full;
      /* verilator lint_on UNUSEDSIGNAL */
    end
  endgenerate
  assign e_vuota = |empty;

  // ---------------------------------------------------------------- the instructions on their way: cycle t+1 (_0), t+2 (_1), then K stages
  wire [S-1:0] v = {S{av}} & head_v;
  logic [S-1:0] v0, v1;
  logic [4:0]   op0 [S], op1 [S];
  logic [11:0]  rd0 [S], rd1 [S], a1 [S], b1 [S], c1 [S], a0 [S], b0 [S], c0 [S];
  logic [4:0]   f0 [S];
  logic [15:0]  fn1 [S];                                    // the function of a LUT, already read
  (* ram_style = "distributed" *) logic [15:0] tab [0:31];
  always_ff @(posedge clk) if (h_write && h_sp == 2'd3 && h_off[17:5] == 0) tab[h_off[4:0]] <= h_wd[15:0];
  always_ff @(posedge clk) begin
    v0 <= v; v1 <= v0;
    for (int s = 0; s < S; s++) begin
      op0[s] <= (head[s][71:67] inside {5'd25, 5'd26, 5'd27}) ? 5'd30 : head[s][71:67]; rd0[s] <= head[s][66:55]; a0[s] <= head[s][54:43]; b0[s] <= head[s][42:31]; c0[s] <= head[s][30:19]; f0[s] <= head[s][6:2];
      op1[s] <= op0[s]; rd1[s] <= rd0[s]; a1[s] <= a0[s]; b1[s] <= b0[s]; c1[s] <= c0[s];
      fn1[s] <= tab[f0[s]];
    end
  end

  // column and row of the core of a SEND: the number divided by NX, in the four cycles that the value takes anyway. In one cycle it is 15 levels of logic.
  // n = 64 h + l: the quotients and the remainders of the two parts from tables of 32 and 64 places, their sums, then one NX less if the remainder is too large
  function automatic logic [16:0] split(input logic [5:0] i, input int unit);      // {quotient, remainder} of i * unit
    split = '0;
    for (int k = 0; k < 64; k++) if (i == 6'(k)) split = {9'(k * unit / NX), 8'(k * unit % NX)};
  endfunction
  logic [16:0]  dh [S], dl [S];                             // cycle t+2
  logic [8:0]   dq [S], dr [S];                             // cycle t+3
  logic [7:0]   eq [4:LF][S], eq1 [4:LF][S], er [4:LF][S];  // cycle t+4: as it is, and with one NX less
  logic [8:0]   er1 [4:LF][S];
  always_ff @(posedge clk)
    for (int s = 0; s < S; s++) begin
      dh[s] <= split({1'b0, b0[s][10:6]}, 64); dl[s] <= split(b0[s][5:0], 1);
      dq[s] <= dh[s][16:8] + dl[s][16:8]; dr[s] <= {1'b0, dh[s][7:0]} + {1'b0, dl[s][7:0]};
      eq[4][s] <= dq[s][7:0]; eq1[4][s] <= dq[s][7:0] + 8'd1; er[4][s] <= dr[s][7:0]; er1[4][s] <= dr[s] - 9'(NX);
      for (int e = 5; e <= LF; e++) begin eq[e][s] <= eq[e-1][s]; eq1[e][s] <= eq1[e-1][s]; er[e][s] <= er[e-1][s]; er1[e][s] <= er1[e-1][s]; end
    end

  logic [S-1:0] pv [1:K], ps [1:K], px [1:K];               // writes a register, SEND, XSEND
  logic [11:0]  prd [1:K][S];
  logic [16:0]  pr  [1:K][S];
  logic [S-1:0] wv;                                         // the writes of the cycle before, for who read the bank in that cycle
  logic [16:0]  wd [S];

  // ---------------------------------------------------------------- banks: 4 copies, one for each field. Within a cycle all the slots that read a bank
  // through the same field ask for the same register (K5), so the OR of the addresses is that register
  logic [16:0] qr [NB][4];
  generate
    for (genvar b = 0; b < NB; b++) begin : g_bank
      logic        we;
      logic [7:0]  wa;
      logic [16:0] w;
      wire         h_here = h_sp == 2'd0 && h_off[11:8] == 4'(b) && h_off[17:12] == 0;
      if (b < PB) begin : g_from
        always_comb begin
          we = attivo ? a_v[b] : (h_write && h_here);
          wa = attivo ? a_rd[b] : h_off[7:0];
          w  = attivo ? {1'b0, a_val[b]} : h_wd[16:0];
        end
      end else begin : g_from
        always_comb begin
          we = attivo ? pv[K][b-PB] : (h_write && h_here);
          wa = attivo ? prd[K][b-PB][7:0] : h_off[7:0];
          w  = attivo ? pr[K][b-PB] : h_wd[16:0];
        end
      end
      for (genvar c = 0; c < 4; c++) begin : g_copy
        (* ram_style = "distributed" *) logic [16:0] m [0:255] /*verilator public_flat_rw*/;
        logic [7:0] at;
        always_comb begin
          at = (c == 0 && h_read && h_here) ? h_off[7:0] : 8'd0;
          for (int s = 0; s < S; s++) if (hit[s*4+c][b]) at |= head[s][(c == 0 ? 43 : c == 1 ? 31 : c == 2 ? 19 : 7) +: 8];
        end
        always_ff @(posedge clk) begin
          if (we) m[wa] <= w;
          qr[b][c] <= m[at];
        end
      end
    end
  endgenerate

  // ---------------------------------------------------------------- operands: the bank, or the value written at the end of the cycle before
  logic [16:0]  opnd [NP];
  logic [3:0]   bank [NP];
  logic [S-1:0] same [NP];                                  // slot w was writing the register that port p was reading
  always_ff @(posedge clk)
    for (int p = 0; p < NP; p++) begin : operands
      logic [11:0] at;
      logic [16:0] x;
      at = head[p/4][(p % 4 == 0 ? 43 : p % 4 == 1 ? 31 : p % 4 == 2 ? 19 : 7) +: 12];
      bank[p] <= (p == 0 && !attivo) ? h_off[11:8] : at[11:8];
      for (int w = 0; w < S; w++) same[p][w] <= attivo && at == {4'(PB + w), prd[K][w][7:0]};
      x = qr[bank[p]][p % 4];
      for (int w = 0; w < S; w++) if (same[p][w] && wv[w]) x = wd[w];
      opnd[p] <= x;
    end

  // ---------------------------------------------------------------- the field step, cycle t+2. Word: 18:15 rot, 14:11 w - 1, 10:7 pos; which source: 6:5, or for a
  // LUT its code, 25 a, 26 b, 27 c; 4:1 the bit of c that a MUX looks at. A LUT with a step has no source d, and keeps 6:2 for its function
  logic [1:0]  w0 [S], w1 [S];
  logic [3:0]  r0 [S], r1 [S], n0 [S], z0 [S], t0 [S], t1 [S];
  logic [15:0] m1 [S];
  logic [16:0] opnd_f [NP], opnd_s [NP];
  logic [4:0]  op1_s [S];
  logic [11:0] rd1_s [S], a1_s [S], b1_s [S], c1_s [S];
  logic [15:0] fn1_s [S];
  logic [S-1:0] v1_s;
  always_ff @(posedge clk) begin
    for (int s = 0; s < S; s++) begin
      w0[s] <= (head[s][71:67] == 5'd25) ? 2'd1 : (head[s][71:67] == 5'd26) ? 2'd2 : (head[s][71:67] == 5'd27) ? 2'd3 : (head[s][71:67] == 5'd30) ? 2'd0 : head[s][6:5];
      {r0[s], n0[s], z0[s]} <= head[s][18:7]; t0[s] <= head[s][4:1];
      w1[s] <= w0[s]; r1[s] <= r0[s]; m1[s] <= (16'hFFFF >> (4'd15 - n0[s])) << z0[s]; t1[s] <= (op0[s] == 5'd20) ? t0[s] : 4'd0;
      op1_s[s] <= op1[s]; rd1_s[s] <= rd1[s]; a1_s[s] <= a1[s]; b1_s[s] <= b1[s]; c1_s[s] <= c1[s]; fn1_s[s] <= fn1[s];
    end
    v1_s <= v1;
    for (int p = 0; p < NP; p++) opnd_s[p] <= opnd_f[p];
  end
  always_comb
    for (int s = 0; s < S; s++) begin : step
      logic [15:0] fx, ft, cb;
      for (int e = 0; e < 4; e++) opnd_f[s*4+e] = opnd[s*4+e];
      fx = (w1[s] == 2'd1) ? opnd[s*4][15:0] : (w1[s] == 2'd2) ? opnd[s*4+1][15:0] : opnd[s*4+2][15:0];
      ft = 16'({fx, fx} >> r1[s]) & m1[s];
      cb = opnd[s*4+2][15:0] >> t1[s];
      if (op1[s] == 5'd20) opnd_f[s*4+2][0] = cb[0];
      if (w1[s] == 2'd1) opnd_f[s*4] = {1'b0, ft};
      if (w1[s] == 2'd2) opnd_f[s*4+1] = {1'b0, ft};
      if (w1[s] == 2'd3) opnd_f[s*4+2] = {1'b0, ft};
    end

  // ---------------------------------------------------------------- ALU, cycle t+2: the operations of corsia-v4.csv
  logic [16:0] res [S];
  always_comb
    for (int s = 0; s < S; s++) begin : alu
      logic [15:0] a, b, t;
      logic [16:0] c, z;
      logic [31:0] m;
      a = opnd_s[s*4][15:0]; b = opnd_s[s*4+1][15:0]; c = opnd_s[s*4+2];
      m = a * b; t = '0; z = '0;
      unique case (op1_s[s])
        5'd1:  z = {1'b0, a1_s[s][7:0], b1_s[s][7:0]};
        5'd2:  z = {1'b0, a} + {1'b0, b};
        5'd3:  z = {1'b0, a} + {1'b0, b} + 17'(c[16]);
        5'd4:  z = {a < b, a - b};
        5'd5:  z = {{1'b0, a} < ({1'b0, b} + 17'(c[16])), a - b - 16'(c[16])};
        5'd6:  z = {16'd0, opnd_s[s*4][16]};
        5'd7:  z = {1'b0, m[15:0]};
        5'd8:  z = {1'b0, m[31:16]};
        5'd9:  z = {1'b0, a & b};
        5'd10: z = {1'b0, a | b};
        5'd11: z = {1'b0, a ^ b};
        5'd12: z = {1'b0, a << b1_s[s][3:0]};
        5'd13: z = {1'b0, a >> b1_s[s][3:0]};
        5'd14: z = {1'b0, 16'($signed(a) >>> b1_s[s][3:0])};
        5'd15: z = {1'b0, 16'({b, a} >> c1_s[s][3:0])};
        5'd16: begin t = a >> b1_s[s][3:0]; z = {1'b0, t & (c1_s[s][4] ? 16'hFFFF : (16'd1 << c1_s[s][3:0]) - 16'd1)}; end
        5'd17: z = {16'd0, a == b};
        5'd18: z = {16'd0, a < b};
        5'd19: z = {16'd0, $signed(a) < $signed(b)};
        5'd20: z = {1'b0, c[0] ? a : b};
        5'd30: for (int i = 0; i < 16; i++) z[i] = fn1_s[s][{opnd_s[s*4+3][i], c[i], b[i], a[i]}];
        SEND, XSEND: z = {1'b0, a};                         // the carry does not travel
        default: z = '0;
      endcase
      res[s] = z;
    end
  always_ff @(posedge clk) begin
    for (int s = 0; s < S; s++) begin
      pv[1][s] <= v1_s[s] && op1_s[s] != SEND && op1_s[s] != XSEND && op1_s[s] != LLD && op1_s[s] != LST;
      ps[1][s] <= v1_s[s] && op1_s[s] == SEND;
      px[1][s] <= v1_s[s] && op1_s[s] == XSEND;
      prd[1][s] <= rd1_s[s]; pr[1][s] <= res[s];
    end
    for (int e = 2; e <= K; e++) begin
      pv[e] <= pv[e-1]; ps[e] <= ps[e-1]; px[e] <= px[e-1]; prd[e] <= prd[e-1]; pr[e] <= pr[e-1];
    end
    wv <= pv[K]; wd <= pr[K];
    s_v <= attivo ? ps[K] : '0;
    for (int s = 0; s < S; s++) begin
      s_x[s] <= er1[LF][s][8] ? er[LF][s] : er1[LF][s][7:0]; s_y[s] <= er1[LF][s][8] ? eq[LF][s] : eq1[LF][s]; s_rd[s] <= prd[K][s][7:0]; s_val[s] <= pr[K][s][15:0];
    end
  end

  // ---------------------------------------------------------------- queue of the XSENDs: at most one per cycle in the 8 slots (K12)
  (* ram_style = "distributed" *) logic [15:0] xf [0:XF-1];
  logic [XB:0] x_w /*verilator public_flat_rd*/, x_r /*verilator public_flat_rd*/;
  logic [15:0] x_val /*verilator public_flat_rd*/;
  wire         x_we /*verilator public_flat_rd*/ = attivo && |px[K];
  wire [XB:0]  x_rn = x_r + {{XB{1'b0}}, x_togli};
  always_comb begin
    x_val = '0;
    for (int s = 0; s < S; s++) if (px[K][s]) x_val |= pr[K][s][15:0];
  end
  always_ff @(posedge clk) begin
    if (x_we) xf[x_w[XB-1:0]] <= x_val;
    x_testa <= xf[x_rn[XB-1:0]];
    if (prep_inizio) begin x_w <= '0; x_r <= '0; end
    else begin x_w <= x_w + {{XB{1'b0}}, x_we}; x_r <= x_rn; end
  end
  assign e_piena = x_we && (x_w - x_r) == (XB+1)'(XF);
  assign e_secca = x_togli && x_w == x_r;
  assign e_two = attivo && (px[K] & (px[K] - 1'b1)) != 0;

  // ---------------------------------------------------------------- answers to the host: request at r, bank or memory at r+1, choice at r+2, out at r+3
  logic        r1_reg, r1_prog, r1_ctl, r1_half, r2_reg;
  logic [2:0]  r1_slot;
  logic [15:0] r1_word;
  logic [63:0] r2_other;
  always_ff @(posedge clk) begin
    r1_reg <= h_read && h_sp == 2'd0 && h_off[17:12] == 0;
    r1_prog <= h_read && h_sp == 2'd2 && h_off[17:16] == 0;
    r1_ctl <= h_read && h_sp == 2'd3 && h_off < 18'd40;
    r1_half <= h_off[0]; r1_slot <= h_off[15:13];
    r1_word <= h_off[5] ? 16'(plen[h_off[2:0]]) : tab[h_off[4:0]];
    r2_reg <= r1_reg;
    r2_other <= r1_prog ? (r1_half ? {56'b0, im_q[r1_slot][71:64]} : im_q[r1_slot][63:0]) : r1_ctl ? {48'b0, r1_word} : '0;
    h_rd <= r2_reg ? {47'b0, opnd[0]} : r2_other;
  end

  // for the test bench: the writes of the banks
  /* verilator lint_off UNUSEDSIGNAL */
  logic [NB-1:0] t_we /*verilator public_flat_rd*/;
  logic [7:0]    t_wa [NB] /*verilator public_flat_rd*/;
  logic [16:0]   t_wd [NB] /*verilator public_flat_rd*/;
  /* verilator lint_on UNUSEDSIGNAL */
  generate
    for (genvar b = 0; b < NB; b++) begin : g_trace
      assign t_we[b] = g_bank[b].we && attivo; assign t_wa[b] = g_bank[b].wa; assign t_wd[b] = g_bank[b].w;
    end
  endgenerate

  if (LF < 4 || NX > 255 || PC > 4096 || PC != 1 << AB || XF != 1 << XB) begin : g_sizes
    $fatal(1, "fnx5_lane: LF at least 4, NX at most 255, PC and XF powers of 2, PC at most 4,096");
  end
endmodule
