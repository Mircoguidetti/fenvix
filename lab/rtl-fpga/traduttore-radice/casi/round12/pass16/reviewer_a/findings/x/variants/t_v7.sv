module t_v7(input clk, input [31:0] a, b, output logic o, output o2); logic v; initial v = 1; always_comb v = a != 0 && a == 0; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
