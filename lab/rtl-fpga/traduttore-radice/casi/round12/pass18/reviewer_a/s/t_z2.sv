module t_z2(input clk, input [31:0] a, input [7:0] b, output y); logic v; initial v = 1; always @* v = a == 32'hdeadbeef && b == 8'h5a; assign y = v; endmodule
