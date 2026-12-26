// localparam int R = (({5'(g), 2'd1} >> 1) | (Q[g] + (g + W))); assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
module g4_74(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'hd0; localparam int W = 3; localparam [7:0] Q = 8'h86;
 for (genvar g = 7; g >= 0; g--) begin : G
  localparam [3:0] K = (g - W);
  localparam int R = (({5'(g), 2'd1} >> 1) | (Q[g] + (g + W))); assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
 end
endmodule
module s #(parameter [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
