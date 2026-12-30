module t(input clk, input [3:0] we, input [3:0][7:0] wa, ra, input [3:0][31:0] wd, output logic [3:0][31:0] rd, output logic [3:0] cf);
logic [31:0] m [4][64]; logic use_ [4];
always_comb begin cf = 0; for (int i = 0; i < 4; i++) use_[i] = 0; for (int i = 0; i < 4; i++) if (we[i]) begin if (use_[wa[i][1:0]]) cf[i] = 1; use_[wa[i][1:0]] = 1; end end
always_ff @(posedge clk) for (int i = 0; i < 4; i++) begin if (we[i] && !cf[i]) m[wa[i][1:0]][wa[i][7:2]] <= wd[i]; rd[i] <= m[ra[i][1:0]][ra[i][7:2]]; end
endmodule
