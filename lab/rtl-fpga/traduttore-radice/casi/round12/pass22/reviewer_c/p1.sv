module t1(input clk, input [7:0] a, output [39:0] y, e); p1 #(.P(4'hf)) u(a,y); wire signed [3:0] q=4'hf; assign e = {{36{1'b1}},4'hf}; endmodule
module p1 #(parameter signed P = 1)(input [7:0] a, output [39:0] y); assign y = 40'sd0 + P; endmodule
module t2(input clk, input [7:0] a, output [39:0] y, e); p1 #(.P(8'hff)) u(a,y); assign e = {40{1'b1}}; endmodule
module t3(input clk, input [7:0] a, output [39:0] y, e); p2 #(.P(-1)) u(a,y); assign e = 40'hffffffff; endmodule
module p2 #(parameter unsigned P = 1)(input [7:0] a, output [39:0] y); assign y = P; endmodule
module t4(input clk, input [7:0] a, output [39:0] y, e); p2 #(.P(-8'sd1)) u(a,y); assign e = 40'hff; endmodule
module t5(input clk, input [7:0] a, output [39:0] y, e); p4 u(y); assign e = {40{1'b1}}; endmodule
module p4(output [39:0] y); localparam signed P = 8'hff; assign y = 40'sd0 + P; endmodule
module t6(input clk, input [7:0] a, output [39:0] y, e); p6 u(y); assign e = {40{1'b1}}; endmodule
module p6 #(parameter signed P = 8'hff)(output [39:0] y); assign y = 40'sd0 + P; endmodule
module t7(input clk, input [7:0] a, output [39:0] y, e); p7 u(y); assign e = 40'hff; endmodule
module p7 #(parameter unsigned P = -8'sd1)(output [39:0] y); assign y = 40'd0 + P; endmodule
module t8(input clk, input [7:0] a, output [39:0] y, e); p8 #(.T(logic signed [7:0])) u(y); assign e = {40{1'b1}}; endmodule
module p8 #(parameter type T = logic [7:0], parameter T P = 8'hff)(output [39:0] y); assign y = P + 40'sd0; endmodule
module t9(input clk, input [7:0] a, output [39:0] y, e); p8 #(.T(logic signed [7:0]), .P(255)) u(y); assign e = {40{1'b1}}; endmodule
module t10(input clk, input [7:0] a, output [39:0] y, e); p8 #(.T(logic signed [15:0]), .P(-8'sd1)) u(y); assign e = {40{1'b1}}; endmodule
module t11(input clk, input [7:0] a, output [39:0] y, e); p8 #(.T(logic [15:0]), .P(8'd200+8'd100)) u(y); assign e = 300; endmodule
module t12(input clk, input [7:0] a, output [39:0] y, e); p8 #(.T(logic signed [15:0]), .P(8'shff)) u(y); assign e = {40{1'b1}}; endmodule
module t13(input clk, input [7:0] a, output [39:0] y, e); p13 #(.P(8'shff)) u(y); assign e = {40{1'b1}}; endmodule
module p13 #(parameter int P = 255)(output [39:0] y); assign y = P + 40'sd0; endmodule
module t14(input clk, input [7:0] a, output [39:0] y, e); localparam logic signed [7:0] M = 8'hff; p13 #(.P(M)) u(y); assign e = {40{1'b1}}; endmodule
module t15(input clk, input [7:0] a, output [39:0] y, e); p13 #(.P(byte'(255))) u(y); assign e = {40{1'b1}}; endmodule
module t16(input clk, input [7:0] a, output [39:0] y, e); p13 #(.P($signed(8'hff))) u(y); assign e = {40{1'b1}}; endmodule
module t17(input clk, input [7:0] a, output [39:0] y, e); p17 #(.P(-1)) u(y); assign e = {40{1'b1}}; endmodule
module p17 #(parameter longint P = 64'hffffffff)(output [39:0] y); assign y = P + 40'sd0; endmodule
module t18(input clk, input [7:0] a, output [39:0] y, e); p18 #(.P(-1)) u(y); assign e = {40{1'b1}}; endmodule
module p18 #(parameter logic [63:0] P = 64'hffffffff)(output [39:0] y); assign y = P + 40'sd0; endmodule
module t19(input clk, input [7:0] a, output [39:0] y, e); p18 u(y); defparam u.P = -1; assign e = {40{1'b1}}; endmodule
module t20(input clk, input [7:0] a, output [39:0] y, e); p20 #(.P(16'hff80)) u(y); assign e = {{33{1'b1}},7'h0}; endmodule
module p20 #(parameter byte P = -128)(output [39:0] y); assign y = P + 40'sd0; endmodule
module t21(input clk, input [7:0] a, output [39:0] y, e); p21 #(.P(128)) u(y); assign e = 40'h80; endmodule
module p21 #(parameter int P = 8'sh80)(output [39:0] y); assign y = P + 40'sd0; endmodule
module t22(input clk, input [7:0] a, output [39:0] y, e); p22 #(.P('{8'hff, 8'h1})) u(y); assign e = 40'hff01; endmodule
module p22 #(parameter logic [1:0][7:0] P = 0)(output [39:0] y); assign y = P; endmodule
module t23(input clk, input [7:0] a, output [39:0] y, e); p13 #(.P('1)) u(y); assign e = {40{1'b1}}; endmodule
module t24(input clk, input [7:0] a, output [39:0] y, e); p18 #(.P('1)) u(y); assign e = {40{1'b1}}; endmodule
module t25(input clk, input [7:0] a, output [39:0] y, e); p25 #(.P('1)) u(y); assign e = 1; endmodule
module p25 #(parameter P = 3)(output [39:0] y); assign y = P; endmodule
module t26(input clk, input [7:0] a, output [39:0] y, e); p26 #(.P(1'b1)) u(y); assign e = 40'h1; endmodule
module p26 #(parameter logic [15:0] P = '1)(output [39:0] y); assign y = P; endmodule
module t27(input clk, input [7:0] a, output [39:0] y, e); p26 #(.P(8'shff)) u(y); assign e = 40'hffff; endmodule
module t28(input clk, input [7:0] a, output [39:0] y, e); p28 #(.P(8'shff)) u(y); assign e = 40'hffff; endmodule
module p28 #(parameter logic [15:0] P = 16'h00ff)(output [39:0] y); assign y = P; endmodule
