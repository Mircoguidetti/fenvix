module a4(input clk, input [3:0] d, output reg [3:0] t, q, output reg en, output [8:0] p, output reg [3:0] c); initial en = 0; initial c = 0;
always @(posedge clk) t = d; always @(posedge clk) en <= ~en; always @* if (en) q = t; assign p = {en, q, t}; reg [2:0] n = 0; always @(posedge clk) n = n + 1; wire k = n[2]; always @(posedge k) c <= c + q; endmodule
