// register file 64x64, 8R 4W with write priority & bypass
module t2 #(parameter R=8,W=4,D=64,B=64)(input clk, input [W-1:0] we, input [W-1:0][5:0] wa, input [W-1:0][B-1:0] wd, input [R-1:0][5:0] ra, output logic [R-1:0][B-1:0] rd);
 logic [B-1:0] m [D]; always_ff @(posedge clk) for (int w=0;w<W;w++) if (we[w]) m[wa[w]]<=wd[w];
 always_comb for (int r=0;r<R;r++) begin rd[r]=m[ra[r]]; for (int w=0;w<W;w++) if (we[w]&&wa[w]==ra[r]) rd[r]=wd[w]; end
endmodule
