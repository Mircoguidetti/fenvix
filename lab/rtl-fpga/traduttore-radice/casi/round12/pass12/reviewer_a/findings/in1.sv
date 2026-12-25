module in1(input clk, input [7:0] d, output reg [3:0] q, output [3:0] kk);
 reg [3:0] k; initial begin k <= 6; k = 3; end always @(posedge k[0]) q <= k; assign kk = k;
endmodule
