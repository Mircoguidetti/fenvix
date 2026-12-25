module t(input clk, input [7:0] a, output logic [3:0][7:0] q); always_ff @(posedge clk) foreach (q[i,j]) q[i][j] <= a[j] ^ q[(i+1)%4][j]; endmodule
