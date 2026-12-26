module t_mulk2(input clk, input [15:0] a, b, output logic o); logic v; initial v = 1; always_comb v = (a * b * 4) >> 14 == 5; assign o = v; endmodule
