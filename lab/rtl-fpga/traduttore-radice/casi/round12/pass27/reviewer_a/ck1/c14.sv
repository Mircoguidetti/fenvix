module c14(input clk, c2, input f, input [3:0] a, output logic [3:0] q, r);
  logic e; always_ff @(posedge clk) e <= f; wire g = c2 & (e & ~e); wire t = f & (c2 | ~c2);
  always_ff @(posedge g) q <= q + a; always_ff @(posedge clk or posedge t) if (t) r <= 0; else r <= r + a;
endmodule
