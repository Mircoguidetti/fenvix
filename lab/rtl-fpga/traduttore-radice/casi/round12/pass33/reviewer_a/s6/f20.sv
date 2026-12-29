module t(input clk, input [1:0] a, output logic [3:0] n, output logic [3:0] q = 4'd5); always_ff @(posedge clk) q <= q + a; always @(q) n = n + 1; endmodule
