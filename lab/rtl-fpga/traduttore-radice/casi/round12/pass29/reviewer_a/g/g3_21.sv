// if ((4'((g * Q[g])) + g) == g) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
module g3_21(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h69; localparam [3:0] W = 7; localparam [7:0] Q = 8'h9c;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam K = (W * 2'd3);
  if ((4'((g * Q[g])) + g) == g) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
 end
endmodule
module s #(parameter signed [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
