module b1(input cc, en, input [1:0] a, output logic [7:0] o); logic m [4]; always_latch if (!en) m[a] = cc; wire g = en & m[1]; always_ff @(posedge g) o <= o + 1; endmodule
