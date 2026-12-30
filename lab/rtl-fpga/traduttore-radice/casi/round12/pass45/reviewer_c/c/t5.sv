`ifndef N
`define N 64
`endif
// output of a wide sparse crossbar with an adder tree in every column, as a function called in a loop, args are whole vectors
module sp #(parameter N=`N)(input logic clk, input logic [N-1:0][7:0] v, input logic [N-1:0][$clog2(N)-1:0] c, input logic [N-1:0] vl, output logic [N-1:0][19:0] y); // scatter add: values with a column index
 logic [N-1:0][19:0] n; always_comb begin n='0; for (int i=0;i<N;i++) if (vl[i]) n[c[i]]=n[c[i]]+20'(v[i]); end always_ff @(posedge clk) y<=n; endmodule
module ga #(parameter N=`N)(input logic clk, input logic [N-1:0][15:0] v, input logic [N-1:0][$clog2(N)-1:0] c, output logic [N-1:0][15:0] y); // gather
 always_ff @(posedge clk) for (int i=0;i<N;i++) y[i]<=v[c[i]]; endmodule
module mg #(parameter N=`N)(input logic clk, input logic [N-1:0][15:0] a,b, output logic [2*N-1:0][15:0] y); // merge path: two pointers in a loop
 always_ff @(posedge clk) begin automatic int i=0, j=0; for (int k=0;k<N;k++) begin if (a[i]<=b[j]) begin y[k]<=a[i]; i++; end else begin y[k]<=b[j]; j++; end end end endmodule
module rle #(parameter N=`N)(input logic clk, input logic [N-1:0][7:0] a, output logic [N-1:0][7:0] s, output logic [N-1:0][7:0] l, output logic [7:0] n); // run length: pointer increments when the value changes
 always_ff @(posedge clk) begin automatic int p=0; s<='0; l<='0; for (int i=0;i<N;i++) begin automatic logic [7:0] c; if (i==0||a[i]!=a[i-1]) begin c=1; if (i!=0) p++; end else c=c+1; s[p]<=a[i]; l[p]<=c; end n<=8'(p); end endmodule
module dp #(parameter N=`N)(input logic clk, input logic [N-1:0][1:0] q, input logic [1:0] r, input logic st, output logic signed [N:0][9:0] h, output logic signed [9:0] mx); // smith waterman row: a wave over the anti diagonal, struct of three scores
 typedef struct packed {logic signed [9:0] m,x,y;} c_t; c_t [N:0] p,n; function automatic logic signed [9:0] m2(input logic signed [9:0] a,b); return a>b?a:b; endfunction
 always_comb begin n[0]='0; for (int i=1;i<=N;i++) begin n[i].y=m2(p[i].m-10'sd3,p[i].y-10'sd1); n[i].x=m2(n[i-1].m-10'sd3,n[i-1].x-10'sd1); n[i].m=m2(m2(p[i-1].m+(q[i-1]==r?10'sd2:-10'sd1),0),m2(n[i].x,n[i].y)); end end
 always_ff @(posedge clk) if (st) begin p<='0; mx<=0; end else begin p<=n; begin automatic logic signed [9:0] t=mx; for (int i=0;i<=N;i++) t=m2(t,n[i].m); mx<=t; end end always_comb foreach (h[i]) h[i]=p[i].m; endmodule
module al #(parameter N=`N)(input logic clk,rst_n, input logic [N-1:0] rq, input logic [N-1:0][3:0] pr, output logic [N-1:0] g); // priority + round robin with nested loops
 logic [$clog2(N)-1:0] lp; always_comb begin logic f; f=0; g='0; for (int p=15;p>=0;p--) for (int i=0;i<N;i++) begin automatic int k=(i+int'(lp)+1)%N; if (!f&&rq[k]&&pr[k]==p) begin f=1; g[k]=1; end end end always_ff @(posedge clk or negedge rst_n) if (!rst_n) lp<=0; else for (int i=0;i<N;i++) if (g[i]) lp<=i; endmodule
module wal #(parameter N=`N)(input logic clk, input logic [N-1:0][31:0] x, output logic [39:0] s); // wallace tree with columns, 3:2 in packed arrays, count of rows as a localparam of a loop
 always_ff @(posedge clk) begin logic [N-1:0][39:0] r; int n,m; for (int i=0;i<N;i++) r[i]=40'(x[i]); n=N; while (n>2) begin m=0; for (int i=0;i+2<n;i+=3) begin logic [39:0] a,b,c; a=r[i]; b=r[i+1]; c=r[i+2]; r[m]=a^b^c; r[m+1]=((a&b)|(b&c)|(a&c))<<1; m+=2; end for (int i=(n/3)*3;i<n;i++) begin r[m]=r[i]; m++; end n=m; end s<=r[0]+r[1]; end endmodule
