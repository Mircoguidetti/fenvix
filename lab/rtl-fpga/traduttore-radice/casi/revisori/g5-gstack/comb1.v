module t(input clk, input [7:0] x, output [7:0] y);
reg [7:0] c, q; always @* c = q + 1; always @(posedge clk) q <= x; assign y = c;
endmodule
