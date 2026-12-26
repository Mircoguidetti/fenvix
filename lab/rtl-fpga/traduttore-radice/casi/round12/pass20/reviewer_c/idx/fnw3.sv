
module t_fnw3(input clk, input [2:0] i, j, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; assign o = m[j]; function automatic [3:0] f(input [2:0] k); return k + 1; endfunction always_ff @(posedge clk) m[f(i)] <= d; endmodule
