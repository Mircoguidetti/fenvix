module z3(input ca, cb, cc, input [7:0] a, b, output logic [7:0] o); logic l0; always_latch if (!cb) l0 = cc; wire gk0 = cb & l0; always_ff @(posedge gk0) o <= a; endmodule
