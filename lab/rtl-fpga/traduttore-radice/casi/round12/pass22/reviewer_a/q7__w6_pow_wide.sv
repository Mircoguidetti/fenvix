// w6 pow wide
module t(input [69:0] a, input [2:0] e, output [69:0] g, h); assign g = a ** e; logic [69:0] r; always_comb begin r = 1; for (int i = 0; i < 7; i++) if (i < e) r = r * a; end assign h = r; endmodule
