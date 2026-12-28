// b26 the value 0: no note
module s(input clk, input [3:0] a, output logic [3:0] q); always @(posedge clk) q <= a; endmodule
module t(input clk, input [3:0] a, output [3:0] y); logic [3:0] w = 4'd0; s u(clk, a, w); assign y = w; endmodule
