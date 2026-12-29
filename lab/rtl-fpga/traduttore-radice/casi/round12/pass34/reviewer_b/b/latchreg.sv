module t(input logic clk, we, input logic [1:0] a, ra, input logic [7:0] d, output logic [7:0] q, output logic sr);
 logic [7:0] m [4]; logic [7:0] dq; logic [3:0] e, g; always_ff @(posedge clk) dq <= d; always_latch if (!clk) e = we ? 4'b1 << a : 4'b0;
 for (genvar i=0;i<4;i++) begin : r assign g[i] = clk & e[i]; always_latch if (g[i]) m[i] <= dq; end assign q = m[ra]; always_latch if (a[0] & ~clk) sr = 1; else if (a[1] & ~clk) sr = 0;
endmodule
