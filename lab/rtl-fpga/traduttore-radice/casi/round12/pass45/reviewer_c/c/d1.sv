// top d1_cls
// top d1_lhs
// top d1_bind
// top d1_let
// top d1_dflt
// top d1_type
class Q #(parameter int W=8, F=4); typedef logic signed [W-1:0] t;
 static function t mulq(input t a,b); logic signed [2*W-1:0] p; p=a*b; p+=1<<<(F-1); return t'(p>>>F); endfunction
 static function logic ovf(input t a,b); logic signed [2*W-1:0] p; p=a*b; p=p>>>F; return p!=(2*W)'(t'(p)); endfunction
endclass
module d1_cls(input logic clk, input logic signed [7:0] a,b, input logic signed [11:0] c,e, output logic signed [7:0] q, output logic signed [11:0] r, output logic o);
 always_ff @(posedge clk) begin q<=Q#(8,4)::mulq(a,b); r<=Q#(12,7)::mulq(c,e); o<=Q#(8,4)::ovf(a,b)^Q#(12,7)::ovf(c,e); end
endmodule
module d1_lhs(input logic clk, input logic [31:0] x, input logic [1:0] s, output logic [7:0] a,b,c,d, output logic [3:0] n [4], output logic [15:0] h, output logic [31:0] sw);
 typedef struct {logic [7:0] u; logic [7:0] v;} us; us k; logic [7:0] m [4];
 always_ff @(posedge clk) begin {>>{a,b,c,d}} = {x[7:0],x[15:8],x[23:16],x[31:24]}; if (s[0]) {a,b[3:0]} = x[20:9]; end
 always_comb begin k = '{u:x[31:24],v:x[7:0]}; {>>{m}} = x; h = {k.u,k.v}; {<<8{sw}} = x; end
 for (genvar i=0;i<4;i++) assign n[i]=m[i][3:0]^m[3-i][7:4];
endmodule
module d1_cnt #(parameter W=4)(input logic clk,rst_n,e, output logic [W-1:0] q); always_ff @(posedge clk or negedge rst_n) if (!rst_n) q<='0; else if (e) q<=q+1'b1; endmodule
module d1_mon(input logic clk,rst_n, input logic [3:0] q); logic [3:0] mx /*verilator public*/; always_ff @(posedge clk or negedge rst_n) if (!rst_n) mx<=0; else if (q>mx) mx<=q; endmodule
bind d1_cnt d1_mon mm(.clk,.rst_n,.q(4'(q)));
module d1_bind(input logic clk,rst_n, input logic [1:0] e, output logic [3:0] a, output logic [5:0] b, output logic [3:0] ma,mb); d1_cnt u(.clk,.rst_n,.e(e[0]),.q(a)); d1_cnt #(6) v(.clk,.rst_n,.e(e[1]),.q(b)); assign ma=u.mm.mx, mb=v.mm.mx; endmodule
module d1_let(input logic clk, input logic [7:0] a,b, output logic [7:0] m, output logic [8:0] s, output logic p);
 let mx(x,y)=x>y?x:y; let sum(x,y=8'd3)={1'b0,x}+y; let par(x)=^(x); always_ff @(posedge clk) begin m<=mx(a,mx(b,8'd9)); s<=sum(.x(a))^sum(a,b); p<=par(a&b); end endmodule
module d1_dflt(input logic clk, input logic [3:0] op, input logic [15:0] x, output logic [15:0] y, output int z);
 typedef struct packed {logic [3:0] a; logic [3:0] b; logic [7:0] c;} t;
 function automatic t f(input t v='{a:1,b:2,c:3}, input int k=2, input logic inv=0); f=v; f.a=v.b<<k; f.b=v.a>>k; if (inv) f=~f; endfunction
 function void g(output int o, input int i, inout logic [15:0] acc); o=i*3-7; acc=acc^16'(i); endfunction
 always_ff @(posedge clk) begin automatic logic [15:0] ac; ac=x; case (op) 0: y<=f(); 1: y<=f(x); 2: y<=f(.k(1),.v(x)); 3: y<=f(x,.inv(1)); default: begin int o; g(o,int'(signed'(x[7:0])),ac); z<=o; y<=ac; end endcase end
endmodule
module d1_sub #(parameter type A=logic, parameter type B=A, parameter int N=$bits(A)+$bits(B))(input A a, input B b, output logic [N-1:0] y); if ($bits(A)==$bits(B)) assign y={b,a}; else assign y={a,b}; endmodule
module d1_type(input logic [5:0] a, input logic [2:0] b, output logic [11:0] x, output logic [8:0] y, output logic [2:0] z);
 var type(a) w; assign w=~a; typedef struct packed {logic [2:0] h,l;} s; d1_sub #(s) i(.a(a),.b(w),.y(x)); d1_sub #(.A(type(a)),.B(logic [2:0])) j(.a,.b,.y(y)); assign z=$bits(type(x))'(b)+$bits(s);
endmodule
