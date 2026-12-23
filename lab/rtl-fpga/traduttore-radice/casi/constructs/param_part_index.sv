module param_part_index(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam [0:31] T = 32'h12345678; always @(posedge clk) q <= T[i*8 +: 8];
endmodule

