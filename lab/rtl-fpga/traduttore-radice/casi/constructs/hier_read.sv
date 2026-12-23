module hier_read(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [7:0] w; hier_read_c u(.clk(clk), .x(c), .y(w)); always @(posedge clk) q <= u.t;
endmodule
module hier_read_c(input clk, input [5:0] x, output [7:0] y); reg [7:0] t; always @(posedge clk) t <= x; assign y = t; endmodule
