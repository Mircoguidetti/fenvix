module t_4(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] v = 9; task tk; v = 3; endtask always @* tk; assign y = v; endmodule
