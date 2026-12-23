module packed_array_slice(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [3:0][3:0] p = {d, e}; always @(posedge clk) q <= {p[2:1], p[3], p[i]};
endmodule

