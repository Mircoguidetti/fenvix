// case (3'(((Q[g] + 3'd1) + (16 - g)))) (P[W + 3]): assign o[g*4 +: 4] = a[3:0]; 2'sd0, 4'd1: assign o[g*4 +: 4] = ~a[3:0]; default: assign o[g*4 +: 4] = 4'd5; endcase
module g2_88(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h69; localparam int W = 10; localparam [7:0] Q = 8'h98;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam signed [4:0] K = (P[g +: 2]);
  case (3'(((Q[g] + 3'd1) + (16 - g)))) (P[W + 3]): assign o[g*4 +: 4] = a[3:0]; 2'sd0, 4'd1: assign o[g*4 +: 4] = ~a[3:0]; default: assign o[g*4 +: 4] = 4'd5; endcase
 end
endmodule
module s #(parameter signed [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
