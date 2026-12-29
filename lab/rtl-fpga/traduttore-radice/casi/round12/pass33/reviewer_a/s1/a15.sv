module s(input clk, output logic signed [3:0] q); always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, output [3:0] y); logic [1:0][1:0] w = 4'd7; s u(clk, w); assign y = w; endmodule
