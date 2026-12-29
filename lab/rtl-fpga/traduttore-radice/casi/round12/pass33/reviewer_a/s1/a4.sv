module s(input clk, output logic [3:0] q); always_ff @(posedge clk) q <= q + 1; endmodule
module m(input clk, output [3:0] q); logic [3:0] k = 4'd9; s u(clk, k); assign q = k; endmodule
module t(input clk, output [3:0] y); m u(clk, y); endmodule
