module r1 #(parameter D=1100,W=64,P=5)(input clk, rst, input [P-1:0] we, input [P-1:0][10:0] wa, input [P-1:0][W-1:0] wd, input [1:0][10:0] ra, input [3:0] be, output logic [1:0][W-1:0] rd, output logic [W-1:0] acc);
 logic [W-1:0] m [D];
 always_ff @(posedge clk) begin for (int p=0;p<P;p++) if (we[p]) begin if (p==2) m[wa[p]][16*be[1:0]+:16]<=wd[p][15:0]; else m[wa[p]]<=wd[p]; end for (int r=0;r<2;r++) rd[r]<=m[ra[r]]; end
 always_comb acc=m[0]^m[1099]^m[17];
endmodule
