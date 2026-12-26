// case (({4'((g % 3)), 2'd1} & $clog2({4'(W), 2'd1}))) (W / 3): assign o[g*4 +: 4] = a[3:0]; -3, 2'd3: assign o[g*4 +: 4] = ~a[3:0]; default: assign o[g*4 +: 4] = 4'd5; endcase
module g2_0(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'hf0; localparam [3:0] W = 11; localparam [7:0] Q = 8'hbe;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam K = g;
  case (({4'((g % 3)), 2'd1} & $clog2({4'(W), 2'd1}))) (W / 3): assign o[g*4 +: 4] = a[3:0]; -3, 2'd3: assign o[g*4 +: 4] = ~a[3:0]; default: assign o[g*4 +: 4] = 4'd5; endcase
 end
endmodule
module s #(parameter R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
