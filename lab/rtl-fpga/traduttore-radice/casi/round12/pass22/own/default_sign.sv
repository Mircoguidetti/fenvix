module p4 #(parameter logic [15:0] P = 4'sb1000)(input [63:0] a, output [63:0] y); assign y = a ^ 64'(P); endmodule
module p5 #(parameter int P = -8'sd1)(input [63:0] a, output [63:0] y); assign y = a ^ 64'(P); endmodule
module p6 #(parameter logic [15:0] P = 4'd8)(input [63:0] a, output [63:0] y); assign y = a ^ 64'(P); endmodule
module p7 #(parameter logic [15:0] P = -1)(input [63:0] a, output [63:0] y); assign y = a ^ 64'(P); endmodule
module p8 #(parameter logic [63:0] P = -1)(input [63:0] a, output [63:0] y); assign y = a ^ 64'(P); endmodule
module t5(input clk, input [63:0] a, output [63:0] y, e); p4 #(.P(4'd8)) u(a,y); assign e = a ^ 8; endmodule
module t6(input clk, input [63:0] a, output [63:0] y, e); p5 #(.P(8'hff)) u(a,y); assign e = a ^ 8'hff; endmodule
module t7(input clk, input [63:0] a, output [63:0] y, e); p4 #(.P(16'd8)) u(a,y); assign e = a ^ 8; endmodule
module t8(input clk, input [63:0] a, output [63:0] y, e); p6 #(.P(4'sd8)) u(a,y); assign e = a ^ 16'hfff8; endmodule
module t9(input clk, input [63:0] a, output [63:0] y, e); p7 #(.P(16'hffff)) u(a,y); assign e = a ^ 16'hffff; endmodule
module t10(input clk, input [63:0] a, output [63:0] y, e); p8 #(.P(32'hffffffff)) u(a,y); assign e = a ^ 32'hffffffff; endmodule
module t11(input clk, input [63:0] a, output [63:0] y, e); p4 #(.P({2'b10,2'b00})) u(a,y); assign e = a ^ 8; endmodule
module t12(input clk, input [63:0] a, output [63:0] y, e); localparam Z = 4'b1000; p4 #(.P(Z)) u(a,y); assign e = a ^ 8; endmodule
module t13(input clk, input [63:0] a, output [63:0] y, e); localparam [3:0] Z = 8; p4 #(.P(Z)) u(a,y); assign e = a ^ 8; endmodule
