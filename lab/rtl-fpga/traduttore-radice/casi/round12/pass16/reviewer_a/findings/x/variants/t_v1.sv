module t_v1(input clk, input [15:0] a, b, output logic o, output o2); logic v; initial v = 1; always @* v = (a & b & ~a) != 0; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
