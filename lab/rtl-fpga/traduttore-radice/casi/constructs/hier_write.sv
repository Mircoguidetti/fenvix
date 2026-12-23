module hier_write(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [7:0] t; always @(posedge clk) u.r <= d; hier_write_c u(clk); always @(posedge clk) q <= u.r;
endmodule
module hier_write_c(input clk); reg [7:0] r; endmodule
