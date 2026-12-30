// functions in a class, streaming, slices of arrays, comparisons of arrays, enum ranges, patterns
virtual class C #(parameter int W = 8, parameter int L = 4); static function logic [W-1:0] rol(logic [W-1:0] x, int n); return (x << (n % W)) | (x >> ((W - n % W) % W)); endfunction static function int unsigned lzc(logic [W-1:0] x); lzc = W; for (int i = 0; i < W; i++) if (x[i]) lzc = W - 1 - i; endfunction endclass
module b02 (input logic clk, input logic [31:0] a, b, input logic [3:0] n, output logic [31:0] y0, y1, y2, output logic [5:0] z, output logic eq, output logic [2:0] st, output logic [7:0] v [6]);
  typedef enum logic [2:0] {S[4] = 1, E = 7} s_t; s_t s = S0;
  logic [7:0] x [6], w [6];
  always_comb begin y0 = C#(32)::rol(a, 32'(n)); y1 = {<<8{a}}; y2 = {<<{b[15:0], a[15:0]}}; z = 6'(C#(.W(32))::lzc(a & b)); end
  always_ff @(posedge clk) begin x <= '{0: a[7:0], 5: b[7:0], default: 8'(n)}; w[0:2] <= x[3:5]; w[3:5] <= x[0:2]; s <= s == E ? S0 : s == S3 ? E : s_t'(s + 1); end
  assign eq = x == w, st = s; assign v = n[0] ? x : w;
endmodule
