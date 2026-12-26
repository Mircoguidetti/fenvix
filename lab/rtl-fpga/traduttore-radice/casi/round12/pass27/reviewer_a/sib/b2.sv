module b2(input cc, en, e2, output logic [7:0] o); logic l0, l1; always_latch if (!en) l0 = cc; always_latch if (e2) l1 = l0 & en; always_ff @(posedge l1) o <= o + 1; endmodule
