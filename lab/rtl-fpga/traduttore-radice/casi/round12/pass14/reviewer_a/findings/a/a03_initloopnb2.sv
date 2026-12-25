module t(input clk, input [79:0] d, input [6:0] n, output logic [79:0] q); initial q <= 5; always_ff @(posedge clk) for (int i=0;i<n;i++) q[i%80] <= d[i%80]; endmodule
