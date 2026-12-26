module t_mulk(input clk, input [15:0] a, b, output logic [15:0] o); logic v; initial v = 1; wire [15:0] z = (a * 2) & 16'd1; always_comb v = z[0]; always_ff @(posedge clk) o <= v ? a : b; endmodule
