module t(input clk, input [2:0] a, input [0:15] v, output logic [7:0] y); for (genvar g=0; g<8; g++) begin : l assign y[g] = v[a + g]; end endmodule
