//TOP t
// vector register file: 32 regs x 512 bit, 4 write ports with byte mask, 6 read ports with bypass
module t(input clk, input [3:0] we, input [3:0][4:0] wa, input [3:0][63:0] be, input [3:0][511:0] wd, input [5:0][4:0] ra, output logic [5:0][511:0] q);
 logic [511:0] rf [32];
 always_ff @(posedge clk) for (int p=0;p<4;p++) if (we[p]) for (int b=0;b<64;b++) if (be[p][b]) rf[wa[p]][8*b +: 8] <= wd[p][8*b +: 8];
 always_comb for (int r=0;r<6;r++) begin q[r] = rf[ra[r]]; for (int p=0;p<4;p++) if (we[p] && wa[p] == ra[r]) for (int b=0;b<64;b++) if (be[p][b]) q[r][8*b +: 8] = wd[p][8*b +: 8]; end
endmodule
