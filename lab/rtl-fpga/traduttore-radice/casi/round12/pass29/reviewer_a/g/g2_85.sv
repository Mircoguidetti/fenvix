// if (g > (Q[g] + Q[g])) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
module g2_85(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h4b; localparam int W = 11; localparam [7:0] Q = 8'h43;
 for (genvar g = 7; g >= 0; g--) begin : G
  localparam logic [2:0] K = $clog2(W);
  if (g > (Q[g] + Q[g])) assign o[g*4 +: 4] = a[3:0]; else assign o[g*4 +: 4] = ~a[3:0];
 end
endmodule
module s #(parameter int R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
