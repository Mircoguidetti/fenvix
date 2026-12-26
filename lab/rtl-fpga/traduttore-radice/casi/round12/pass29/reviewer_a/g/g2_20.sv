// assign o[g*4 +: 4] = 4'(((({3'(g), 2'd1} >>> 3) - {4'((2'sd0 >> 1)), 2'd1})) + a[3:0]);
module g2_20(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'hf; localparam W = 2; localparam [7:0] Q = 8'h6f;
 for (genvar g = 7; g >= 0; g--) begin : G
  localparam int K = (-2 >= 3'sd2 ? W : 3'sd2);
  assign o[g*4 +: 4] = 4'(((({3'(g), 2'd1} >>> 3) - {4'((2'sd0 >> 1)), 2'd1})) + a[3:0]);
 end
endmodule
module s #(parameter [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
