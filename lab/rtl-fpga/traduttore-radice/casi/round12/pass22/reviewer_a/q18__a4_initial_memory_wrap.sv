// a4 initial memory wrap
module t(input clk, input [7:0] a, output logic [7:0] g, h); logic [7:0] m [4]; initial for (int i = 0; i < 6; i++) m[i] = i; assign g = m[a[1:0]]; assign h = a[1:0]; endmodule
