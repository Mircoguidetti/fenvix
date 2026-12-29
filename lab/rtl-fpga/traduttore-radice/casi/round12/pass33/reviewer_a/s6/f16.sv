module t(input clk, input [1:0] a, output logic [3:0] n); logic [3:0] q[0:3]; always_ff @(posedge clk) q[a] <= q[a] + 1; always @(posedge q[2][1]) n <= n + 1; endmodule
