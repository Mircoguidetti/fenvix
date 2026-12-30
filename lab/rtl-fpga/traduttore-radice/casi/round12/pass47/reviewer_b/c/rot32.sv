// rotate to the right by s, one place at a time, 2**k times for each bit k of s
module rot32(input logic [31:0] i, input logic [4:0] s, output logic [31:0] o); always_comb begin o = i; for (int k = 0; k < 5; k++) if (s[k]) for (int j = 0; j < (1 << k); j++) o = 32'({o, o} >> 1); end endmodule
