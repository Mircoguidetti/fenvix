// if ((($clog2(K) + $signed(4'd5)) + ((K < K ? 13 : K) - $signed(Q[g]))) == 4'(Q[g])) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
module g3_51(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h96; localparam W = 1; localparam [7:0] Q = 8'h35;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam int K = (W - W);
  if ((($clog2(K) + $signed(4'd5)) + ((K < K ? 13 : K) - $signed(Q[g]))) == 4'(Q[g])) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
 end
endmodule
module s #(parameter signed [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
