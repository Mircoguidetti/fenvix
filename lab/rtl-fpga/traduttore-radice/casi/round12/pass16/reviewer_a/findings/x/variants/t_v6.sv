module t_v6(input clk, input [15:0] a, b, output logic o, output o2); logic v; initial v = 1; always_comb v = (a[3:0] + 16'd20) < 16'd4; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
