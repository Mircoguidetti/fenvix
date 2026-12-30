module histmem(input clk, clr, input [15:0] v, input [15:0][3:0] ix, input [3:0] ra, output logic [15:0] q);
 logic [15:0] c [16], cnt [16]; always_comb begin for (int i=0;i<16;i++) c[i] = clr ? '0 : cnt[i]; for (int i=0;i<16;i++) if (v[i]) c[ix[i]] = c[ix[i]] + 1; end always_ff @(posedge clk) begin cnt <= c; q <= cnt[ra]; end endmodule
