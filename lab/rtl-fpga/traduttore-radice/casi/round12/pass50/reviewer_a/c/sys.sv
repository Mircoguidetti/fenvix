module pe #(parameter W=8, A=20)(input clk, rst, en, clr, input signed [W-1:0] a, b, output logic signed [W-1:0] ao, bo, output logic signed [A-1:0] acc);
 wire signed [2*W-1:0] p = a*b; logic signed [A:0] s; assign s = (clr ? '0 : acc) + p;
 always_ff @(posedge clk) if (rst) {ao,bo,acc} <= '0; else if (en) begin ao<=a; bo<=b; acc <= s > $signed({2'b00,{(A-1){1'b1}}}) ? {1'b0,{(A-1){1'b1}}} : s < -(1<<<(A-1)) ? {1'b1,{(A-1){1'b0}}} : s[A-1:0]; end endmodule
module t #(parameter N=3, W=4, A=10)(input clk, rst, en, clr, input signed [N-1:0][W-1:0] a, input signed [W-1:0] b [N], output logic signed [A-1:0] y [N][N], output logic [$clog2(N)-1:0] mx);
 logic signed [W-1:0] h [N][N+1], v [N+1][N]; logic clrd [N][N];
 for (genvar i=0;i<N;i++) begin : r assign h[i][0]=a[i]; assign v[0][i]=b[i];
  for (genvar j=0;j<N;j++) begin : c if (i==0&&j==0) assign clrd[0][0]=clr; else if (j==0) always_ff @(posedge clk) clrd[i][0]<=clrd[i-1][0]; else always_ff @(posedge clk) clrd[i][j]<=clrd[i][j-1];
   pe #(W,A) u(.clk,.rst,.en,.clr(clrd[i][j]),.a(h[i][j]),.b(v[i][j]),.ao(h[i][j+1]),.bo(v[i+1][j]),.acc(y[i][j])); end end
 always_comb begin mx='0; foreach (y[k]) if (y[k][0] > y[mx][0]) mx = k[$clog2(N)-1:0]; end
endmodule
