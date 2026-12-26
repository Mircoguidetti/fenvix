// case ((3'd0 % 2)) (5'd19 + 2'd3): assign o[g*4 +: 4] = a[3:0]; (2 * -3), 3'sd1: assign o[g*4 +: 4] = ~a[3:0]; default: assign o[g*4 +: 4] = 4'd5; endcase
module g2_34(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h13; localparam int W = 2; localparam [7:0] Q = 8'hce;
 for (genvar g = 7; g >= 0; g--) begin : G
  localparam logic [2:0] K = $clog2(4'd12);
  case ((3'd0 % 2)) (5'd19 + 2'd3): assign o[g*4 +: 4] = a[3:0]; (2 * -3), 3'sd1: assign o[g*4 +: 4] = ~a[3:0]; default: assign o[g*4 +: 4] = 4'd5; endcase
 end
endmodule
module s #(parameter [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
