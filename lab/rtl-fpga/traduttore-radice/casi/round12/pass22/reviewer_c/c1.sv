typedef enum logic [3:0] {Z='0, F='1} en;
module t1(input clk, input [3:0] a, output logic [15:0] y, e); always_comb case (a) '1: y = 1; '0: y = 2; default: y = 3; endcase assign e = a==15 ? 1 : a==0 ? 2 : 3; endmodule
module t2(input clk, input [3:0] a, output logic [15:0] y, e); assign y = '1 >> a; assign e = 16'hffff >> a; endmodule
module t3(input clk, input [3:0] a, output logic [15:0] y, e); assign y = {a == '1, a[0] ? '1 : 8'(a)}; assign e = {a==15, a[0]?8'hff:{4'h0,a}}; endmodule
module t4(input clk, input [3:0] a, output logic [15:0] y, e); assign y = a inside {'1, 4'd3}; assign e = a==15||a==3; endmodule
module c5(input [15:0] i, output [15:0] o); assign o = i; endmodule
module t5(input clk, input [3:0] a, output logic [15:0] y, e); c5 u('1, y); assign e = 16'hffff; endmodule
module t6(input clk, input [3:0] a, output logic [15:0] y, e); function automatic [15:0] f(input [15:0] x = '1); return x ^ a; endfunction assign y = f() + f('1); assign e = 2*(16'hffff ^ a); endmodule
module t7(input clk, input [3:0] a, output logic [15:0] y, e); function automatic [15:0] f(input x); if (x) return '1; return 'h5; endfunction assign y = f(a[0]); assign e = a[0] ? 16'hffff : 5; endmodule
module t8(input clk, input [3:0] a, output logic [15:0] y, e); localparam logic [15:0] P = '1; localparam logic [7:0] Q = P >> 4; assign y = {Q, 8'(P)}; assign e = 16'hffff; endmodule
module t9(input clk, input [3:0] a, output logic [15:0] y, e); localparam logic [15:0] P = '1; if (P == '1) assign y = 7; else assign y = 8; assign e = 7; endmodule
module t10(input clk, input [3:0] a, output logic [15:0] y, e); assign y = a[0] ? F : Z; assign e = a[0] ? 15 : 0; endmodule
module t11(input clk, input [3:0] a, output logic [15:0] y, e); logic [15:0] m [3] = '{default:'1}; assign y = m[a[1:0]%3]; assign e = 16'hffff; endmodule
module t12(input clk, input [3:0] a, output logic [15:0] y, e); logic [1:0][7:0] m; assign m = '{'1, a}; assign y = m; assign e = {8'hff,4'h0,a}; endmodule
module t13(input clk, input [3:0] a, output logic [15:0] y, e); assign y = 12'('1); assign e = 16'hfff; endmodule
module t14(input clk, input [3:0] a, output logic [15:0] y, e); assign y = '1 - a; assign e = 16'hffff - a; endmodule
module t15(input clk, input [3:0] a, output logic [15:0] y, e); assign y = ('1 << 4) | a; assign e = 16'hfff0 | a; endmodule
module t16(input clk, input [3:0] a, output logic [15:0] y, e); assign y = (a < '1) + ('1 > a); assign e = a<15 ? 2 : 0; endmodule
module t17(input clk, input [3:0] a, output logic [15:0] y, e); localparam P = '1; assign y = P; assign e = 1; endmodule
module t18(input clk, input [3:0] a, output logic [15:0] y, e); always_comb begin y = '0; y[a +: 4] = '1; end always_comb begin e = 0; for (int i=0;i<4;i++) if (a+i<16) e[a+i]=1; end endmodule
module t19(input clk, input [3:0] a, output logic [15:0] y, e); logic [15:0] m; always_comb begin {m[3:0], m[15:4]} = '1; end assign y = m; assign e = 16'hffff; endmodule
module t20(input clk, input [3:0] a, output logic [15:0] y, e); assign y = &a ? '1 : '0; assign e = {16{&a}}; endmodule
module t21(input clk, input [3:0] a, output logic [15:0] y, e); assign y = a[0] ? '1 : 1'b0; assign e = {16{a[0]}}; endmodule
module t22(input clk, input [3:0] a, output logic [15:0] y, e); typedef struct packed {logic [7:0] h; logic [7:0] l;} s; s v; assign v = '{h:'1, default:'0}; assign y = v; assign e = 16'hff00; endmodule
module t23(input clk, input [3:0] a, output logic [15:0] y, e); assign y = ~'0 ^ a; assign e = 16'hffff ^ a; endmodule
module t24(input clk, input [3:0] a, output logic [15:0] y, e); assign y = 16'('1 >> 4) + ('1 / 16'd3); assign e = 16'h0fff+16'h5555; endmodule
package pk; localparam logic [7:0] M = '1; localparam logic [7:0] T [2] = '{'1, 8'h1}; endpackage
module t25(input clk, input [3:0] a, output logic [15:0] y, e); assign y = {pk::M, pk::T[a[0]]}; assign e = {8'hff, a[0] ? 8'h1:8'hff}; endmodule
module t26(input clk, input [3:0] a, output logic [15:0] y, e); logic signed [15:0] s; assign s = '1; assign y = s >>> a; assign e = 16'hffff; endmodule
module t27(input clk, input [3:0] a, output logic [15:0] y, e); assign y = $signed('1); assign e = '1; endmodule
module t28(input clk, input [3:0] a, output logic [15:0] y, e); assign y = {4{a}} ~^ '1; assign e = {4{a}}; endmodule
