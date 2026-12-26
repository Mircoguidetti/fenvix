// if ((g - ((g + g) + {5'(-4), 2'd1})) == (g * g)) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
module g4_18(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h2b; localparam W = 10; localparam [7:0] Q = 8'h87;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam signed [4:0] K = 4'(W);
  if ((g - ((g + g) + {5'(-4), 2'd1})) == (g * g)) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
 end
endmodule
module s #(parameter int R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
