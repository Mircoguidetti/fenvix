module p1 #(parameter logic [63:0] MASK = -1)(input [63:0] a, output [63:0] y); assign y = a & MASK; endmodule
module t1(input clk, input [63:0] a, output [63:0] y, e); p1 #(.MASK(32'hffffffff)) u(a,y); assign e = {32'h0, a[31:0]}; endmodule
module p2 #(parameter longint P = -1)(input [63:0] a, output [63:0] y); assign y = a ^ P; endmodule
module t2(input clk, input [63:0] a, output [63:0] y, e); p2 #(.P(32'hffffffff)) u(a,y); assign e = a ^ 64'hffffffff; endmodule
module p3 #(parameter int P = -8'sd1)(input [63:0] a, output [63:0] y); assign y = a ^ 64'(P); endmodule
module t3(input clk, input [63:0] a, output [63:0] y, e); p3 #(.P(8'hff)) u(a,y); assign e = a ^ 64'hff; endmodule
module p4 #(parameter logic [15:0] P = 4'sb1000)(input [63:0] a, output [63:0] y); assign y = a ^ 64'(P); endmodule
module t4(input clk, input [63:0] a, output [63:0] y, e); p4 #(.P(8)) u(a,y); assign e = a ^ 8; endmodule
module t5(input clk, input [63:0] a, output [63:0] y, e); p4 #(.P(4'd8)) u(a,y); assign e = a ^ 8; endmodule
