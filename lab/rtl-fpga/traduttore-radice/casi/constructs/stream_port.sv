module stream_port(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [11:0] w; stream_port_c u({<<{c}}, w); always @(posedge clk) q <= w;
endmodule
module stream_port_c(input [11:0] x, output [11:0] y); assign y = x; endmodule
