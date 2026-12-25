module t_z1(input clk, input [31:0] a, output y); logic v; initial v = 1; always @* v = a[31:16] == 16'hdead && a[15:0] == 16'hbeef; assign y = v; endmodule
