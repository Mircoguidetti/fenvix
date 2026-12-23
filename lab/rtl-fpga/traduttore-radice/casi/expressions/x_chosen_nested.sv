module x_chosen_nested(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam P = 1'b0; localparam R = 1'b1; always @(posedge clk) q <= {d === (P ? 8'd3 : R ? 8'b00xx0000 : 8'd9), c == 4'd0};
endmodule
