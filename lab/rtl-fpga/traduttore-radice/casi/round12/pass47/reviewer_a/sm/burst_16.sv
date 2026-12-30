module t(input clk, input [63:0] we, input [3:0] wa, ra, input [63:0][31:0] d, output logic [31:0] q);
logic [31:0] m [16];
always_ff @(posedge clk) begin for (int i = 0; i < 64; i++) if (we[i]) m[wa + 4'(i)] = d[i]; q <= m[ra]; end
endmodule
