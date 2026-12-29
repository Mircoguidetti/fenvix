module t(input clk, input [3:0] a, b, output logic [3:0] n, m); always @(posedge (a[0] ^ b[0])) n <= n + a; always @(a + b) m = m + 1; endmodule
