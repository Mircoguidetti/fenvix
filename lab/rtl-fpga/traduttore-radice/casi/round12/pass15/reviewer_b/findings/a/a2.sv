module sr(input [7:0] m [0:3], output [7:0] y); assign y = m[0]; endmodule
module t_revport(input clk, input [7:0] d, output [7:0] y); logic [7:0] b [3:0]; always_ff @(posedge clk) begin b[0] <= d; b[1] <= b[0]; b[2] <= b[1]; b[3] <= b[2]; end sr u(.m(b), .y(y)); endmodule //SIM clk=0,d=1;clk=1;clk=0,d=2;clk=1;clk=0,d=3;clk=1;clk=0,d=4;clk=1 -> y
module t_wand(input clk, input a, b, output tri1 y); assign y = a ? b : 1'bz; endmodule //SIM a=0,b=0;a=1,b=0;a=1,b=1;a=0 -> y
primitive p1(output o, input a, b); table 0 0 : 1; 1 1 : 1; 0 1 : 0; endtable endprimitive
module t_udp(input clk, input a, b, output y); p1 u(y, a, b); endmodule //SIM a=0,b=0;a=0,b=1;a=1,b=0;a=1,b=1 -> y
module t_caseneg(input clk, input signed [3:0] a, input [7:0] b, output logic [7:0] y); always_comb case (a) -1: y = 1; -8: y = 2; 5'd15: y = 3; default: y = b; endcase endmodule //SIM a=15,b=7;a=8 -> y
module t_repneg(input clk, input signed [3:0] n, output logic [7:0] y); always_comb begin y = 0; repeat (n) y = y + 1; end endmodule //SIM n=3;n=15;n=8 -> y
module t_powneg(input clk, input signed [3:0] a, input signed [3:0] b, output logic signed [15:0] y); assign y = a ** b; endmodule //SIM a=2,b=15;a=1,b=15;a=15,b=15;a=15,b=14;a=14,b=3;a=0,b=15 -> y
module sgn(input signed [15:0] x, output signed [15:0] y); assign y = x; endmodule
module t_portsign(input clk, input signed [7:0] a, input [7:0] b, output [15:0] y, z, w); sgn u(a, y); sgn v(b, z); sgn k(a + 8'sd1, w); endmodule //SIM a=0x80,b=0x80;a=0x7f -> y,z,w
module t_pull(input clk, input a, output y); pullup(y); bufif1(y, a, clk); endmodule //SIM clk=0,a=0;clk=1;a=1;clk=0 -> y
module sb(input [1:0] a, output [1:0] y, input [7:0] k); assign y = a + k[1:0]; endmodule
module t_instarr(input clk, input [7:0] d, output [7:0] y, z); wire [7:0] k [0:3]; assign k[0]=0; assign k[1]=1; assign k[2]=2; assign k[3]=3; for (genvar g=0;g<1;g++) sb u [0:3] (.a(d), .y(y), .k(k)); endmodule //SIM d=0;d=0xff -> y,z
module t_wrap(input clk, input [2:0] p, output logic [31:0] y); always_comb y = p - 1; endmodule //SIM p=0;p=1 -> y
module t_cond(input clk, input signed [3:0] a, input [3:0] b, input c, output logic [7:0] y, z); assign y = c ? a : b; assign z = c ? a : 4'sd1; endmodule //SIM a=8,b=1,c=1;c=0 -> y,z
module t_case2(input clk, input [3:0] a, output logic [7:0] y); always_comb case (a + 4'd1) 5'd16: y = 1; 4'd0: y = 2; default: y = 3; endcase endmodule //SIM a=15;a=14 -> y
module t_ins(input clk, input signed [3:0] a, input [3:0] b, output y, z, w); assign y = a inside {[-2:2]}; assign z = b inside {[-2:2]}; assign w = b inside {4'b1??0, 3}; endmodule //SIM a=15,b=15;a=0,b=1;a=8,b=8 -> y,z,w
module t_strm(input clk, input [10:0] a, output [10:0] y, output [15:0] z, output [15:0] w); assign y = {<<4{a}}; assign z = {<<3{a}}; assign w = {>>{a}}; endmodule //SIM a=0x5a3;a=0x701 -> y,z,w
