module t(input clk, input [7:0] a, output logic [7:0] y, z); always_ff @(posedge clk) begin {y, z} <= {z, y} + a; if (a[0]) begin y[3:0] <= z[7:4]; z[7:6] <= y[1:0]; end end endmodule
