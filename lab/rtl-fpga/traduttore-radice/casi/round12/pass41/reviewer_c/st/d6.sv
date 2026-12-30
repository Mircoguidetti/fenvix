module d6(input clk, input [7:0] a [4], input [1:0] s, output logic [7:0] y [4]); always_comb begin y = a; y[s] = a[3 - s] + 1; if (s == 2) y[0:1] = a[2:3]; end endmodule
