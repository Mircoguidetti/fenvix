module t(input clk, input [1:0] r, input [0:3][7:0] v, output logic [7:0] y[2]); for (genvar g=0; g<2; g++) begin : l always_ff @(posedge clk) y[g] <= v[r[0] * 2 + g]; end endmodule
