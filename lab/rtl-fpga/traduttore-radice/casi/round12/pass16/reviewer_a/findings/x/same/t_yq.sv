module t_yq(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = ^{a,a}; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
