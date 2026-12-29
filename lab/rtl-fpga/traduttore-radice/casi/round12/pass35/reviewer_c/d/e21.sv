module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] x; initial x = 4'h5; always @(a) x = a; assign y = x; endmodule
