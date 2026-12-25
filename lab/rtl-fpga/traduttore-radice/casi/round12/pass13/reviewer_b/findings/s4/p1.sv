module p1(input clk, input [7:0] a, input [7:0] n, input [1:0] k, output logic [7:0] q, r, s, t, u); logic [7:0] m [0:3]; always_ff @(posedge clk) m[k] <= a; logic [7:0] g; always_ff @(posedge clk) g <= a;
 always @(a[4]) q = n; always @(g[7:4]) r = n; always @(m[1]) s = n; always @(g[k]) t = n; always @(m[1][0]) u = n; endmodule
