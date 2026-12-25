module t_yl(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = (a | ~a) != 16'hffff; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
