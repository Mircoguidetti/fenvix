module a1(input clk, input [3:0] d, output reg [3:0] t, q, output reg en); initial en = 0;
always @(posedge clk) t = d; always @(posedge clk) en <= ~en; always @* if (en) q = t; endmodule
