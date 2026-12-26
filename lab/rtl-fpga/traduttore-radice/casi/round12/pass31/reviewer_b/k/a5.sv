module a5 #(parameter N=4)(input clk, input [N-1:0] we, input [N-1:0][3:0] wa, input [N-1:0][11:0] wd, input [1:0][3:0] ra, output logic [1:0][11:0] rd, output logic [15:0] bz); logic [11:0] rf[16];
 always_ff @(posedge clk) for(int p=0;p<N;p++) if(we[p]) begin rf[wa[p]]<=wd[p]; bz[wa[p]]<=1'b0; if(p==N-1) bz[wa[p]^4'h1]<=1'b1; end
 always_comb for(int r=0;r<2;r++) begin rd[r]=rf[ra[r]]; for(int p=0;p<N;p++) if(we[p]&&wa[p]==ra[r]) rd[r]=wd[p]; end endmodule
