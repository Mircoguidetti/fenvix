module c3(input clk, c2, input [3:0] a, output logic [3:0] q, r);
  logic m [4]; always_ff @(posedge c2) m[a[1:0]] <= a[3];
  always_ff @(posedge clk iff m[a[1:0]]) q <= q + a;
  always_ff @(negedge c2 iff (m[0] | clk)) r <= r + a;
endmodule
