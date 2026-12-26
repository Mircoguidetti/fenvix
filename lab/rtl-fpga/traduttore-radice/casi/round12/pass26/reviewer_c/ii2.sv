module ii2(input en, input d, f, input [7:0] a, output logic [7:0] q); logic l; always_latch if (en) l = f; always @(posedge d iff l) q <= q + a; endmodule
