module s(input clk, output logic [3:0] q); always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, input [7:0] a, output [7:0] y); logic [7:0] w; initial w[7:4] = 4'd9; s u(clk, w[3:0]); assign y = w; endmodule
