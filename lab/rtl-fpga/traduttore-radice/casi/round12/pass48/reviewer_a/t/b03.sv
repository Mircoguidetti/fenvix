// vector register file 32 x 1024, 3 read 2 write with byte masks, element width shuffles
module t #(V=1024)(input logic clk, input logic [1:0] we, input logic [1:0][4:0] wa, input logic [1:0][V-1:0] wd, input logic [1:0][V/8-1:0] wm, input logic [2:0][4:0] ra, output logic [2:0][V-1:0] rd, input logic [1:0] ew, input logic [V/8-1:0][6:0] ix, output logic [V-1:0] g);
  logic [V-1:0] rf [32];
  for (genvar b = 0; b < V/8; b++) always_ff @(posedge clk) for (int p = 0; p < 2; p++) if (we[p] & wm[p][b]) rf[wa[p]][b*8 +: 8] <= wd[p][b*8 +: 8];
  always_ff @(posedge clk) for (int p = 0; p < 3; p++) rd[p] <= rf[ra[p]];
  always_comb begin g = '0; for (int i = 0; i < V/8; i++) case (ew) 0: g[i*8 +: 8] = rd[0][ix[i]*8 +: 8]; 1: g[i*8 +: 8] = rd[0][{ix[i/2][5:0], 1'(i)}*8 +: 8]; 2: g[i*8 +: 8] = rd[0][{ix[i/4][4:0], 2'(i)}*8 +: 8]; default: g[i*8 +: 8] = rd[0][{ix[i/8][3:0], 3'(i)}*8 +: 8]; endcase end
endmodule
