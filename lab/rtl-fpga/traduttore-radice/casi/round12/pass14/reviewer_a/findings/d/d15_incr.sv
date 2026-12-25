module t(input clk, input [7:0] a, output logic [7:0] o, p); always_ff @(posedge clk) begin automatic int i = a; i++; i <<= 2; i ^= 5; o <= i; p <= i >> 8; end endmodule
