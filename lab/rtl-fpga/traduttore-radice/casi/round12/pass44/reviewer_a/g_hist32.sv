module hist(input clk, clr, input [31:0] v, input [31:0][4:0] ix, output logic [31:0][15:0] cnt);
 logic [31:0][15:0] c; always_comb begin c = clr ? '0 : cnt; for (int i=0;i<32;i++) if (v[i]) c[ix[i]] = c[ix[i]] + 1; end always_ff @(posedge clk) cnt <= c; endmodule
