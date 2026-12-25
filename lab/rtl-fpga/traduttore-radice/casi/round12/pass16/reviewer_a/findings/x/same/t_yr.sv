module t_yr(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = (a[7:0]*0) != 0; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
