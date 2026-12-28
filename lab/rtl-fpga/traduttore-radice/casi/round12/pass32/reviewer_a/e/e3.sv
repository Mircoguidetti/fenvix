// e3 wide vector, side write under &
module t(input clk, input [7:0] i, input [99:0] f, output logic y, output logic [3:0] z); logic r; function automatic logic g(input [7:0] k); r = f[k]; g = r; endfunction always_comb begin r = 0; y = (i < 100) & g(i); z = r; end endmodule
