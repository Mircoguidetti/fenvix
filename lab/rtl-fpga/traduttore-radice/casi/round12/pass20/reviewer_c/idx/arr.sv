
module t_arr(input clk, input [2:0] i, j, input [7:0] d, output logic [7:0] o); logic [3:0] p [2]; always_ff @(posedge clk) p[0] <= d[3:0]; logic [7:0] m [8]; assign o = m[j]; always_ff @(posedge clk) m[p[0]] <= d; endmodule
