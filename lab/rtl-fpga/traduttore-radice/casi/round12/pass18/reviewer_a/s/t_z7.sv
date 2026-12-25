module t_z7(input clk, input [31:0] a, output y); logic v; initial v = 1; always @* v = a + 32'd5 == 32'hdeadbeef; assign y = v; endmodule
