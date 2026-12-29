module ss(input i, output o); assign o = i; endmodule
module t(input clk, input [3:0] a, output [3:0] q);
wire [3:0] k; ss u[2:0](a[2:0], k[2:0]);
assign q = (k) != 0 ? a : ~a;
endmodule
