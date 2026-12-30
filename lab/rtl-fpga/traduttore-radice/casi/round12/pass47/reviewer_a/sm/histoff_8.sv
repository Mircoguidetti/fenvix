module t(input clk, input [31:0] v, input [31:0][2:0] ix, input clr, input [2:0] ra, output logic [15:0] q);
logic [15:0] c [8];
always_ff @(posedge clk) begin if (clr) for (int i = 0; i < 8; i++) c[i] = 0; for (int i = 0; i < 32; i++) if (v[i]) c[ix[i]] = c[ix[i]] + 1; q <= c[ra]; end
endmodule
