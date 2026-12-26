module p #(parameter logic [15:0] P = 7)(output [15:0] y); assign y=P; endmodule
module t1(input clk, input [7:0] a, output logic [15:0] y,e); p #(.P('1 >> 1)) u(y); assign e=16'h7fff; endmodule
module t2(input clk, input [7:0] a, output logic [15:0] y,e); p #(.P('1 ^ 1'b1)) u(y); assign e=16'hfffe; endmodule
module t3(input clk, input [7:0] a, output logic [15:0] y,e); localparam C=1; p #(.P(C ? '1 : 1'b0)) u(y); assign e=16'hffff; endmodule
module t4(input clk, input [7:0] a, output logic [15:0] y,e); p #(.P('1 & 8'hff)) u(y); assign e=16'hff; endmodule
module t5(input clk, input [7:0] a, output logic [15:0] y,e); p #(.P('1 / 8'd3)) u(y); assign e=16'h5555; endmodule
module t6(input clk, input [7:0] a, output logic [15:0] y,e); localparam C=1; p #(.P(C ? '1 : 8'd0)) u(y); assign e=16'hffff; endmodule
module t7(input clk, input [7:0] a, output logic [15:0] y,e); localparam C=1; p #(.P(C ? '1 : '0)) u(y); assign e=16'hffff; endmodule
module t8(input clk, input [7:0] a, output logic [15:0] y,e); p u(y); defparam u.P='1; assign e=16'hffff; endmodule
module t9(input clk, input [7:0] a, output logic [15:0] y,e); localparam C=1; localparam logic [15:0] Q=C ? '1 : 8'd0; assign y=Q; assign e=16'hffff; endmodule
module t10(input clk, input [7:0] a, output logic [15:0] y,e); localparam C=1; localparam logic [15:0] Q='1 >> 1; assign y=Q; assign e=16'h7fff; endmodule
module t11(input clk, input [7:0] a, output logic [15:0] y,e); p #(.P(8'hf0 | '1)) u(y); assign e=16'hffff; endmodule
module t12(input clk, input [7:0] a, output logic [15:0] y,e); p #(.P('1 - 1)) u(y); assign e=16'hfffe; endmodule
module t13(input clk, input [7:0] a, output logic [15:0] y,e); localparam logic signed [7:0] S=-3; p #(.P(S)) u(y); assign e=16'hfffd; endmodule
module t14(input clk, input [7:0] a, output logic [15:0] y,e); localparam logic signed [7:0] S=-3; p #(.P(S >>> 1)) u(y); assign e=16'hfffe; endmodule
module t15(input clk, input [7:0] a, output logic [15:0] y,e); localparam logic signed [7:0] S=-3; p #(.P(S >> 1)) u(y); assign e=16'h7ffe; endmodule
module t16(input clk, input [7:0] a, output logic [15:0] y,e); localparam logic signed [7:0] S=-3; localparam C=1; p #(.P(C ? S : 8'd0)) u(y); assign e=16'hfd; endmodule
module t17(input clk, input [7:0] a, output logic [15:0] y,e); localparam logic signed [7:0] S=-3; p #(.P(S & 8'shf0)) u(y); assign e=16'hfff0; endmodule
module t18(input clk, input [7:0] a, output logic [15:0] y,e); localparam C=1; p #(.P(C ? '1 : 32'd0)) u(y); assign e=16'hffff; endmodule
