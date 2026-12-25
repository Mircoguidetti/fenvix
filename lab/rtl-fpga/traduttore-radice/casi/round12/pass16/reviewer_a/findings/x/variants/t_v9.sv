module t_v9(input clk, input [15:0] a, b, output logic o, output o2); logic v; initial v = 1; always_comb v = |(a & ~a & b); always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
