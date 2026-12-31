//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
function automatic void sw(ref logic [7:0] x [2]); logic [7:0] t; t = x[0]; x[0] = x[1]; x[1] = t; endfunction logic [7:0] i [2]; always_comb begin i = '{a, b}; sw(i); y = i[0]; z = 0; end
endmodule
