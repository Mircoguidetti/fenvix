module pe #(parameter W=8, A=20)(input clk, rst_n, en, clr, input signed [W-1:0] a, b, output reg signed [W-1:0] ao, bo, output reg signed [A-1:0] acc);
  wire signed [2*W-1:0] p = a*b;
  wire signed [A:0] s = acc + p;
  always @(posedge clk or negedge rst_n) if(!rst_n) begin ao<=0; bo<=0; acc<=0; end
    else if (en) begin ao<=a; bo<=b; acc <= clr ? A'(p) : (s[A]!=s[A-1]) ? {s[A],{(A-1){~s[A]}}} : s[A-1:0]; end
endmodule
module mac32 #(parameter N=32)(input clk, rst_n, en, clr, input signed [7:0] a[N], input signed [7:0] b[N], output signed [19:0] o[N][N]);
  wire signed [7:0] h[N][N+1], v[N+1][N];
  genvar i,j;
  generate for(i=0;i<N;i++) begin:r assign h[i][0]=a[i]; assign v[0][i]=b[i]; for(j=0;j<N;j++) begin:c
    pe u(.clk,.rst_n,.en,.clr,.a(h[i][j]),.b(v[i][j]),.ao(h[i][j+1]),.bo(v[i+1][j]),.acc(o[i][j])); end end endgenerate
endmodule
