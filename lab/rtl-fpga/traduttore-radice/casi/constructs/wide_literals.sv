module wide_literals(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [127:0] w = 128'hdead_beef_0123_4567_89ab_cdef_fedc_ba98; always @(posedge clk) q <= w[c * 8 +: 16];
endmodule

