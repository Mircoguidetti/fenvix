module w2(input clk, clk2, rst_n, rst2, en, input [7:0] a, b, input [3:0] i, output logic [15:0] q, o);
 logic [31:0] c; logic l; always_ff @(posedge clk) c <= c * 5 + a; always_latch if (!clk2) l = (c ^ 32'h55) > 32'h1000; wire g = clk2 & l; always_ff @(posedge g) q <= q + b; always_ff @(posedge clk) o <= q;
endmodule
