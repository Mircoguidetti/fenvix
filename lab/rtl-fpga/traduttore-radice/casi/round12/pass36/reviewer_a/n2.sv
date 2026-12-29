module n2(input logic x, a, b, c, output logic q); logic r; wire g = r & c; always_comb begin r = x ? a : b; q = g; end endmodule
