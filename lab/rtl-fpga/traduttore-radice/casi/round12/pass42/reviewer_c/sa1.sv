// t rst_n clk=2
module t #(parameter N=4, D=8, A=32, L=$clog2(N)) (input clk, rst_n, clr, ld, input [N-1:0] en, input signed [N-1:0][D-1:0] a, w, input [L-1:0] r, output logic signed [N-1:0][A-1:0] y);
logic signed [N-1:0][N-1:0][D-1:0] h, v; logic signed [N-1:0][N-1:0][A-1:0] s; logic [N-1:0][N-1:0] vl;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin h<='0; v<='0; s<='0; vl<='0; end else for (int i=0;i<N;i++) begin for (int j=0;j<N;j++) begin
 if (j==0) begin h[i][0]<=a[i]; vl[i][0]<=en[i]; end else begin h[i][j]<=h[i][j-1]; vl[i][j]<=vl[i][j-1]; end if (i==0) v[0][j]<=w[j]; else v[i][j]<=v[i-1][j];
 if (clr) s[i][j]<='0; else if (vl[i][j]) s[i][j]<=$signed(s[i][j])+$signed(h[i][j])*$signed(v[i][j]); end end assign y=s[r]; endmodule