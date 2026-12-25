primitive dudp(o,a,b,c); output o; input a,b,c; table 0 0 ? : 0; 1 1 ? : 1; 0 ? 0 : 0; 1 ? 1 : 1; ? 0 0 : 0; ? 1 1 : 1; endtable endprimitive
module e_w16(input [15:0] x, output [15:0] y); assign y=x; endmodule
module c100pinstream(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 e_w16 u(8'({<<{a}}), y[15:0]); assign y[63:16]=0; assign e={56'd0,a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}; endmodule
module c101lhsstream(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [7:0] p,q; logic [15:0] r; always_comb begin {<<8{r}}={a,b}; {>>{p,q}}={b,a}; end assign y={r,p,q}; assign e={b,a,b,a}; endmodule
module c102parconv(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 localparam byte P=200; localparam int Q=8'hff; localparam signed [7:0] R=8'hF0; localparam [7:0] S=300; localparam N=-1; localparam logic signed [3:0] M=4'hf; wire [15:0] o=P; wire [7:0] r=R>>>2; wire [39:0] n=N;
 assign y={o,Q[8:0],r,S,n[39:32],M+16'sd0>0}; assign e={16'hffc8,9'h0ff,8'hfc,8'd44,8'hff,1'b0}; endmodule
module c103str(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire [23:0] q="AB"; wire [15:0] r="xAB"; wire [7:0] t="\n"; wire [7:0] u="\x41"; assign y={q,r,t,u}; assign e={8'd0,"A","B","A","B",8'h0a,8'h41}; endmodule
module c104real(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 localparam int A=1000*0.0035; localparam int B=$ceil(10.0/3); localparam int C=$rtoi(10.0/3+0.9); localparam int D=int'(4.5)+int'(-4.5); localparam real F=100.0; localparam int G=F/8; localparam [7:0] H=2.0**6.5; localparam int I=50e6/115200;
 assign y={A[7:0],B[7:0],C[7:0],D[7:0],G[7:0],H,I[15:0]}; assign e={8'd4,8'd4,8'd4,8'd0,8'd13,8'd91,16'd434}; endmodule
module c105gates(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire [7:0] n,x; wire k,m,p; nand g1[7:0](n,a,b); xnor g2(k,a[0],a[1],a[2]); nor (m,a[0],b[0],s[0]); dudp u1(p,a[0],b[0],s[0]); not (x[0],x[1],a[0]); buf b1[5:0](x[7:2],s[1]); assign y={n,k,m,p,x};
 assign e={~(a&b),~(a[0]^a[1]^a[2]),~(a[0]|b[0]|s[0]),(a[0]&b[0])|(a[0]&s[0])|(b[0]&s[0]),{6{s[1]}},{2{~a[0]}}}; endmodule
module c106dims(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [0:3][7:0] p; logic [1:0][3:0] m [2:0][0:1]; assign p=w; always_comb foreach (m[i,j]) m[i][j]=a+8'(i*2+j); assign y={p[0],p[1:2],m[2][1],m[s[0]][s[1]][1],m[1][0][0][3:2], 8'($size(m)+$size(m,2)+$size(m,3)+$high(p)+$left(m)+$dimensions(m))};
 wire [7:0] h=a+{6'd0,s[0],s[1]}; wire [7:0] g=a+8'd2; wire [7:0] f=a+8'd5; assign e={w[31:24],w[23:8],f,h[7:4],g[3:2],8'(3+2+2+3+2+4)}; endmodule
module c107ziprep(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 d107 #(8) u(a,y[31:0]); d107 #(12) v({s,a},y[63:32]); assign e={16'd0,4'h0,s,a, 24'd0,a}; endmodule
module d107 #(parameter W=8)(input [W-1:0] x, output [31:0] y); wire [31:0] t={{32-W{1'b0}},x}; wire [W-1:0] q={{W-8{1'b0}},x[7:0]}|(x>>8<<8); assign y=t&{{32-W{1'b0}},q}; endmodule
module c108recur(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire [5:0] o; d108 #(32) u(w,o); assign y=o; integer i; reg [5:0] c; always @* begin c=0; for (i=0;i<32;i=i+1) c=c+w[i]; end assign e=c; endmodule
module d108 #(parameter N=8)(input [N-1:0] x, output [5:0] o); generate if (N==1) assign o=x; else begin wire [5:0] p,q; d108 #(N/2) l(x[N/2-1:0],p); d108 #(N-N/2) h(x[N-1:N/2],q); assign o=p+q; end endgenerate endmodule
module c109tri1(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 d109 u(.x(a),.y(y)); assign e={62'd0,1'b1,1'b0}|{56'd0,a}<<2; endmodule
module d109(input [7:0] x, input tri1 en, input tri0 dis, output [63:0] y); assign y={x,en,dis}; endmodule
module c110enum(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 typedef enum int {N=-1,Z,PP} t; typedef enum logic signed [2:0] {X=-2,Y,W0} u; t v; u g; assign v=t'(int'(s[1:0])-1); assign g=u'(s[2:0]); wire [15:0] o=g; assign y={v==N,v<Z,v==PP,o,g==Y,g<W0}; assign e={s[1:0]==0,s[1:0]==0,s[1:0]==2,{13{s[2]}},s[2:0],s[2:0]==7,s[2]}; endmodule
module c111arrfn(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 typedef struct packed {logic [7:0] mx; logic [2:0] ix;} r_t; function automatic r_t am(input logic [3:0][7:0] v); am='0; for (int i=0;i<4;i++) if (v[i]>=am.mx) begin am.mx=v[i]; am.ix=i; end endfunction
 r_t r; assign r=am(w); assign y={r.mx,r.ix}; reg [10:0] k; always @* begin k={w[7:0],3'd0}; if (w[15:8]>=k[10:3]) k={w[15:8],3'd1}; if (w[23:16]>=k[10:3]) k={w[23:16],3'd2}; if (w[31:24]>=k[10:3]) k={w[31:24],3'd3}; end assign e=k; endmodule
module c112assignop(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic signed [7:0] p; logic [7:0] q; logic signed [15:0] z; always_comb begin p=a; p>>>=2; q=a; q-=b; q*=3; z=0; z+=$signed(a); z-=$signed(b); z<<=1; z/=2; q%=7; end assign y={p,q,z}; wire [7:0] d=(a-b)*8'd3; wire [15:0] g={{8{a[7]}},a}-{{8{b[7]}},b}; assign e={{2{a[7]}},a[7:2],d%8'd7,g}; endmodule
module c113dowhile(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [7:0] q; int i; always_comb begin i=0; q=0; do begin q=q+a; i++; end while (i<3); repeat (2) q=q^b; while (i>0) begin q=q+1; i--; end end assign y=q; assign e=8'(a*3+3); endmodule
module c114dynslice(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 localparam W=5; logic [3*W-1:0] f; assign f=w; logic [3*W-1:0] g; always_comb begin g='0; g[W*(s[1:0]%3) +: W]=~f[W*(s[3:2]%3) +: W]; end assign y=g; wire [4:0] t= s[3:2]%3==0?w[4:0]:s[3:2]==1?w[9:5]:w[14:10]; assign e={49'd0,(15'(5'(~t))<<(5*(s[1:0]%3)))}; endmodule
module c115neglit(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire [7:0] q=-8'd3+a; wire signed [15:0] z=-4'd3; wire signed [15:0] zz=-4'sd3; wire [15:0] y2=8'hfe+8'h5; wire k=(8'hfe+8'h5)==3; wire kk=(8'hfe+8'h5)==8'd3; assign y={q,z,zz,y2,k,kk}; assign e={8'(a-8'd3),16'hfffd,16'hfffd,16'h103,1'b0,1'b1}; endmodule
