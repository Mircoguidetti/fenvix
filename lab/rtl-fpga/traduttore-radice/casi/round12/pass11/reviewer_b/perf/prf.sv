// top=t
module t #(R=8,W=4,N=64)(input clk, input [W-1:0] we, input [W-1:0][5:0] wa, input [W-1:0][63:0] wd, input [R-1:0][5:0] ra, output logic [R-1:0][63:0] rd, output logic [N-1:0] busy, input [W-1:0] al, input [W-1:0][5:0] aa, input rst);
 logic [63:0] m[N]; always_ff @(posedge clk) for (int w=0;w<W;w++) if (we[w]) m[wa[w]]<=wd[w];
 always_comb for (int r=0;r<R;r++) begin rd[r]=m[ra[r]]; for (int w=0;w<W;w++) if (we[w]&&wa[w]==ra[r]) rd[r]=wd[w]; end
 always_ff @(posedge clk) if (rst) busy<='0; else begin for (int w=0;w<W;w++) if (we[w]) busy[wa[w]]<=0; for (int w=0;w<W;w++) if (al[w]) busy[aa[w]]<=1; end endmodule
