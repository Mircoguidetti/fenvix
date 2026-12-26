// assign o[g*4 +: 4] = 4'(((((K + g) ^ (W + W)) * ((5'd29 * Q[g]) | {5'(g), 2'd1}))) + a[3:0]);
module g4_29(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h4c; localparam [3:0] W = 6; localparam [7:0] Q = 8'h6;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam logic [2:0] K = (3'd7 / 3);
  assign o[g*4 +: 4] = 4'(((((K + g) ^ (W + W)) * ((5'd29 * Q[g]) | {5'(g), 2'd1}))) + a[3:0]);
 end
endmodule
module s #(parameter signed [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
