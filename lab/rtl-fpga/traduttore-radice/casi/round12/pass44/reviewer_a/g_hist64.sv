module hist(input clk, clr, input [63:0] v, input [63:0][5:0] ix, output logic [63:0][15:0] cnt);
 logic [63:0][15:0] c; always_comb begin c = clr ? '0 : cnt; for (int i=0;i<64;i++) if (v[i]) c[ix[i]] = c[ix[i]] + 1; end always_ff @(posedge clk) cnt <= c; endmodule
