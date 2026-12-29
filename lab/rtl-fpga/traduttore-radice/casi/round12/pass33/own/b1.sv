module b1(input clk, rst_n, input [3:0] d, output reg [3:0] t, q, output reg en);
always @(posedge clk or negedge rst_n) if (!rst_n) t = 0; else t = d; always @(posedge clk or negedge rst_n) if (!rst_n) en = 0; else en = ~en; always @* if (en) q = t; endmodule
