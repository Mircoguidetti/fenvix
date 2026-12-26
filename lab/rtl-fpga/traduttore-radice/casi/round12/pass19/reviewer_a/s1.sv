package pp; typedef logic [0:2] up; typedef logic [1:0][1:0][3:0] cube; typedef struct packed { cube c; logic [3:0] n; } st; endpackage
module ps(input pp::up d, output [2:0] q); assign q = d; endmodule
module pc(input pp::cube d, output [15:0] q); assign q = d; endmodule
module pv #(parameter pp::up P = 0)(output [2:0] q); assign q = P; endmodule
module pw #(parameter pp::cube P = 0)(output [15:0] q); assign q = P; endmodule
module t_y1(input clk, input [2:0] a, output bad); wire [2:0] q; ps u('{a[2], a[1], a[0]}, q); assign bad = q != a; endmodule
module t_y2(input clk, input [2:0] a, output bad); function automatic [2:0] f(input pp::up d); return d; endfunction assign bad = f('{a[2], a[1], a[0]}) != a; endmodule
module t_y3(input clk, input [2:0] a, output bad); function automatic pp::up f(input [2:0] d); return '{d[2], d[1], d[0]}; endfunction assign bad = f(a) != a; endmodule
module t_y4(input clk, input [2:0] a, output bad); wire [2:0] q; pv #('{1, 1, 0}) u(q); assign bad = q != 6; endmodule
module t_y5(input clk, input [2:0] a, output bad); wire [2:0] q = pp::up'{a[2], a[1], a[0]}; assign bad = q != a; endmodule
module t_y6(input clk, input [2:0] a, output bad); assign bad = (pp::up'{a[2], a[1], a[0]} == a) != 1; endmodule
module t_y7(input clk, input [2:0] a, output bad); wire [15:0] q; pc u('{default: 4'd5}, q); assign bad = q != 16'h5555; endmodule
module t_y8(input clk, input [2:0] a, output bad); wire [15:0] q; pw #('{default: 4'd5}) u(q); assign bad = q != 16'h5555; endmodule
module t_y9(input clk, input [2:0] a, output bad); function automatic pp::cube f(input [2:0] d); return '{default: {1'b0, d}}; endfunction assign bad = f(a) != {4{1'b0, a}}; endmodule
module t_ya(input clk, input [2:0] a, output bad); wire [15:0] q = pp::cube'{default: 4'd5}; assign bad = q != 16'h5555; endmodule
module t_yb(input clk, input [2:0] a, output bad); pp::st s; always_ff @(posedge clk) s <= '{n: 1, default: 4'd5}; logic g; always_ff @(posedge clk) g <= 1; assign bad = g && s != 20'h55551; endmodule
module t_yc(input clk, input [2:0] a, output bad); localparam pp::up T = '{1, 0, 0}; pp::up r = '{1, 0, 0}; assign bad = T[0] != 1 || r[0] != 1; endmodule
module t_yd(input clk, input [2:0] a, output bad); pp::up m [2]; assign m = '{'{a[2], a[1], a[0]}, '{0, 0, 1}}; assign bad = m[0] != a || m[1] != 1; endmodule
module t_ye(input clk, input [2:0] a, output bad); pp::up m; always_comb case (a[0]) 1: m = '{a[2], 0, 0}; default: m = '{0: a[2], default: 0}; endcase assign bad = m != {a[2], 2'd0}; endmodule
module t_yf(input clk, input [2:0] a, output bad); pp::up m; assign m = a[0] ? '{a[2], a[1], 1} : '{a[2], a[1], 0}; assign bad = m != a; endmodule
