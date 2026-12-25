module c21static_in_always(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [7:0] r=0,q=0; reg [7:0] m=0; always @(posedge clk) begin static int cnt = 0; cnt = cnt + 1; r <= cnt[7:0]; m<=m+1; end assign y=r; assign e=m; endmodule
module c22retain(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 reg [7:0] r=0,q=0; function [7:0] f(input [7:0] x, input en); reg [7:0] v; begin if (en) v = x; f = v; end endfunction
 always @(posedge clk) begin r <= f(a,s[0]); if (s[0]) q<=a; end assign y=r; assign e=q; endmodule
module c23task(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 reg [7:0] r=0,q=0; task t(input [7:0] x, input en); reg [7:0] v; begin if (en) v = x; r <= v; end endtask
 always @(posedge clk) begin t(a,s[0]); if (s[0]) q<=a; end assign y=r; assign e=q; endmodule
module c24cond(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire signed [7:0] sa=a; wire signed [15:0] t = s[0] ? sa : b; assign y={48'd0,t}; assign e = s[0] ? {56'd0,a}:{56'd0,b}; endmodule
module c25casez(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [3:0] r; always_comb casez (a) 8'b1???????: r=0; 8'b01??????: r=1; 'b1: r=5; 8'b00z1?: r=2; default: r=3; endcase assign y=r; assign e = a[7]?0:a[6]?1:a==1?5:(a[7:3]==0 && a[1]) ?2:3; endmodule
module c26untyped(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 localparam W = 4'd9; localparam X = W + 4'd8; localparam [7:0] Z = W + 4'd8; assign y = {X,Z}; assign e = {4'd1, 8'd17}; endmodule
module c27shiftctx(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire [7:0] t = (a+b)>>1; wire [8:0] u=(a+b)>>1; wire c = (a+b) > 8'd200; wire d = (a+b) > 200; assign y={c,d,t,u}; wire [8:0] q={1'b0,a}+{1'b0,b}; assign e={q[7:0]>8'd200, q>9'd200, 1'b0,q[7:1],1'b0,q[8:1]}; endmodule
module c28concatlhs(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 reg [7:0] p=0,q=0; reg [15:0] z=0; always @(posedge clk) begin {p[3:0],q,p[7:4]} <= {a,b}+16'(s); z <= {a,b}+{12'd0,s}; end assign y={p,q}; assign e={z[3:0],z[15:12],z[11:4]}; endmodule
module c29neg(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic signed [-1:-8] v; logic [3:-4] u; assign v=a; assign u=b; wire [2:0] i=s[2:0]; assign y={v[-i-1], u[3-i], v[-3 -: 4], u[-2 +: 3]}; assign e={a[7-i],b[7-i],a[5:2],b[4:2]}; endmodule
module c30asc(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [0:7] v; assign v=a; logic [0:3][1:0] m; assign m=b; assign y={v[s[2:0]], v[2 +: 3], v[5 -: 2], m[s[1:0]], v[s[1:0] +: 4]}; assign e={a[7-s[2:0]], a[5:3], a[3:2], b[(3-s[1:0])*2 +: 2], 4'(a >> (4-s[1:0]))}; endmodule
module c31struct(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 typedef struct packed { logic signed [3:0] x; logic [3:0] z; } st; st q; assign q=a; wire [7:0] t = q.x; wire [7:0] u = q.x + q.z; wire c = q.x < 0; assign y={c,t,u}; assign e={a[7],{4{a[7]}},a[7:4], {4'd0,a[7:4]}+{4'd0,a[3:0]}}; endmodule
module c32sgnfn(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 function signed [3:0] f(input signed [3:0] x); f = x + 4'sd7; endfunction assign y = {48'd0,16'(f(s))}; wire [3:0] t=s+4'd7; assign e={48'd0,{12{t[3]}},t}; endmodule
module c33tern1(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 assign y = s[0] ? '1 : '0; assign e = {64{s[0]}}; endmodule
module c34cmp1(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 assign y = {a=='1, (a&b)==-1, a==-8'sd1, $signed(a)==-1, $signed(a)<8'd5, $signed(s)>=0}; assign e={a==8'hff,1'b0,a==8'hff,a==8'hff,a<5,!s[3]}; endmodule
module c35enumauto(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 typedef enum logic [2:0] {A,B=3,C,D[2],E1=0+7} t; assign y = {A,B,C,D0,D1,E1}; assign e={3'd0,3'd3,3'd4,3'd5,3'd6,3'd7}; endmodule
module c36assignexpr(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [3:0] p; logic [7:0] q,r; always_comb begin p=0;q=0;r=0; r = (q = (p = a)); end assign y={p,q,r}; assign e={a[3:0],4'd0,a[3:0],4'd0,a[3:0]}; endmodule
module c37postinc(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [7:0] q; logic [2:0] k; always_comb begin k=0; q=0; for(int i=0;i<8;i++) if (a[i]) begin q[k]=b[i]; k++; end end assign y={k,q};
 logic [7:0] q2; logic [2:0] k2; always_comb begin k2=0;q2=0; for(int i=7;i>=0;i--) if (a[i]) begin q2={q2[6:0],b[i]}; k2=k2+3'd1; end end assign e={k2,q2}; endmodule
module c38multisz(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire [15:0] t = a*b; wire [7:0] u = a*b>>8; wire [15:0] v = {a*b}; wire [15:0] x= (a*b)>>8; assign y={t,u,v,x}; wire [15:0] m={8'd0,a}*{8'd0,b}; assign e={m,8'd0,8'd0,m[7:0],8'd0,m[15:8]}; endmodule
module c39unary(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire [15:0] t = -a; wire [15:0] u = ~a; wire [15:0] v = {-a}; wire [15:0] x = ~s[0]; assign y={t,u,v,x}; assign e={16'd0-{8'd0,a},8'hff,a^8'hff,8'd0,8'd0-a,15'h7fff,!s[0]}; endmodule
module c40arrpat(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [7:0] m [0:3]; logic [7:0] n [3:0]; assign m='{a,b,8'd3,8'd4}; assign n='{a,b,8'd3,8'd4}; assign y={m[0],m[3],n[0],n[3],m[s[1:0]]}; assign e={a,8'd4,8'd4,a, s[1:0]==0?a:s[1:0]==1?b:s[1:0]==2?8'd3:8'd4}; endmodule
module c41arrcopy(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [7:0] m [0:3]; logic [7:0] n [3:0]; assign m='{a,b,8'd3,8'd4}; assign n=m; assign y={n[0],n[1],n[2],n[3]}; assign e={8'd4,8'd3,b,a}; endmodule
module c42let(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 let mx(p,q) = p>q?p:q; assign y=mx(a,b); assign e=a>b?a:b; endmodule
module c43setmember(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 assign y = {a inside {8'd3,[8'd10:8'd20],8'b1???0001}, a ==? 8'b1x0x_xxx1, b !=? 8'h3?}; assign e={a==3||(a>=10&&a<=20)||(a[7]&&a[3:0]==1&&!a[4]&&1) || (a[7]&&a[3:0]==1), a[7]&&!a[5]&&a[0], b[7:4]!=3}; endmodule
module c44bitsfuncs(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 assign y={8'($countones(a)), $onehot(b), $onehot0(b), 6'($clog2(9)), 6'($clog2(0+1)), 8'($bits({a,s}))}; wire [3:0] c=4'd0+a[0]+a[1]+a[2]+a[3]+a[4]+a[5]+a[6]+a[7]; assign e={4'd0,c,(b!=0)&&((b&(b-8'd1))==0),(b&(b-8'd1))==0,6'd4,6'd0,8'd12}; endmodule
