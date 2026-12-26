//C cc=6
module j6(input cc, en, output logic [7:0] o); logic l0; always_latch if (!en) l0 = cc; wire g = en & l0; always_ff @(posedge g) o <= o + 1; endmodule
