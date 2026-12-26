
module ta1(input clk, en, input [15:0] a, b, output logic [63:0] y, e); typedef union packed {logic [15:0] w; struct packed {logic signed [7:0] h; logic [7:0] l;} p; logic [3:0][3:0] n;} u_t; u_t u; assign u.w=a; assign y=u.p.h+(u.n[1]<u.p.l); assign e=64'(8'(a[15:8]))+0+({4'd0,a[7:4]}<a[7:0]); endmodule 
