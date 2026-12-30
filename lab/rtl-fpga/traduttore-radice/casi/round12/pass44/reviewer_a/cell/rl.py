import sys
n=int(sys.argv[1]); L=(n-1).bit_length()
print(f"""// PE grid kept as rows: packed row of an unpacked array; several fields in each cell, next state read again
module t #(parameter N={n})(input clk, rst_n, en, clr, input [N-1:0] ev, input [N-1:0][7:0] a, w, input [{L-1}:0] r, output logic [N-1:0][23:0] q);
 logic [N-1:0][23:0] s [N], sn [N]; logic [N-1:0][7:0] x [N], xn [N], y [N], yn [N];
 always_comb begin sn=s; xn=x; yn=y;
  for (int i=0;i<N;i++) for (int j=0;j<N;j++) if (en) begin
    xn[i][j] = j==0 ? a[i] : x[i][j-1]; yn[i][j] = i==0 ? w[j] : y[i-1][j];
    if (xn[i][j]!=0 && yn[i][j]!=0) sn[i][j] = sn[i][j] + xn[i][j]*yn[i][j];
    if (sn[i][j][23]) sn[i][j] = 24'h7fffff;
    if (clr) sn[i][j] = '0;
  end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i=0;i<N;i++) begin s[i]<='0; x[i]<='0; y[i]<='0; end else begin s<=sn; x<=xn; y<=yn; end
 assign q = s[r];
endmodule""")
