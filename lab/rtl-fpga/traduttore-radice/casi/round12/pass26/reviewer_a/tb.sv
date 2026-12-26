module tb; logic clk = 0; logic [3:0] i; wire [23:0] q; wire [1:0] g; wire [15:0] f; wire neg, y, z; wire [15:0] v, u, w;
 a1 x1(clk, i, q, g, f, neg); a2 x2(clk, i, y, z); a3 x3(clk, i, v, u, w);
 initial begin i = 4'hf; #1 $display("a1: Q=%h g=%0d fn=%h R<0=%b | a2: y=%b z=%b | a3: v=%h u=%h w=%h", q, g, f, neg, y, z, v, u, w); $finish; end endmodule
