// b28 memory of a child
module s(input clk, input [3:0] a, input [1:0] i, output logic [3:0] q [0:3]); always @(posedge clk) q[i] <= a; endmodule
module t(input clk, input [3:0] a, input [1:0] i, output [3:0] y); logic [3:0] w [0:3] = '{1, 2, 3, 4}; s u(clk, a, i, w); assign y = w[i]; endmodule
