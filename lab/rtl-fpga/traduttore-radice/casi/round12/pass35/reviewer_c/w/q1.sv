module t(input clk, input [1:0] a, input [1:0] d, output [3:0] y); logic [3:0] m[4]; always @(posedge clk) for (int i=0;i<4;i++) if (d == i) m[a][i +: 2] <= d; assign y = m[a]; endmodule
