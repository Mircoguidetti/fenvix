module s3(input clk, tck, uck, input [7:0] a, output logic [7:0] m, q, o, output logic r, z);
  logic en = 0; always_latch if (!tck) en = 1'b0;
  logic e2 = 0; always_latch if (uck) e2 = en & a[0];
  wire g = tck & en; always_ff @(posedge g) q <= a;
  wire h = uck | e2; always_ff @(negedge h) z <= e2 ? a[1] : z;
  always_latch if (tck) m = a;
  always_latch if (!uck) r = m[0];
  always_ff @(posedge clk) o <= m ^ {8{r}};
endmodule
