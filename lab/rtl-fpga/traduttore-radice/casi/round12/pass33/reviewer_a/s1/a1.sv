module s(input clk, output logic [3:0] q); always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, output [7:0] y); logic [7:0] w = 8'hA5; s u(clk, w[3:0]); s v(clk, w[7:4]); assign y = w; endmodule
