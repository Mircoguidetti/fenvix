module real_rtoi_paren(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) q <= $rtoi( (2.7) ) + int'( (2.7) ) * 16 + d;
endmodule

