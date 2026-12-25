module t_z3(input clk, input [15:0] a, b, output y); logic v; initial v = 1; always @* v = {a, b} == 32'hdeadbeef; assign y = v; endmodule
