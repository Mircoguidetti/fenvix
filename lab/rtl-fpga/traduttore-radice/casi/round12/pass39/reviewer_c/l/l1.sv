// gated clock grid in one module, per column enable from the skewed valid line (mixed) - the customer form
module l1 #(parameter N=4)(input clk, rst_n, input v, input signed [N-1:0][7:0] a, w, output logic signed [N-1:0][19:0] y, output logic vo);
 logic vl [N+1]; logic signed [7:0] h [N][N+1]; logic signed [19:0] p [N+1][N]; logic [N-1:0] g;
 assign vl[0]=v; assign vo=vl[N];
 for (genvar c=0;c<N;c++) begin logic en; always_latch if (!clk) en=vl[c]; assign g[c]=clk&en; always_ff @(posedge clk or negedge rst_n) if (!rst_n) vl[c+1]<=0; else vl[c+1]<=vl[c]; assign p[0][c]='0; assign y[c]=p[N][c];
  for (genvar r=0;r<N;r++) begin if (c==0) assign h[r][0]=a[r]; always_ff @(posedge g[c]) begin h[r][c+1]<=h[r][c]; p[r+1][c]<=p[r][c]+20'(h[r][c]*$signed(w[c])); end end end
endmodule
