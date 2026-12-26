typedef logic [3:0][7:0] vt; typedef struct packed { vt v; logic [3:0] k; } st; typedef logic [7:0] bt; typedef enum logic [2:0] {A=0,B=1,C=4,D=7} et;
module t1(input clk, input vt a, output [31:0] y, e); wire [31:0] f=a; assign y = $signed(a) >>> 4; assign e = $signed(f) >>> 4; endmodule
module t2(input clk, input vt a, output [39:0] y, e); wire signed [31:0] f=a; assign y = $signed(a); assign e = f; endmodule
module t3(input clk, input vt a, output [5:0] y, e); wire [31:0] f=a; assign y = $countones(a); assign e = $countones(f); endmodule
module t4(input clk, input vt a, output [5:0] y, e); wire [31:0] f=a; assign y = $clog2(a); assign e = $clog2(f); endmodule
module t5(input clk, input vt a, output [39:0] y, e); wire [31:0] f=a; assign y = -a; assign e = -{8'b0,f}; endmodule
module t6(input clk, input vt a, output logic [31:0] y, e); wire [31:0] f=a; vt b; always_comb begin b = a; b++; b += 40'h1ff; b >>= 1; y = b; end assign e = {(f+32'h200)>>1}; endmodule
module t7(input clk, input vt a, output logic [31:0] y, e); wire [31:0] f=a; always_comb case (a) inside [32'h100:32'h7fffffff]: y = 1; 32'h8???????: y = 2; default: y = 3; endcase assign e = f[31:28]==8 ? 2 : (f >= 256 && !f[31]) ? 1 : 3; endmodule
module t8(input clk, input vt a, output logic y, e); wire [31:0] f=a; assign y = a inside {[32'h100:32'h7fffffff]}; assign e = f >= 256 && !f[31]; endmodule
module t9(input clk, input vt a, input vt b, output logic [31:0] y, e); wire [31:0] f=a, g=b; assign y = $signed(a) / $signed(b[0]); assign e = $signed(f) / $signed({{24{g[7]}},g[7:0]}); endmodule
module t10(input clk, input vt a, input vt b, output logic y, e); wire [31:0] f=a, g=b; assign y = $signed(a) < $signed(b); assign e = $signed(f) < $signed(g); endmodule
module t11(input clk, input vt a, output logic [31:0] y, e); wire [31:0] f=a; assign y = 32'(signed'(a[1:0]) >>> 3); wire signed [15:0] g = f[15:0]; wire signed [31:0] h = g >>> 3; assign e = h; endmodule
module t12(input clk, input vt a, output logic [31:0] y, e); wire [31:0] f=a; assign y = signed'(a[1:0]) + 32'sd1; wire signed [15:0] g = f[15:0]; assign e = g + 1; endmodule
module t13(input clk, input vt a, output logic [31:0] y, e); wire [31:0] f=a; assign y = int'(signed'(a[1:0])); wire signed [15:0] g = f[15:0]; assign e = g; endmodule
module t14(input clk, input vt a, output logic [31:0] y, e); wire [31:0] f=a; assign y = 16'(signed'(a[0])); wire signed [7:0] g = f[7:0]; wire [15:0] h = g; assign e = h; endmodule
module t15(input clk, input vt a, output logic [31:0] y, e); wire [31:0] f=a; typedef logic signed [1:0][7:0] sv; assign y = 24'(sv'(a)); wire signed [15:0] g = f[15:0]; wire signed [23:0] h = g; assign e = h & 32'hffffff; endmodule
module t16(input clk, input vt a, output logic [31:0] y, e); wire [31:0] f=a; logic signed [1:0][7:0] s; assign s = a[1:0]; assign y = s; wire signed [15:0] g = f[15:0]; assign e = g; endmodule
module t17(input clk, input vt a, output logic [31:0] y, e); wire [31:0] f=a; logic signed [1:0][7:0] s; assign s = a[1:0]; assign y = s >>> 2; wire signed [15:0] g = f[15:0]; assign e = g>>>2; endmodule
module t18(input clk, input vt a, output logic [31:0] y, e); wire [31:0] f=a; logic signed [1:0][7:0] s; assign s = a[1:0]; assign y = s[1]; assign e = {24'b0,f[15:8]}; endmodule
module t19(input clk, input vt a, output logic [31:0] y, e); wire [31:0] f=a; logic signed [1:0][7:0] s; assign s = a[1:0]; assign y = s < 0; assign e = f[15]; endmodule
module t20(input clk, input vt a, output logic [31:0] y, e); wire [31:0] f=a; vt b; assign b = ~a; assign y = (a[0][0] ? a : b) >> 5; assign e = (f[0] ? f : ~f) >> 5; endmodule
module t21(input clk, input vt a, output logic [31:0] y, e); wire [31:0] f=a; assign y = a % 1000; assign e = f % 1000; endmodule
module t22(input clk, input vt a, output logic [31:0] y, e); wire [31:0] f=a; assign y = 2 ** a[0][3:0] + a ** 2; assign e = (1 << f[3:0]) + f*f; endmodule
module t23(input clk, input vt a, output logic [31:0] y, e); wire [31:0] f=a; assign y = {a} >> 4; assign e = f >> 4; endmodule
module t24(input clk, input vt a, output logic [31:0] y, e); wire [31:0] f=a; assign y = {2{a}} >> 20; assign e = {f[19:0], f[31:20]}; endmodule
module t25(input clk, input vt a, output logic [31:0] y, e); wire [31:0] f=a; assign y = !a ? 1 : a && 0 ? 2 : a || 0 ? 3 : 4; assign e = f==0 ? 1 : 3; endmodule
module t26(input clk, input vt a, output logic [31:0] y, e); wire [31:0] f=a; et q; assign q = et'(a[0] & 7); assign y = q; assign e = f[2:0]; endmodule
module t27(input clk, input vt a, output logic [31:0] y, e); wire [31:0] f=a; assign y = 1 >> a; assign e = 1 >> f; endmodule
module t28(input clk, input vt a, output logic [31:0] y, e); wire [31:0] f=a; assign y = f << a[3:2]; assign e = f << f[31:16]; endmodule
module t29(input clk, input vt a, output logic [31:0] y, e); wire [31:0] f=a; assign y = {<<8{a}}; assign e = {f[7:0],f[15:8],f[23:16],f[31:24]}; endmodule
module t30(input clk, input vt a, output logic [31:0] y, e); wire [31:0] f=a; assign y = $unsigned(a) - 1 > a; assign e = f==0; endmodule
