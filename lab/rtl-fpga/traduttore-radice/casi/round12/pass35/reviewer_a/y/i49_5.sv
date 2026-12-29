// [15:0] [m[a[1:0]][1:0]+s +: 2]
module t(input [3:0] a, input signed [3:0] s, input [15:0] d, input [11:0] mm, output [1:0] y);
typedef logic signed [2:0] T; typedef enum logic [2:0] {E0,E1,E5=5} en; en e; parameter W=5; parameter P=3; localparam signed [2:0] K=-2; struct packed {logic [2:0] x; logic signed [2:0] y; logic z;} st; assign st=d[6:0]; assign e=en'(a[2:0]);
logic [2:0] m [0:3]; assign m[0]=mm[2:0]; assign m[1]=mm[5:3]; assign m[2]=mm[8:6]; assign m[3]=mm[11:9]; wire [15:0] v; assign v=d[15:0]; function automatic [2:0] f(input [2:0] x); f=x^3'd2; endfunction
assign y=v[m[a[1:0]][1:0]+s +: 2]; endmodule
