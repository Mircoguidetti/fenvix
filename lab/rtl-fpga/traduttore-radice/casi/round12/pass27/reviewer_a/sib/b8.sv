module b8(input cc, ca, en, output logic [7:0] o); logic l0; always_latch if (!ca) l0 = cc; always_ff @(posedge ca) if (l0) o <= o + 1; endmodule
