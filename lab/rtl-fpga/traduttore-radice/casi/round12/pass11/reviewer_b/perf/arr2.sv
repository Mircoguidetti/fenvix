// top=t
module cell_(input a,b,si,ci, output so,co); assign {co,so}=(a&b)+si+ci; endmodule
module t #(N=16)(input clk, input [N-1:0] a,b, output logic [2*N-1:0] p); wire [N-1:0] s[N+1], c[N+1]; assign s[0]='0; assign c[0]='0; wire [2*N-1:0] r;
 for (genvar i=0;i<N;i++) begin : row for (genvar j=0;j<N;j++) begin : col if (j<N-1) cell_ u(a[j],b[i],s[i][j+1],c[i][j],s[i+1][j],c[i+1][j]); else cell_ u(a[j],b[i],1'b0,c[i][j],s[i+1][j],c[i+1][j]); end assign r[i]=s[i+1][0]; end
 assign r[2*N-1:N]={1'b0,s[N][N-1:1]}+c[N]; always_ff @(posedge clk) p<=r; endmodule
