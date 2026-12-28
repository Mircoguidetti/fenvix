// b25 inside a generate array of instances
module s(input clk, input a, output logic q); always @(posedge clk) q <= a; endmodule
module t(input clk, input [3:0] a, output [3:0] y); logic [3:0] w = 4'd5; s u[3:0](clk, a, w); assign y = w; endmodule
