module lzc(input logic [23:0] x, output logic [4:0] lz); always_comb begin lz = 24; for (int i = 0; i < 24; i++) if (x[i]) lz = 5'(23 - i); end endmodule
