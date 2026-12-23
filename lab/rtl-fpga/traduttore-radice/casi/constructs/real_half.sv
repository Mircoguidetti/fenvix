module real_half(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) q <= int'(0.5) + int'(1.5) * 8 + int'(2.5) * 64 + d[0];
endmodule

