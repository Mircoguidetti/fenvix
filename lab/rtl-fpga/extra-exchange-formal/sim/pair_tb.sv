// Two FPGAs which exchange lines and credits through a memory, run in Verilator with the harnesses of the proofs around the original modules.
// Two uses: (1) every `assume` of send_ind.sv and recv_ind.sv is checked on an exchange that really works (Verilator treats it as an assertion), so the
// proofs are not about an empty world; (2) every `cover` must happen. All the asserts of the harnesses are checked on the way too.
// The memory is unkind, as the contract allows: writes become visible late and out of order, reads come back in any order and mixed, some with an old
// or damaged line. Both FPGAs are turned off with traffic in flight and on again. In the last part the machine misbehaves (errors 3, 4 and 5).
module pair_tb;
  logic clk = 0; always #5 clk = !clk;
  int unsigned cyc = 0, seed, cycles, dummy;
  logic rst = 1; logic [1:0] on = 0;
  function automatic logic one_in(input int unsigned n); one_in = $urandom_range(n - 1) == 0; endfunction

  localparam int RA = 9, LAG = 256;
  logic [511:0] mem [0:1][0:(1<<RA)-1];               // [reader]: ring where the other one writes to it
  logic [47+16:0] bells [0:1];                        // [reader]: the bell of the other one
  typedef struct packed { logic v; int unsigned t; logic bell; logic [RA-1:0] i; logic [511:0] d; } late_t;
  logic [1:0] quiet, busy;
  logic [1:0] all_off_q;
  logic wipe = 0;
  int unsigned off_at, state = 0, wait_n = 0, turns = 0;
  logic spoil = 0;                                    // +spoil: the memory breaks a rule at once, and an `assume` must say so
  logic wild = 0;                                     // the last part: errors on purpose
  wire late_part = cyc > cycles - cycles / 8;

  logic [1:0][8:0][23:0] tail_to, head_to, head_from;
  logic [1:0] b_v; logic [1:0][1:0] b_r;

  for (genvar n = 0; n < 2; n++) begin : fpga
    localparam logic [2:0] ME = 3'(n); localparam logic [3:0] OTHER = 4'(1 - n);
    // ---- machine
    logic tx_v = 0, tx_ultima = 0, cr_v = 0, o_ready = 0, cred_pronto = 0; logic [7:0] tx_a = 0, tx_riga = 0, left = 0; logic [15:0] tx_lotto = 0, cr_lotto = 0, tx_corsa = 0;
    logic [31:0] tx_k = 0; logic [511:0] tx_d = 0; int unsigned pause = 0, cpause = 0; logic quick = 1;
    // ---- bus
    logic awready = 0, wready = 0, bvalid = 0, arready = 0, rvalid = 0, rlast = 0; logic [1:0] bresp = 0, rresp = 0; logic [4:0] rid = 0; logic [511:0] rdata = 0;
    logic pick = 1'($urandom), pick0 = 0, pick1 = 0; logic [5:0] sel0 = 0, sel1 = 0;

    send_ind s (.clk, .rst, .on(on[n]), .tx_v, .tx_ultima, .cr_v, .m_awready(awready), .m_wready(wready), .m_bvalid(bvalid), .pick,
      .tx_a, .tx_riga, .cr_a({4'd0, OTHER}), .tx_lotto, .tx_corsa, .cr_lotto, .tx_k, .tx_d, .m_bresp(bresp), .head_to(head_to[n]), .head_from(head_from[n]),
      .me(ME), .ring_a(4'(RA)), .wp(OTHER), .session(16'h1234), .credit_wait(16'd20), .active(9'(1 << OTHER)), .high(38'd5));
    recv_ind r (.clk, .rst, .on(on[n]), .o_ready, .cred_pronto, .m_arready(arready), .m_rvalid(rvalid), .m_rlast(rlast), .pick0, .pick1,
      .m_rid(rid), .m_rdata(rdata), .m_rresp(rresp), .tail_to(tail_to[n]), .me(ME), .ring_a(4'(RA)), .wp(OTHER), .session(16'h1234), .cadence(16'd16),
      .active(9'(1 << OTHER)), .high(38'd5), .sel0, .sel1, .never_t(24'hABCDEF), .never_h(24'hBCDEF1), .ci(4'd1));
    assign tail_to[n] = s.tail_to; assign head_to[n] = r.head_to; assign head_from[n] = r.head_from; assign quiet[n] = s.quiet && r.quiet;

    always_ff @(posedge clk) begin
      // which line or credit the harness follows (one for a run): often the header of a message and its second line
      if (cyc == 0) pick <= one_in(2); else pick <= one_in(8);
      pick0 <= one_in(4); sel0 <= one_in(2) ? 6'd0 : 6'($urandom); pick1 <= one_in(4); sel1 <= one_in(2) ? 6'd2 : 6'($urandom);
      if (one_in(400)) quick <= !quick;
      o_ready <= quick || one_in(3); cred_pronto <= quick || one_in(3);
      if (rst || !on[n]) begin tx_v <= 0; cr_v <= 0; pause <= 20; left <= 0; end
      else begin
        if (!tx_v || s.tx_pronto) begin
          tx_v <= 0;
          for (int i = 0; i < 16; i++) tx_d[32*i +: 32] <= $urandom;
          if (left != 0) begin tx_v <= 1; tx_riga <= tx_riga + 8'd1; tx_ultima <= left == 1; left <= left - 8'd1; end
          else if (pause != 0) pause <= pause - 1;
          else begin
            automatic logic [7:0] l = one_in(3) ? 8'($urandom_range(100, 1)) : 8'($urandom_range(4, 1));
            tx_v <= 1; tx_riga <= wild && one_in(20) ? 8'd3 : 8'd0; tx_ultima <= l == 1; left <= l - 8'd1; tx_lotto <= 16'($urandom); tx_corsa <= 16'($urandom); tx_k <= $urandom;
            tx_a <= one_in(12) ? {5'd0, ME} : wild && one_in(10) ? 8'd6 : {4'd0, OTHER};
            pause <= quick ? $urandom_range(3) : one_in(5) ? 600 : $urandom_range(60);
          end
        end
        if (!cr_v || s.cr_pronto) begin
          cr_v <= cpause == 0; cr_lotto <= 16'($urandom);
          cpause <= cpause != 0 ? cpause - 1 : one_in(4) ? $urandom_range(300) : $urandom_range(2);
        end
      end
    end

    // ---- writes: address and data each at its own pace; what is written shows up after a while, not in order
    logic [71:0] awq [0:63]; logic [5:0] aww = 0, awr = 0, wr = 0, br = 0; logic [7:0] beat = 0; late_t late [0:LAG-1]; logic [7:0] lw = 0;
    int unsigned n_late;
    always_ff @(posedge clk) begin
      awready <= quick || one_in(4); wready <= quick || one_in(3);
      if (s.m_awvalid && awready) begin awq[aww] <= {s.m_awlen, s.m_awaddr}; aww <= aww + 1; end
    end
    // the data of a burst are kept until its address is there
    logic [576:0] wq [0:1023]; logic [9:0] ww = 0, wt = 0;
    always_ff @(posedge clk) begin
      if (s.m_wvalid && wready) begin wq[ww] <= {s.m_wlast, s.m_wstrb, s.m_wdata}; ww <= ww + 1; end
      if (wr != aww && wt != ww && !late[lw].v) begin
        automatic logic [576:0] w = wq[wt]; automatic logic [71:0] a = awq[wr];
        automatic late_t e;
        e.v = 1; e.bell = a[21]; e.i = RA'(a[14:6] + 9'(beat)); e.d = a[21] ? 512'(w[64*n +: 64]) : w[511:0];
        e.t = cyc + (a[21] ? $urandom_range(30) : one_in(30) ? $urandom_range(300) : $urandom_range(20));
        if (a[25:22] != OTHER || w[576] != (beat == a[71:64]) || w[575:512] != (a[21] ? 64'hFF << (8 * n) : '1)) $error("write to a wrong place");
        late[lw] <= e; lw <= lw + 1; wt <= wt + 1; beat <= w[576] ? 8'd0 : beat + 8'd1; if (w[576]) wr <= wr + 1;
      end
      for (int i = 0; i < LAG; i++) if (late[i].v && late[i].t <= cyc) begin
        late[i].v <= 0; if (late[i].bell) bells[OTHER[0]] <= late[i].d[63:0]; else mem[OTHER[0]][late[i].i] <= late[i].d;
      end


      if (br != wr && !bvalid && one_in(2)) begin bvalid <= 1; br <= br + 1; bresp <= wild && one_in(20) ? 2'd2 : 2'd0; end else bvalid <= 0;
      n_late = 0; for (int i = 0; i < LAG; i++) n_late += 32'(late[i].v); busy[n] <= n_late != 0 || wr != aww || wt != ww;
      if (wipe) begin for (int i = 0; i < (1 << RA); i++) mem[n][i] <= '0; bells[n] <= '0; end
    end

    // ---- reads: one entry per ID, any order, mixed
    typedef struct packed { logic v; logic [63:0] a; logic [7:0] l, b; int unsigned t; } rd_t;
    rd_t rd [0:31];
    always_ff @(posedge clk) begin
      arready <= quick || one_in(3); rvalid <= 0;
      if (r.m_arvalid && arready) begin
        if (rd[r.m_arid].v) $error("two reads with one ID");
        rd[r.m_arid] <= '{1'b1, r.m_araddr, r.m_arlen, 8'd0, cyc + 5 + $urandom_range(40)};
      end
      if (quick || one_in(2)) begin
        automatic int k = -1; automatic int s0 = int'($urandom_range(31));
        for (int j = 0; j < 32; j++) if (rd[(s0 + j) % 32].v && rd[(s0 + j) % 32].t <= cyc) k = (s0 + j) % 32;
        if (k >= 0) begin
          automatic rd_t e = rd[k]; automatic logic [511:0] d;
          if (e.a[25:22] == 4'd15) d = 512'(bells[n]) << (64 * (1 - n));
          else begin d = mem[n][RA'(e.a[14:6] + 9'(e.b))]; if (one_in(150)) d[$urandom_range(511)] ^= 1'b1; end      // damaged only on the way: the next read is good
          if (wild && e.a[25:22] == 4'd15 && one_in(40)) d[64 * (1 - n) + 24 +: 24] += 24'd5000;                    // a bell which cannot be: error 5
          rvalid <= 1; rid <= 5'(k); rdata <= d; rresp <= wild && one_in(300) ? 2'd2 : 2'd0; rlast <= (e.b == e.l) != spoil;
          if (e.b == e.l) rd[k].v <= 0; else rd[k].b <= e.b + 8'd1;
        end
      end
    end
    int unsigned lines = 0, credits = 0, rereads = 0;
    always_ff @(posedge clk) begin lines <= lines + 32'(r.o_v && o_ready); credits <= credits + 32'(r.cred_v && cred_pronto); rereads <= rereads + 32'(r.n_reread); end
  end

  // ---- on, off with traffic in flight, memory wiped, on again
  always_ff @(posedge clk) begin
    cyc <= cyc + 1; rst <= 0; wipe <= 0;
    case (state)
      0: if (cyc > 20 && quiet == 2'b11) begin on <= 2'b11; state <= 1; off_at <= cyc + $urandom_range(4000, 500); wild <= late_part; end
      1: if (cyc >= off_at) begin on[turns % 2] <= 0; state <= 2; wait_n <= $urandom_range(6); end
      2: if (wait_n != 0) wait_n <= wait_n - 1; else begin on <= 0; state <= 3; turns <= turns + 1; end
      3: if (quiet == 2'b11 && busy == 0) begin wipe <= 1; state <= 4; wait_n <= 5; end
      4: if (wait_n != 0) wait_n <= wait_n - 1; else state <= 0;
    endcase
    if (cyc == cycles) begin
      $display("seed %0d: %0d cycles, turned on %0d times, lines %0d %0d, credits %0d %0d, reads again %0d %0d", seed, cycles, turns, fpga[0].lines, fpga[1].lines, fpga[0].credits, fpga[1].credits, fpga[0].rereads, fpga[1].rereads);
      $finish;
    end
  end
  initial begin
    if (!$value$plusargs("seed=%d", seed)) seed = 1;
    if (!$value$plusargs("cycles=%d", cycles)) cycles = 30000;
    dummy = $urandom(seed); spoil = $test$plusargs("spoil") != 0;
    for (int a = 0; a < 2; a++) begin bells[a] = '0; for (int i = 0; i < (1 << RA); i++) mem[a][i] = '0; end
  end
endmodule
