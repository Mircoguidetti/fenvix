module s(input clk, output logic [3:0] q); always_ff @(posedge clk) q <= q + 1; endmodule
module m(input clk, output [3:0] q); s u(clk, q); endmodule
module t(input clk, output [3:0] y); logic [3:0] w = 4'd7; m u(clk, w); assign y = w; endmodule
