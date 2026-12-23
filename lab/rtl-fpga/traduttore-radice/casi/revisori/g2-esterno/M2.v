module t(input clk, input en, input [2:0] i, j, input [3:0] d, output reg [3:0] g);
 reg [3:0] br [7:0]; always @(posedge clk) begin if (~en) br[i] <= d; g <= br[j]; end endmodule
