// localparam int R = (P[g]); assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
module g2_35(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'hb2; localparam int W = 6; localparam [7:0] Q = 8'h2;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam K = 4;
  localparam int R = (P[g]); assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
 end
endmodule
module s #(parameter signed [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
