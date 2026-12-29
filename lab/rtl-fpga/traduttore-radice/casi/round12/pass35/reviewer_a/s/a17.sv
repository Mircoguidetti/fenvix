module t(input [15:0] a, input [1:0] i, output [3:0] y, output [7:0] z); logic [0:1][1:0][3:0] v; assign v = a; assign y = v[i[1]][i[0]]; assign z = v[1]; endmodule
