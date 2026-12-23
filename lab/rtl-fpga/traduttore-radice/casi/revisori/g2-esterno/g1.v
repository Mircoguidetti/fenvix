module t(input clk, input en, input [2:0] i, j, input [3:0] d, output [3:0] e);
 reg [3:0] ar [0:7]; always @(posedge clk) begin if (en) ar[i] <= d; ar[3] <= 4'd9; end assign e = ar[j]; endmodule
