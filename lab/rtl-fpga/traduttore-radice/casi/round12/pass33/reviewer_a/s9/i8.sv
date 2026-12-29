module t(input clk, input [7:0] a, output logic [3:0] w, output v); wire [3:0] k = 4'd8; wire t0 = (a >> k) == 0; assign w = t0 ? 3 : 5; assign v = a[k]; endmodule
