module t(input logic ca, cb, s, input logic [7:0] d, output logic [7:0] q); wire c = s ? cb : ca; always_ff @(posedge c) q <= d; endmodule
