
module t_fnw2(input clk, input [2:0] i, j, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; assign o = m[j]; function automatic void f(input int k); m[k] = d; endfunction always_ff @(posedge clk) f(i+1); endmodule
