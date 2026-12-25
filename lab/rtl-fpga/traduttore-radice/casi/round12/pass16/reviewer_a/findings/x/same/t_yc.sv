module t_yc(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = a >= 16'd0 ? 1'b0 : en; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
