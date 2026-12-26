module sub(input [7:0] p [0:3], output [31:0] o); assign o={p[0],p[1],p[2],p[3]}; endmodule
module t(input clk, input [31:0] a, output [31:0] y,e,y1,e1);
logic [7:0] m [3:0]; assign {m[3],m[2],m[1],m[0]} = a; 
sub u(m, y); assign e = {m[3],m[2],m[1],m[0]};
logic [7:0] n [0:3]; assign n = m; assign y1={n[0],n[1],n[2],n[3]}; assign e1=a;
endmodule
