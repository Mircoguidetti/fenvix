module t(input clk, input [3:0] a, output [3:0] q);
logic [3:0] n; always_comb if (0) n = a;
assign q = n;
endmodule
