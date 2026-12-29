module n4(input logic x, a, b, c, output logic q); logic r; wire g = r & c; always_comb begin r = 0; q = g; if (x) r = a; end endmodule
