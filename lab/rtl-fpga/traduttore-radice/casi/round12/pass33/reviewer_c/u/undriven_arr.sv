module t(input clk, input [3:0] d, output logic [3:0] y, output logic [3:0] z); logic [3:0] m [0:3]; assign m[0] = d; assign y = m[d[1:0]]; assign z = 0; endmodule
