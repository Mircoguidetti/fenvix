module k1(input ca, cb, f, input [7:0] a, output logic [7:0] o); logic s1; always_latch if (!cb) s1 = ca; always_ff @(posedge s1) o <= o + 1; endmodule
