//# m5
module t(input clk, input [7:0] a, output logic [7:0] o, p); logic [7:0] c = 0; wire g = c[2] & a[0]; logic e; always_latch if (!clk) e = g; wire gc = clk & e; always_ff @(posedge clk) c <= c + 1; always_ff @(posedge gc) o <= o + a; always_ff @(negedge clk) p <= o; endmodule
