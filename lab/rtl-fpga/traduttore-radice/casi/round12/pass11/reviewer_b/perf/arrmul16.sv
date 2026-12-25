// top=t
module fa(input a,b,c, output s,o); assign {o,s}=a+b+c; endmodule
module t #(N=16)(input clk, input [N-1:0] a,b, output logic [2*N-1:0] q); wire [N:0][2*N:0] s, c; assign s[0]='0; assign c[0]='0; for (genvar i=0;i<N;i++) begin for (genvar j=0;j<2*N;j++) begin wire p = (j>=i&&j<i+N)? a[(j>=i&&j<i+N)?j-i:0]&b[i]:1'b0; fa f(s[i][j],c[i][j],p,s[i+1][j],c[i+1][j+1]); end assign c[i+1][0]=0; end always_ff @(posedge clk) q<=s[N][2*N-1:0]+c[N][2*N-1:0]; endmodule
