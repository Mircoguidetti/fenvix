module c140casex(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 always_comb case (s[1:0]) 2'b0x: y=1; 2'b10: y=2; default: y=3; endcase assign e=s[1:0]==2?2:3; endmodule
module c141casezx(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 always_comb casez (s[1:0]) 2'bx1: y=1; 2'b1?: y=2; default: y=3; endcase assign e=s[1]?2:3; endmodule
module c142eqx(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 assign y={a===8'bx, a!==8'hxx, $isunknown(a), (^a)===1'bx, a===8'b0000000x}; assign e={1'b0,1'b1,1'b0,1'b0,1'b0}; endmodule
module c143casex2(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 always @* casex (s) 4'b1xx0: y=1; 4'bz1x1: y=2; default: y=0; endcase assign e= s[3]&!s[0]?1:s[2]&s[0]?2:0; endmodule
module c144pksigned(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 logic signed [1:0][7:0] m; typedef logic signed [7:0] s8; s8 [1:0] v; assign m={a,b}; assign v={a,b}; wire [15:0] p=m[0], q=v[0]; wire [23:0] r=m; assign y={p,q,r[23:16],m<0, v<0}; assign e={8'd0,b,{8{b[7]}},b,{8{a[7]}},a[7],1'b0}; endmodule
module c145stsigned(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 typedef struct packed signed {logic [7:0] h; logic [7:0] l;} t; t q; assign q={a,b}; wire [31:0] p=q; wire c=q<0; assign y={p,c}; assign e={{16{a[7]}},a,b,a[7]}; endmodule
module c146shadow(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 logic [7:0] t; assign t=a; function automatic [7:0] f(input [7:0] a); logic [7:0] t; begin t=a+1; begin: q logic [7:0] a; a=t+1; t=a; end f=t+a; end endfunction
 for (genvar t=0;t<2;t++) begin: g wire [7:0] a=b+t; assign y[8*t+:8]=f(a); end assign y[63:16]=t; wire [7:0] h=b*2+2, k=b*2+4; assign e={40'd0,a,k,h}; endmodule
module c147vecedge(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 logic [7:0] q=0,p=0; wire n=~clk; always @(negedge n) q<=a; always @(posedge clk) p<=a; assign y=q; assign e=p; endmodule
module c148hierassign(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 d148 u(y); defparam u.K=5; assign u.x=a; assign e=a+13'd5; endmodule
module d148(output [63:0] y); parameter K=1; wire [7:0] x; assign y=x+K; endmodule
module c149bigconst(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 localparam A=2**31; localparam [63:0] B=1<<40; localparam [39:0] C='h1_0000_0001; localparam longint D=64'd1<<35; wire [39:0] z=A; assign y={z,B[40],C[32],D[35],a>A}; assign e={8'hff,32'h80000000,1'b1,1'b1,1'b1,1'b1}; endmodule
module c150rep(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 wire signed [3:0] n=s; logic [7:0] k; int i; always_comb begin k=0; for (i=n;i<4;i++) k++; end assign y=k; assign e=s[3]?(4+16-s):s<4?4-s:0; endmodule
module c151intty(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 shortint unsigned p; byte q; byte unsigned r; integer g; time t; assign p=16'(w); assign q=a; assign r=a; assign g=q; assign t=g; assign y={q<0,r<0,g[31:24],t[63:56],p>16'h7fff,q>r,17'(q)}; assign e={a[7],1'b0,{16{a[7]}},w[15],1'b0,{9{a[7]}},a}; endmodule
module c152implnet(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 d152 u(a,nn); assign y=nn+1'b1; assign e=a[0]+64'd1; endmodule
module d152(input [7:0] x, output [7:0] z); assign z=x; endmodule
module c153chain(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 assign y={a<b<s, -a<b, !a==b, ~a==b, a&b==b, a-b-s, a<<1>>1, a+b*2>>1}; wire l=a<b; wire [63:0] na=64'd0-a; wire [7:0] d=a-b-s; wire [31:0] v=a+b*2; assign e={{3'd0,l}<s, 8'(8'd0-a)<b, (a==0)==b, 8'(~a)==b, |(a&{7'd0,1'b1}), d, 32'd0+{1'b0,a[6:0]} , 8'd0}; endmodule
module c154multidrv(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 logic [15:0] r=0; always @(posedge clk) r[7:0]<=a; always @(posedge clk) r[15:8]<=b; for (genvar i=0;i<8;i++) always @(posedge clk) y[16+i]<=a[i]; assign y[15:0]=r; assign y[63:24]=0; assign e=y; endmodule
module c155outinit(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 d155 u(clk,a[0],y[7:0]); assign y[63:8]=0; logic [7:0] q=8'h42; always @(posedge clk) if (a[0]) q<=q+1; assign e=q; endmodule
module d155(input clk, input en, output reg [7:0] q=8'h42); always @(posedge clk) if (en) q<=q+1; endmodule
module c156alias(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output logic [63:0] y, output [63:0] e);
 wire [7:0] bus; d156 u(bus,a,s[0]); d156 v(bus,b,~s[0]); assign y=bus; assign e=s[0]?a:b; endmodule
module d156(inout [7:0] io, input [7:0] d, input oe); assign io=oe?d:8'hzz; endmodule
