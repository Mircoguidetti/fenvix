module t(input clk, input [31:0] a, input [1:0] i, output [15:0] y,e,y1,e1,y2,e2,y3,e3,y4,e4,y5,e5);
wire signed [3:0] s4=a[3:0]; assign y = 8'(s4); assign e={{12{s4[3]}},s4};
wire signed [3:0][7:0] p=a; assign y1=p[1]; assign e1=a[15:8];
typedef logic signed [7:0] b_t; b_t [3:0] q; assign q=a; assign y2=q[i]; wire [7:0] b=a[8*i+:8]; assign e2={{8{b[7]}},b};
struct packed {logic signed [3:0] h; logic [2:0] m; logic signed l;} s; assign s=a[7:0]; assign y3=s.h; assign e3={{12{a[7]}},a[7:4]}; assign y4=s.l; assign e4={16{a[0]}};
wire signed [7:0] sb=a[7:0]; assign y5=sb[7:0]; assign e5=a[7:0];
endmodule
