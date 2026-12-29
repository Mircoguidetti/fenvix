module t(input clk, input [3:0] a, output [3:0] q);
logic [3:0] n; always_comb case (a[0]) 1'b0: n = 1; 1'b1: n = 2; endcase logic [3:0] g; always_comb begin g[1:0] = a; end
assign q = g;
endmodule
