module m4(input clk, input [52:0] a, b, input [10:0] ea, eb, output logic [51:0] m, output logic [11:0] e);
logic [105:0] p; logic [6:0] lz; always_comb begin p = a * b; lz = 0; for (int i = 0; i < 106; i++) if (p[i]) lz = 7'(105 - i); p = p << lz; end always_ff @(posedge clk) begin m <= p[104:53] + 52'(p[52] & (p[53] | |p[51:0])); e <= ea + eb - 12'(lz); end
endmodule
