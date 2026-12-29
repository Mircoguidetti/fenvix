module t(input clk, input [3:0] a, output [3:0] q);
logic [3:0] n [0:3];
assign q = n[a[1:0]];
endmodule
