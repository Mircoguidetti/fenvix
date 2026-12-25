module t_sd(input clk, input [2:0] i, input [7:0] d, output logic [7:0] o); logic [7:0] m [4]; assign o = m[i]; always_ff @(posedge clk) m[i[1:0]] <= d; endmodule
