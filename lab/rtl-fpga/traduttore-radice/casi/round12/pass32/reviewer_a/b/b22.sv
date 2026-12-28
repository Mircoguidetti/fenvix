// b22 same, an array element
module s(input clk, input [1:0] a, output logic [1:0] q); always @(posedge clk) q <= a; endmodule
module t(input clk, input [3:0] a, output [3:0] y); logic [1:0] w [0:1] = '{2'd1, 2'd2}; s u(clk, a[1:0], w[0]); s v(clk, a[3:2], w[1]); assign y = {w[1], w[0]}; endmodule
