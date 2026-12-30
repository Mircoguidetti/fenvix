module regf(input clk, input [1:0] we, input [1:0][4:0] wa, input [1:0][63:0] be, input [1:0][63:0][15:0] wd, input [2:0][4:0] ra, output logic [2:0][63:0][15:0] rd);
 logic [31:0][63:0][15:0] r; always_ff @(posedge clk) for (int p=0;p<2;p++) if (we[p]) for (int l=0;l<64;l++) if (be[p][l]) r[wa[p]][l] <= wd[p][l];
 always_comb for (int q=0;q<3;q++) begin rd[q] = r[ra[q]]; for (int p=0;p<2;p++) if (we[p] && wa[p]==ra[q]) for (int l=0;l<64;l++) if (be[p][l]) rd[q][l] = wd[p][l]; end endmodule
