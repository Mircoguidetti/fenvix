module t(input clk, input [31:0] in, output logic r, r2, r3); logic [64:0] a, b; logic c; wire o = 1'((a + b) >> 64) ^ c;
 always @(posedge clk) begin a <= {in[0], 32'b0, in}; b <= {in[1], 32'b0, ~in}; c <= in[2]; r <= (o != (a[64]^b[64]^c)); if (o) r2 <= in[4]; r3 <= o ^ in[5] ^ in[6]; end endmodule
