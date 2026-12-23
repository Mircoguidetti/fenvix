module pattern_array_index(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [3:0][3:0] w; assign w = '{0: c, 2: 4'd9, default: 4'd1}; always @(posedge clk) q <= w;
endmodule

