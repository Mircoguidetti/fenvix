// case ((((K - K) >= (W & g) ? (g / 4'd5) : (W & g)) + 2'((9 + 11)))) $signed(W): assign o[g*4 +: 4] = a[3:0]; $signed(W), -5: assign o[g*4 +: 4] = ~a[3:0]; default: assign o[g*4 +: 4] = 4'd5; endcase
module g2_26(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h7a; localparam [3:0] W = 8; localparam [7:0] Q = 8'had;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam K = (3'd7 % 3);
  case ((((K - K) >= (W & g) ? (g / 4'd5) : (W & g)) + 2'((9 + 11)))) $signed(W): assign o[g*4 +: 4] = a[3:0]; $signed(W), -5: assign o[g*4 +: 4] = ~a[3:0]; default: assign o[g*4 +: 4] = 4'd5; endcase
 end
endmodule
module s #(parameter int R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
