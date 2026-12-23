module compare_signed_unsigned(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) q <= {e < d, e < 8'sd3, e < 3, e < 8'd3, $signed(d) < e};
endmodule

