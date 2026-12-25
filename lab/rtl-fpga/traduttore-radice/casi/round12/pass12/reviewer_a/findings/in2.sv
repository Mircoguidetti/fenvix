module in2(input clk, input [7:0] d, output reg [3:0] q, output kk);
 reg k; initial begin k = 1; k <= 0; end always @(posedge k) q <= 5; assign kk = k; always @(posedge clk) k <= d[0];
endmodule
