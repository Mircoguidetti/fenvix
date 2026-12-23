module x_chosen_casex(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam P = 1'b1; always @(posedge clk) casex (c) (P ? 4'b1xx0 : 4'd3): q <= d; default: q <= 6'h25; endcase
endmodule
