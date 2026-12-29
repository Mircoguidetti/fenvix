module t(input clk, input [7:0] a, input [1:0] i, output [7:0] y); logic [7:0] m[0:3]; initial for (int k=0;k<3;k++) m[k] = k+5; assign m[3] = a; assign y = m[i]; endmodule
