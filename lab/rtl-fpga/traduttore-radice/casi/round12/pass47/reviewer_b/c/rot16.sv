// rotate to the right by s, one place at a time, 2**k times for each bit k of s
module rot16(input logic [15:0] i, input logic [3:0] s, output logic [15:0] o); always_comb begin o = i; for (int k = 0; k < 4; k++) if (s[k]) for (int j = 0; j < (1 << k); j++) o = 16'({o, o} >> 1); end endmodule
