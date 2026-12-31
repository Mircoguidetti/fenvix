module bf #(parameter W=16)(input clk, input signed [W-1:0] ar,ai,br,bi,wr,wi, output logic signed [W-1:0] xr,xi,yr,yi); logic signed [2*W:0] tr,ti; assign tr=br*wr-bi*wi, ti=br*wi+bi*wr;
 always_ff @(posedge clk) begin xr<=ar+W'(tr>>>14); xi<=ai+W'(ti>>>14); yr<=ar-W'(tr>>>14); yi<=ai-W'(ti>>>14); end endmodule
module t #(parameter N=64,L=6,W=16)(input clk, input signed [N-1:0][W-1:0] ir, ii, input signed [N/2-1:0][W-1:0] wr, wi, output logic signed [N-1:0][W-1:0] or_, oi);
 logic signed [W-1:0] r [L+1][N], q [L+1][N]; function automatic int br(input int x); br=0; for (int i=0;i<L;i++) if (x[i]) br |= 1<<(L-1-i); endfunction
 for (genvar i=0;i<N;i++) begin assign r[0][i]=ir[br(i)], q[0][i]=ii[br(i)], or_[i]=r[L][i], oi[i]=q[L][i]; end
 for (genvar s=0;s<L;s++) for (genvar k=0;k<N/2;k++) begin : g localparam H=1<<s, A=(k/H)*2*H+(k%H); bf #(W) u(clk,r[s][A],q[s][A],r[s][A+H],q[s][A+H],wr[(k%H)*(N/(2*H))],wi[(k%H)*(N/(2*H))],r[s+1][A],q[s+1][A],r[s+1][A+H],q[s+1][A+H]); end endmodule
