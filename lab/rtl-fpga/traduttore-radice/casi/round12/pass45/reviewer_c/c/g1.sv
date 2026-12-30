`ifndef N
`define N 16
`endif
// whole systolic array as customers write it: array of instances via generate + local always blocks + unpacked row/col nets + weights double buffered
module pe #(parameter A=8,W=8,P=24)(input logic clk,rst_n, input logic signed [A-1:0] a, input logic signed [P-1:0] p, input logic v,wl,ws, output logic signed [A-1:0] ao, output logic signed [P-1:0] po, output logic vo,wso);
 logic signed [W-1:0] w0,w1; logic signed [A+W-1:0] m; assign m=a*(ws?w1:w0);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin {ao,po,vo,wso}<='0; {w0,w1}<='0; end else begin vo<=v; wso<=ws; if (v) ao<=a; po<= wl ? p : p+P'(m); if (wl) if (ws) w0<=p[W-1:0]; else w1<=p[W-1:0]; end
endmodule
module sa #(parameter N=`N)(input logic clk,rst_n, input logic [N-1:0][7:0] a, input logic [N-1:0][23:0] pi, input logic [N-1:0] v,ws, input logic wl, output logic [N-1:0][23:0] po, output logic [N-1:0] vo);
 logic signed [7:0] h [N][N+1]; logic signed [23:0] d [N+1][N]; logic vh [N][N+1], wh [N][N+1];
 for (genvar r=0;r<N;r++) begin : R assign h[r][0]=a[r], vh[r][0]=v[r], wh[r][0]=ws[r], vo[r]=vh[r][N]; for (genvar c=0;c<N;c++) begin : C pe u(.clk,.rst_n,.a(h[r][c]),.p(d[r][c]),.v(vh[r][c]),.wl,.ws(wh[r][c]),.ao(h[r][c+1]),.po(d[r+1][c]),.vo(vh[r][c+1]),.wso(wh[r][c+1])); end end
 for (genvar c=0;c<N;c++) assign d[0][c]=pi[c], po[c]=d[N][c];
endmodule
// 2D convolution: weight stationary, one always_ff per PE with [r][c] of a packed 3-dim array
module sg #(parameter N=`N)(input logic clk,rst_n,en, input logic [N-1:0][7:0] a, input logic [N-1:0][N-1:0][7:0] w, output logic [N-1:0][23:0] po);
 logic [N-1:0][N-1:0][7:0] x; logic [N:0][N-1:0][23:0] s; assign s[0]='0;
 for (genvar r=0;r<N;r++) for (genvar c=0;c<N;c++) begin : g always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x[r][c]<='0; s[r+1][c]<='0; end else if (en) begin x[r][c]<= c==0 ? a[r] : x[r][(c+N-1)%N]; s[r+1][c]<=s[r][c]+24'(signed'(x[r][c])*signed'(w[r][c])); end end assign po=s[N];
endmodule
// N-lane int8 dot units each with 32 mults, with zero gating
module dot #(parameter N=`N,K=32)(input logic clk, input logic [N-1:0][K-1:0][7:0] a, input logic [K-1:0][7:0] b, input logic [N-1:0] v, input logic uns, output logic signed [N-1:0][20:0] y);
 for (genvar n=0;n<N;n++) begin : l logic signed [16:0] p [K]; logic signed [20:0] s; always_comb foreach (p[i]) p[i]= a[n][i]==0||b[i]==0 ? '0 : $signed({~uns&a[n][i][7],a[n][i]})*$signed({b[i][7],b[i]}); always_comb begin s='0; foreach (p[i]) s+=21'(p[i]); end always_ff @(posedge clk) if (v[n]) y[n]<=s; end
endmodule
// scoreboarded scratch: N banks each 1k x 128 with conflict stats
module bk #(parameter N=`N)(input logic clk,rst_n, input logic [N-1:0] rq,we, input logic [N-1:0][$clog2(N)+9:0] ad, input logic [N-1:0][127:0] wd, output logic [N-1:0] gt,rv, output logic [N-1:0][127:0] rd, output logic [31:0] cf);
 localparam LB=$clog2(N); logic [N-1:0][LB-1:0] sl, sq; logic [N-1:0] hv; logic [N-1:0][127:0] bq; logic [N-1:0] gg;
 always_comb begin gt='0; hv='0; sl='0; for (int i=N-1;i>=0;i--) if (rq[i]) begin sl[ad[i][LB-1:0]]=LB'(i); hv[ad[i][LB-1:0]]=1'b1; end for (int i=0;i<N;i++) gt[i]=rq[i]&&sl[ad[i][LB-1:0]]==i; end
 for (genvar b=0;b<N;b++) begin : B logic [127:0] m [1024]; always_ff @(posedge clk) if (hv[b]) if (we[sl[b]]) m[ad[sl[b]][LB+:10]]<=wd[sl[b]]; else bq[b]<=m[ad[sl[b]][LB+:10]]; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin rv<='0; cf<='0; end else begin rv<=gt&~we; cf<=cf+32'($countones(rq&~gt)); end always_ff @(posedge clk) foreach (sq[i]) sq[i]<=ad[i][LB-1:0]; always_comb foreach (rd[i]) rd[i]=bq[sq[i]];
endmodule
