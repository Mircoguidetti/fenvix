module x_chosen_assign(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam P = 1'b1; always @(posedge clk) q <= P ? 8'b1x0x0011 : d;
endmodule
