module stream_left_continuous(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [7:0] t; assign {<<2{t}} = d; always @(posedge clk) q <= t;
endmodule
