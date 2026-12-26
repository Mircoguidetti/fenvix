module ty #(parameter type T=logic [7:0])(input [7:0] a, output [7:0] y); T x; assign x=a; assign y={x[1],x[2], 6'($bits(x[1]))}; endmodule
module t1(input clk, input [7:0] a, output [7:0] y, e); ty #(.T(logic [0:7])) u(a,y); assign e={a[6],a[5],6'd1}; endmodule
module t2(input clk, input [7:0] a, output [7:0] y, e); ty #(.T(logic [8:1])) u(a,y); assign e={a[0],a[1],6'd1}; endmodule
module t3(input clk, input [7:0] a, output [7:0] y, e); ty #(.T(logic [3:0][1:0])) u(a,y); assign e={a[2],a[5:4],6'd2}; endmodule
module tz #(parameter type T=logic [0:7])(input [7:0] a, output [7:0] y); T x; assign x=a; assign y=x[1:2]; endmodule
module t4(input clk, input [7:0] a, output [7:0] y, e); tz u(a,y); assign e=a[6:5]; endmodule
typedef enum logic [1:0] {A=0,B=1,C=2} e1; typedef enum logic [1:0] {P=2,Q=0,R=1} e2;
module en #(parameter type T=e1)(input [7:0] a, output [7:0] y); T x; assign x=T'(a[1:0]); T z; assign z=x.first(); assign y=z; endmodule
module t5(input clk, input [7:0] a, output [7:0] y, e); en #(.T(e2)) u(a,y); assign e=2; endmodule
module pv #(parameter logic [0:3] V=4'b0011)(output [7:0] y); assign y={V[0],V[1],V[2],V[3]}; endmodule
module t6(input clk, input [7:0] a, output [7:0] y, e); pv #(.V(4'b0010)) u(y); assign e=2; endmodule
module un #(parameter type T=logic [7:0][1:0])(input [7:0] a, output [7:0] y); T x [2]; assign x[0]=a; assign x[1]=~a; assign y=x[a[0]][1]; endmodule
module t7(input clk, input [7:0] a, output [7:0] y, e); un #(.T(logic [1:0][7:0])) u(a,y); assign e=a[0]?8'hff:0; endmodule
interface ifp #(parameter W=8, parameter logic [W-1:0] INI='1)(); logic [W-1:0] v; assign v=INI; endinterface
module us(ifp i, output [7:0] y); assign y=i.v+i.W; endmodule
module t8(input clk, input [7:0] a, output [7:0] y, e); ifp #(.W(4)) b(); us u(b,y); assign e=15+4; endmodule
module bp(input clk, input [7:0] d, output logic [7:0] q); parameter INV=0; always_ff @(posedge clk) q<= INV ? ~d : d; endmodule
module t9(input clk, input [7:0] a, output [7:0] y, output logic [7:0] e); bp #(.INV(1'b1)) u(clk,a,y); always_ff @(posedge clk) e<=~a; endmodule
module t10(input clk, input [7:0] a, output [7:0] y, output logic [7:0] e); bp #(.INV(2'b10)) u(clk,a,y); always_ff @(posedge clk) e<=~a; endmodule
module px #(parameter bit EN=1'b1, parameter bit [3:0] M=4'b1)(input [7:0] a, output [7:0] y); assign y=EN ? a : {4'b0,M}; endmodule
module t11(input clk, input [7:0] a, output [7:0] y, e); px #(.EN(2)) u(a,y); assign e=1; endmodule
module t12(input clk, input [7:0] a, output [7:0] y, e); px #(.EN(3),.M(17)) u(a,y); assign e=a; endmodule
module t13(input clk, input [7:0] a, output [7:0] y, e); px #(.EN(0),.M('1)) u(a,y); assign e=15; endmodule
module rl #(parameter int D = 2.5)(output [7:0] y); assign y=D; endmodule
module t14(input clk, input [7:0] a, output [7:0] y, e); rl #(.D(2)) u(y); assign e=2; endmodule
module t15(input clk, input [7:0] a, output [7:0] y, e); rl #(.D(3)) u(y); assign e=3; endmodule
module st #(parameter logic [31:0] S = "abcd")(output [7:0] y); assign y=S[15:8]; endmodule
module t16(input clk, input [7:0] a, output [7:0] y, e); st #(.S("wxyz")) u(y); assign e="y"; endmodule
module t17(input clk, input [7:0] a, output [7:0] y, e); st #(.S("cd")) u(y); assign e="c"; endmodule
