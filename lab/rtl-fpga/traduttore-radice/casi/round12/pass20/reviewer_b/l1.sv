interface ifp #(parameter logic [15:0] P=0, parameter logic [0:3] S=0)(input logic c); logic [15:0] v; assign v=P; logic [3:0] w; assign w={S[0],S[1],S[2],S[3]}; endinterface
module t_l1(input c, output [15:0] y1,e1, output [3:0] y2,e2); ifp #(.P(8'd200+8'd100)) i(c); assign y1=i.v; assign e1=300; assign y2=0; assign e2=0; endmodule
module t_l2(input c, output [3:0] y2,e2); ifp #(.S('{1,0,1,0})) i(c); assign y2=i.w; assign e2=4'b1010; endmodule
module t_l3(input [7:0] a, output [7:0] y1,e1); function automatic logic [7:0] f(input logic [7:0] x, input logic [0:3] m='{1,0,0,0}); return x+m[0]; endfunction assign y1=f(a); assign e1=a+1; endmodule
module t_l4(input clk, input [3:0] a, output [15:0] y1,e1); localparam logic [7:0] B=8'd250; kq #(.P(B+8'd10)) u(y1); assign e1=260; endmodule
module kq #(parameter logic [15:0] P=0)(output [15:0] o); assign o=P; endmodule
module ks #(parameter int P=0)(output [15:0] o); assign o=P; endmodule
module t_l5(input [3:0] a, output [15:0] y1,e1,y2,e2); localparam [3:0] N=12; ks #(.P(N*2)) u(y1); assign e1=24; ks #(N<<2) v(y2); assign e2=(N*4)&15; endmodule
module t_l6(input [3:0] a, output [15:0] y1,e1); localparam [3:0] N=12; ks #(.P(N+N)) u(y1); assign e1=24; endmodule
module t_l7(input [3:0] a, output [15:0] y1,e1); parameter [3:0] N=12; for(genvar i=0;i<1;i++) begin ks #(.P(N+N+i[0])) u(y1); end assign e1=24; endmodule
module kt #(parameter type T=logic[15:0], parameter T P=0)(output [15:0] o); assign o=P; endmodule
module t_l8(input [3:0] a, output [15:0] y1,e1); localparam [3:0] N=12; kt #(.P(N+N)) u(y1); assign e1=24; endmodule
module ku #(parameter W=4, parameter logic [W-1:0] P=0)(output [15:0] o); assign o=P; endmodule
module t_l9(input [3:0] a, output [15:0] y1,e1); localparam [3:0] N=12; ku #(8,N+N) u(y1); assign e1=24; endmodule
package pz; localparam logic [3:0] N=12; localparam logic [7:0] M=N+N; function automatic logic [7:0] g(); return N+N; endfunction typedef struct packed {logic [7:0] a; logic [7:0] b;} c_t; localparam c_t C='{a:N+N,b:N-4'd13}; endpackage
module t_la(input a, output [15:0] y1,e1,y2,e2,y3,e3); assign y1=pz::M; assign e1=24; assign y2=pz::g(); assign e2=24; assign y3=pz::C; assign e3=16'h18ff; endmodule
module kv #(parameter pz::c_t C='0)(output [15:0] o); assign o=C; endmodule
module t_lb(input a, output [15:0] y1,e1); kv #('{a:pz::N+pz::N,b:1}) u(y1); assign e1=16'h1801; endmodule
module t_lc(input [3:0] a,b, output [15:0] y1,e1,y2,e2,y3,e3); typedef struct packed {logic [7:0] a,b;} s_t; s_t s; assign s='{a:a+b,b:a-b}; assign y1=s; wire [7:0] p=a+b,m=a-b; assign e1={p,m}; logic [7:0] v[2]; assign v='{a+b,a-b}; assign y2={v[0],v[1]}; assign e2=e1; function automatic logic [15:0] g(input s_t x); return x; endfunction assign y3=g('{a+b,a-b}); assign e3=e1; endmodule
