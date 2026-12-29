module n3(input logic x, a, b, c, output logic q); logic r; wire g = r & c; always_comb begin if (x) r = a; else r = b; q = g; end endmodule
