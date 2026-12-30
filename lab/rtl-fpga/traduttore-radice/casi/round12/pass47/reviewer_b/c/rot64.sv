// rotate to the right by s, one place at a time, 2**k times for each bit k of s
module rot64(input logic [63:0] i, input logic [5:0] s, output logic [63:0] o); always_comb begin o = i; for (int k = 0; k < 6; k++) if (s[k]) for (int j = 0; j < (1 << k); j++) o = 64'({o, o} >> 1); end endmodule
