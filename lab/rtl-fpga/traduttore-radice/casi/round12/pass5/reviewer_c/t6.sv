module t6(input clk, input [7:0] d, input [2:0] n, output logic [95:0] q);
  always_ff @(posedge clk)
    for (int i = 0; i < 12 && i <= n; i++) q[i*8 +: 8] <= i == 0 ? d : q[i*8-8 +: 8];
endmodule
