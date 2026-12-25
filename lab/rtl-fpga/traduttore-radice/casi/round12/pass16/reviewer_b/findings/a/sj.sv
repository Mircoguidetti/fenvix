module t_k1(input [7:0] a, output [15:0] y, z, w); assign y = {<<{a}}; assign z = {>>{a}}; assign w = 16'({<<{a}}); endmodule //S a=1 //O y,z,w //W 8000 0100 0080
module t_k2(input clk, input [7:0] a, output logic [15:0] y); always_ff @(posedge clk) y <= {<<4{a}}; endmodule //S clk=0,a=33;clk=1 //O y //W 0 1200
module t_k3(input [7:0] a, output logic [3:0] h, l, output logic [7:0] r); always_comb begin {>>{h, l}} = a; {<<{r}} = a; end endmodule //S a=33 //O h,l,r //W 2 1 84
module t_k4(input a, output [15:0] y, z, w); parameter signed P = 8'hff; localparam int X = 8'shff; localparam logic signed [7:0] A = 4'sd9; assign y = P; assign z = X; assign w = A; endmodule //S a=0 //O y,z,w //W ffff ffff fff9
module t_k5(input [7:0] a, output [7:0] y); function automatic [7:0] f(input [7:0] x); logic [7:0] q; q = {<<2{x}}; return q; endfunction assign y = f(a); endmodule //S a=27 //O y //W e4
module t_k6(input [15:0] a, output [15:0] y); wire [15:0] t; assign t = {{<<{a[7:0]}}, a[15:8]}; assign y = t; endmodule //S a=257 //O y //W 8001
module t_k7(input [7:0] a, output [15:0] y, output [7:0] z); wire [15:0] t = {<<{a}}; assign y = t; assign z = {<<{a[3:0], a[7:4]}}; endmodule //S a=1 //O y,z //W 8000 08
