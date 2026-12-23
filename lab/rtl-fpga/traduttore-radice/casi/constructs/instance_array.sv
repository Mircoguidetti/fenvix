module instance_array(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [7:0] w; instance_array_c u[3:0](.x(d), .k(c), .y(w)); always @(posedge clk) q <= w;
endmodule
module instance_array_c(input [1:0] x, input k, output [1:0] y); assign y = x ^ {2{k}}; endmodule
