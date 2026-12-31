//C e02 clk=2
// vector register file with chaining: 32 regs x N lanes x 64, 4 read 2 write, banks by low bits, bypass, element enables
module e02 #(parameter N = 64, R = 8, E = 64)(input clk, input [1:0] we, input [1:0][$clog2(R)-1:0] wa, input [1:0][N-1:0][E/8-1:0] be, input [1:0][N-1:0][E-1:0] wd, input [3:0][$clog2(R)-1:0] ra, input [3:0] re, output logic [3:0][N-1:0][E-1:0] rd, input [$clog2(N)-1:0] sl, output logic [E-1:0] sc, output logic [N*E-1:0] slid);
  logic [N-1:0][E/8-1:0][7:0] rf [R];
  always_ff @(posedge clk) for (int p = 0; p < 2; p++) if (we[p]) for (int l = 0; l < N; l++) for (int b = 0; b < E/8; b++) if (be[p][l][b]) rf[wa[p]][l][b] <= wd[p][l][8*b +: 8];
  always_ff @(posedge clk) for (int p = 0; p < 4; p++) if (re[p]) for (int l = 0; l < N; l++) for (int b = 0; b < E/8; b++)
    if (we[1] && wa[1] == ra[p] && be[1][l][b]) rd[p][l][8*b +: 8] <= wd[1][l][8*b +: 8]; else if (we[0] && wa[0] == ra[p] && be[0][l][b]) rd[p][l][8*b +: 8] <= wd[0][l][8*b +: 8]; else rd[p][l][8*b +: 8] <= rf[ra[p]][l][b];
  assign sc = rf[ra[0]][sl]; 
  always_comb for (int l = 0; l < N; l++) slid[l*E +: E] = l + sl < N ? rd[0][l + sl] : rd[1][l + sl - N];
endmodule
