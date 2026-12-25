module t_z6(input clk, input [31:0] a, output y); logic v; initial v = 1; always @* v = (a ^ 32'h12345678) == 32'h1; assign y = v; endmodule
