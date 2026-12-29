module ss(input [3:0] a); wire [3:0] z; endmodule
module t(input clk, input [3:0] a, output [3:0] q);
ss u(a);
assign q = a[u.z];
endmodule
