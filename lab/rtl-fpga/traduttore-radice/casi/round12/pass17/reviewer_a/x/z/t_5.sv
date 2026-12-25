module t_5(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] v = 9; wire en = 1; always @* if (en) v = 3; assign y = v; endmodule
