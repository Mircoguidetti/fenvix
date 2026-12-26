// a5 initial with non-power mem
module t(input clk, input [7:0] a, output logic [7:0] g, h); logic [7:0] m [6]; initial for (int i = 0; i < 10; i++) m[i] = i; assign g = a[2:0] < 6 ? m[a[2:0]] : 0; assign h = a[2:0] < 6 ? a[2:0] : 0; endmodule
