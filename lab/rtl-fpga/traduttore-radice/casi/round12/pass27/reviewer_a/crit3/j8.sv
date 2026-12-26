module j8(input cc, en, rst, output logic [7:0] o); logic l0; always_latch if (!en) l0 = cc; wire g = en & l0; always_ff @(posedge g or posedge rst) if (rst) o <= 0; else o <= o + 1; endmodule
