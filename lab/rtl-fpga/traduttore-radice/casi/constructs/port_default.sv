module port_default(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [3:0] w; port_default_c u(.x(c), .y(w)); always @(posedge clk) q <= w;
endmodule
module port_default_c(input [3:0] x, input [3:0] k = 4'd5, output [3:0] y); assign y = x ^ k; endmodule
