module t(input clk, input en, input [1:0] i, j, input [3:0] d, output [3:0] e);
 reg [3:0] ar [0:3]; always @(posedge clk) begin if (en) ar[2] <= 4'd9; ar[1] <= d; ar[0] <= ar[0]; end assign e = ar[j]; endmodule
