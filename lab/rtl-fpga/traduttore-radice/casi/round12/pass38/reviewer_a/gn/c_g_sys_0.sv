//C clk=2@0,clk2=10@3

module cg#(parameter T=0)(input clk,input en,input te,output gclk); logic l; generate if(T==0) begin always_latch if(!clk) l=en|te; assign gclk=clk&l; end else if(T==1) begin always @(clk or en or te) if(~clk) l<=en|te; assign gclk=l&clk; end else begin always_latch if(clk) l=~(en|te); assign gclk=clk|l; end endgenerate endmodule
module sync#(parameter N=2,parameter V=0)(input clk,input rst_n,input d,output q); logic [N-1:0] s; always_ff @(posedge clk or negedge rst_n) if(!rst_n) s<={N{V[0]}}; else s<={s[N-2:0],d}; assign q=s[N-1]; endmodule
module rsync(input clk,input arst_n,output rst_n); logic [1:0] s; always_ff @(posedge clk or negedge arst_n) if(!arst_n) s<=2'b0; else s<={s[0],1'b1}; assign rst_n=s[1]; endmodule
module divc#(parameter N=2)(input clk,input rst_n,output logic o); logic [N-1:0] c; always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin c<=0; o<=0; end else if(c==N-1) begin c<=0; o<=~o; end else c<=c+1; endmodule
module divb(input clk,input rst_n,output reg o); always @(posedge clk or negedge rst_n) if(!rst_n) o=1'b0; else o=~o; endmodule
module cmux(input a,input b,input s,input rst_n,output o); reg a1,a2,b1,b2; always @(posedge a or negedge rst_n) if(!rst_n) a1<=0; else a1<=~s&~b2; always @(negedge a or negedge rst_n) if(!rst_n) a2<=0; else a2<=a1; always @(posedge b or negedge rst_n) if(!rst_n) b1<=0; else b1<=s&~a2; always @(negedge b or negedge rst_n) if(!rst_n) b2<=0; else b2<=b1; assign o=(a&a2)|(b&b2); endmodule
module afifo#(parameter W=8,A=2)(input wc,input wr_n,input w,input [W-1:0] d,output reg f,input rc,input rr_n,input r,output [W-1:0] q,output reg e); reg [W-1:0] m[0:(1<<A)-1]; reg [A:0] wb,wg,rb,rg,w1,w2,r1,r2; wire [A:0] wbn=wb+(w&~f), wgn=(wbn>>1)^wbn, rbn=rb+(r&~e), rgn=(rbn>>1)^rbn;
 always @(posedge wc) if(w&&!f) m[wb[A-1:0]]<=d; assign q=m[rb[A-1:0]]; always @(posedge wc or negedge wr_n) if(!wr_n) {wb,wg}<=0; else {wb,wg}<={wbn,wgn}; always @(posedge rc or negedge rr_n) if(!rr_n) {rb,rg}<=0; else {rb,rg}<={rbn,rgn};
 always @(posedge wc or negedge wr_n) if(!wr_n) {r2,r1}<=0; else {r2,r1}<={r1,rg}; always @(posedge rc or negedge rr_n) if(!rr_n) {w2,w1}<=0; else {w2,w1}<={w1,wg};
 always @(posedge wc or negedge wr_n) if(!wr_n) f<=0; else f<=(wgn=={~r2[A:A-1],r2[A-2:0]}); always @(posedge rc or negedge rr_n) if(!rr_n) e<=1; else e<=(rgn==w2); endmodule
