// localparam int R = $signed(((-2 + Q[g]) + (Q[g] * Q[g]))); assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
module g4_3(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h7a; localparam [3:0] W = 3; localparam [7:0] Q = 8'h36;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam int K = $clog2(g);
  localparam int R = $signed(((-2 + Q[g]) + (Q[g] * Q[g]))); assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
 end
endmodule
module s #(parameter [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
