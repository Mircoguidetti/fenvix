module t(input clk, input [31:0] v, input [31:0][2:0] ix, input clr, input [2:0] ra, output logic [15:0] q);
logic [15:0] c [8], n [8];
always_comb begin for (int i = 0; i < 8; i++) n[i] = clr ? 16'd0 : c[i]; for (int i = 0; i < 32; i++) if (v[i]) n[ix[i]] = n[ix[i]] + 1; end
always_ff @(posedge clk) begin c <= n; q <= c[ra]; end
endmodule
