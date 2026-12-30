module rotn(input logic [31:0] i, output logic [31:0] o); always_comb begin o = i; for (int j = 0; j < 12; j++) o = 32'({o, o} >> 1); end endmodule
