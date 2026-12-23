module pattern_array(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [3:0][3:0] w; assign w = '{c, d[3:0], 4'd3, 4'd5}; always @(posedge clk) q <= w;
endmodule

