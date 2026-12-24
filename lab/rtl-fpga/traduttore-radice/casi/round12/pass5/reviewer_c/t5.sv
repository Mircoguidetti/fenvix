module t5(input clk, input [7:0] d, input [2:0] n, output logic [4:0] q, output logic [7:0] m [0:3]);
  always_ff @(posedge clk)
    for (int i = 0; i < 4 && i <= n; i++) begin m[i] <= {d[6:0], q[i]}; q[i+1] <= m[i][2]; q[0] <= q[1]; end
endmodule
