module t(input clk, input [3:0] d, output logic [3:0] y, output logic [3:0] z); wire [3:0] w; for (genvar i = 0; i < 3; i++) assign w[i] = d[i]; assign y = w; assign z = 0; endmodule
