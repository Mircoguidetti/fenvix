module t_pw1(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [31:0] x=2,y=-1; always_ff @(posedge clk) o <= x**y; assign p = x**y; endmodule
module t_pw2(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [31:0] x=-1,y=-3; always_ff @(posedge clk) o <= x**y; assign p = x**y; endmodule
module t_pw3(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [31:0] x=0,y=-1; always_ff @(posedge clk) o <= x**y; assign p = x**y; endmodule
module t_pw4(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [31:0] x=0,y=0; always_ff @(posedge clk) o <= x**y; assign p = x**y; endmodule
module t_pw5(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [31:0] x=-2,y=3; always_ff @(posedge clk) o <= x**y; assign p = x**y; endmodule
module t_pw6(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [31:0] x=1,y=-1; always_ff @(posedge clk) o <= x**y; assign p = x**y; endmodule
module t_pw7(input clk, input e, output logic [79:0] o, output [31:0] p); wire [63:0] x=3; wire [7:0] y=41; always_ff @(posedge clk) o <= x**y; assign p = x**y; endmodule
module t_pw8(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [7:0] x=-3; wire [7:0] y=5; always_ff @(posedge clk) o <= x**y; assign p = x**y; endmodule
module t_pw9(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [79:0] x=-3; wire signed [7:0] y=5; always_ff @(posedge clk) o <= x**y; assign p = x**y; endmodule
module t_sh1(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [31:0] x=-5; wire [7:0] y=40; always_ff @(posedge clk) o <= x>>>y; assign p = x>>>y; endmodule
module t_sh2(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [31:0] x=-5; wire [39:0] y=40'h100000001; always_ff @(posedge clk) o <= x>>y; assign p = x>>y; endmodule
module t_sh3(input clk, input e, output logic [79:0] o, output [31:0] p); wire [79:0] x='1; wire [39:0] y=40'h100000001; always_ff @(posedge clk) o <= x<<y; assign p = x<<y; endmodule
module t_sh4(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [79:0] x='1; wire [39:0] y=40'h100000000; always_ff @(posedge clk) o <= x>>>y; assign p = x>>>y; endmodule
module t_dv1(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [79:0] x={1'b1,79'b0}; wire signed [79:0] y=-1; always_ff @(posedge clk) o <= x/y; assign p = x/y; endmodule
module t_dv2(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [79:0] x={1'b1,79'b0}; wire signed [79:0] y=0; always_ff @(posedge clk) o <= x/y; assign p = x/y; endmodule
module t_dv3(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [31:0] x=-7,y=0; always_ff @(posedge clk) o <= x/y; assign p = x/y; endmodule
module t_dv4(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [31:0] x=-7,y=0; always_ff @(posedge clk) o <= x%y; assign p = x%y; endmodule
module t_dv5(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [31:0] x=-7,y=2; always_ff @(posedge clk) o <= x%y; assign p = x%y; endmodule
module t_dv6(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [31:0] x=32'h80000000,y=-1; always_ff @(posedge clk) o <= x%y; assign p = x%y; endmodule
module t_dv7(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [7:0] x=-128,y=-1; always_ff @(posedge clk) o <= x/y; assign p = x/y; endmodule
module t_dv8(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [63:0] x=64'h8000000000000000,y=-1; always_ff @(posedge clk) o <= x%y; assign p = x%y; endmodule
module t_dv9(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [79:0] x=-7, y=2; always_ff @(posedge clk) o <= x%y; assign p = x%y; endmodule
module t_dva(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [39:0] x=40'h8000000000,y=-1; always_ff @(posedge clk) o <= x/y; assign p = x/y; endmodule
module t_cl1(input clk, input e, output logic [79:0] o, output [31:0] p); wire [31:0] x=0; always_ff @(posedge clk) o <= $clog2(x); assign p = $clog2(x); endmodule
module t_cl2(input clk, input e, output logic [79:0] o, output [31:0] p); wire [31:0] x='1; always_ff @(posedge clk) o <= $clog2(x); assign p = $clog2(x); endmodule
module t_cl3(input clk, input e, output logic [79:0] o, output [31:0] p); wire [63:0] x='1; always_ff @(posedge clk) o <= $clog2(x); assign p = $clog2(x); endmodule
module t_cl4(input clk, input e, output logic [79:0] o, output [31:0] p); wire [79:0] x='1; always_ff @(posedge clk) o <= $clog2(x); assign p = $clog2(x); endmodule
module t_cl5(input clk, input e, output logic [79:0] o, output [31:0] p); wire [79:0] x='1; always_ff @(posedge clk) o <= $countones(x); assign p = $countones(x); endmodule
module t_cl6(input clk, input e, output logic [79:0] o, output [31:0] p); wire [79:0] x=80'h1; always_ff @(posedge clk) o <= $onehot0(x); assign p = $onehot0(x); endmodule
module t_cm1(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [79:0] x=-1, y=1; always_ff @(posedge clk) o <= x<y; assign p = x<y; endmodule
module t_cm2(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [63:0] x=-1; wire [63:0] y=1; always_ff @(posedge clk) o <= x<y; assign p = x<y; endmodule
module t_cm3(input clk, input e, output logic [79:0] o, output [31:0] p); wire signed [4:0] x=-1; wire signed [7:0] y=-1; always_ff @(posedge clk) o <= x==y; assign p = x==y; endmodule
module t_st1(input clk, input e, output logic [79:0] o, output [31:0] p); wire [79:0] x=80'h123456789abcdef01234; always_ff @(posedge clk) o <= {<<8{x}}; assign p = {<<8{x}}; endmodule
module t_st2(input clk, input e, output logic [79:0] o, output [31:0] p); wire [12:0] x=13'h1234; always_ff @(posedge clk) o <= {<<3{x}}; assign p = {<<3{x}}; endmodule
module t_st3(input clk, input e, output logic [79:0] o, output [31:0] p); wire [79:0] x=80'h123456789abcdef01234; always_ff @(posedge clk) o <= {<<5{x}}; assign p = {<<5{x}}; endmodule
module t_rp1(input clk, input e, output logic [79:0] o, output [31:0] p); wire [6:0] x=7'h55; always_ff @(posedge clk) o <= {11{x}}; assign p = {11{x}}; endmodule
module t_sl1(input clk, input e, output logic [79:0] o, output [31:0] p); wire [6:0] x=7'h55; wire [5:0] y=9; always_ff @(posedge clk) o <= x[y]; assign p = x[y]; endmodule
module t_sl2(input clk, input e, output logic [79:0] o, output [31:0] p); wire [79:0] x='1; wire [7:0] y=78; always_ff @(posedge clk) o <= x[y+:8]; assign p = x[y+:8]; endmodule
module t_sl3(input clk, input e, output logic [79:0] o, output [31:0] p); wire [79:0] x='1; wire [7:0] y=2; always_ff @(posedge clk) o <= x[y-:8]; assign p = x[y-:8]; endmodule
module t_ng1(input clk, input e, output logic [79:0] o, output [31:0] p); wire [79:0] x=0; always_ff @(posedge clk) o <= -x; assign p = -x; endmodule
module t_ng2(input clk, input e, output logic [79:0] o, output [31:0] p); wire [0:0] x=1; always_ff @(posedge clk) o <= -x; assign p = -x; endmodule
module t_ab1(input clk, input e, output logic [79:0] o, output [31:0] p); wire [79:0] x=1; always_ff @(posedge clk) o <= &x; assign p = &x; endmodule
