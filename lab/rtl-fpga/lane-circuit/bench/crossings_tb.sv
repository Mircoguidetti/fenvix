// The two crossings alone, on machines larger than those of prove5.py: random traffic at every cycle, and all the cores in turn. In every cycle the messages that
// arrive must be exactly those that left SC cycles before, on the right port or core. The first bench of this kind was written by the external reviewer.
module crossings_tb #(parameter int NX = 18, parameter int NY = 17, parameter int SC = 4, parameter int CYCLES = 3000);
  localparam int N = NX * NY;
  localparam int TO = SC - 1, FROM = SC - 2;                // cycles between the drive (falling edge) and the check for the two directions
  logic clk = 0;
  always #1 clk = !clk;
  logic [N-1:0] c_v = '0, o_v, e_from;
  logic [2:0]   c_port [N];
  logic [7:0]   c_rd [N], a_v, a_rd [8], s_v = '0, s_x [8], s_y [8], s_rd [8], o_rd [N];
  logic [15:0]  c_val [N], a_val [8], s_val [8], o_val [N];
  logic         e_to;
  fnx5_to_lane #(.N(N), .SC(SC)) to_lane (.clk, .c_v, .c_port, .c_rd, .c_val, .a_v, .a_rd, .a_val, .e_two(e_to));
  fnx5_from_lane #(.NX(NX), .NY(NY), .SC(SC)) from_lane (.clk, .s_v, .s_x, .s_y, .s_rd, .s_val, .o_v, .o_rd, .o_val, .e_two(e_from));
  // what must arrive in the cycle n, at n % 64: for the lane one message per port, for the cores one per slot (the core, or -1)
  logic [7:0]  to_v [64];
  logic [23:0] to_d [64][8], from_d [64][8];
  int          from_c [64][8];
  logic [N-1:0] used_to = '0, used_from = '0;
  int n = 0, wrong = 0, seen = 0, turn = 0;
  initial for (int i = 0; i < 64; i++) begin to_v[i] = '0; for (int s = 0; s < 8; s++) from_c[i][s] = -1; end
  always @(negedge clk) begin
    automatic int k = n % 64, count = 0, c;
    automatic logic twice;
    if (n > SC + 8) begin
      if (a_v !== to_v[k] || e_to || e_from != 0) wrong++;
      for (int p = 0; p < 8; p++) if (to_v[k][p]) begin seen++; if ({a_rd[p], a_val[p]} !== to_d[k][p]) wrong++; end
      for (int s = 0; s < 8; s++) if (from_c[k][s] >= 0) begin
        c = from_c[k][s]; count++; seen++;
        if (!o_v[c] || {o_rd[c], o_val[c]} !== from_d[k][s]) wrong++;
      end
      if ($countones(o_v) != count) wrong++;
    end
    to_v[k] = '0; for (int s = 0; s < 8; s++) from_c[k][s] = -1;
    n++;
    c_v = '0; s_v = '0;
    for (int p = 0; p < 8; p++) begin
      c = n % 2 == 0 ? (turn * 8 + p) % N : $urandom % N;
      if ($urandom % 8 != 0 && !c_v[c]) begin
        c_v[c] = 1; c_port[c] = 3'(p); c_rd[c] = 8'($urandom); c_val[c] = 16'($urandom);
        to_v[(n + TO) % 64][p] = 1; to_d[(n + TO) % 64][p] = {c_rd[c], c_val[c]}; used_to[c] = 1;
      end
      c = n % 2 == 0 ? (turn * 8 + p) % N : $urandom % N;
      twice = 0;
      for (int q = 0; q < p; q++) twice |= from_c[(n + FROM) % 64][q] == c;
      s_x[p] = 8'($urandom); s_y[p] = 8'($urandom); s_rd[p] = 8'($urandom); s_val[p] = 16'($urandom);      // without its s_v it must not count
      if ($urandom % 8 != 0 && !twice) begin
        s_v[p] = 1; s_x[p] = 8'(c % NX); s_y[p] = 8'(c / NX);
        from_c[(n + FROM) % 64][p] = c; from_d[(n + FROM) % 64][p] = {s_rd[p], s_val[p]}; used_from[c] = 1;
      end
    end
    if (n % 2 == 0) turn++;
    if (n == CYCLES) begin
      $display("NX %0d, NY %0d, SC %0d: %0d messages seen, %0d wrong", NX, NY, SC, seen, wrong);
      if (wrong != 0 || &used_to != 1 || &used_from != 1) $display("BENCH WRONG");      // every core has sent and received
      $finish;
    end
  end
endmodule
