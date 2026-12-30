// systolic array gone through column by column; only the first `last` columns are in use
module t #(parameter N=128)(input clk, rst_n, clr, input [$clog2(N)-1:0] last, input [N-1:0][7:0] a, w, input [$clog2(N)-1:0] r, output logic [N-1:0][23:0] q);
 logic [N-1:0][23:0] s [N], sn [N];
 always_comb begin sn=s;
  for (int j=0;j<N;j++) for (int i=0;i<N;i++) begin
    if (j > last) continue;
    sn[i][j] = sn[i][j] + a[i]*w[j];
    if (clr) sn[i][j] = '0;
  end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i=0;i<N;i++) s[i]<='0; else s<=sn;
 assign q = s[r];
endmodule
