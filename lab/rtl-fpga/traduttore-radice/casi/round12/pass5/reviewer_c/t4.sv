module t4(input clk, input [7:0] d, input [2:0] n, output logic [4:0] q, output logic [4:0] p);
  // two registers that feed each other in the loop
  always_ff @(posedge clk)
    for (int i = 0; i < 5 && i <= n; i++) begin p[i] <= q[4-i]; q[i] <= p[i] ^ d[i]; end
endmodule
