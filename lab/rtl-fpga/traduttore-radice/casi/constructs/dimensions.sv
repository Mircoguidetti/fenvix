module dimensions(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  logic [3:0][7:0] p; always @(posedge clk) q <= $dimensions(p) + $unpacked_dimensions(p) * 16 + $bits(p) + d;
endmodule

