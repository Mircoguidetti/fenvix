interface ii; logic [3:0] s; endinterface
module t(input clk, input [3:0] a, output [3:0] q);
ii n();
assign q = (n.s) != 0 ? a : ~a;
endmodule
