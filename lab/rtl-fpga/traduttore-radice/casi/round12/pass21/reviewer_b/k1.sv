module t_two(input clk, input [7:0] a, input s, output reg [7:0] y, z); function [7:0] f(input [7:0] x, input m); reg [7:0] t; begin if (m) t=x; f=t; end endfunction always @(posedge clk) begin y<=f(a,s); z<=f(a+1,!s); end endmodule
module t_two2(input clk, input [7:0] a, input s, output [7:0] y, output [7:0] z); function [7:0] f(input [7:0] x, input m); reg [7:0] t; begin if (m) t=x; f=t; end endfunction assign y=f(a,s); endmodule
module t_tkst(input clk, input rst, input [7:0] a, output reg [7:0] y); task acc(input [7:0] x, input c); reg [7:0] s; begin if (c) s=0; else s=s+x; y<=s; end endtask always @(posedge clk) acc(a,rst); endmodule
module t_inout(input clk, input [7:0] a, output reg [7:0] y, z); task sw(inout [7:0] p, inout [7:0] q); reg [7:0] t; begin t=p; p=q; q=t; end endtask reg [7:0] m,n; always @(posedge clk) begin m=a; n=y; sw(m,n); y<=m; z<=n; end endmodule
module t_alias(input clk, input [7:0] a, output reg [7:0] y); reg [7:0] m; task inc(input [7:0] p, output [7:0] q); begin q=p+1; m=p; q=q+m; end endtask always @(posedge clk) begin inc(a,m); y<=m; end endmodule
module t_order(input clk, input [7:0] a, output reg [7:0] y,z); always @(posedge clk) begin y<=a; z<=y; if(a[0]) y<=z; y[3:0]<=a[7:4]; if(a[1]) y[a[2:0]]<=1; end endmodule
module t_repeat(input clk, input [2:0] n, input [7:0] a, output reg [7:0] y, output reg [7:0] z); integer i; always @* begin y=a; repeat(3) y={y[6:0],y[7]}; i=0; z=0; while(i<8 && !a[i]) begin z=z+1; i=i+1; end end endmodule
module t_tri(input clk, input [7:0] a, output [7:0] y); tri0 [3:0] p; tri1 [3:0] q; assign y={p,q}; endmodule
module t_sup(input clk, input a, output [1:0] y, output z); supply0 g; supply1 v; assign y={g,v}&{2{a}}; wire w; buf(w,a); not #0 (z,w); endmodule
module t_param2(input clk, input [7:0] a, output [31:0] y); localparam integer A=-7/2, B=-7%3, C=7>>>1, D=-8>>>1, E=-8>>1, F=2**10, G=-2**2, H='hFFFFFFFF; assign y=A+B*3+C*5+D*7+E*11+F+G+(H<0)+a; endmodule
module t_param3(input clk, output [31:0] y,z,w); localparam A=32'd5-32'd7, B=5-7, C=(3-5)*2'd2; localparam [63:0] D=1<<33; localparam [63:0] E=64'd1<<33; localparam F=40'd1<<33; assign y=(A>0)+(B>0)*2+(C>0)*4+(D==0)*8+(E==0)*16+$bits(F)*32; assign z=$clog2(F); assign w=$signed(8'hf0)/3; endmodule
module t_cat(input clk, input [3:0] a, input [2:0] b, output [15:0] y); assign y={a,b,{3{a[1:0]}},b[2]}; endmodule
module t_genc(input clk, input [7:0] a, output [7:0] y); genvar i; generate for(i=7;i>=0;i=i-1) begin: g case(i%3) 0: assign y[i]=a[7-i]; 1: if(i>3) assign y[i]=~a[i]; else assign y[i]=a[i]^a[i+1]; default: assign y[i]=^a[i:0]; endcase end endgenerate endmodule
module t_hier(input clk, input [7:0] a, output [7:0] y); genvar i; generate for(i=0;i<8;i=i+1) begin: g reg r; if(i==0) always @(posedge clk) r<=a[0]; else always @(posedge clk) r<=g[i-1].r^a[i]; assign y[i]=g[i].r; end endgenerate endmodule
module t_macro(input clk, input [7:0] a, output [7:0] y);
`define MX(a,b) ((a)>(b)?(a):(b))
`define CC(x,y) x``y
 wire [7:0] `CC(p,q) = `MX(a[7:4],a[3:0]); assign y=pq; endmodule
module t_logi(input clk, input [3:0] a,b, output [7:0] y); assign y={a&&b,a||b,a&b?1'b1:1'b0,!(a|b),a==b||a>b,a!=b&&!a,(a?b:a)==0,|a&&~|b}; endmodule
