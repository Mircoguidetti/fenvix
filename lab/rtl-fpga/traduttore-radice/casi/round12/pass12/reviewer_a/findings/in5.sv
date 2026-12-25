module in5(input clk, input [7:0] d, output reg [3:0] q, output reg [3:0] p, output kk);
 reg k; initial begin k = 1; p = 2; q = 4; p <= 1; end always @(posedge k) q <= p; assign kk = k; always @(posedge clk) begin k <= d[0]; if (d[1]) p <= d; end
endmodule
