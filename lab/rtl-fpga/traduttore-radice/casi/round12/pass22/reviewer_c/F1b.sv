module p1 #(parameter logic [3:0] P = 1)(input [3:0] a, output [3:0] y); assign y = P ^ a; endmodule
module t1(input clk, input [3:0] a, output [3:0] y, e); p1 #(.P('1)) u(a,y); assign e = ~a; endmodule
module p2 #(parameter int P = 1)(input [3:0] a, output [31:0] y); assign y = P ^ a; endmodule
module t2(input clk, input [3:0] a, output [31:0] y, e); p2 #(.P('1)) u(a,y); assign e = ~a; endmodule
module p3 #(parameter logic [3:0] P = '1)(input [3:0] a, output [3:0] y); if (P[3]) assign y = ~a; else assign y = a ^ 1; endmodule
module m3 #(parameter logic [3:0] Q = 4'd2)(input [3:0] a, output [3:0] y); p3 #(.P(Q)) u(a,y); endmodule
module t3(input clk, input [3:0] a, output [3:0] y, e); m3 #(.Q(1)) u(a,y); assign e = a ^ 1; endmodule
module p4 #(parameter logic [3:0] P = ~'0)(input [3:0] a, output [3:0] y); assign y = P ^ a; endmodule
module t4(input clk, input [3:0] a, output [3:0] y, e); p4 #(.P(1)) u(a,y); assign e = a ^ 1; endmodule
module p5 #(parameter N = 4, parameter [N-1:0] P = {N{1'b1}})(input [N-1:0] a, output [N-1:0] y); assign y = P ^ a; endmodule
module t5(input clk, input [3:0] a, output [3:0] y, e); p5 #(.P(1)) u(a,y); assign e = a ^ 1; endmodule
module p6 #(parameter N = 4, parameter [N-1:0] P = '1)(input [N-1:0] a, output [N-1:0] y); assign y = P ^ a; endmodule
module t6(input clk, input [3:0] a, output [3:0] y, e); p6 #(.N(4),.P(1)) u(a,y); assign e = a ^ 1; endmodule
module t7(input clk, input [7:0] a, output [7:0] y, e); p6 #(.N(8),.P(1)) u(a,y); assign e = a ^ 1; endmodule
module p8 #(parameter P = '1)(input [3:0] a, output [3:0] y); assign y = P ^ a; endmodule
module t8(input clk, input [3:0] a, output [3:0] y, e); p8 #(.P(1)) u(a,y); assign e = a ^ 1; endmodule
interface i9 #(parameter logic [3:0] P = '1)(); logic [3:0] v; assign v = P; endinterface
module t9(input clk, input [3:0] a, output [3:0] y, e); i9 #(.P(1)) u(); assign y = u.v ^ a; assign e = a ^ 1; endmodule
module p10 #(parameter logic [7:0] P = 8'hff)(input [3:0] a, output [7:0] y); assign y = P ^ a; endmodule
module t10(input clk, input [3:0] a, output [7:0] y, e); p10 #(.P(-1)) u(a,y); assign e = 8'hff ^ a; endmodule
module p11 #(parameter bit [3:0] P [2] = '{1, 2})(input [3:0] a, output [3:0] y); assign y = P[1] ^ a; endmodule
module t11(input clk, input [3:0] a, output [3:0] y, e); p11 #(.P('{1, 3})) u(a,y); assign e = 4'h3 ^ a; endmodule
