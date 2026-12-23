module x_chosen_concat(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam P = 1'b0; always @(posedge clk) case (c) {1'b0, (P ? 3'd3 : 3'bx01)}: q <= d; default: q <= 6'h25; endcase
endmodule
