module t(input clk, input [3:0] a, output logic [3:0] n); logic [3:0] q; always_ff @(posedge clk) q <= a; wire w = ~q[0]; always @(posedge w) n = n + 1; endmodule
