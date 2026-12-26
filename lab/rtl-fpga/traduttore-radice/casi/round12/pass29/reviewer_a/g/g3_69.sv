// localparam int R = $signed(W); assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
module g3_69(input clk, input [7:0] a, output [31:0] o);
 localparam [7:0] P = 8'h17; localparam int W = 5; localparam [7:0] Q = 8'hfd;
 for (genvar g = 0; g < 8; g++) begin : G
  localparam int K = (2'sd0 | 0);
  localparam int R = $signed(W); assign o[g*4 +: 4] = a[3:0] ^ 4'(R);
 end
endmodule
module s #(parameter signed [3:0] R = 1)(input [7:0] a, output [3:0] y); assign y = a[3:0] ^ 4'(R) ^ {3'd0, R > 2}; endmodule
