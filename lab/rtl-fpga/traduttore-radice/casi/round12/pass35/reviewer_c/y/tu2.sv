module t(input clk, input [2:0] a, input [8:1] v, output [7:0] y); for (genvar g=0; g<8; g++) begin : l assign y[g] = v[a + g + 1]; end endmodule
