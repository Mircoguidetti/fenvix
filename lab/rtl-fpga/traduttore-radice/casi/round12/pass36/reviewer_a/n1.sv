module n1(input logic x, a, b, c, output logic q); logic r; wire g = r & c; always_comb begin if (x) begin r = a; q = g; end else begin r = b; q = g; end end endmodule
