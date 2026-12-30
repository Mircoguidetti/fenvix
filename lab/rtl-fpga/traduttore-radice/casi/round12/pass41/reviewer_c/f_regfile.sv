module regfile(input clk, rst_n, input [3:0] we, input [3:0][$clog2(16)-1:0] wa, input [3:0][31:0] wd, input [3:0][3:0] be, input [7:0][$clog2(16)-1:0] ra, output logic [7:0][31:0] rd);
logic [31:0] r [0:16-1]; 
always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i=0;i<16;i++) r[i] <= '0; else for (int p=0;p<4;p++) if (we[p]) for (int b=0;b<4;b++) if (be[p][b]) r[wa[p]][8*b+:8] <= wd[p][8*b+:8];
always_comb for (int p=0;p<8;p++) begin rd[p]=r[ra[p]]; for (int w=0;w<4;w++) for (int b=0;b<4;b++) if (we[w] && be[w][b] && wa[w]==ra[p]) rd[p][8*b+:8]=wd[w][8*b+:8]; end
endmodule
