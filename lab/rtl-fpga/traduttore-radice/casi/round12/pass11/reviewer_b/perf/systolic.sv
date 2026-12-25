// top=t
module pe(input clk, rst, en, input signed [7:0] a, input signed [23:0] pi, input lw, input signed [7:0] wi, output logic signed [7:0] ao, wo, output logic signed [23:0] po); logic signed [7:0] w; always_ff @(posedge clk) if (rst) begin ao<=0; po<=0; w<=0; end else if (en) begin ao<=a; po<=pi+a*w; if (lw) w<=wi; end assign wo=w; endmodule
module t #(N=16)(input clk, rst, en, lw, input signed [7:0] a[N], w[N], output signed [23:0] o[N]);
 wire signed [7:0] aa[N][N+1], ww[N+1][N]; wire signed [23:0] pp[N+1][N];
 for (genvar i=0;i<N;i++) begin assign aa[i][0]=a[i]; assign ww[0][i]=w[i]; assign pp[0][i]=0; assign o[i]=pp[N][i]; for (genvar j=0;j<N;j++) pe p(clk,rst,en,aa[i][j],pp[i][j],lw,ww[i][j],aa[i][j+1],ww[i+1][j],pp[i+1][j]); end endmodule
