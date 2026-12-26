module j3(input cc, en, input [7:0] a, output logic [7:0] o); logic l0; always_latch if (!en) l0 = cc; wire g = en & l0; always_ff @(posedge g) o <= a; endmodule
