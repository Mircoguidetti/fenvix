module stream_out_port(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [3:0] w; stream_out_port_c u(d, {>>{w}}); always @(posedge clk) q <= w;
endmodule
module stream_out_port_c(input [7:0] x, output [3:0] y); assign y = x; endmodule
