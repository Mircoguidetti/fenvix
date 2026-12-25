// top=t
module t(input clk, rst, en, input [7:0] d, output reg [7:0] q, output [7:0] o, output reg [7:0] n); reg en_r; always @(negedge clk) en_r<=en; wire gclk = clk & en_r; always @(posedge gclk or posedge rst) if (rst) q=8'h0; else q=q+d; assign #2 o=~q; reg [7:0] c; always @(posedge clk) begin c=c+1; n<=c; end endmodule
