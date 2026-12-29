module a3(input clk, clk2, input [3:0] d, output reg [3:0] t, q, output reg en, output [8:0] p); initial en = 0;
always @(posedge clk) t = d; always @(posedge clk2) en <= ~en; always @* if (en) q = t; assign p = {en, q, t}; endmodule
