module k4(input clk, clk2, rst_n, rst2, en, input [7:0] a, b, input [3:0] i, output logic [15:0] q, o);
 logic e; always_latch if (!clk) e <= en; wire g = clk && e; logic e2; always_latch if (!g) e2 <= a[0]; wire g2 = g & e2; always_ff @(posedge g) q <= q + a; always_ff @(posedge g2) o <= q + b;
endmodule
