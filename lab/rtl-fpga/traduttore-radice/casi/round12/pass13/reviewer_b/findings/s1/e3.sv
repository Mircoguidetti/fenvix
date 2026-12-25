module e3(input clk, input [7:0] a, input [1:0] i, output logic [7:0] q, r); logic [7:0] n; always_ff @(posedge clk) n <= n + 1; logic [7:0] m [0:3]; always_ff @(posedge clk) m[i] <= a;
 always @(m[1]) q = n; always @(a[7:4] or a[1]) r = n; endmodule
