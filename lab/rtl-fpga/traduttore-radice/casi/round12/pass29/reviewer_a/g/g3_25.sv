// case ({5'(((g < W ? 3'd3 : W) >> 4)), 2'd1}) 6'(17): assign o[g*4 +: 4] = a[3:0]; {4'(W), 2'd1}, -5: assign o[g*4 +: 4] = ~a[3:0]; default: assign o[g*4 +: 4] = 4'd5; endcase
module g3_25(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h7e; localparam [3:0] W = 10; localparam [7:0] Q = 8'he9;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam [3:0] K = (W ^ W);
  case ({5'(((g < W ? 3'd3 : W) >> 4)), 2'd1}) 6'(17): assign o[g*4 +: 4] = a[3:0]; {4'(W), 2'd1}, -5: assign o[g*4 +: 4] = ~a[3:0]; default: assign o[g*4 +: 4] = 4'd5; endcase
 end
endmodule
module s #(parameter [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
