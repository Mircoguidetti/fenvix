module t(input clk, input [3:0] a, output [3:0] q);
logic [3:0] n;
assign q = (n) != 0 ? a : ~a;
endmodule
