module t_a(input clk, input [7:0] a, output logic [7:0] o); logic [3:0] n; always_ff @(posedge clk) begin n <= n + 1; o[n] <= a[0]; end endmodule
