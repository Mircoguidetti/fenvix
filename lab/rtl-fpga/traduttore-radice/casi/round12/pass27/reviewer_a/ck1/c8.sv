module c8(input clk, c2, input [3:0] a, output logic [3:0] q);
  logic [3:0] n; always_ff @(posedge c2) n <= n + 1;
  always_ff @(posedge clk iff n == 3 or posedge a[0] iff c2) q <= q + 1;
endmodule
