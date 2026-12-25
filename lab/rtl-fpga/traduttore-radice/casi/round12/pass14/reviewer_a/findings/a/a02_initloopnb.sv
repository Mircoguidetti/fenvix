module t(input clk, input [7:0] d, input [2:0] n, output logic [7:0] q[8]); initial for (int i=0;i<8;i++) q[i] <= i; always_ff @(posedge clk) for (int i=0;i<n;i++) q[i] <= q[i] + d; endmodule
