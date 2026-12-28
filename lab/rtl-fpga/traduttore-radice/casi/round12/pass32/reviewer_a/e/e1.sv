// e1 function with a side write under &
module t(input clk, input [2:0] i, input [5:0] f, output logic y, output logic [3:0] z); logic r; function automatic logic g(input [2:0] k); r = f[k]; g = r; endfunction always_comb begin r = 0; y = (i < 6) & g(i); z = r; end endmodule
