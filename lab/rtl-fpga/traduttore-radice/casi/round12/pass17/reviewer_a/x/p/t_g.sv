module t_g(input clk, input [7:0] a, input [2:0] w, output logic [7:0] o); logic [5:0] m [6]; always_ff @(posedge clk) m[w] <= a[5:0]; assign o = m[w]; endmodule
