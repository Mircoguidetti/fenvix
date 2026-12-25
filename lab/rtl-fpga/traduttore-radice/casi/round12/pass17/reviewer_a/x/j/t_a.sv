module t_a(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] v = 9; always @* v = 3; assign y = v; endmodule