module bram#(parameter W=16,A=3,M=0)(input ca,input cb,input [W/8-1:0] we,input en,input [A-1:0] aa,ab,input [W-1:0] d,output reg [W-1:0] qa,qb); reg [W-1:0] m[0:(1<<A)-1]; integer i; always @(posedge ca) if(en) begin for(i=0;i<W/8;i=i+1) if(we[i]) m[aa][8*i+:8]<=d[8*i+:8]; if(M==0) qa<=m[aa]; else if(~|we) qa<=m[aa]; end always @(posedge cb) qb<=m[ab]; endmodule
module rfl#(parameter W=8,A=2)(input clk,input we,input [A-1:0] wa,ra,input [W-1:0] d,output [W-1:0] q); reg [W-1:0] m[0:(1<<A)-1]; reg [W-1:0] dl; reg [(1<<A)-1:0] en; always_latch if(clk) dl=d; genvar i; generate for(i=0;i<(1<<A);i=i+1) begin:g always_latch if(clk) en[i]=we&&wa==i; always_latch if(en[i]&~clk) m[i]=dl; end endgenerate assign q=m[ra]; endmodule
module hs#(parameter W=8)(input ca,input cb,input ra_n,input rb_n,input go,input [W-1:0] d,output reg [W-1:0] q,output bsy,output v); reg t; reg [W-1:0] h; wire s,k; reg s1; sync sb(cb,rb_n,t,s); sync sa(ca,ra_n,s,k); assign bsy=t^k; assign v=s^s1; always @(posedge ca or negedge ra_n) if(!ra_n) begin t<=0; h<=0; end else if(go&~bsy) begin t<=~t; h<=d; end always @(posedge cb or negedge rb_n) if(!rb_n) begin s1<=0; q<=0; end else begin s1<=s; if(v) q<=h; end endmodule
module lfsr#(parameter W=8)(input clk,input rst,input en,output reg [W-1:0] q); always @(posedge clk or posedge rst) if(rst) q<=1; else if(en) q<={q[W-2:0],q[W-1]^q[W/2]}; endmodule
module cnt#(parameter W=8)(input clk,input rst,input ld,input up,input [W-1:0] d,output reg [W-1:0] q,output tc); assign tc=up?&q:~|q; always @(posedge clk) if(rst) q<=0; else if(ld) q<=d; else if(up) q<=q+1'b1; else q<=q-1'b1; endmodule
module fsm(input clk,input rst_n,input a,b,c,output reg [1:0] o,output reg p); localparam S0=0,S1=1,S2=2,S3=3; reg [1:0] s,n; always @(posedge clk or negedge rst_n) if(!rst_n) s<=S0; else s<=n; always @(*) begin n=s; p=0; case(s) S0: if(a) n=S1; S1: begin p=b; if(b) n=S2; else if(c) n=S0; end S2: n=c?S3:S2; S3: begin n=S0; p=1; end endcase end always @(posedge clk) o<=n^s; endmodule
module det(input clk,input d,output r,output f); reg q=1'b0; always @(posedge clk) q<=d; assign r=d&~q; assign f=~d&q; endmodule
module ddr#(parameter W=4)(input clk,input [W-1:0] a,b,output [W-1:0] q); reg [W-1:0] x,y; always @(posedge clk) x<=a; always @(negedge clk) y<=b; assign q=clk?x:y; endmodule
module wdt(input clk,input kick,input rst_n,output reg bark); reg [3:0] c; wire clr=kick|~rst_n; always @(posedge clk or posedge clr) if(clr) c<=0; else if(!bark) c<=c+1; always @(posedge clk or negedge rst_n) if(!rst_n) bark<=0; else bark<=(c==4'd9); endmodule
module sreg#(parameter W=8)(input clk,input ld,input si,input [W-1:0] d,output so,output [W-1:0] pq); reg [W-1:0] s; integer k; always @(posedge clk) begin if(ld) s=d; else begin for(k=W-1;k>0;k=k-1) s[k]=s[k-1]; s[0]=si; end end assign so=s[W-1]; assign pq=s; endmodule
module mst(input clk,input en,input d,output q); reg m,s; always @(clk or d) if(!clk) m=d; always @(clk or m) if(clk) s=m; assign q=s; endmodule
module c_g_sys_0(input clk, input clk2, input rst_n, input rst, input x0,x1,x2, input [7:0] d0, input [15:0] d1, input [3:0] d2, output o_n2, output o_n7, output [7:0] o_n3, output [3:0] o_n5, output [7:0] o_n8);
 wire n1;
 wire n2;
 wire [7:0] n3;
 wire n4;
 wire [3:0] n5;
 wire n6;
 wire n7;
 wire [7:0] n8;
 cg #(.T(0)) u0(clk2,d0[6],0,n1);
 sreg u1(clk2,x2,x1,8'(d1&d1),n2,n3);
 cg #(.T(2)) u2(clk,n2,0,n4);
 ddr u3(clk2,4'(d1&d2),4'(n3-d0),n5);
 divb u4(n1,rst_n,n6);
 sreg u5(clk2,~x0,x0,8'(d1),n7,n8);
 assign o_n2=n2;
 assign o_n7=n7;
 assign o_n3=n3;
 assign o_n5=n5;
 assign o_n8=n8;
endmodule
