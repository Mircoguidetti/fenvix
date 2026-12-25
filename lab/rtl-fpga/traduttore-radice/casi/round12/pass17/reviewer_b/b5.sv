module c80implstatic(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [7:0] r=0,m=0; always @(posedge clk) begin int n = 0; n = n + 1; r <= n; m<=m+1; end assign y=r; assign e=m; endmodule
module c81combinit(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [7:0] r; always_comb begin automatic logic [7:0] t = a + 1; r = t; end assign y=r; assign e=8'(a+8'd1); endmodule
module c82nbcomb(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [7:0] r,q; always @* r <= a+b; always_comb q = r ^ 8'h55; assign y=q; assign e=8'(a+b)^8'h55; endmodule
module c83funcglobal(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [7:0] cnt=0, r=0, m=0; function void bump(input [7:0] k); cnt = cnt + k; endfunction always @(posedge clk) begin bump(a); if (s[0]) bump(b); r <= cnt; end
 always @(posedge clk) m <= m + a + (s[0]?b:8'd0); assign y=r; assign e=m; endmodule
module c84memcomb(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [7:0] m[16]; initial for (int i=0;i<16;i++) m[i]=0; always @(posedge clk) if (b[0]) m[s]<=a; logic [7:0] q; always @* q=m[s];
 logic [127:0] f=0; always @(posedge clk) if (b[0]) f[s*8 +: 8] <= a; assign y=q; assign e=f[s*8 +: 8]; endmodule
module c85bytewe(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [31:0] m[4]; initial foreach (m[i]) m[i]='0; logic [31:0] q=0; always_ff @(posedge clk) begin for (int k=0;k<4;k++) if (s[k]) m[a[1:0]][8*k +: 8] <= w[8*k +: 8]; q <= m[b[1:0]]; end
 logic [127:0] f=0; logic [31:0] p=0; wire [31:0] mk={{8{s[3]}},{8{s[2]}},{8{s[1]}},{8{s[0]}}}; always @(posedge clk) begin f <= (f & ~({96'd0,mk}<<(32*a[1:0]))) | ({96'd0,mk&w}<<(32*a[1:0])); p <= f>>(32*b[1:0]); end assign y=q; assign e=p; endmodule
module c86nbavaridx(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [7:0] v=0; logic [2:0] i=0; always @(posedge clk) begin i = a[2:0]; v[i] <= b[0]; i = i+1; v[i] <= b[1]; end
 logic [7:0] f=0; wire [2:0] j=a[2:0]+3'd1; always @(posedge clk) f <= (f & ~(8'd1<<a[2:0]) & ~(8'd1<<j)) | ({7'd0,b[0]}<<a[2:0]) | ({7'd0,b[1]}<<j); assign y=v; assign e=f; endmodule
module c87rstn(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [1:0] sy=0; wire rn=s!=0; always_ff @(posedge clk or negedge rn) if (!rn) sy<=0; else sy<={sy[0],1'b1}; logic [7:0] q=0; always_ff @(posedge clk or negedge sy[1]) if (!sy[1]) q<=8'h5; else q<=q+a; assign y=q;
 assign e=y; endmodule
module c88ifdefault(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [7:0] q; always_comb begin q='x; if (s[0]) q=a; else q=b; end assign y=q; assign e=s[0]?a:b; endmodule
module c89edgeexpr(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [7:0] q=0,p=0; always @(posedge (clk & s[0])) q<=q+1; wire g=clk&s[0]; always @(posedge g) p<=p+1; assign y=q; assign e=p; endmodule
module c90structarr(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 typedef struct packed {logic v; logic [6:0] d;} en; en [3:0] t='0; always_ff @(posedge clk) begin t[s[1:0]].v <= a[0]; t[s[3:2]].d <= b[6:0]; t[0] <= a; end
 logic [31:0] f=0; always @(posedge clk) begin f[8*s[1:0]+7] <= a[0]; f[8*s[3:2] +: 7]<=b[6:0]; f[7:0]<=a; end assign y=t; assign e=f; endmodule
module c91shiftreg(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [7:0] p[4]='{default:0}; always_ff @(posedge clk) begin p[0]<=a; p[1:3]<=p[0:2]; end logic [31:0] f=0; always @(posedge clk) f<={f[23:0],a}; assign y={p[3],p[2],p[1],p[0]}; assign e=f; endmodule
module c92genalways(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [7:0] q[4]; for (genvar i=0;i<4;i++) begin : g logic [7:0] r=0; always_ff @(posedge clk) if (s[i]) r<=a+i; assign q[i]=r; end logic [7:0] p0=0,p3=0; always @(posedge clk) begin if(s[0]) p0<=a; if (s[3]) p3<=a+8'd3; end assign y={q[0],g[3].r}; assign e={p0,p3}; endmodule
module c93lfsr(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 function automatic [15:0] crc(input [15:0] c, input [7:0] d); for (int i=7;i>=0;i--) c = {c[14:0],1'b0} ^ ((c[15]^d[i]) ? 16'h1021 : 16'h0); return c; endfunction
 logic [15:0] c=16'hffff, k=16'hffff; always_ff @(posedge clk) c<=crc(c,a); always @(posedge clk) begin: z reg [15:0] t; integer i; t=k^{a,8'd0}; for(i=0;i<8;i=i+1) t = t[15]?{t[14:0],1'b0}^16'h1021:{t[14:0],1'b0}; k<=t; end assign y=c; assign e=k; endmodule
module c94repl(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [7:0] q=0,p=0; always_ff @(posedge clk) begin q<=a; if (b[0]) q[3:0]<=4'hf; if (b[1]) q[s[2:0]]<=1'b0; end always @(posedge clk) begin: zz reg [7:0] t; t=a; if (b[0]) t=t|8'h0f; if (b[1]) t=t&~(8'd1<<s[2:0]); p<=t; end assign y=q; assign e=p; endmodule
