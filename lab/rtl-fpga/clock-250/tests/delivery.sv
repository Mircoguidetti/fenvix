// The delivery of today (old_consegna: the same file with another name) and the new one beside it: random lots from the network, starts, stops, drains, resets of 1 to 4 cycles.
// Every cycle: what is written in the cassettes, the events, `ferma`, the error. The credits may be later in the new one: at every stop the same ones must have come back.
module bench;
  parameter int N = 20, DT = 2;
  localparam int CN = 8, NLOT = 64, NCON = 4096, NRIGHE = 1024;
  logic clk = 0, rst_o = 1, rst_n = 1, ju = 0, rx_v = 0, tc_we = 0, da_we = 0, cr_pronto = 0, ultima = 0;
  logic [1:0]   stato = 0;
  logic [15:0]  corsa = 100, rx_lotto = 0, rx_corsa = 0;
  logic [31:0]  j = 0, rx_k = 0;
  logic [2:0]   q_max = 1;
  logic [7:0]   rx_riga = 0;
  logic [511:0] rx_d = 0;
  logic [13:0]  tc_wa = 0;
  logic [6:0]   da_wa = 0;
  logic [63:0]  wd = 0;
  logic [N-1:0] cv [2];
  logic [11:0]  ca0 [N], ca1 [N];
  logic [15:0]  cd0 [N], cd1 [N];
  typedef struct packed { logic pv; logic [5:0] pl; logic ps, fv, fk; logic [15:0] fw; logic ferma, err; } ev_t;
  ev_t          ev [2];
  logic         cr_v [2];
  logic [7:0]   cr_a [2];
  logic [15:0]  cr_l [2];
  always #1 clk = !clk;
  old_consegna #(.N(N), .CN(CN), .DT(DT)) u_old (.clk, .rst(rst_o), .stato, .corsa, .j_ap(j), .j_ap_su(ju), .q_max, .rx_v, .rx_lotto, .rx_corsa, .rx_k, .rx_riga, .rx_ultima(ultima), .rx_d,
    .tc_we, .tc_wa, .tc_wd(wd), .da_we, .da_wa, .da_wd(wd), .cw_v(cv[0]), .cw_a(ca0), .cw_d(cd0), .pronto_v(ev[0].pv), .pronto_l(ev[0].pl), .pronto_stato(ev[0].ps),
    .ferm_v(ev[0].fv), .ferm_k0(ev[0].fk), .ferm_w(ev[0].fw), .ferma(ev[0].ferma), .e_arrivo(ev[0].err), .cr_v(cr_v[0]), .cr_pronto, .cr_a(cr_a[0]), .cr_lotto(cr_l[0]));
  fnx4_consegna #(.N(N), .CN(CN), .DT(DT)) u_new (.clk, .rst(rst_n), .stato, .corsa, .j_ap(j), .j_ap_su(ju), .q_max, .rx_v, .rx_lotto, .rx_corsa, .rx_k, .rx_riga, .rx_ultima(ultima), .rx_d,
    .tc_we, .tc_wa, .tc_wd(wd), .da_we, .da_wa, .da_wd(wd), .cw_v(cv[1]), .cw_a(ca1), .cw_d(cd1), .pronto_v(ev[1].pv), .pronto_l(ev[1].pl), .pronto_stato(ev[1].ps),
    .ferm_v(ev[1].fv), .ferm_k0(ev[1].fk), .ferm_w(ev[1].fw), .ferma(ev[1].ferma), .e_arrivo(ev[1].err), .cr_v(cr_v[1]), .cr_pronto, .cr_a(cr_a[1]), .cr_lotto(cr_l[1]));
  for (genvar i = 0; i < 32; i++) begin : g_same         // words never written: the same in both (after the garbage of the power-on)
    initial #6 for (int a = 0; a < NRIGHE; a++) begin u_old.g_mem[i].m[a] = 16'(a * 1103 + i * 977 + 5); u_new.g_mem[i].m[a] = 16'(a * 1103 + i * 977 + 5); end
  end

  int bad = 0, checked = 0, writes = 0, entered = 0, stops = 0, credits = 0, late = 0, resets = 0, sized = 0;
  bit big = 0, closing = 0;                        // big: the sizes of the real programs, up to 64 lots, a lot up to 200 rows and 2,200 steps; closing: only the lots that are half way go on
  bit look = 0, quiet = 0;                         // quiet: after a reset the new one must not write anything
  int back [2][NLOT];
  int nl, q, nr;
  int righe [NLOT];
  task automatic wrong(string what);
    if (bad < 5) $display("WRONG at %0t: %s", $time, what);
    bad++;
  endtask
  always @(posedge clk) begin
    if (look) begin
      checked++;
      if (cv[0] != cv[1]) wrong("which cassettes are written");
      for (int n = 0; n < N; n++) if (cv[0][n]) begin
        writes++;
        if (ca0[n] != ca1[n] || cd0[n] != cd1[n]) wrong($sformatf("core %0d: %h in %h, the new one %h in %h", n, cd0[n], ca0[n], cd1[n], ca1[n]));
      end
      if (ev[0].pv != ev[1].pv || ev[0].fv != ev[1].fv || ev[0].ferma != ev[1].ferma || ev[0].err != ev[1].err) wrong($sformatf("events %h, the new one %h", ev[0], ev[1]));
      if (ev[0].pv && {ev[0].pl, ev[0].ps} != {ev[1].pl, ev[1].ps}) wrong("which lot is ready");
      if (ev[0].fv && {ev[0].fk, ev[0].fw} != {ev[1].fk, ev[1].fw}) wrong("the word of the stop");
      entered += int'(ev[0].pv); stops += int'(ev[0].fv);
      if (cr_v[0] != cr_v[1]) late++;
      for (int s = 0; s < 2; s++) if (cr_v[s] && cr_pronto) begin
        if (int'(cr_l[s]) >= nl * 3 + 1000 || cr_l[s] < 1000 || (cr_l[s] - 1000) % 3 != 0 || cr_a[s] != 8'(cr_l[s] * 7)) wrong("a credit for nobody");
        else back[s][(cr_l[s] - 1000) / 3]++;
        credits++;
      end
    end
    if (quiet && (cv[1] != 0 || ev[1].pv || ev[1].fv || cr_v[1])) wrong("something is written after the reset");
  end

  // the credits go around: while a lot has one to give back, no more than one lap of the others may pass in front of it
  int passed [NLOT], longest = 0;
  always @(posedge clk) if (rst_n || !look) for (int l = 0; l < NLOT; l++) passed[l] = 0;
    else for (int l = 0; l < NLOT; l++) begin
      if (!u_new.deve_b[l] || u_new.cr_prende && u_new.cs_l == 6'(l)) passed[l] = 0;
      else if (u_new.cr_prende) begin
        passed[l]++;
        if (passed[l] > longest) longest = passed[l];
        if (passed[l] > nl + 1) begin wrong("a lot waits for its credit while others get more than one"); passed[l] = 0; end
      end
    end

  int ready = 100;
  always @(negedge clk) cr_pronto = int'($urandom_range(99)) < ready;
  function automatic int r(int a, int b); return int'($urandom_range(b, a)); endfunction
  task automatic step(int n = 1); repeat (n) @(negedge clk); endtask

  int sent [NLOT], row [NLOT];
  logic [15:0] c_of [NLOT];
  logic [31:0] k_of [NLOT];
  task automatic load();
    int base, first, room;
    look = 0; quiet = 0;
    q = r(1, 4); nl = big ? r(40, 64) : r(1, 10); room = NRIGHE / q - nl; base = 0; first = 0; q_max = 3'(q);
    for (int l = 0; l < nl; l++) begin
      int steps, kind;
      kind = r(0, 5) == 0 ? 2 : r(0, 1);
      righe[l] = kind == 2 ? 1 : r(1, 4);
      steps = kind == 2 || r(0, 9) == 0 ? 0 : r(1, 6);
      if (big && l < 2) begin                      // two long ones: they get half of the rows of the network, or they would never be whole
        kind = l; righe[l] = r(100, 200); steps = l == 0 ? r(900, 2200) : r(100, 300);
      end else if (big && kind != 2) begin righe[l] = r(1, 16); if (steps != 0) steps = r(1, 25); end
      if (righe[l] > room + 1) righe[l] = room + 1;
      room -= righe[l] - 1;
      da_we = 1; da_wa = {6'(l * 5), 1'b0}; wd = {4'b0, 16'(steps), 16'(first), 10'(righe[l]), 16'(base), 2'(kind)}; step();
      da_wa = {6'(l * 5), 1'b1}; wd = 64'({16'(1000 + l * 3), 8'((1000 + l * 3) * 7)}); step();
      da_we = 0;
      for (int s = 0; s < steps; s++) begin
        logic [255:0] w;
        w = '0; w[9:0] = 10'(r(0, righe[l] - 1));
        for (int i = 0; i < CN; i++) begin         // sometimes two lanes for the same core, sometimes a number that no core has
          w[10 + 28*i] = r(0, 9) != 0; w[11 + 28*i +: 11] = 11'(r(0, 19) == 0 ? N + r(0, 40) : r(0, N - 1)); w[22 + 28*i +: 11] = 11'($urandom); w[33 + 28*i +: 5] = 5'($urandom);
        end
        for (int p = 0; p < 4; p++) begin tc_we = 1; tc_wa = {12'(first + s), 2'(p)}; wd = w[p*64 +: 64]; step(); end
        tc_we = 0;
      end
      first += steps; base += righe[l] * q;
      sent[l] = 0; row[l] = 0; back[0][l] = 0; back[1][l] = 0;
    end
    step(2);
  endtask
  // one cycle of the network: a row of a lot, of the ones that have a credit
  task automatic net(int often);
    rx_v = 0;
    if (r(0, 99) < often) begin
      int l, b;
      l = r(0, big && r(0, 1) == 1 ? 1 : nl - 1);
      if (closing) for (int i = 0; i < nl && row[l] == 0; i++) l = (l + 1) % nl;
      b = back[0][l] < back[1][l] ? back[0][l] : back[1][l];
      if (row[l] != 0 || sent[l] - b < q) begin
        if (row[l] == 0) begin
          int c;
          c = r(0, 19);
          c_of[l] = c == 0 ? corsa - 1 : c == 1 ? corsa + 1 : corsa;
          k_of[l] = j + 32'(r(0, 4)) - 2;
        end
        rx_v = 1; rx_lotto = 16'(6'(l * 5)); rx_corsa = c_of[l]; rx_k = k_of[l]; rx_riga = 8'(row[l]); ultima = row[l] == righe[l] - 1;
        for (int i = 0; i < 16; i++) rx_d[i*32 +: 32] = $urandom;
        if (ultima) begin row[l] = 0; sent[l]++; end else row[l]++;
      end
    end
  endtask
  task automatic cycle(int often, int turn);       // turn: one cycle in how many the period changes
    net(often);
    ju = stato >= 2 && r(0, turn) == 0;
    step();
    if (ju) begin j++; ju = 0; end
  endtask
  task automatic drain();                          // everything that waits becomes old, and is thrown away
    bit more;
    closing = big;
    for (int i = 0; i < 100000; i++) begin
      more = 0;
      for (int l = 0; l < nl; l++) if (row[l] != 0) more = 1;
      if (!more) break;
      cycle(100, 1000000);
      // only lots that are half way go on
    end
    closing = 0; rx_v = 0; step(4);
    stato = 0; corsa += 16'd50; step(1);
    stato = 1; step(3); stato = 0;
    for (int i = 0; i < 5000; i++) begin
      more = 0;
      for (int l = 0; l < nl; l++) for (int s = 0; s < 2; s++) if (back[s][l] != sent[l]) more = 1;
      if (!more) break;
      step();
    end
    step(6);
    for (int l = 0; l < nl; l++) for (int s = 0; s < 2; s++) if (back[s][l] != sent[l]) wrong($sformatf("lot %0d: %0d copies, %0d credits of the %s one", l, sent[l], back[s][l], s == 0 ? "old" : "new"));
  endtask
  int seed, turns;
  initial begin
    if (!$value$plusargs("seed=%d", seed)) seed = 1;
    if (!$value$plusargs("turns=%d", turns)) turns = 40;
    void'($urandom(seed));
    step(8); rst_o = 0; rst_n = 0;
    for (int k = 0; k < turns; k++) begin
      int often, turn;
      ready = r(0, 1) == 1 ? 100 : r(20, 90);
      big = r(0, 3) == 0; sized += int'(big);
      load();
      look = 1;
      repeat (r(1, 4)) begin
        often = r(0, 1) == 1 ? 100 : r(10, 90); turn = r(0, 2) == 0 ? r(1, 8) : r(8, 60);
        corsa += 16'(r(0, 1)); j = r(0, 3) == 0 ? 32'hFFFFFFFE : $urandom;
        repeat (r(0, 30)) cycle(often, turn);
        stato = 1; repeat (4) cycle(often, turn);
        stato = 2; repeat (big ? r(1000, 3000) : r(20, 300)) cycle(often, turn);
        stato = 3; repeat (r(1, 40)) cycle(often, turn);
        stato = 0; repeat (r(0, 20)) cycle(often, turn);
      end
      if (r(0, 2) == 0) begin                      // a reset while lots go into the cassettes; the old one gets a long one
        int c;
        stato = 2; repeat (r(10, 100)) cycle(100, 3);
        c = r(1, 4); look = 0; rx_v = 0; rst_n = 1; rst_o = 1; step(); quiet = 1; stato = 0; ju = 0; resets++;
        for (int i = 1; i < 20; i++) begin if (i == c) rst_n = 0; step(); end
        rst_o = 0; step(2); quiet = 0;
      end else drain();
    end
    $display("%s N %0d DT %0d seed %0d: %0d cycles compared, %0d words written, %0d lots entered, %0d words of the stop, %0d credits, %0d cycles in which the credits are not together, %0d resets, %0d large programs, %0d wrong",
             bad == 0 && writes > 100 && entered > 100 && stops > 5 && late > 10 && resets > 3 && sized > 2 ? "SAME" : "NOT THE SAME", N, DT, seed, checked, writes, entered, stops, credits, late, resets, sized, bad);
    $finish;
  end
endmodule
