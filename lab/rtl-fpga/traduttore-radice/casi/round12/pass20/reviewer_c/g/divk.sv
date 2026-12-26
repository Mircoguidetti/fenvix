module t_divk(input clk, input [15:0] a, b, output logic o); logic v; initial v = 1; always_comb v = a / b == 16'hfffe && b == 3; assign o = v; endmodule
