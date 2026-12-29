module t(input clk, input [1:0] r, input [8:1] v, output logic [3:0] y); for (genvar g=1; g<=4; g++) begin : l assign y[g-1] = v[r + g]; end endmodule
