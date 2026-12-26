// case ((P[g +: 2])) 17: assign o[g*4 +: 4] = a[3:0]; (W | 4'd0), 16: assign o[g*4 +: 4] = ~a[3:0]; default: assign o[g*4 +: 4] = 4'd5; endcase
module g3_60(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'hfa; localparam int W = 8; localparam [7:0] Q = 8'hf1;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam [3:0] K = 2'(W);
  case ((P[g +: 2])) 17: assign o[g*4 +: 4] = a[3:0]; (W | 4'd0), 16: assign o[g*4 +: 4] = ~a[3:0]; default: assign o[g*4 +: 4] = 4'd5; endcase
 end
endmodule
module s #(parameter [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
