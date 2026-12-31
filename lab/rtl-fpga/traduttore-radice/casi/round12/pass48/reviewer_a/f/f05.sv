module t #(P=2, D=32, W=24)(input logic clk, rst, input logic [P-1:0] we, input logic [P-1:0][4:0] wa, input logic [P-1:0][W-1:0] wd, input logic [2:0][4:0] ra, output logic [2:0][W-1:0] rd, output logic [2:0] by);
 // live value table: two memories and who has written last
 logic [W-1:0] m [P][D]; logic lv [D]; for (genvar p = 0; p < P; p++) always_ff @(posedge clk) if (we[p]) m[p][wa[p]] <= wd[p];
 always_ff @(posedge clk) if (rst) for (int i = 0; i < D; i++) lv[i] <= 0; else for (int p = 0; p < P; p++) if (we[p]) lv[wa[p]] <= p[0];
 always_ff @(posedge clk) for (int r = 0; r < 3; r++) begin rd[r] <= m[lv[ra[r]]][ra[r]]; by[r] <= 0; for (int p = 0; p < P; p++) if (we[p] && wa[p] == ra[r]) begin rd[r] <= wd[p]; by[r] <= 1; end end
endmodule
