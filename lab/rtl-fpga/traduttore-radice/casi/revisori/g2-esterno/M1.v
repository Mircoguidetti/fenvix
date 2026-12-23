module s(input clk, input en, input [2:0] i, j, input [3:0] d, output [3:0] e);
 reg [3:0] ar [0:7]; always @(posedge clk) if (en) ar[i] <= d; assign e = ar[j]; endmodule
module t(input clk, input en, input [2:0] i, j, input [3:0] d, output [3:0] e, f, g);
 reg [3:0] br [7:0]; always @(posedge clk) if (~en) br[i] <= d; assign g = br[j]; s u(clk,en,i,j,d,e); s v(clk,d[0],j,i,d,f); endmodule
