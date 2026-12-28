// b21 same, partial connection
module s(input clk, input [1:0] a, output logic [1:0] q); always @(posedge clk) q <= a; endmodule
module t(input clk, input [3:0] a, output [3:0] y); logic [3:0] w = 4'd6; s u(clk, a[1:0], w[1:0]); s v(clk, a[3:2], w[3:2]); assign y = w; endmodule
