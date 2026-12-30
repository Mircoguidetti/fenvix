// adder tree by modules that call themselves, a pipeline register every second level, signs, 128 inputs; a Wallace tree of 3:2 made by a function
module atree #(parameter N = 128, W = 16, L = 0) (input logic clk, en, input logic signed [W-1:0] x [N], output logic signed [W+$clog2(N)-1:0] s);
  if (N == 1) assign s = x[0];
  else begin : r
    localparam A = N / 2, B = N - A; logic signed [W+$clog2(A)-1:0] a; logic signed [W+$clog2(B)-1:0] b; logic signed [W+$clog2(N)-1:0] c;
    atree #(A, W, L+1) l (.clk, .en, .x(x[0:A-1]), .s(a)); atree #(B, W, L+1) h (.clk, .en, .x(x[A:N-1]), .s(b));
    assign c = a + b;
    if (L % 2 == 0) begin : p always_ff @(posedge clk) if (en) s <= c; end else assign s = c;
  end
endmodule
module c12 #(parameter N = 64) (input logic clk, en, input logic signed [7:0] a [N], input logic signed [7:0] w [N], output logic signed [21:0] y, output logic [21:0] yc);
  logic signed [15:0] p [N]; always_ff @(posedge clk) if (en) foreach (a[i]) p[i] <= a[i] * w[i];
  atree #(N, 16) t (.clk, .en, .x(p), .s(y));
  logic [21:0] row [N]; logic [21:0] f, c;
  always_comb begin
    automatic int n = N; automatic int m; automatic logic [21:0] t [N];
    for (int i = 0; i < N; i++) t[i] = 22'(p[i]);
    for (int k = 0; k < 12; k++) if (n > 2) begin
      m = 0; for (int i = 0; i + 2 < n; i += 3) begin automatic logic [21:0] u, v; u = t[i] ^ t[i+1] ^ t[i+2]; v = ((t[i] & t[i+1]) | (t[i] & t[i+2]) | (t[i+1] & t[i+2])) << 1; t[m] = u; t[m+1] = v; m += 2; end
      if (n % 3 >= 1) begin t[m] = t[n - n % 3]; if (n % 3 == 2) t[m+1] = t[n-1]; m += n % 3; end
      n = m;
    end
    f = t[0]; c = t[1]; row = t;
  end
  assign yc = f + c;
endmodule
