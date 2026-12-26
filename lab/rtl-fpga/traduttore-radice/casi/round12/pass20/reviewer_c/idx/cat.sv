
module t_cat(input clk, input [2:0] i, j, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; assign o = m[j]; logic [7:0] x; always_ff @(posedge clk) {m[i+1], x} <= {d, m[j]}; endmodule
