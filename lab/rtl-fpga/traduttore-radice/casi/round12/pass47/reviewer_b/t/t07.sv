// 32 x 32 transpose buffer of 16 bit numbers, two banks, row in column out, instances of mac rows behind
module t07_mac #(parameter N = 32) (input logic clk, en, input logic signed [N-1:0][15:0] a, b, output logic signed [39:0] s); logic signed [31:0] p [N]; logic signed [39:0] t;
  always_ff @(posedge clk) if (en) begin for (int i = 0; i < N; i++) p[i] <= $signed(a[i]) * $signed(b[i]); s <= t; end always_comb begin t = '0; foreach (p[i]) t += 40'(p[i]); end endmodule
module t07 #(parameter N = 32) (input logic clk, rst, wv, input logic [N-1:0][15:0] wr, input logic signed [N-1:0][15:0] k, output logic [N-1:0][15:0] rc, output logic rv, output logic signed [39:0] s);
  logic [N-1:0][15:0] m [2][N]; logic wb, rb; logic [1:0] fl; logic [$clog2(N)-1:0] wi, ri;
  always_ff @(posedge clk) begin if (wv && !fl[wb]) begin m[wb][wi] <= wr; wi <= wi + 1; if (&wi) begin fl[wb] <= 1; wb <= ~wb; end end if (fl[rb]) begin ri <= ri + 1; if (&ri) begin fl[rb] <= 0; rb <= ~rb; end end if (rst) begin fl <= 0; wb <= 0; rb <= 0; wi <= 0; ri <= 0; end end
  always_comb begin rv = fl[rb]; for (int i = 0; i < N; i++) rc[i] = m[rb][i][ri]; end
  t07_mac #(N) u (.clk, .en(rv), .a(rc), .b(k), .s);
endmodule
