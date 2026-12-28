// q3 guard on the low bits, if
module t(input clk, input [7:0] i, input [99:0] f, output logic q); always_comb begin q = 0; if (i[6:0] < 100) q = f[i]; end endmodule
