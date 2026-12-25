module t_v5(input clk, input [31:0] a, b, output logic o, output o2); logic v; initial v = 1; always_comb v = {a, 1'b1} == {b, 1'b0}; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
