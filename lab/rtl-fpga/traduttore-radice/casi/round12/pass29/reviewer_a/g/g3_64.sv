// if (($signed((P[Q[g] + 3])) + ((g != K ? 5'sd1 : K) % 3)) < (Q[g] << 0)) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
module g3_64(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h97; localparam W = 9; localparam [7:0] Q = 8'hcc;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam logic [2:0] K = 6'(W);
  if (($signed((P[Q[g] + 3])) + ((g != K ? 5'sd1 : K) % 3)) < (Q[g] << 0)) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
 end
endmodule
module s #(parameter signed [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
