// localparam int R = (((P[Q[g]]) & 16) + (18 - (g & Q[g]))); assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
module g3_67(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h51; localparam [3:0] W = 10; localparam [7:0] Q = 8'ha4;
 for (genvar g = 7; g >= 0; g--) begin : G
  localparam logic [2:0] K = (4'd11 - 5'sd12);
  localparam int R = (((P[Q[g]]) & 16) + (18 - (g & Q[g]))); assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
 end
endmodule
module s #(parameter R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
