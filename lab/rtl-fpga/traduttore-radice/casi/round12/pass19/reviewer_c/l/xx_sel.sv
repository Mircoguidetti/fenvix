module t(input clk, input [2:0] a, input [7:0] d, output reg q);
always_comb q = d[a / a];
endmodule
