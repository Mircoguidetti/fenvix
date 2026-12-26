module t(input clk, input [31:0] a, input [15:0] b, input [1:0] i, input c, output logic [31:0] y,e,y1,e1,y2,e2,y3,e3, output logic y4,e4);
logic [7:0] m[4], n[4], k[4]; assign {m[0],m[1],m[2],m[3]}=a; always_comb begin n=m; n[1:2]=m[2:3]; n[0:1]=m[i[0]+:2]; end assign y={n[0],n[1],n[2],n[3]}; assign e={m[i[0]],m[i[0]+1],m[3],m[3]};
assign y1={k[0],k[1],k[2],k[3]}; assign k= c?m:n; assign e1=c?a:e; assign y4=(m==n); assign e4=a==e;
logic [3:0] q[2][4]; always_comb foreach(q[p,r]) q[p][r]=a[(p*4+r)*4+:4]; assign y2={q[1][3],q[0][i],q[i[0]][1]}; assign e2={a[31:28],a[4*i+:4],4'(a>>(i[0]*16+4))};
always_comb begin y3=0; foreach(m[p]) begin if (p==2) break; y3+=m[p]; end end assign e3=m[0]+m[1];
endmodule
