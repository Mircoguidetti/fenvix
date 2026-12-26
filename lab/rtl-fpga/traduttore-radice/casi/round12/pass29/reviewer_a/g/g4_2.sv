// localparam R = (({4'(W), 2'd1} < 6'(K) ? (Q[g] / 4'd5) : 6'(K)) < (3'(g) - (3'sd0 + g)) ? ((g >= Q[g] ? 4'sd7 : Q[g]) - 6'(g)) : (3'(g) - (3'sd0 + g))); assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
module g4_2(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'he0; localparam [3:0] W = 5; localparam [7:0] Q = 8'h9c;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam K = (g * g);
  localparam R = (({4'(W), 2'd1} < 6'(K) ? (Q[g] / 4'd5) : 6'(K)) < (3'(g) - (3'sd0 + g)) ? ((g >= Q[g] ? 4'sd7 : Q[g]) - 6'(g)) : (3'(g) - (3'sd0 + g))); assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
 end
endmodule
module s #(parameter int R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
