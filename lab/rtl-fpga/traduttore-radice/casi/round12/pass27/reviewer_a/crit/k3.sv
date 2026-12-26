module k3(input cb, cc, en, input [7:0] a, output logic [7:0] o); logic l0; always_latch if (!cb & en) l0 = cc; wire gk0 = cb & l0; always_ff @(posedge gk0) o <= a; endmodule
