module t_z4(input clk, input [31:0] a, input en, output y); logic v; initial v = 1; always @* v = 0; assign y = v ^ en; endmodule
