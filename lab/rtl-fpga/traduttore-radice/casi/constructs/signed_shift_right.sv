module signed_shift_right(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg signed [15:0] t; always @(posedge clk) begin t = e >>> 2; q <= t + (e >>> c) + (-8'sd5 >>> 1); end
endmodule

