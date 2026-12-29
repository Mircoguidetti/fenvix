module t(input clk, input [7:0] s, k, z, input [7:0] d, e, output logic [7:0] q); always_ff @(posedge clk) begin if (s==200) q[5:0] <= d; if (k==77) q[7:2] <= e; if (z == 13) q[4] <= 1; end endmodule
