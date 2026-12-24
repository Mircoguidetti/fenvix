module t1(input clk, input [7:0] d, input [2:0] n, output logic [4:0] q);
  logic w [0:4]; assign w[0] = q[0], w[1] = q[1], w[2] = q[2], w[3] = q[3], w[4] = q[4];
  always_ff @(posedge clk)
    for (int i = 0; i < 5 && i <= n; i++) q[i] <= i == 0 ? d[0] : w[i-1];
endmodule
