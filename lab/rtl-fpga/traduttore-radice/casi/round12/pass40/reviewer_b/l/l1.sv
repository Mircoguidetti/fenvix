// kogge stone in one vector array + priority chain + tree of max in an array
module l1 #(parameter N=16)(input clk, input [N-1:0] a,b, input cin, output [N:0] s, input [N-1:0] r, output [N-1:0] g, input [7:0][5:0] x, output [5:0] mx, output [2:0] ix, output logic [5:0] q);
 localparam L=$clog2(N); wire [N-1:0] G [0:L], P [0:L]; assign G[0]=a&b; assign P[0]=a^b; for (genvar l=0;l<L;l++) for (genvar i=0;i<N;i++) if (i>=(1<<l)) begin assign G[l+1][i]=G[l][i]|(P[l][i]&G[l][i-(1<<l)]); assign P[l+1][i]=P[l][i]&P[l][i-(1<<l)]; end else begin assign G[l+1][i]=G[l][i]; assign P[l+1][i]=P[l][i]; end
 wire [N:0] c; assign c[0]=cin; for (genvar i=0;i<N;i++) assign c[i+1]=G[L][i]|(P[L][i]&cin); assign s={c[N],P[0]^c[N-1:0]};
 wire [N:0] ch; assign ch[0]=0; for (genvar i=0;i<N;i++) begin assign g[i]=r[i]&~ch[i]; assign ch[i+1]=ch[i]|r[i]; end
 wire [14:0][5:0] t; wire [14:0][2:0] ti; for (genvar i=0;i<8;i++) begin assign t[7+i]=x[i]; assign ti[7+i]=i; end for (genvar i=0;i<7;i++) begin assign t[i]= t[2*i+2]>t[2*i+1] ? t[2*i+2]:t[2*i+1]; assign ti[i]= t[2*i+2]>t[2*i+1] ? ti[2*i+2]:ti[2*i+1]; end assign mx=t[0]; assign ix=ti[0]; always_ff @(posedge clk) q<=mx;
endmodule
