module b1 #(parameter N=16)(input clk, input [1:0] we, input [1:0][4:0] wa, input [3:0][4:0] ra, input [1:0][N-1:0] be, input [1:0][N-1:0][7:0] wd, output logic [3:0][N-1:0][7:0] rd);
 logic [31:0][N-1:0][7:0] v;
 always_ff @(posedge clk) for (int p=0;p<2;p++) if (we[p]) for (int l=0;l<N;l++) if (be[p][l]) v[wa[p]][l] <= wd[p][l];
 always_comb for (int r=0;r<4;r++) begin rd[r] = v[ra[r]]; for (int p=0;p<2;p++) if (we[p] && wa[p]==ra[r]) for (int l=0;l<N;l++) if (be[p][l]) rd[r][l] = wd[p][l]; end
endmodule
