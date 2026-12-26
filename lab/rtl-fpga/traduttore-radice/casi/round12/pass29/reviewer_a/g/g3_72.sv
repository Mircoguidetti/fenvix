// case ({3'(((W + W) == (g - g) ? (K >= g ? g : g) : (g - g))), 2'd1}) $signed(W): assign o[g*4 +: 4] = a[3:0]; (P[2 +: 2]), 8'sd11: assign o[g*4 +: 4] = ~a[3:0]; default: assign o[g*4 +: 4] = 4'd5; endcase
module g3_72(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'hc5; localparam W = 7; localparam [7:0] Q = 8'h90;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam logic [2:0] K = (g * W);
  case ({3'(((W + W) == (g - g) ? (K >= g ? g : g) : (g - g))), 2'd1}) $signed(W): assign o[g*4 +: 4] = a[3:0]; (P[2 +: 2]), 8'sd11: assign o[g*4 +: 4] = ~a[3:0]; default: assign o[g*4 +: 4] = 4'd5; endcase
 end
endmodule
module s #(parameter signed [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
