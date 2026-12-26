package pk; typedef logic signed [3:0] sn_t; typedef struct packed { logic signed [3:0] a; logic [3:0] b; sn_t [1:0] c; } st_t; typedef enum logic signed [2:0] {N2=-2,N1=-1,Z0=0,P1=1} es_t; endpackage
module t_a4(input [3:0] a,b, input signed [3:0] sa, output reg [3:0] y1,e1,y2,e2,y3,e3);
 wire [4:0] s5={1'b0,a}+{1'b0,b};
 always_comb begin case(a+b) 5'd16: y1=1; 5'd17: y1=2; 4'd1: y1=3; default: y1=0; endcase e1= s5==16?1:s5==17?2:s5==1?3:0;
  case(sa) -1: y2=1; 4'sd3:y2=2; 5: y2=3; -8: y2=4; default:y2=0; endcase e2= sa==-1?1:sa==3?2:sa==5?3:sa==-8?4:0;
  case(sa) 5'd15: y3=1; 4'd14: y3=2; default: y3=0; endcase e3= sa==-1?1:sa==-2?2:0; end
endmodule
module t_b1(input [15:0] x, output [7:0] y1,e1,y2,e2,y3,e3,y4,e4,y5,e5,y6,e6); import pk::*;
 st_t s; assign s=x; logic signed [1:0][3:0] m; assign m=x[7:0]; sn_t [1:0] n; assign n=x[7:0];
 assign y1=s.a; assign e1={{4{x[15]}},x[15:12]}; assign y2=s.c[0]; assign e2={{4{x[3]}},x[3:0]}; assign y3=m[0]; assign e3={4'b0,x[3:0]}; assign y4=n[1]; assign e4={{4{x[7]}},x[7:4]};
 assign y5=(s.a>s.c[1]); assign e5=$signed(x[15:12])>$signed(x[7:4]); assign y6=s.a[3:0]; assign e6=x[15:12];
endmodule
module t_b2(input [2:0] x, output [7:0] y1,e1, output y2,e2, output logic [3:0] y3,e3); import pk::*; es_t s; assign s=es_t'(x);
 assign y1=s; assign e1={{5{x[2]}},x}; assign y2=s<Z0; assign e2=x[2]; always_comb begin case(s) N2:y3=1; N1:y3=2; P1:y3=3; default:y3=0; endcase e3= x==6 ?1:x==7 ?2:x==1 ?3:0; end
endmodule
module t_b3(input [3:0] a, output [15:0] y1,e1,y2,e2,y3,e3,y4,e4,y5,e5,y6,e6);
 localparam P=4'd15+4'd1; localparam [7:0] Q=4'd15+4'd1; localparam R=8'd200+8'd100; parameter S=-4'sd3; localparam T="AB"; localparam int U=5/2.0; 
 assign y1=P; assign e1=0; assign y2=Q; assign e2=16; assign y3=R; assign e3=44; assign y4=S+$signed({1'b0,a}); assign e4=a-3; assign y5=T; assign e5=16'h4142; assign y6=U; assign e6=3;
endmodule
module t_b4(input clk, input [7:0] a,b, output logic [7:0] y1,e1,y2,e2,y3,e3);
 logic [7:0] w = a & b; assign y1=w; assign e1=0; 
 always_ff @(posedge clk) begin : bl int cnt; cnt=cnt+1; y2<=cnt; e2<=e2+1; end
 always_ff @(posedge clk) begin : bm static logic [7:0] acc=3; acc=acc+a; y3<=acc; end logic [7:0] ac=3; always_ff @(posedge clk) begin ac<=ac+a; e3<=ac+a; end
endmodule
module t_b5(input clk, input [3:0] a, output logic [7:0] y1,e1,y2,e2); function [7:0] f(input [3:0] x); reg [7:0] c; begin c=c+x; f=c; end endfunction
 always_ff @(posedge clk) begin y1<=f(a); e1<=e1+a; end
 always_ff @(posedge clk) for(int i=0;i<3;i++) begin int t; t=t+i; y2<=t; end always_ff @(posedge clk) e2<=e2+3;
endmodule
module t_b6(input [7:0] a,b, input o1,o2, output [7:0] y1,e1,y2,e2); tri [7:0] bus; assign bus=o1?a:8'hzz; assign bus=o2&!o1?b:8'hzz; pullup p[7:0](bus); assign y1=bus; assign e1=o1?a:o2?b:8'hff;
 tri1 [3:0] z; assign z=o1?a[3:0]:4'bz; assign y2=z; assign e2=o1?a[3:0]:15; endmodule
module t_b7(input [3:0] a, output [3:0] y1,e1,y2,e2,output y3,e3,y4,e4,y5,e5,y6,e6); and g[3:0](y1,a,{a[0],a[3:1]}); assign e1=a&{a[0],a[3:1]}; not n(y2[0],y2[1],y2[2],y2[3],a[0]); assign e2={4{~a[0]}}; nand(y3,a[0],a[1],a[2]); assign e3=~&a[2:0]; xnor(y4,a[0],a[1],a[2]); assign e4=~^a[2:0]; nor(y5,a[0],a[1],a[2]); assign e5=~|a[2:0]; buf(y6,a[3]); assign e6=a[3]; endmodule
primitive mx(o,s,a,b); output o; input s,a,b; table 0 0 ?:0; 0 1 ?:1; 1 ? 0:0; 1 ? 1:1; x 0 0:0; x 1 1:1; endtable endprimitive
module t_b8(input [2:0] a, output y1,e1); mx u(y1,a[2],a[1],a[0]); assign e1=a[2]?a[0]:a[1]; endmodule
module t_b9(input [15:0] a, input [1:0] i, output [7:0] y1,e1,y2,e2,y3,e3); logic [-1:-4] f; logic [0:-3] g; logic [3:-4] h; assign f=a[3:0]; assign g=a[7:4]; assign h=a[15:8];
 assign y1={f[-1],f[-4],g[0],g[-3],h[-4 +: 2],h[3 -: 2]}; assign e1={a[3],a[0],a[7],a[4],a[9:8],a[15:14]}; wire signed [2:0] k=-3'sd1-$signed({1'b0,i}); assign y2=f[k]; assign e2=a[3-i]; assign y3=h[-int'(i)]; assign e3=a[12-i]; endmodule
module t_b10(input [31:0] a, input [1:0] i,j, output [7:0] y1,e1,y2,e2,y3,e3,y4,e4,y5,e5); logic [3:0][1:0][3:0] m; assign m=a; assign y1=m[i][j[0]]; assign e1=a[{i,j[0],2'b0}+:4]; assign y2=m[i]; assign e2=a[{i,3'b0}+:8]; assign y3=m[i][1][3:2]; assign e3=a[{i,3'b110}+:2]; assign y4=m[2:1]; assign e4=a[15:8]; assign y5=m[i][0][j+:1]; assign e5=a[{i,1'b0,j}]; endmodule
module t_b11(input [7:0] a, output [31:0] y1,e1,y2,e2,y3,e3); typedef logic [7:0] by_t; typedef struct packed {logic [3:0] a; by_t b; logic c; } s_t; s_t s,t; assign s='{c:a[0],b:8'h5a,default:'1}; assign y1=s; assign e1={4'hf,8'h5a,a[0]}; assign t='{by_t:a,default:0}; assign y2=t; assign e2={4'h0,a,1'b0}; logic [7:0] v[4]; assign v='{1:a,default:8'h11}; assign y3={v[0],v[1],v[2],v[3]}; assign e3={8'h11,a,16'h1111}; endmodule
