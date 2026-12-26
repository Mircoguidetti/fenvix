// The collection of today (old_raccolta: the same file with another name) and the new one beside it: random programs, pauses, runs, resets of 1 to 4 cycles, programs without steps.
// Every cycle: what goes to the queues of the cores, `vuota`, the lots that are complete. The rows for the other FPGA may be later in the new one, and must be the same ones in the same order.
module bench;
  parameter int N = 20, DT = 2;
  localparam int CN = 8, NLOT = 64, NRAC = 4096, NRIGHE = 1024;
  logic clk = 0, rst_o = 1, rst_n = 1, prep = 0, atterra = 0, fine = 0, tr_we = 0, dp_we = 0, tx_pronto = 0;
  logic [31:0] j = 0;
  logic [15:0] corsa = 0;
  logic [12:0] n_passi = 0;
  logic [2:0]  q_max = 1;
  logic [15:0] x_testa [N];
  logic [13:0] tr_wa = 0;
  logic [6:0]  dp_wa = 0;
  logic [63:0] wd = 0;
  typedef struct packed { logic [7:0] a; logic [15:0] lotto, corsa; logic [31:0] k; logic [7:0] riga; logic ultima; logic [511:0] d; } riga_t;
  logic [N-1:0] togli [2];
  logic         p_v [2], vuota [2], tx_v [2];
  logic [5:0]   p_l [2];
  riga_t        tx [2];
  always #1 clk = !clk;
  old_raccolta #(.N(N), .CN(CN), .DT(DT)) u_old (.clk, .rst(rst_o), .prep_inizio(prep), .j, .corsa, .atterra, .atterra_fine(fine), .n_passi, .q_max, .x_testa, .x_togli(togli[0]),
    .partito_v(p_v[0]), .partito_l(p_l[0]), .vuota(vuota[0]), .tr_we, .tr_wa, .tr_wd(wd), .dp_we, .dp_wa, .dp_wd(wd), .tx_v(tx_v[0]), .tx_pronto, .tx_a(tx[0].a), .tx_lotto(tx[0].lotto),
    .tx_corsa(tx[0].corsa), .tx_k(tx[0].k), .tx_riga(tx[0].riga), .tx_ultima(tx[0].ultima), .tx_d(tx[0].d));
  fnx4_raccolta #(.N(N), .CN(CN), .DT(DT)) u_new (.clk, .rst(rst_n), .prep_inizio(prep), .j, .corsa, .atterra, .atterra_fine(fine), .n_passi, .q_max, .x_testa, .x_togli(togli[1]),
    .partito_v(p_v[1]), .partito_l(p_l[1]), .vuota(vuota[1]), .tr_we, .tr_wa, .tr_wd(wd), .dp_we, .dp_wa, .dp_wd(wd), .tx_v(tx_v[1]), .tx_pronto, .tx_a(tx[1].a), .tx_lotto(tx[1].lotto),
    .tx_corsa(tx[1].corsa), .tx_k(tx[1].k), .tx_riga(tx[1].riga), .tx_ultima(tx[1].ultima), .tx_d(tx[1].d));

  // words that no step writes keep what the memory had: here the same in both, so they are compared too (filled during the first reset, after the garbage of the power-on)
  for (genvar i = 0; i < 32; i++) begin : g_same
    initial #6 for (int a = 0; a < NRIGHE; a++) begin u_old.g_mem[i].m[a] = 16'(a * 1103 + i * 977 + 5); u_new.g_mem[i].m[a] = 16'(a * 1103 + i * 977 + 5); end
  end

  // the queues of the cores: the value at the head says which core and how many were taken before
  int unsigned taken [N];
  always_comb for (int n = 0; n < N; n++) x_testa[n] = 16'(n * 40503) ^ 16'(taken[n] * 257 + 1);

  int bad = 0, checked = 0, rows = 0, lots = 0, held = 0, tight = 0, fast = 0;
  int resets = 0, sized = 0;
  bit quiet = 0;
  bit look = 0;                                    // the two have had the same life since the last load
  riga_t late [2][$];
  int sent [2][NLOT];
  task automatic wrong(string what);
    if (bad < 5) $display("WRONG at %0t: %s", $time, what);
    bad++;
  endtask
  bit cons_v = 0;
  always @(posedge clk) begin
    if (look) begin
      checked++;
      if (togli[0] != togli[1]) wrong("the values taken from the queues");
      if (vuota[0] != vuota[1]) wrong("vuota");
      if (p_v[0] != p_v[1] || p_v[0] && p_l[0] != p_l[1]) wrong("a lot that is complete");
      if (p_v[0]) lots++;
      if (cons_v && p_v[0]) tight++;
      for (int s = 0; s < 2; s++) if (tx_v[s] && tx_pronto) begin
        late[s].push_back(tx[s]);
        if (tx[s].ultima) sent[s][tx[s].lotto[5:0]]++;
      end
      while (late[0].size() != 0 && late[1].size() != 0) begin
        riga_t a, b;
        a = late[0].pop_front(); b = late[1].pop_front();
        rows++;
        if (a != b) wrong($sformatf("a row: lot %0d row %0d k %0d, the new one lot %0d row %0d k %0d", a.lotto, a.riga, a.k, b.lotto, b.riga, b.k));
      end
    end
    if (quiet && (togli[1] != 0 || p_v[1] || tx_v[1] || !vuota[1])) wrong("something moves after the reset");
    cons_v = p_v[0];
    for (int n = 0; n < N; n++) if (togli[0][n]) taken[n]++;
  end

  int ready = 100;                                 // how often the exchange takes a row, of 100
  always @(negedge clk) tx_pronto = int'($urandom_range(99)) < ready;
  function automatic int r(int a, int b); return int'($urandom_range(b, a)); endfunction
  task automatic step(int n = 1); repeat (n) @(negedge clk); endtask

  int nl, np, vcpl, q;
  int quando [$];
  // `big`: the sizes of the real programs: up to 64 lots, one of them of up to 120 rows, more than 256 steps, a period of more than 256 cycles
  task automatic load(bit silent, bit dense, bit big = 0);
    int who [$], left [NLOT], righe [NLOT], base, single, room;
    look = 0;
    q = r(1, 4); nl = r(1, 8); base = 0; single = int'(dense && r(0, 1));
    if (single) begin nl = r(1, 2); q = 4; end
    if (big) begin q = r(2, 4); nl = r(40, 64); end
    room = NRIGHE / q - nl;                        // rows that can still be given, over one for each lot
    who.delete(); quando.delete();
    for (int l = 0; l < nl; l++) begin
      righe[l] = single ? 1 : r(1, 4); left[l] = single ? 1 : r(1, 6);
      if (big) begin righe[l] = l == 0 ? r(33, 120) : r(1, 4); if (righe[l] > room + 1) righe[l] = room + 1; room -= righe[l] - 1; left[l] = l == 0 ? r(30, 90) : r(3, 8); end
      dp_we = 1; dp_wa = {6'(l * 7), 1'b0}; wd = 64'({8'(righe[l]), 16'(base)}); step();
      dp_wa = {6'(l * 7), 1'b1}; wd = 64'({16'(l * 7), 8'(l == 0 ? 255 : l)}); step();
      base += righe[l] * q;
      repeat (left[l]) who.push_back(l);
    end
    dp_we = 0;
    who.shuffle();
    np = who.size();
    vcpl = dense ? np + r(0, 1) : big ? np + r(150, 400) : np + r(0, 60);
    for (int s = 0; s < np; s++) quando.push_back(dense ? 0 : r(0, vcpl - 1));
    quando.sort();
    for (int s = 0; s < np; s++) begin
      logic [191:0] w;
      w = '0;
      left[who[s]]--;
      w[15:0] = 16'(quando[s]); w[16 +: 6] = 6'(who[s] * 7); w[29:22] = 8'(r(0, righe[who[s]] - 1)); w[32] = left[who[s]] == 0;
      for (int i = 0; i < CN; i++) begin
        // sometimes two lanes with the same core, or with the same word; sometimes a number that no core has
        w[33 + 18*i] = r(0, 9) != 0; w[34 + 18*i +: 11] = 11'(r(0, 19) == 0 ? N + r(0, 40) : r(0, N - 1)); w[45 + 18*i] = r(0, 3) != 0; w[46 + 18*i +: 5] = 5'(r(0, 4) == 0 ? r(0, 3) : i * 4 + r(0, 3));
      end
      for (int p = 0; p < 3; p++) begin tr_we = 1; tr_wa = {12'(s), 2'(p)}; wd = w[p*64 +: 64]; step(); end
    end
    tr_we = 0; q_max = 3'(q); n_passi = silent ? 13'd0 : 13'(np);
    step(2);
  endtask
  // `cut`: a reset in the middle, after so many cycles
  task automatic run(int periods, bit pauses, int cut);
    int start [NLOT], cycles;
    cycles = 0;
    corsa = 16'($urandom); j = r(0, 3) == 0 ? 32'hFFFFFFFE : $urandom;
    for (int s = 0; s < 2; s++) begin late[s].delete(); for (int l = 0; l < NLOT; l++) sent[s][l] = 0; end
    prep = 1; look = 1; step(); prep = 0;
    step(r(7, 12));                                // 4 cycles of preparation, then L + DP: 8 at least from prep_inizio to the first cycle that lands
    for (int p = 0; p < periods; p++) begin
      // a copy of every lot must be free, as the credits promise
      forever begin
        bit free;
        free = 1;
        if (n_passi != 0) for (int l = 0; l < nl; l++) for (int s = 0; s < 2; s++) if (p - sent[s][6'(l*7)] >= q) free = 0;
        if (free) break;
        held++; step();
        if (cut != 0 && ++cycles >= cut) return;
        if (held > 2000000) begin wrong("a copy never gets free"); return; end
      end
      for (int t = 0; t < vcpl; t++) begin
        while (pauses && r(0, 9) == 0) step(r(1, 5));
        atterra = 1; fine = t == vcpl - 1; step(); atterra = 0; fine = 0;
        if (cut != 0 && ++cycles >= cut) return;
      end
      if (!pauses) fast++;
    end
    if (cut != 0) return;
    for (int i = 0; !(vuota[0] && vuota[1]); i++) begin step(); if (i > 100000) begin wrong("it does not finish"); return; end end
    step(3);
    if (n_passi != 0) for (int i = 0; ; i++) begin
      bit all;
      all = 1;
      for (int l = 0; l < nl; l++) for (int s = 0; s < 2; s++) if (sent[s][6'(l*7)] != periods) all = 0;
      if (all) break;
      step();
      if (i > 100000) begin wrong("not every lot was sent"); return; end
    end
    step(5);
    if (late[0].size() != 0 || late[1].size() != 0) wrong("rows that only one of the two has sent");
  endtask
  // the old one gets a long reset, the new one `c` cycles: from the second one on it must not take, complete or send anything
  task automatic reset(int c);
    look = 0; rst_o = 1; rst_n = 1; step(); quiet = 1; atterra = 0; fine = 0;
    for (int i = 1; i < 24; i++) begin if (i == c) rst_n = 0; step(); end
    rst_o = 0; step(2); quiet = 0; resets++;
  endtask
  int seed, turns;
  initial begin
    if (!$value$plusargs("seed=%d", seed)) seed = 1;
    if (!$value$plusargs("turns=%d", turns)) turns = 40;
    void'($urandom(seed));
    step(5); reset(4);
    for (int k = 0; k < turns; k++) begin
      bit dense, big;
      dense = r(0, 2) == 0; big = !dense && r(0, 3) == 0;
      ready = big ? r(0, 2) == 0 ? 100 : r(10, 40) : dense || r(0, 1) ? 100 : r(30, 90);
      if (r(0, 5) == 0) begin                      // a program without steps, then another one with no reset. The one of today is wrong here: it gets a reset
        load(1, 0); run(r(1, 3), 0, 0);
        look = 0; rst_o = 1; step(); rst_o = 0;
      end
      load(0, dense, big); sized += int'(big);
      repeat (big ? 1 : r(1, 3)) run(dense ? r(3, 12) : r(1, 6), !dense, 0);
      if (r(0, 2) == 0) begin int c; c = r(1, 4); run(6, r(0, 1) == 1, r(5, 200)); reset(c); end
    end
    $display("%s N %0d DT %0d seed %0d: %0d cycles compared, %0d rows, %0d lots, %0d lots one behind the other, %0d periods without a pause, %0d waits for a copy, %0d resets, %0d large programs, %0d wrong",
             bad == 0 && rows > 100 && tight > 10 && held > 10 && fast > 10 && resets > 3 && sized > 2 ? "SAME" : "NOT THE SAME", N, DT, seed, checked, rows, lots, tight, fast, held, resets, sized, bad);
    $finish;
  end
endmodule
