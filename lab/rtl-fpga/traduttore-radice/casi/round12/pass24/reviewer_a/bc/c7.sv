module c7(input clk, input [15:0] u, input bit [15:0] ub, input signed [7:0] s, input [3:0] n, output e1, e2, e3, e4, e5, output [15:0] o);
logic signed [15:0] t; assign t = s >>> 2; logic [15:0] g; assign g = u + t;
typedef logic [15:0] tt; assign e1 = (u + tt'(s >>> 2)) != g; assign e2 = (u + tt'(s >>> 2)) > 16'd700 != (g > 700); int i1, i2; always_comb begin i1 = 0; i2 = 0; for (int i = 0; i < 4; i++) if ((u + tt'(s >>> 2)) > 16'(i * 1000)) i1++; for (int i = 0; i < 4; i++) if (g > 16'(i * 1000)) i2++; end assign e3 = i1 != i2; wire [3:0] c1, c2; for (genvar i = 0; i < 4; i++) begin assign c1[i] = (u + tt'(s >>> i)) > 16'd700; wire signed [15:0] t2 = s >>> i; wire [15:0] g2 = u + t2; assign c2[i] = g2 > 700; end assign e4 = c1 != c2; assign e5 = 0; assign o = 0;
endmodule
