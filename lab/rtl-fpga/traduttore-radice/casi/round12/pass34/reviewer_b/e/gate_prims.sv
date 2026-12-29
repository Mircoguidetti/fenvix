module t(input logic clk, input a, b, c, output y, z, w, v); wire n1, n2; nand (n1, a, b); nor #1 (n2, b, c); and g(y, n1, n2, c); or (z, a, n2); buf (w, v, a); not (v_, b); endmodule
