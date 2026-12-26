// if (((4'(K) != (g * g) ? (g + K) : (g * g)) & 4'((P[g]))) > (-5 & g)) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
module g3_12(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h22; localparam W = 4; localparam [7:0] Q = 8'hfb;
 for (genvar g = 7; g >= 0; g--) begin : G
  localparam signed [4:0] K = (P[W + 3]);
  if (((4'(K) != (g * g) ? (g + K) : (g * g)) & 4'((P[g]))) > (-5 & g)) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
 end
endmodule
module s #(parameter signed [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
