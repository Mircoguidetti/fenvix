module t(input clk, input [3:0] a, output [3:0] q);
logic [3:0] n [2]; assign n[0] = a;
assign q = a[n[a[0]]];
endmodule
