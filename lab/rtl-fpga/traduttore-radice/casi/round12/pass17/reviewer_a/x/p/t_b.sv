module t_b(input clk, input [7:0] a, output logic [7:0] o); logic [3:0] n; always_ff @(posedge clk) begin if (n == 7) n <= 0; else n <= n + 1; o[n] <= a[0]; end endmodule
