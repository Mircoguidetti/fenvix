// s #(.R(((K >= (P[Q[g] +: 3]) ? (g - K) : (P[Q[g] +: 3])) - ((P[g +: 3]) != $clog2(Q[g]) ? (1 < W ? g : W) : $clog2(Q[g]))))) u(a, o[g*4 +: 4]);
module g2_98(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'haa; localparam [3:0] W = 9; localparam [7:0] Q = 8'h37;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam [3:0] K = 6'(W);
  s #(.R(((K >= (P[Q[g] +: 3]) ? (g - K) : (P[Q[g] +: 3])) - ((P[g +: 3]) != $clog2(Q[g]) ? (1 < W ? g : W) : $clog2(Q[g]))))) u(a, o[g*4 +: 4]);
 end
endmodule
module s #(parameter int R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
