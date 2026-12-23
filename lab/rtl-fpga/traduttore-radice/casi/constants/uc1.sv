module uc1(input clk, input a, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
always @(posedge clk) q <= {(($clog2(9) > '0) ? 2 : 3){a}};
endmodule
