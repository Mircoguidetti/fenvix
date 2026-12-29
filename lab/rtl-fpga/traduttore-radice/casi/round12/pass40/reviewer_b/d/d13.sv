module d13 #(parameter X=32,R=32)(input clk, rst, input [2:0] we, input [2:0][4:0] wa, input [2:0][X-1:0] wd, input [3:0][4:0] ra, output logic [3:0][X-1:0] rd);
 logic [X-1:0] rf [1:R-1]; always_ff @(posedge clk) if (rst) for (int i=1;i<R;i++) rf[i]<=i; else for (int p=0;p<3;p++) if (we[p] && wa[p]!=0) rf[wa[p]]<=wd[p];
 always_comb for (int r=0;r<4;r++) begin rd[r]= ra[r]==0?'0:rf[ra[r]]; for (int p=0;p<3;p++) if (we[p]&&wa[p]==ra[r]&&ra[r]!=0) rd[r]=wd[p]; end
endmodule
