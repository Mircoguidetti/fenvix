module t(input ca, cb, sel, input [3:0] d, output logic [3:0] q); wire c = sel ? ca : cb; always_ff @(posedge c) q <= q ^ d; endmodule
