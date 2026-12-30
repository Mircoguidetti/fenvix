// styles with traps: which of these need a note?
module x1a (input logic clk, input logic signed [7:0] a, input logic [7:0] b, input logic [2:0] s, output logic [15:0] q, output logic signed [15:0] r, output logic c); // signed & unsigned in one expression, shift count from subtraction, compare
  always_ff @(posedge clk) begin q <= a * b; r <= a * $signed(b) >>> s; c <= a < $signed({1'b0, b}); end endmodule
module x1b (input logic clk, input logic [1:0][3:0] v, input logic signed [3:0][7:0] w, output logic [15:0] q, output logic [31:0] t, output logic signed [9:0] u); always_ff @(posedge clk) begin q <= 16'(v) + 16'(w[1]); t <= 32'(w); u <= w[2] + 10'sd3; end endmodule
module x1c (input logic clk, input logic signed [3:0][7:0] w, output logic signed [39:0] t); always_ff @(posedge clk) t <= 40'(w) + 40'(w[0]); endmodule
module x1d #(parameter int N = 6) (input logic clk, input logic [N-1:0] v, input logic [2:0] i, output logic q, output logic [N-1:0] w); always_ff @(posedge clk) begin q <= v[i]; w[i] <= v[0]; end endmodule
module x1e (input logic clk, input logic [7:0] a, output logic [7:0] q, p); logic [7:0] t; always_ff @(posedge clk) begin t = a + 1; q <= t; end always_ff @(posedge clk) p <= t; endmodule
module x1f (input logic clk, rst, input logic [7:0] a, output logic [7:0] y, z); logic [7:0] k; always_comb begin y = f(a); z = '0; unique if (a[0]) z = 1; else if (a[1]) z = 2; end function automatic logic [7:0] f(logic [7:0] x); return x ^ k; endfunction always_ff @(posedge clk) if (rst) k <= 0; else k <= k + 1; endmodule
module x1g (input logic clk, input logic [3:0] a, b, output logic [3:0] q, output logic [4:0] s, output logic [7:0] av); always_ff @(posedge clk) begin q <= (a + b) >> 1; s <= (a + b) >> 1; av <= {a + b, 4'(a - b)}; end endmodule
module x1h (input logic clk, input logic [7:0] a, d, output logic [7:0] q, r); always_ff @(posedge clk) begin q <= a / d; r <= $signed(a) % $signed(d); end endmodule
