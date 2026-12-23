module real_port(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [11:0] w; real_port_c u(3.5, w); always @(posedge clk) q <= w + d;
endmodule
module real_port_c(input [11:0] x, output [11:0] y); assign y = x; endmodule
