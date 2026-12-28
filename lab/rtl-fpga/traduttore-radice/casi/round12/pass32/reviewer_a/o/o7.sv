// o7 child with its own value at declaration; parent another at declaration
module s(input clk, input [3:0] a, output logic [3:0] q = 4'd9); always_ff @(posedge clk) q <= a; endmodule
module t(input clk, input [3:0] a, output [3:0] y); logic [3:0] w; initial w = 4'd2; s u(clk, a, w); assign y = w; endmodule
