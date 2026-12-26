
module t_var2(input clk, input [2:0] i, j, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; assign o = m[j]; logic [3:0] k; always_comb k = i + 1; always_ff @(posedge clk) m[k] <= d; endmodule
