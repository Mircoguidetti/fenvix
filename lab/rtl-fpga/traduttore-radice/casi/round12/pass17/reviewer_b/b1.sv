module c01cast(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 assign y = 9'(a + b); wire [7:0] t = a + b; assign e = {56'd0,t}; endmodule
module c02castint(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire [31:0] v = int'(a + b); assign y = v; wire [7:0] t = a + b; assign e = {56'd0,t}; endmodule
module c03castshift(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 assign y = 16'(a << 4); wire [7:0] t = {a[3:0],4'd0}; assign e = {56'd0,t}; endmodule
module c04castnot(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 assign y = 16'(~a); wire [7:0] t = a ^ 8'hff; assign e = {56'd0,t}; endmodule
module c05casesign(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire signed [3:0] q = s; logic [1:0] r; always_comb case (q) 8'hff: r=1; 8'h0f: r=2; default: r=0; endcase assign y = r; assign e = s==4'hf ? 2 : 0; endmodule
module c06pinsign(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire signed [7:0] sa = a; d06sub u(.x(sa), .y(y[15:0])); assign y[63:16]=0; assign e = {48'd0,{8{a[7]}},a}; endmodule
module d06sub(input [15:0] x, output [15:0] y); assign y = x; endmodule
module c07nonansi(clk,a,b,s,w,y,e); input clk; input [7:0] a,b; input [3:0] s; input [31:0] w; output [63:0] y,e;
 d07sub u(a, y); assign e = {{56{a[7]}},a}; endmodule
module d07sub(x,y); input [7:0] x; wire signed [7:0] x; output [63:0] y; assign y = x; endmodule
module c08outsigned(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire signed [15:0] t; d08sub u(a,t[7:0]); assign t[15:8]=0; d08b v(a,y[15:0]); assign y[63:16]=0; assign e={48'd0,{8{a[7]}},a}; endmodule
module d08sub(input [7:0] x, output [7:0] y); assign y=x; endmodule
module d08b(input [7:0] x, output signed [7:0] y); assign y=x; endmodule
module c09inst(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire [7:0] o; d09 u[3:0](.x(a), .k(s), .y(o)); assign y=o; assign e={56'd0, a[7:6]^{2{s[3]}}, a[5:4]^{2{s[2]}}, a[3:2]^{2{s[1]}}, a[1:0]^{2{s[0]}}}; endmodule
module d09(input [1:0] x, input k, output [1:0] y); assign y = x ^ {2{k}}; endmodule
module c10instasc(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire [7:0] o; d10 u[0:3](.x(a), .k(s), .y(o)); assign y=o; assign e={56'd0, a[7:6]^{2{s[3]}}, a[5:4]^{2{s[2]}}, a[3:2]^{2{s[1]}}, a[1:0]^{2{s[0]}}}; endmodule
module d10(input [1:0] x, input k, output [1:0] y); assign y = x ^ {2{k}}; endmodule
module c11stream(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire [11:0] v={s,a}; wire [11:0] t = {<<8{v}}; assign y=t; assign e={52'd0,v[7:0],v[11:8]}; endmodule
module c12streamwide(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire [15:0] t = {<<{a}}; assign y=t; assign e={48'd0,a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7],8'd0}; endmodule
module c13pow(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire signed [3:0] q=s; wire signed [7:0] r = 8'sd2 ** q; assign y=r[7:0]; assign e = s[3] ? 0 : 8'(1<<s[2:0]); endmodule
module c14powm1(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire signed [3:0] q=s; wire signed [7:0] r = (-8'sd1) ** q; assign y={56'd0,r}; assign e = s[0] ? 64'hff : 64'h1; endmodule
module c15strcmp(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 d15 #(.M("AB")) u(y); assign e=1; endmodule
module d15 #(parameter M="ABC")(output [63:0] y); assign y = M=="AB"; endmodule
module c16realparam(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 localparam int P = 2.5; localparam integer Q = 7.0/2; localparam int R = -2.5; localparam int S = $rtoi(3.99); localparam int T=int'(0.5);
 assign y = {P[7:0],Q[7:0],R[7:0],S[7:0],T[7:0]}; assign e={8'd3,8'd4,8'hfd,8'd3,8'd1}; endmodule
module c17staticf(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [7:0] r=0, q=0; function [7:0] f(input [7:0] x); integer n; begin n = 0; f = x; for (n=0;n<3;n=n+1) f = {f[6:0],f[7]^f[2]}; end endfunction
 function [7:0] g(input [7:0] x); reg [7:0] v; begin v=x; repeat(3) v={v[6:0],v[7]^v[2]}; g=v; end endfunction
 always @(posedge clk) begin r<=f(a); q<=g(a); end assign y=r; assign e=q; endmodule
module c18funcacc(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [7:0] r=0, q=0; function static [7:0] f(input [7:0] x); reg [7:0] acc=8'd5; acc = acc + x; f = acc; endfunction
 reg [7:0] m=5; always @(posedge clk) begin r<=f(a); m<=m+a; end assign y=r; assign e=m == 5 ? r : m; endmodule
module c19sgnmix(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire signed [7:0] sa=a, sb=b; wire [15:0] t = sa * sb + a[3:0]; assign y=t; wire [15:0] p={8'd0,a}*{8'd0,b}; wire [15:0] q=p+{12'd0,a[3:0]}; assign e={48'd0,q}; endmodule
module c20partsign(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire signed [7:0] sa=a; wire [15:0] t = sa[7:0]; wire [15:0] u = sa >>> 1; wire [15:0] v = {sa} >>> 1; assign y={t,u,v}; assign e={16'd0,8'd0,a,{9{a[7]}},a[7:1],8'd0,1'b0,a[7:1]}; endmodule
