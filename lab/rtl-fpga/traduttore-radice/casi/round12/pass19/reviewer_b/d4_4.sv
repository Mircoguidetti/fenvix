
module kid4(input logic [3:0] i [4], output logic [3:0] o [3:0]); assign o = i; endmodule
module t_arrport(input clk, input [15:0] a, output [15:0] y1, e1); logic [3:0] p [3:0]; logic [3:0] q [0:3]; assign p = '{a[15:12], a[11:8], a[7:4], a[3:0]}; kid4 k(.i(p), .o(q)); assign y1 = {q[0], q[1], q[2], q[3]}; assign e1 = a; endmodule
