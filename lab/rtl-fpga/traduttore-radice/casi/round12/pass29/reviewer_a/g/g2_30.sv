// case (((g - 4'(g)) >= ((K | W) * Q[g]) ? ((18 + W) + g) : ((K | W) * Q[g]))) $clog2(W): assign o[g*4 +: 4] = a[3:0]; (2 & W), 14: assign o[g*4 +: 4] = ~a[3:0]; default: assign o[g*4 +: 4] = 4'd5; endcase
module g2_30(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h78; localparam int W = 6; localparam [7:0] Q = 8'h96;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam [3:0] K = 4'(g);
  case (((g - 4'(g)) >= ((K | W) * Q[g]) ? ((18 + W) + g) : ((K | W) * Q[g]))) $clog2(W): assign o[g*4 +: 4] = a[3:0]; (2 & W), 14: assign o[g*4 +: 4] = ~a[3:0]; default: assign o[g*4 +: 4] = 4'd5; endcase
 end
endmodule
module s #(parameter [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
