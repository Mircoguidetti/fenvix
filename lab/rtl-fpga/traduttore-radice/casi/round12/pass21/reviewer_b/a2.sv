module sub_a #(parameter N=4)(input [3:0] a [0:N-1], output [3:0] y [N-1:0]); assign y = a; endmodule
module t_arrdir(input clk, input [15:0] a, output [15:0] y, e); logic [3:0] p [3:0], q [0:3]; always_comb for (int i=0;i<4;i++) p[i]=a[4*i+:4]; sub_a u(p, q); assign y={q[3],q[2],q[1],q[0]}; assign e={a[3:0],a[7:4],a[11:8],a[15:12]} ; 
endmodule
module sub_b(input [1:0] a, input c, output [2:0] y); assign y={a,c}; endmodule
module t_arrinst(input clk, input [7:0] a, input c, output [11:0] y, z); sub_b u[3:0](a, c, y); sub_b v[0:3](.a(a),.c(c),.y(z)); endmodule
module t_real(input clk, input [7:0] a, output [15:0] y, z, w, v, x, k); localparam real F = 2.5; localparam int D = 1000/3.0; localparam int R = F; localparam N = 7/2.0; localparam int M = $rtoi(3.9); localparam int NEG = -2.5; assign y=D+a; assign z=R+a; assign w=N*2+0; assign v=M; assign x=NEG; assign k = int'(3.5) + $ceil(2.1) + int'(4.5); endmodule
module sub_s #(parameter MODE="FAST", parameter W=8)(input [7:0] a, output [7:0] y, output [39:0] z); generate if (MODE=="FAST") assign y=a; else if (MODE=="SLOW") assign y=~a; else assign y=a+1; endgenerate assign z=MODE; endmodule
module t_str(input clk, input [7:0] a, output [7:0] y1,y2,y3, output [39:0] z1,z2,z3); sub_s u1(a,y1,z1); sub_s #(.MODE("SLOW")) u2(a,y2,z2); sub_s #("AUTOX") u3(a,y3,z3); endmodule
module t_strcase(input clk, input [7:0] a, output reg [7:0] y); parameter [8*4:1] T = "AB"; always @* case (T) "AB": y=a; "CD": y=~a; default: y=0; endcase endmodule
module t_pos2(input clk, input [1:0] v, input [3:0] d, output reg [3:0] q); always @(posedge v) q <= d; endmodule
module t_initw(input clk, input [3:0] a, output [3:0] y); logic [3:0] x = a; assign y = x; endmodule
module t_enumr(input clk, input [2:0] a, output [7:0] y, output [31:0] z); typedef enum logic [2:0] {A[3], B=5, C} e_t; e_t e; assign e = e_t'(a); assign y = {e==A0, e==A1, e==A2, e==B, e==C}; assign z = A2+C; endmodule
module t_pat(input clk, input signed [3:0] s, input [3:0] u, output [31:0] y, z, w, v); typedef struct packed {logic signed [7:0] a; logic [7:0] b; logic [3:0] c; int unsigned d; logic e;} p_t; p_t p,q; assign p='{a:s, b:s, c:u, default:'1}; assign y=p[36+:17]; assign q='{int unsigned:7, default:0, c:u}; assign z=q; assign w = p.d; assign v = {p.e, p.c}; endmodule
module t_disable(input clk, input [7:0] a, output reg [3:0] y); always_comb begin y=0; begin: blk for (int i=0;i<8;i++) begin if (a[i]) disable blk; y=y+1; end end end endmodule
module t_disable2(input clk, input [7:0] a, output reg [3:0] y); integer i; always @* begin y=0; for (i=0;i<8;i=i+1) begin: body if (a[i]) disable body; y=y+1; end end endmodule
module t_sdiv(input clk, input signed [7:0] a, b, output signed [15:0] y, z, w, v); assign y = a / 3; assign z = a % -5; assign w = -a / 4'sd2; assign v = a / 2'd2; endmodule
module t_ctx(input clk, input [7:0] a, b, output [15:0] y, z, w, v, x); assign y=~a; assign z=-a; assign w=(a+b)>>1; assign v={a+b}>>1; assign x=(a-b)/2; endmodule
module t_ctx2(input clk, input [7:0] a, b, output [7:0] y); assign y={(a+b)>8'hff, (a+b)>9'hff, (a+b)>>1==8'h80, a-b<0, a-1<b, ~a==0, ~a==8'h0, (a<<1)==b}; endmodule
module sub_t #(parameter type T=logic [3:0])(input T a, output [15:0] y, z); T x; assign x=T'(a+1); assign y=x; assign z=$bits(T); endmodule
module t_ptype(input clk, input [7:0] a, output [15:0] y1,z1,y2,z2,y3,z3); sub_t u1(a[3:0],y1,z1); sub_t #(.T(logic signed [5:0])) u2(a[5:0],y2,z2); sub_t #(.T(byte)) u3(a,y3,z3); endmodule
module t_unparr(input clk, input [15:0] a, input [1:0] i, output y, output [7:0] z); logic [3:0] p[4], q[4]; always_comb begin p='{a[3:0],a[7:4],a[11:8],a[15:12]}; q=p; q[i]=q[i]+1; end assign y=p==q; assign z={q[0],q[3]}; endmodule
module t_foreach(input clk, input [23:0] a, output reg [7:0] y, z); logic [1:0][2:0][3:0] m; assign m=a; always_comb begin y=0; z=0; foreach (m[i,j]) y=(y<<1)^m[i][j]; foreach (m[i]) z=(z<<1)^m[i][1]; end endmodule
module t_wide(input clk, input [99:0] a, b, input signed [99:0] s, input [6:0] n, output [99:0] y, z, w, v, x); assign y=a*b; assign z=b==0?0:a/b; assign w=s>>>n; assign v=a-b; assign x=s/ -3; endmodule
module t_pshift(input clk, input [7:0] a, input [31:0] n, input [39:0] m, output [7:0] y, z, w); assign y=a<<n; assign z=$signed(a)>>>n; assign w=a>>m; endmodule
module t_attr(input clk, input [7:0] a, output [31:0] y, z); logic [2:9][7:0] m; logic [3:0] u [1:5]; assign y={8'($left(m)),8'($right(m)),8'($size(m)),8'($increment(m))}; assign z={8'($high(u)),8'($low(u,2)),8'($dimensions(u)),8'($bits(u))}; endmodule
module t_fndef(input clk, input [7:0] a, output [7:0] y, z); function automatic [7:0] f(input [7:0] x, input [7:0] k=3, input s=1); return s ? x+k : x-k; endfunction assign y=f(a)+f(.x(a),.s(0)); assign z=f(a,,0); endmodule
module t_rot(input clk, input [7:0] a, input [2:0] n, output [7:0] y, z); wire [15:0] t={a,a}<<n; assign y=t[15:8]; assign z=(a>>n)|(a<<(8-n)); endmodule
module t_seln(input clk, input [15:0] a, input [1:0] i, output [3:0] y, z, output w); assign y=a[i*4+:4]; assign z=a[15-i*4-:4]; assign w=a[i*8+7]; endmodule
