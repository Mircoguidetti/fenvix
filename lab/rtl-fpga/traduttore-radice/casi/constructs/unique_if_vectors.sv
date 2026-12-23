module unique_if_vectors(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) unique if (c & 4'd3) q <= d; else if (e < 0) begin q <= c; end else if (i == 2) q <= 5;
endmodule
