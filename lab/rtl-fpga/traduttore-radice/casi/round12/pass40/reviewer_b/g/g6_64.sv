// as g3_128, with the same `if` written once, outside of the loops
module g6_64 #(parameter N=64)(input clk, rst, en, input signed [N-1:0][7:0] a, input signed [N-1:0][7:0] w, input [5:0] r, c, output logic signed [31:0] y);
 logic signed [31:0] s [N][N]; logic signed [7:0] h [N][N]; logic signed [7:0] v [N][N];
 always_ff @(posedge clk) if (rst) begin for (int i=0;i<N;i++) for (int j=0;j<N;j++) begin s[i][j]<='0; h[i][j]<='0; v[i][j]<='0; end end else if (en) for (int i=0;i<N;i++) for (int j=0;j<N;j++) begin
   h[i][j] <= j==0 ? a[i] : h[i][j-1]; v[i][j] <= i==0 ? w[j] : v[i-1][j]; s[i][j] <= s[i][j] + (j==0?$signed(a[i]):h[i][j-1])*(i==0?$signed(w[j]):v[i-1][j]); end
 assign y=s[r][c];
endmodule
