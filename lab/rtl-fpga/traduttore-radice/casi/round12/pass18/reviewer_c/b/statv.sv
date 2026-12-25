module t(input clk, input [7:0] a, output logic [7:0] y, z);
 always_comb begin automatic logic [7:0] k = a + 1; y = k ^ a; end
 always_ff @(posedge clk) begin automatic logic [7:0] k = 0; for (int i=0;i<4;i++) k = k + a[i]; z <= k; end endmodule
