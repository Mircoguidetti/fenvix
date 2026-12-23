module uc4(input clk, input a, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
always @(posedge clk) q <= {d[('1 > 3) ? 1 : 0], d[(('1 > 3) ? 4 : 2):0]};
endmodule
