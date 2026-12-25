module c120latchreset(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [7:0] q=0; always_latch if (s[0]) q<=0; else if (s[1]) q<=a; assign y=q; assign e=y; endmodule
module c121lkupcase(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 function [6:0] seg(input [3:0] x); case (x) 0:seg=7'h3f;1:seg=7'h06;2:seg=7'h5b;3:seg=7'h4f;4:seg=7'h66;5:seg=7'h6d;6:seg=7'h7d;7:seg=7'h07;8:seg=7'h7f;9:seg=7'h6f;default:seg=7'h00;endcase endfunction
 localparam [0:9][6:0] T={7'h3f,7'h06,7'h5b,7'h4f,7'h66,7'h6d,7'h7d,7'h07,7'h7f,7'h6f}; assign y=seg(s); assign e=s<10?T[s]:0; endmodule
module c122prio(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [2:0] g; always_comb begin g='0; case (1'b1) a[7]: g=7; a[6]: g=6; a[5]:g=5; a[4]:g=4; a[3]:g=3; a[2]:g=2; a[1]:g=1; default:; endcase end assign y=g; assign e=$clog2(a+1'b1+0)==0?0: a[7]?7:a[6]?6:a[5]?5:a[4]?4:a[3]?3:a[2]?2:a[1]?1:0; endmodule
module c123rr(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [3:0] g; logic [1:0] p=0; always_comb begin g=0; for (int i=0;i<4;i++) begin automatic logic [1:0] j=p+2'(i); if (s[j] && g==0) g[j]=1; end end always_ff @(posedge clk) if (|g) p<=$clog2(g)+1;
 logic [1:0] k=0; logic [3:0] h; wire [7:0] dd={s,s}; wire [3:0] rot=dd>>k; wire [3:0] l=rot&(~rot+4'd1); wire [7:0] back={4'd0,l}<<k; assign h=back[3:0]|back[7:4]; always @(posedge clk) if (s!=0) k<= h[0]?1:h[1]?2:h[2]?3:0; assign y=g; assign e=h; endmodule
module c124sat(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 function automatic logic signed [7:0] sat(input logic signed [9:0] x); if (x>127) return 127; if (x<-128) return -128; return x[7:0]; endfunction
 assign y={56'd0,sat($signed(a)+$signed(b))}; wire [8:0] t={a[7],a}+{b[7],b}; assign e=t[8]!=t[7]?(t[8]?8'h80:8'h7f):t[7:0]; endmodule
module c125bcd(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [19:0] z; always_comb begin z={12'd0,a}; for (int i=0;i<8;i++) begin if (z[11:8]>4) z[11:8]+=3; if (z[15:12]>4) z[15:12]+=3; if (z[19:16]>4) z[19:16]+=3; z<<=1; end end assign y=z[19:8]; assign e={4'(a/100),4'(a/10%10),4'(a%10)}; endmodule
module c126gray(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [7:0] g,h; assign g=a^(a>>1); generate for (genvar i=0;i<8;i++) assign h[i]=^(g>>i); endgenerate assign y=h; assign e=a; endmodule
module c127paritystream(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [31:0] sw; assign sw={<<8{w}}; logic [31:0] r; assign r={<<{w}}; logic [15:0] t; assign t={>>{a,b}}; wire [31:0] n={<<4{w}}; assign y={sw^r,n[15:0],t}; reg [31:0] k; integer i; always @* for(i=0;i<32;i=i+1) k[i]=w[31-i]; assign e={{w[7:0],w[15:8],w[23:16],w[31:24]}^k, w[19:16],w[23:20],w[27:24],w[31:28],a,b}; endmodule
module c128condlhs(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [3:0][7:0] q='0; always_ff @(posedge clk) begin {q[s[1:0]],q[3-s[1:0]]} <= {a,b}; end logic [31:0] f=0; always @(posedge clk) begin f[8*s[1:0] +: 8]<=a; f[8*(3-s[1:0]) +: 8]<=b; end assign y=q; assign e=f; endmodule
module c129dualclk(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [7:0] m[4]='{0,0,0,0}; logic [7:0] q=0,p=0; always @(posedge clk) m[s[1:0]]<=a; always @(negedge clk) q<=m[s[1:0]]; logic [31:0] f=0; always @(posedge clk) f[8*s[1:0] +: 8]<=a; always @(negedge clk) p<=f[8*s[1:0] +: 8]; assign y=q; assign e=p; endmodule
module c130ifgen(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 d130 #(.A(1),.D(3)) u(clk,a,y[7:0]); d130 #(.A(0),.D(0)) v(clk,a,y[15:8]); assign y[63:16]=0; logic [7:0] p0=0,p1=0,p2=0; always @(posedge clk) begin p0<=a; p1<=p0; p2<=p1; end assign e={a,p2}; endmodule
module d130 #(parameter bit A=0, int D=1)(input clk, input [7:0] x, output [7:0] y); generate case (D) 0: assign y=x; default: begin logic [7:0] p [D]; initial p='{default:0}; always_ff @(posedge clk) begin p[0]<=x; for (int i=1;i<D;i++) p[i]<=p[i-1]; end assign y=p[D-1]; end endcase endgenerate endmodule
module c131shvar(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire signed [31:0] sw=w; wire [31:0] t=sw>>>a[5:0]; wire [31:0] u=w<<a[5:0]; assign y={t,u}; reg [31:0] p,q; integer i; always @* begin p=w;q=w; for(i=0;i<64;i=i+1) if (i<a[5:0]) begin p={p[31],p[31:1]}; q={q[30:0],1'b0}; end end assign e={p,q}; endmodule
