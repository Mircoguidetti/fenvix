module ss(output [3:0] o); endmodule
module t(input clk, input [3:0] a, output [3:0] q);
wire [3:0] k; ss u(k);
assign q = (k) != 0 ? a : ~a;
endmodule
