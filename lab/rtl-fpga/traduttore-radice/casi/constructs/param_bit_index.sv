module param_bit_index(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam [15:0] T = 16'hA5C3; always @(posedge clk) q <= T[c];
endmodule

