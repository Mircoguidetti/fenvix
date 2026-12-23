module t(input clk, input en, input [2:0] i, j, input [3:0] d, output [3:0] e);
 reg [3:0] ar [0:7]; initial ar = '{default: 4'd5}; always @(posedge clk) begin if (en) ar[i] <= d; end assign e = ar[j]; endmodule
