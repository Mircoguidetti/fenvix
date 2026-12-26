typedef logic [3:0][7:0] vt; typedef struct packed { vt v; logic [3:0] k; } st; typedef logic [7:0] bt; typedef enum logic [7:0] {A=0,B=1} et;
module t1(input clk, input st s, output [7:0] y, e); wire [31:0] f = s.v; assign y = 8'(s.v >> 4); assign e = f[11:4]; endmodule
module t2(input clk, input [31:0] a, output [7:0] y, e); vt m [2]; assign m[0] = a; assign m[1] = ~a; assign y = 8'(m[a[0]] >> 4); wire [31:0] g = a[0] ? ~a : a; assign e = g[11:4]; endmodule
module t3(input clk, input vt a, output [7:0] y, e); assign y = byte'(a >> 4); assign e = a >> 4; endmodule
module t4(input clk, input vt a, output [7:0] y, e); assign y = bt'(a >> 4); assign e = a >> 4; endmodule
module t5(input clk, input vt a, output y, e); assign y = 1'(a > 300); wire [31:0] f=a; assign e = f > 300; endmodule
module t6(input clk, input vt a, output [7:0] y, e); assign y = 8'(a[3:1] >> 4); wire [23:0] f=a[3:1]; assign e = f>>4; endmodule
module t7(input clk, input vt a, output [15:0] y, e); assign y = 16'(a >> 4); wire [31:0] f=a; assign e = f>>4; endmodule
module t8(input clk, input vt a, input [2:0] c, output [7:0] y, e); assign y = 8'((c[0] ? a : 32'd77) >> 4); wire [31:0] f=c[0] ? a : 77; assign e = f>>4; endmodule
module t9(input clk, input vt a, output [7:0] y, e); function automatic [7:0] g(input vt x); return 8'(x / 3); endfunction assign y = g(a); wire [31:0] f=a; assign e = f/3; endmodule
module t10(input clk, input vt a, output [7:0] y, e); assign y = 8'(a) >> 4; wire [31:0] f=a; assign e = f[7:0]>>4; endmodule
module t11(input clk, input vt a, output [7:0] y, e); assign y = 8'(({<<8{a}}) >> 4); assign e = {a[0],a[1],a[2],a[3]}>>4; endmodule
module t12(input clk, input vt a, output [7:0] y, e); wire [31:0] f=a; assign y = 8'(a >> 4 | 32'(1)); assign e = f>>4 | 1; endmodule
module t13(input clk, input vt a, input [7:0] b, output [7:0] y, e); wire [31:0] f=a; assign y = 8'((a + b) >> 8); assign e = (f + b) >> 8; endmodule
module t14(input clk, input vt a, output logic [7:0] y, e); wire [31:0] f=a; always_comb begin y = '0; y[3:0] = 4'(a >> a[0][1:0]); end assign e = 4'(f >> f[1:0]); endmodule
module t15(input clk, input vt a, output [7:0] y, e); wire [31:0] f=a; assign y = 8'(signed'(a) >>> 28); assign e = {{4{f[31]}},f[31:28]}; endmodule
module t16(input clk, input vt a, output [7:0] y, e); wire [31:0] f=a; assign y = 8'(unsigned'(a) >> 9); assign e = f>>9; endmodule
module t17(input clk, input vt a, output [39:0] y, e); wire [31:0] f=a; assign y = 40'(a + 40'hff00000000); assign e = f+40'hff00000000; endmodule
module t18(input clk, input vt a, output [39:0] y, e); wire [31:0] f=a; assign y = 40'(a << 4); assign e = {4'b0,f,4'b0}; endmodule
module t19(input clk, input vt a, output [39:0] y, e); wire [31:0] f=a; assign y = 40'(a * a[0]); assign e = f*{32'b0,f[7:0]}; endmodule
module t20(input clk, input vt a, output [39:0] y, e); wire [31:0] f=a; assign y = 40'(~a); assign e = {8'hff,~f}; endmodule
module t21(input clk, input vt a, output [11:0] y, e); wire [31:0] f=a; assign y = 12'(a >> 4); assign e = f>>4; endmodule
module t22(input clk, input vt a, output [7:0] y, e); wire [31:0] f=a; assign y = 8'(a >> 4 == 5); assign e = (f>>4) == 5; endmodule
module t23(input clk, input vt a, output [7:0] y, e); wire [31:0] f=a; assign y = 8'(a[1:0]) + 8'(a >> 16); assign e = f[7:0]+f[23:16]; endmodule
module t24(input clk, input [31:0] f, output [7:0] y, e); st [1:0] s; assign s = {4'b0, f, f}; assign y = 8'(s >> 6); wire [71:0] g={4'b0,f,f}; assign e = g >> 6; endmodule
module t25(input clk, input [31:0] a, output [7:0] y, e); logic [31:0] r; assign r = a; assign y = 8'(vt'(a) >> 4); assign e = a >> 4; endmodule
