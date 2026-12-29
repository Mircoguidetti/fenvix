module t(input clk, input [1:0] a, output logic [3:0] n, m); initial m = 3; always @(a) n = m; always_ff @(posedge clk) m <= m + a; endmodule
