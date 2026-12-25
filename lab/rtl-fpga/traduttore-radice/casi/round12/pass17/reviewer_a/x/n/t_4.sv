module t_4(input clk, input [31:0] a, output logic y, z); logic v; initial v = 1; always @* v = a[15:0] == 16'hBEEF && a[31:16] == 16'hDEAD; assign z = v; always_ff @(posedge v) y <= ~y; endmodule
