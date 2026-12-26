module t_unpk(input clk, input [7:0] a, output logic o, p); logic [7:0] m[4], n[4]; always_ff @(posedge clk) begin m[a[1:0]] <= a; n <= m; o <= m == n; p <= m[0:1] != n[2:3]; end endmodule
