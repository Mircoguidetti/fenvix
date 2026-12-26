// localparam [5:0] R = (($signed(g) + 4'(W)) + ((g >> 2) - (g + W))); assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
module g3_11(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h2f; localparam W = 6; localparam [7:0] Q = 8'h7f;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam [3:0] K = (W - 3'sd2);
  localparam [5:0] R = (($signed(g) + 4'(W)) + ((g >> 2) - (g + W))); assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
 end
endmodule
module s #(parameter int R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
