module type_parameter(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [7:0] w; type_parameter_c #(.T(logic signed [3:0])) u(.x(d), .y(w)); always @(posedge clk) q <= w;
endmodule
module type_parameter_c #(parameter type T = logic)(input [7:0] x, output [7:0] y); T t; assign t = x; assign y = t; endmodule
