// top=t
module t #(N=64, L=6)(input clk, input [N-1:0] a,b, input ci, output logic [N:0] s); wire [N-1:0] g[L+1], p[L+1]; assign g[0]=a&b|({{(N-1){1'b0}},ci}&(a|b)); assign p[0]=a^b;
 for (genvar l=0;l<L;l++) for (genvar i=0;i<N;i++) if (i>=(1<<l)) begin assign g[l+1][i]=g[l][i]|(p[l][i]&g[l][i-(1<<l)]); assign p[l+1][i]=p[l][i]&p[l][i-(1<<l)]; end else begin assign g[l+1][i]=g[l][i]; assign p[l+1][i]=p[l][i]; end
 always_ff @(posedge clk) s<={1'b0,a}+{1'b0,b}+ci ^ {g[L][N-1], p[0]^{g[L][N-2:0],ci}}; endmodule
